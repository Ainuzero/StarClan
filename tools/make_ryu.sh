#!/usr/bin/env bash
# make_ryu.sh: bangun sheet karakter Ryu (128x128, sel 16x32) dari Universal LPC
# lalu|style-kan ke palet StarClan (starclan_50) + normal map.
#
# Sumber LPC (lokal):
#   /storage/emulated/0/Project/Sprite maker/Universal LPC/spritesheets/
#     body/bodies/male/{idle,walk}.png
#     head/heads/human/male/{idle,walk}.png
#     hair/idol/adult/{idle,walk}.png
#     torso/armour/plate/male/{idle,walk}.png
#
# Output:
#   assets/art/characters/ryu/ryu_sheet.png
#   assets/art/characters/ryu/ryu_sheet_n.png
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

OUT_DIR="assets/art/characters/ryu"
mkdir -p "$OUT_DIR" build

echo "[1/3] susun dari Universal LPC ..."
python3 tools/build_character_lpc.py \
  --out build/ryu_lpc_raw.png \
  --hair "${LPC_HAIR:-idol}" \
  --armour "${LPC_ARMOUR:-plate}" \
  --preview build/ryu_lpc_preview.png --preview-zoom 5

echo "[2/3] style ke palet starclan_50 + normal map ..."
# hapus meta idempotensi lama supaya sheet selalu dibangun ulang dari LPC
rm -f "$OUT_DIR/ryu_sheet.meta.json" "$OUT_DIR/ryu_sheet_n.meta.json"
python3 tools/stylize_pixelart.py \
  build/ryu_lpc_raw.png "$OUT_DIR/ryu_sheet.png" \
  --preset character --normal

echo "[3/3] rapikan ..."
rm -f "$OUT_DIR/ryu_sheet.meta.json" "$OUT_DIR/ryu_sheet_n.meta.json"
cp build/ryu_lpc_preview.png build/ryu_preview.png 2>/dev/null || true
ls -la "$OUT_DIR"
echo "Selesai."
