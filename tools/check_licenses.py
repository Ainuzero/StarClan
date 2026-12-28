#!/usr/bin/env python3
"""Verify non-placeholder/non-original assets in data/asset_catalog.json are recorded in docs/ASSET_LICENSES.csv."""

from __future__ import annotations

import csv
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    cat_path = ROOT / "data" / "asset_catalog.json"
    lic_path = ROOT / "docs" / "ASSET_LICENSES.csv"
    if not cat_path.exists():
        print("check_licenses.py: OK (no catalog)")
        return 0

    cat = json.loads(cat_path.read_text(encoding="utf-8"))
    licensed_ids: set[str] = set()
    if lic_path.exists():
        with lic_path.open("r", encoding="utf-8", newline="") as f:
            for row in csv.DictReader(f):
                rid = str(row.get("id", row.get("pack_id", ""))).strip()
                if rid and str(row.get("license", "")).strip():
                    licensed_ids.add(rid)

    errors: list[str] = []
    for row in cat.get("rows", []):
        pack = str(row.get("pack", "placeholder")).strip()
        if pack in ("placeholder", "original", ""):
            continue
        rid = str(row.get("id", ""))
        if rid not in licensed_ids and pack not in licensed_ids:
            errors.append(f"Asset '{rid}' (pack={pack}) missing entry in docs/ASSET_LICENSES.csv")

    if errors:
        for e in errors:
            print(f"LICENSE ERROR: {e}", file=sys.stderr)
        return 1
    print("check_licenses.py: OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
