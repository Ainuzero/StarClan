#!/usr/bin/env bash
set -euo pipefail

readonly VERSION="4.8-stable"
readonly WORK_DIR="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/starclan-godot-${VERSION}"
readonly BIN_ARCHIVE="${WORK_DIR}/Godot_v${VERSION}_linux.x86_64.zip"
readonly TEMPLATE_ARCHIVE="${WORK_DIR}/Godot_v${VERSION}_export_templates.tpz"
readonly INSTALL_DIR="${HOME}/.local/bin"
readonly TEMPLATE_DIR="${HOME}/.local/share/godot/export_templates/4.8.stable"

mkdir -p "$WORK_DIR" "$INSTALL_DIR" "$TEMPLATE_DIR"
curl -fsSL --retry 3 \
  "https://github.com/godotengine/godot/releases/download/${VERSION}/Godot_v${VERSION}_linux.x86_64.zip" \
  -o "$BIN_ARCHIVE"
printf '%s  %s\n' \
  "df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893" \
  "$BIN_ARCHIVE" | sha256sum --check

curl -fsSL --retry 3 \
  "https://github.com/godotengine/godot/releases/download/${VERSION}/Godot_v${VERSION}_export_templates.tpz" \
  -o "$TEMPLATE_ARCHIVE"
printf '%s  %s\n' \
  "b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78" \
  "$TEMPLATE_ARCHIVE" | sha256sum --check

mkdir -p "${WORK_DIR}/binary" "${WORK_DIR}/templates"
unzip -q "$BIN_ARCHIVE" -d "${WORK_DIR}/binary"
unzip -q "$TEMPLATE_ARCHIVE" -d "${WORK_DIR}/templates"
install -m 0755 "${WORK_DIR}/binary/Godot_v${VERSION}_linux.x86_64" "${INSTALL_DIR}/godot"
cp -a "${WORK_DIR}/templates/templates/." "$TEMPLATE_DIR/"

if [ -n "${GITHUB_PATH:-}" ]; then
  printf '%s\n' "$INSTALL_DIR" >> "$GITHUB_PATH"
fi
"${INSTALL_DIR}/godot" --headless --version
