#!/usr/bin/env bash
# tools/ci/setup_android.sh
# (1) cari SDK: ${ANDROID_SDK_ROOT:-${ANDROID_HOME:-/usr/local/lib/android/sdk}}
# (2) "yes | sdkmanager --licenses"; sdkmanager --install "platform-tools" "cmdline-tools;latest" "build-tools;35.0.1" "platforms;android-35"
# (3) buat debug.keystore dgn keytool (alias androiddebugkey, sandi android, pkcs12)
# (4) jalankan "godot --headless --editor --quit --path ." sekali; temukan ~/.config/godot/editor_settings-*.tres
#     (bila tak ada buat editor_settings-4.tres dan editor_settings-4.8.tres berisi [gd_resource type="EditorSettings" format=3] + [resource]);
#     sisipkan di bawah [resource]: export/android/android_sdk_path = "<SDK>" dan export/android/java_sdk_path = "<JAVA_HOME>"
# (5) tulis ke $GITHUB_ENV: GODOT_ANDROID_KEYSTORE_DEBUG_PATH, ..._USER=androiddebugkey, ..._PASSWORD=android
set -euo pipefail

SDK="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-/usr/local/lib/android/sdk}}"
if [ ! -d "$SDK" ]; then
  echo "setup_android: SDK tidak ada di $SDK (cek env ANDROID_SDK_ROOT/ANDROID_HOME)" >&2
  # lanjut: Godot boleh bisa menemukan SDK sendiri; catat dan lanjut dengan jalan
  SDK=""
fi

JAVA_HOME="${JAVA_HOME:-$(dirname "$(dirname "$(command -v java 2>/dev/null || echo java)")")}"

if [ -n "$SDK" ]; then
  SDKMGR="$(command -v sdkmanager 2>/dev/null || true)"
  if [ -z "$SDKMGR" ]; then
    for cand in \
      "$SDK/cmdline-tools/latest/bin/sdkmanager" \
      "$SDK/cmdline-tools/"*/bin/sdkmanager \
      "$SDK/tools/bin/sdkmanager"; do
      if [ -x "$cand" ]; then
        SDKMGR="$cand"
        break
      fi
    done
  fi
  if [ -n "$SDKMGR" ]; then
    export PATH="$(dirname "$SDKMGR"):$PATH"
    set +o pipefail
    yes | "$SDKMGR" --licenses >/dev/null 2>&1 || true
    set -o pipefail
    "$SDKMGR" --install "platform-tools" "cmdline-tools;latest" "build-tools;35.0.1" "platforms;android-35"
  else
    echo "setup_android: sdkmanager tidak ditemukan di $SDK" >&2
    exit 1
  fi
fi

# debug keystore
# - Kalau secret ANDROID_DEBUG_KEYSTORE_BASE64 diset -> pakai keystore itu (stabil,
#   sehingga APK CI berikutnya bisa install di atas APK CI sebelumnya).
# - Kalau tidak ada secret -> buat keystore baru (pertama kali), lalu simpan base64-nya
#   sebagai output workflow supaya bisa disalin ke Settings > Secrets.
KEYSTORE="${GITHUB_WORKSPACE:-$PWD}/build/debug.keystore"
mkdir -p "$(dirname "$KEYSTORE")"
if [ -n "${ANDROID_DEBUG_KEYSTORE_BASE64:-}" ]; then
  echo "$ANDROID_DEBUG_KEYSTORE_BASE64" | base64 -d > "$KEYSTORE"
  echo "setup_android: memakai keystore dari secret ANDROID_DEBUG_KEYSTORE_BASE64"
else
  keytool -genkeypair -v -keystore "$KEYSTORE" -storetype pkcs12 -alias androiddebugkey \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass android -keypass android -dname "CN=Android Debug,O=Android,C=US"
  echo "setup_android: keystore debug baru dibuat (simpan base64-nya sebagai secret agar stabil)"
fi
if [ -n "${GITHUB_OUTPUT:-}" ]; then
  {
    echo "keystore_base64<<EOF"
    base64 -w0 "$KEYSTORE"
    echo "EOF"
  } >> "$GITHUB_OUTPUT"
fi

# editor settings agar export android tahu SDK & JAVA_HOME
if [ -n "$SDK" ]; then
  EDITOR_DIR="$HOME/.config/godot"
  mkdir -p "$EDITOR_DIR"
  for fname in editor_settings-4.tres editor_settings-4.8.tres; do
    file="$EDITOR_DIR/$fname"
    if [ ! -f "$file" ]; then
      printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\n' > "$file"
    fi
    # sisipkan kunci bila belum ada (konvensi: baris [resource] lalu param)
    if ! grep -q "android_sdk_path" "$file"; then
      # sisipkan tepat setelah baris [resource] pertama
      awk -v sdk="$SDK" -v java="$JAVA_HOME" '
        { if ($0 ~ /^\[resource\]/ && !done) { print; print "export/android/android_sdk_path = \"" sdk "\""; print "export/android/java_sdk_path = \"" java "\""; done=1; next } print }
      ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
    fi
  done
fi

if [ -n "${GITHUB_ENV:-}" ]; then
  {
    echo "GODOT_ANDROID_KEYSTORE_DEBUG_PATH=$KEYSTORE"
    echo "GODOT_ANDROID_KEYSTORE_DEBUG_USER=androiddebugkey"
    echo "GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=android"
  } >> "$GITHUB_ENV"
fi

echo "setup_android: selesai (sdk=$SDK java=$JAVA_HOME keystore=$KEYSTORE)"
