#!/usr/bin/env bash
# make_ryu.sh: bangun sheet karakter Ryu (128x128, sel 16x32) dari Universal LPC
# lalu|style-kan ke palet StarClan (starclan_50) + normal map.
#
# Sumber LPC (lokal):
#   /storage/emulated/0/Project/Sprite maker/Universal LPC/spritesheets/
#     cape/solid/bg                                     -> jubah merah gelap
#     body/bodies/male                                  -> kulit
#     head/heads/human/male                             -> kepala
#     hair/idol/adult                                   -> rambut idol (CC0)
#     torso/clothes/longsleeve/longsleeve/male          -> baju hitam
#     legs/pants/male                                   -> celana hitam
#     legs/armour/plate/male                            -> armor lutut perak
#     feet/boots/basic/male                             -> sepatu perak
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
