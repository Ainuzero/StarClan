#!/usr/bin/env bash
# make_apollo_assets.sh: aset kapal bergaya "Apollo-Era NASA" (referensi gambar
# dari pengguna) -> assets/art/.
#
# Semua warna aset ini langsung diambil dari palet starclan_50, jadi audit_palette
# lolos tanpa tahap quantize tambahan.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

python3 tools/gen_apollo_assets.py --out-dir assets/art
find assets/art -name "*.meta.json" -delete
echo "OK."
