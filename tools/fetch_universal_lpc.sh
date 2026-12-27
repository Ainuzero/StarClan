#!/usr/bin/env bash
# Ambil hanya sumber sprite + metadata LPC yang diperlukan; UI Vite/Mithril tidak dibundel ke game.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="${LPC_DIR:-$ROOT/.cache/universal-lpc}"
URL="https://github.com/LiberatedPixelCup/Universal-LPC-Spritesheet-Character-Generator.git"
REF="${LPC_REF:-master}"

mkdir -p "$(dirname "$DEST")"
if [ ! -d "$DEST/.git" ]; then
  git clone --depth 1 --filter=blob:none --sparse --branch "$REF" "$URL" "$DEST"
else
  git -C "$DEST" fetch --depth 1 origin "$REF"
  git -C "$DEST" checkout -f FETCH_HEAD
fi

git -C "$DEST" sparse-checkout set --no-cone \
  '/CREDITS.csv' \
  '/LICENSE' \
  '/README.md' \
  '/sheet_definitions/' \
  '/spritesheets/body/bodies/' \
  '/spritesheets/head/heads/human/' \
  '/spritesheets/headwear/' \
  '/spritesheets/hat/' \
  '/spritesheets/accessory/' \
  '/spritesheets/neck/' \
  '/spritesheets/facial/' \
  '/spritesheets/eyes/human/' \
  '/spritesheets/hair/' \
  '/spritesheets/cape/' \
  '/spritesheets/torso/clothes/' \
  '/spritesheets/torso/armour/' \
  '/spritesheets/legs/pants/' \
  '/spritesheets/legs/armour/' \
  '/spritesheets/feet/boots/' \
  '/spritesheets/arms/hands/' \
  '/spritesheets/arms/gloves/'

test -s "$DEST/CREDITS.csv"
test -d "$DEST/spritesheets/body/bodies"
test -d "$DEST/sheet_definitions"

echo "Universal LPC source siap di: $DEST"
echo "Branch sumber: $REF"
echo "Catatan: folder web Vite/Mithril tidak dimasukkan ke build Godot."
