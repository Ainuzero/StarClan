#!/usr/bin/env bash
# tools/ci/install_godot.sh [--templates]
# Contoh siap pakai (versi & URL [CEK ULANG] - skrip mencoba dua basis URL).
set -euo pipefail

VER="${GODOT_TAG:-4.8-stable}"
FILE="Godot_v${VER}_linux.x86_64"
BASES=("https://github.com/godotengine/godot-builds/releases/download/${VER}" "https://github.com/godotengine/godot/releases/download/${VER}")

mkdir -p "$HOME/godot_bin"
cd "$HOME/godot_bin"
USED=""
for b in "${BASES[@]}"; do
  if curl -fsSL -o godot.zip "$b/${FILE}.zip"; then
    USED="$b"
    break
  fi
done
[ -n "$USED" ] || { echo "Gagal mengunduh Godot ${VER}"; exit 1; }
unzip -q -o godot.zip
chmod +x "$FILE"
sudo ln -sf "$PWD/$FILE" /usr/local/bin/godot
godot --version

if [ "${1:-}" = "--templates" ]; then
  curl -fsSL -o templates.tpz "$USED/Godot_v${VER}_export_templates.tpz"
  unzip -q -o templates.tpz
  TPL="$HOME/.local/share/godot/export_templates/${VER/-/.}"
  mkdir -p "$TPL"
  mv templates/* "$TPL/"
fi
