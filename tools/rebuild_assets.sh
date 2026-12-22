#!/usr/bin/env bash
# rebuild_assets.sh: baca data/asset_catalog.json; jalankan stylize untuk baris dengan "raw"
# dan pack asli, lalu jalankan gen_placeholders.py untuk semua aset pack "placeholder".
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

python3 - <<'PY'
import json, subprocess, sys
from pathlib import Path

root = Path.cwd()
catalog = json.loads((root / "data" / "asset_catalog.json").read_text(encoding="utf-8"))
for row in catalog.get("rows", []):
    pack = str(row.get("pack", ""))
    raw = str(row.get("raw", "")).strip()
    if pack in ("", "placeholder", "original") or not raw:
        continue
    src = root / raw.replace("res://", "")
    dst = root / str(row["src"]).replace("res://", "")
    if not src.exists():
        print(f"rebuild_assets: PERINGATAN raw tidak ada: {src}", file=sys.stderr)
        continue
    preset = str(row.get("preset", "prop"))
    cmd = [sys.executable, "tools/stylize_pixelart.py", str(src), str(dst), "--preset", preset]
    if row.get("normal"):
        cmd.append("--normal")
    if row.get("emissive"):
        cmd.append("--emissive")
    subprocess.run(cmd, check=True)
PY

python3 tools/gen_placeholders.py
python3 tools/gen_credits.py
echo "rebuild_assets: selesai"
