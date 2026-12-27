#!/usr/bin/env python3
"""Validator modular untuk data/asset_catalog.json.
Memeriksa: id unik, kind valid, src ada di repo, pack asli terdaftar di ASSET_LICENSES.csv,
dan struktur tileset (tile=16, koordinat unik, walkable/solid konsisten)."""

from __future__ import annotations

import csv
import json
from pathlib import Path
from typing import List, Set, Tuple

VALID_KINDS = {
    "tileset", "prop", "character", "portrait", "ship", "planet", "ui", "icon", "fx"
}


def validate(root: Path) -> List[str]:
    problems: List[str] = []
    catalog_path = root / "data" / "asset_catalog.json"
    if not catalog_path.exists():
        return ["data/asset_catalog.json tidak ada"]

    data = json.loads(catalog_path.read_text(encoding="utf-8"))
    rows = data.get("rows", [])
    if not isinstance(rows, list):
        return ["data/asset_catalog.json: 'rows' harus berupa array"]

    known_packs: Set[str] = set()
    csv_path = root / "docs" / "ASSET_LICENSES.csv"
    if csv_path.exists():
        with csv_path.open(encoding="utf-8", newline="") as fh:
            for r in csv.DictReader(fh):
                pid = (r.get("pack_id") or "").strip()
                if pid:
                    known_packs.add(pid)

    seen_ids: Set[str] = set()
    for row in rows:
        rid = str(row.get("id", "")).strip()
        if not rid:
            problems.append("asset_catalog: ada baris tanpa 'id'")
            continue
        if rid in seen_ids:
            problems.append(f"asset_catalog: id duplikat '{rid}'")
        seen_ids.add(rid)

        kind = str(row.get("kind", "")).strip()
        if kind not in VALID_KINDS:
            problems.append(f"asset_catalog '{rid}': kind tak valid '{kind}'")

        src_str = str(row.get("src", "")).strip()
        if not src_str:
            problems.append(f"asset_catalog '{rid}': field 'src' kosong")
        else:
            src_path = root / src_str.replace("res://", "")
            if not src_path.exists():
                problems.append(f"asset_catalog '{rid}': berkas src tidak ada: {src_str}")

        pack = str(row.get("pack", "")).strip()
        if pack and pack.lower() not in {"placeholder", "original"} and pack not in known_packs:
            problems.append(f"asset_catalog '{rid}': pack '{pack}' tak terdaftar di ASSET_LICENSES.csv")

        if kind == "tileset":
            if int(row.get("tile", 0)) not in (16, 32):
                problems.append(f"asset_catalog '{rid}': tileset harus punya 'tile': 16 atau 32")
            tiles = row.get("tiles", {})
            if not isinstance(tiles, dict) or not tiles:
                problems.append(f"asset_catalog '{rid}': tileset wajib punya 'tiles'")
            else:
                used_coords: Set[Tuple[int, int]] = set()
                for tname, tdef in tiles.items():
                    if not isinstance(tdef, list) or len(tdef) < 3:
                        problems.append(f"asset_catalog '{rid}': tile '{tname}' format harus [col, row, flags]")
                        continue
                    coord = (int(tdef[0]), int(tdef[1]))
                    if coord in used_coords:
                        problems.append(f"asset_catalog '{rid}': koordinat ganda {coord} pada '{tname}'")
                    used_coords.add(coord)
                    flags = tdef[2]
                    if isinstance(flags, dict) and flags.get("walkable") and flags.get("solid"):
                        problems.append(f"asset_catalog '{rid}': tile '{tname}' tidak boleh walkable & solid sekaligus")
    return problems
