#!/usr/bin/env python3
"""gen_manifest.py: tulis data/manifest.json dari daftar tabel yang ada di folder data/
(deterministik, urut abjad)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
MANIFEST = DATA / "manifest.json"

# tabel yang diharapkan ada di data/; yang tak ada dilewati tanpa error
TABLE_FILES = [
    ("assets", "asset_catalog.json"),
    ("audio", "audio_catalog.json"),
    ("items", "items.json"),
    ("recipes", "recipes.json"),
    ("crew", "crew.json"),
    ("ships", "ships.json"),
    ("factions", "factions.json"),
    ("goods", "goods.json"),
    ("buildings", "buildings.json"),
    ("biomes", "biomes.json"),
    ("galaxy_params", "galaxy_params.json"),
]


def main() -> int:
    tables: dict[str, str] = {}
    for key, name in TABLE_FILES:
        path = DATA / name
        if path.exists():
            tables[key] = f"res://data/{name}"

    manifest = {"tables": dict(sorted(tables.items())), "balance": "res://data/balance.json"}

    MANIFEST.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"gen_manifest: menulis {MANIFEST.relative_to(ROOT)} ({len(tables)} tabel)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
