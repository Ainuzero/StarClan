#!/usr/bin/env bash
# tools/ci/setup_android.sh
# Menyiapkan SDK Android + debug keystore + editor settings Godot untuk ekspor APK debug.
# Prinsip: bagian opsional (unduh paket SDK) dibuat best-effort dan mencetak diagnostik;
# yang wajib hanya keystore dan path SDK/JAVA untuk Godot.
set -euo pipefail

log() { echo "setup_android: $*"; }

# (1) cari SDK
SDK=""
for cand in "${ANDROID_SDK_ROOT:-}" "${ANDROID_HOME:-}" "/usr/local/lib/android/sdk" "$HOME/Android/Sdk"; do
  if [ -n "$cand" ] && [ -d "$cand" ]; then
    SDK="$cand"
    break
  fi
done
if [ -z "$SDK" ]; then
  log "SDK tidak ditemukan di ANDROID_SDK_ROOT/ANDROID_HOME/kandidat standar"
else
  log "SDK=$SDK"
  ls -1 "$SDK" 2>/dev/null | tr '\n' ' '; echo
fi

# (2) JAVA_HOME + keytool
if [ -z "${JAVA_HOME:-}" ]; then
  JAVA_BIN="$(command -v java 2>/dev/null || true)"
  if [ -n "$JAVA_BIN" ]; then
    JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$JAVA_BIN")")")"
  fi
fi
KEYTOOL="$(command -v keytool 2>/dev/null || true)"
if [ -z "$KEYTOOL" ] && [ -n "$JAVA_HOME" ] && [ -x "$JAVA_HOME/bin/keytool" ]; then
  KEYTOOL="$JAVA_HOME/bin/keytool"
fi
if [ -z "${JAVA_HOME:-}" ] || [ -z "$KEYTOOL" ]; then
  log "JAVA_HOME atau keytool tidak ditemukan (JAVA_HOME=${JAVA_HOME:-kosong})"
  exit 1
fi
log "JAVA_HOME=$JAVA_HOME keytool=$KEYTOOL"
"$KEYTOOL" -help >/dev/null 2>&1 || true

# (3) sdkmanager: terima lisensi + pasang paket (best-effort; runner biasanya sudah punya SDK)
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
    log "sdkmanager=$SDKMGR"
    set +o pipefail
    (yes | timeout 180 "$SDKMGR" --sdk_root="$SDK" --licenses >/dev/null 2>&1) || log "lisensi: dilewati/gagal (tidak fatal)"
    set -o pipefail
    if timeout 600 "$SDKMGR" --sdk_root="$SDK" --install \
        "platform-tools" "platforms;android-35" "build-tools;35.0.1"; then
      log "paket SDK terpasang"
    else
      log "PERINGATAN: sdkmanager --install gagal (lanjut; pakai SDK yang sudah ada)"
    fi
  else
    log "PERINGATAN: sdkmanager tidak ditemukan di $SDK (lanjut)"
  fi
  log "isi SDK: $(ls -1 "$SDK" | tr '\n' ' ')"
  for sub in platforms build-tools; do
    if [ -d "$SDK/$sub" ]; then
      log "$sub: $(ls -1 "$SDK/$sub" | tr '\n' ' ')"
    fi
  done
fi

# (4) debug keystore
KEYSTORE="${GITHUB_WORKSPACE:-$PWD}/build/debug.keystore"
mkdir -p "$(dirname "$KEYSTORE")"
rm -f "$KEYSTORE"
"$KEYTOOL" -genkeypair -v -keystore "$KEYSTORE" -storetype pkcs12 -alias androiddebugkey \
  -keyalg RSA -keysize 2048 -storepass android -keypass android \
  -dname "CN=Android Debug,O=Android,C=US" -validity 10000
log "keystore dibuat: $KEYSTORE"

# (5) editor settings agar ekspor Android tahu SDK & JAVA_HOME
if [ -n "$SDK" ]; then
  EDITOR_DIR="$HOME/.config/godot"
  mkdir -p "$EDITOR_DIR"
  for fname in editor_settings-4.tres editor_settings-4.8.tres; do
    file="$EDITOR_DIR/$fname"
    if [ ! -f "$file" ]; then
      printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\n' > "$file"
    fi
    if ! grep -q "android_sdk_path" "$file"; then
      awk -v sdk="$SDK" -v java="$JAVA_HOME" '
        { if ($0 ~ /^\[resource\]/ && !done) { print; print "export/android/android_sdk_path = \"" sdk "\""; print "export/android/java_sdk_path = \"" java "\""; done=1; next } print }
      ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
    fi
    log "editor settings: $file"
  done
fi

# (6) variabel untuk Godot
if [ -n "${GITHUB_ENV:-}" ]; then
  {
    echo "GODOT_ANDROID_KEYSTORE_DEBUG_PATH=$KEYSTORE"
    echo "GODOT_ANDROID_KEYSTORE_DEBUG_USER=androiddebugkey"
    echo "GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=android"
    if [ -n "$SDK" ]; then
      echo "ANDROID_SDK_ROOT=$SDK"
      echo "ANDROID_HOME=$SDK"
    fi
  } >> "$GITHUB_ENV"
fi

log "selesai (sdk=${SDK:-kosong} java=$JAVA_HOME keystore=$KEYSTORE)"
