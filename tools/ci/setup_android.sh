#!/usr/bin/env bash
set -euo pipefail

SDK_ROOT="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [ -z "$SDK_ROOT" ]; then
  echo "ERROR: Android SDK path is missing (ANDROID_HOME/ANDROID_SDK_ROOT)." >&2
  exit 1
fi

if command -v sdkmanager >/dev/null 2>&1; then
  SDKMANAGER="$(command -v sdkmanager)"
else
  SDKMANAGER="${SDK_ROOT}/cmdline-tools/latest/bin/sdkmanager"
fi
if [ ! -x "$SDKMANAGER" ]; then
  echo "ERROR: sdkmanager not found under ${SDK_ROOT}." >&2
  exit 1
fi

python3 - "$SDKMANAGER" <<'PY'
import subprocess
import sys

subprocess.run(
    [sys.argv[1], "--licenses"],
    input="y\n" * 100,
    text=True,
    check=True,
)
PY

"$SDKMANAGER" --install \
  "platform-tools" \
  "platforms;android-36" \
  "build-tools;36.1.0" \
  "ndk;29.0.14206865" \
  "cmake;3.22.1"

DEBUG_KEYSTORE="${HOME}/.android/debug.keystore"
mkdir -p "$(dirname "$DEBUG_KEYSTORE")"
if [ ! -f "$DEBUG_KEYSTORE" ]; then
  keytool -genkeypair \
    -keystore "$DEBUG_KEYSTORE" \
    -storetype PKCS12 \
    -storepass android \
    -alias androiddebugkey \
    -keypass android \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US"
fi

{
  printf 'ANDROID_HOME=%s\n' "$SDK_ROOT"
  printf 'ANDROID_SDK_ROOT=%s\n' "$SDK_ROOT"
  printf 'GODOT_ANDROID_KEYSTORE_DEBUG_PATH=%s\n' "$DEBUG_KEYSTORE"
  printf 'GODOT_ANDROID_KEYSTORE_DEBUG_USER=androiddebugkey\n'
  printf 'GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=android\n'
} >> "${GITHUB_ENV:?GITHUB_ENV must be provided by GitHub Actions}"
