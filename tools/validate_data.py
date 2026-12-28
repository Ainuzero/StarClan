#!/usr/bin/env python3
"""Modular JSON validator for res://data/*.json, localization parity, and registered validators."""

from __future__ import annotations

import importlib.util
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def _load_json(path: Path) -> object:
    return json.loads(path.read_text(encoding="utf-8"))


def main() -> int:
    errors: list[str] = []
    data_dir = ROOT / "data"
    manifest_path = data_dir / "manifest.json"
    if not manifest_path.exists():
        print("ERROR: data/manifest.json missing")
        return 1

    manifest = _load_json(manifest_path)
    if not isinstance(manifest, dict):
        print("ERROR: data/manifest.json must be JSON object")
        return 1

    for t_name, res_path in manifest.get("tables", {}).items():
        rel = str(res_path).replace("res://", "")
        p = ROOT / rel
        if not p.exists():
            errors.append(f"Manifest table '{t_name}' file missing: {rel}")
            continue
        parsed = _load_json(p)
        if not isinstance(parsed, dict) or not isinstance(parsed.get("rows"), list):
            errors.append(f"Table '{t_name}' must contain 'rows' list")

    loc_id_path = data_dir / "loc" / "id.json"
    loc_en_path = data_dir / "loc" / "en.json"
    loc_id = _load_json(loc_id_path) if loc_id_path.exists() else {}
    loc_en = _load_json(loc_en_path) if loc_en_path.exists() else {}
    if not isinstance(loc_id, dict) or not isinstance(loc_en, dict):
        errors.append("loc/id.json and loc/en.json must be dicts")
        loc_id = {}
        loc_en = {}
    else:
        only_id = set(loc_id.keys()) - set(loc_en.keys())
        only_en = set(loc_en.keys()) - set(loc_id.keys())
        if only_id:
            errors.append(f"Keys in id.json missing in en.json: {sorted(only_id)[:10]}")
        if only_en:
            errors.append(f"Keys in en.json missing in id.json: {sorted(only_en)[:10]}")

    cat_path = data_dir / "asset_catalog.json"
    catalog_ids: set[str] = set()
    if cat_path.exists():
        cat = _load_json(cat_path)
        if isinstance(cat, dict):
            for row in cat.get("rows", []):
                cid = str(row.get("id", ""))
                if cid:
                    catalog_ids.add(cid)
                    src = str(row.get("src", "")).replace("res://", "")
                    if src and not (ROOT / src).exists():
                        errors.append(f"Asset catalog '{cid}' file missing on disk: {src}")

    validators_dir = ROOT / "tools" / "validators"
    if validators_dir.exists():
        for py_file in sorted(validators_dir.glob("*.py")):
            spec = importlib.util.spec_from_file_location(f"val_{py_file.stem}", py_file)
            if spec and spec.loader:
                mod = importlib.util.module_from_spec(spec)
                spec.loader.exec_module(mod)
                if hasattr(mod, "validate"):
                    errors.extend(mod.validate(ROOT, loc_id, loc_en, catalog_ids))

    if errors:
        for err in errors:
            print(f"VALIDATION ERROR: {err}", file=sys.stderr)
        return 1
    print("validate_data.py: OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
