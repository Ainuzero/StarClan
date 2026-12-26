#!/usr/bin/env python3
"""validate_data.py: parse semua JSON di data/, cocokkan manifest, id unik per tabel,
paritas kunci loc id.json == en.json. Arsitektur modular: tools/validators/*.py dimuat otomatis."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
VALIDATORS = ROOT / "tools" / "validators"

problems: list[str] = []


def load_json(path: Path) -> dict:
    try:
        with path.open(encoding="utf-8") as fh:
            return json.load(fh)
    except json.JSONDecodeError as exc:
        problems.append(f"{path.relative_to(ROOT)}: JSON tak valid: {exc}")
        return {}


def check_manifest() -> dict:
    manifest_path = DATA / "manifest.json"
    if not manifest_path.exists():
        problems.append("data/manifest.json tidak ada")
        return {}
    manifest = load_json(manifest_path)
    if "tables" not in manifest:
        problems.append("data/manifest.json tanpa kunci 'tables'")
        return {}
    for name, path_str in manifest["tables"].items():
        path = ROOT / str(path_str).replace("res://", "")
        if not path.exists():
            problems.append(f"manifest tabel '{name}' -> {path_str} tidak ada")
    if "balance" in manifest and not (ROOT / str(manifest["balance"]).replace("res://", "")).exists():
        problems.append(f"manifest balance -> {manifest['balance']} tidak ada")
    return manifest


def check_table(name: str, path: Path) -> None:
    data = load_json(path)
    if "rows" not in data:
        problems.append(f"{path.relative_to(ROOT)}: tanpa kunci 'rows'")
        return
    seen: set[str] = set()
    for row in data["rows"]:
        rid = row.get("id")
        if rid is None:
            problems.append(f"{path.relative_to(ROOT)}: baris tanpa 'id'")
            continue
        if rid in seen:
            problems.append(f"{path.relative_to(ROOT)}: id duplikat '{rid}'")
        seen.add(rid)


def check_loc() -> None:
    id_path = DATA / "loc" / "id.json"
    en_path = DATA / "loc" / "en.json"
    if not id_path.exists() or not en_path.exists():
        problems.append("data/loc/id.json atau en.json tidak ada")
        return
    id_map = load_json(id_path)
    en_map = load_json(en_path)
    missing = [k for k in id_map if k not in en_map]
    extra = [k for k in en_map if k not in id_map]
    for k in missing:
        problems.append(f"loc: kunci '{k}' ada di id.json tapi tak ada di en.json")
    for k in extra:
        problems.append(f"loc: kunci '{k}' ada di en.json tapi tak ada di id.json")


def check_modular() -> None:
    """tools/validators/*.py ditambah tiap fase; dimuat dan dijalankan otomatis."""
    if not VALIDATORS.exists():
        return
    import importlib.util

    for validator in sorted(VALIDATORS.glob("*.py")):
        if validator.name.startswith("_"):
            continue
        spec = importlib.util.spec_from_file_location(
            f"validator_{validator.stem}", validator
        )
        if spec is None or spec.loader is None:
            problems.append(f"tools/validators/{validator.name}: gagal memuat spesifikasi modul")
            continue
        mod = importlib.util.module_from_spec(spec)
        try:
            spec.loader.exec_module(mod)
        except Exception as exc:
            problems.append(f"tools/validators/{validator.name}: error import: {exc}")
            continue
        fn = getattr(mod, "validate", None)
        if callable(fn):
            for err in fn(ROOT):
                problems.append(str(err))


def main() -> int:
    if not DATA.exists():
        print(f"validate_data: GAGAL: folder {DATA} tidak ada", file=sys.stderr)
        return 1

    check_manifest()
    check_loc()
    check_modular()

    # periksa semua tabel yang dipakai manifest
    manifest = load_json(DATA / "manifest.json") if (DATA / "manifest.json").exists() else {}
    for name, path_str in manifest.get("tables", {}).items():
        path = ROOT / str(path_str).replace("res://", "")
        if path.exists():
            check_table(name, path)

    # validasi JSON di semua data/ (non-recurse untuk di-deep)
    for json_file in sorted(DATA.rglob("*.json")):
        if json_file.name == "manifest.json":
            continue
        _ = load_json(json_file)  # duplikat diperiksa di atas

    if problems:
        for p in problems:
            print(p)
        print(f"validate_data: GAGAL ({len(problems)} masalah)", file=sys.stderr)
        return 1

    print("validate_data: OK (tabel, id unik, paritas loc)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
