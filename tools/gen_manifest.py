#!/usr/bin/env python3
"""Deterministically generate data/manifest.json from data/*.json table files."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    data_dir = ROOT / "data"
    tables: dict[str, str] = {}
    for p in sorted(data_dir.glob("*.json")):
        if p.name in ("manifest.json", "balance.json"):
            continue
        data = json.loads(p.read_text(encoding="utf-8"))
        if not isinstance(data, dict) or not isinstance(data.get("rows"), list):
            continue
        tables[p.stem] = f"res://data/{p.name}"

    manifest = {
        "tables": dict(sorted(tables.items())),
        "balance": "res://data/balance.json" if (data_dir / "balance.json").exists() else "",
    }
    (data_dir / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print("gen_manifest.py: OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
