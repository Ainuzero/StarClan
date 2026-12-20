#!/usr/bin/env python3
"""check_licenses.py: tiap baris katalog (asset_catalog & audio_catalog) dengan pack bukan
"placeholder"/"original" harus punya baris di docs/ASSET_LICENSES.csv dengan license terisi &
downloaded=yes; baris CC-BY wajib credit_text. Katalog kosong = lolos."""

from __future__ import annotations

import csv
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
CSV_PATH = ROOT / "docs" / "ASSET_LICENSES.csv"

problems: list[str] = []


def load_csv() -> list[dict[str, str]]:
    if not CSV_PATH.exists():
        return []
    with CSV_PATH.open(encoding="utf-8", newline="") as fh:
        return list(csv.DictReader(fh))


def check_catalog(name: str, path: Path) -> None:
    if not path.exists():
        return
    data = json.loads(path.read_text(encoding="utf-8"))
    rows = data.get("rows", []) if isinstance(data, dict) else data
    csv_rows = load_csv()
    csv_by_pack = {r.get("pack_id", ""): r for r in csv_rows}
    for row in rows:
        pack = str(row.get("pack", row.get("pack_id", "")))
        if not pack:
            continue
        if pack.lower() in {"placeholder", "original"}:
            continue
        csv_row = csv_by_pack.get(pack)
        if csv_row is None:
            problems.append(f"{name}: pack '{pack}' tidak ada di docs/ASSET_LICENSES.csv")
            continue
        license_val = csv_row.get("license", "").strip()
        downloaded = csv_row.get("downloaded", "").strip().lower()
        if not license_val:
            problems.append(f"{name}: pack '{pack}' license kosong di ASSET_LICENSES.csv")
        if downloaded != "yes":
            problems.append(f"{name}: pack '{pack}' downloaded != yes di ASSET_LICENSES.csv")
        license_low = license_val.lower()
        if "cc-by" in license_low or "creative commons attribution" in license_low:
            credit = csv_row.get("credit_text", "").strip()
            if not credit:
                problems.append(f"{name}: pack '{pack}' CC-BY wajib credit_text di ASSET_LICENSES.csv")


def main() -> int:
    check_catalog("asset_catalog", DATA / "asset_catalog.json")
    check_catalog("audio_catalog", DATA / "audio_catalog.json")

    if problems:
        for p in problems:
            print(p)
        print(f"check_licenses: GAGAL ({len(problems)} masalah)", file=sys.stderr)
        return 1

    print("check_licenses: OK (katalog kosong atau lisensi lengkap)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
