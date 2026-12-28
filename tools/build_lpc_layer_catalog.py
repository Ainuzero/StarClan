#!/usr/bin/env python3
"""Build a deterministic, license-aware catalog from Universal LPC definitions.

The catalog is metadata only; it does not copy sprite files into the game.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path, PurePosixPath
from typing import Any

PROFILES = ("male", "muscular", "female", "teen", "pregnant", "child")
REQUIRED_ANIMATIONS = ("idle", "walk")
CATEGORY_ALIASES = {
    ("torso", "armour"): "torso_armor",
    ("torso", "armor"): "torso_armor",
    ("legs", "armour"): "leg_armor",
    ("legs", "armor"): "leg_armor",
    ("torso", "clothes"): "torso",
    ("legs", "pants"): "legs",
    ("arms", "hands"): "hands",
    ("arms", "gloves"): "gloves",
    ("head", "hats"): "headwear",
    ("head", "helmets"): "headwear",
    ("headwear", "accessories"): "accessories",
    ("headwear", "coverings"): "headwear",
    ("headwear", "hats"): "headwear",
    ("headwear", "helmets"): "headwear",
    ("headwear", "neck"): "neckwear",
}


def _safe_sprite_path(value: str, definition_path: Path) -> str:
    normalized = value.strip().replace("\\", "/").strip("/")
    path = PurePosixPath(normalized)
    if not normalized or path.is_absolute() or any(part in ("", ".", "..") for part in path.parts):
        raise ValueError(
            f"Jalur sprite tidak aman pada {definition_path}: {value!r}"
        )
    return path.as_posix()


def _definition_options(
    definition_path: Path,
    definitions_root: Path,
    spritesheets_root: Path,
    profile: str,
) -> list[dict[str, Any]]:
    try:
        data = json.loads(definition_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise ValueError(f"Definisi tidak valid: {definition_path}: {exc}") from exc
    if not isinstance(data, dict):
        raise ValueError(f"Definisi harus berupa object JSON: {definition_path}")

    relative_definition = definition_path.relative_to(definitions_root)
    parts = relative_definition.parts
    category_root = parts[0] if parts else "misc"
    category_sub = parts[1] if len(parts) > 1 else ""
    type_name = str(data.get("type_name") or category_root)
    category = CATEGORY_ALIASES.get(
        (category_root, category_sub), category_root
    )
    definition_stem = definition_path.stem.lower()
    if category_root == "arms" and type_name in ("hands", "gloves"):
        category = type_name
    elif category_root == "legs" and ("armour" in definition_stem or "armor" in definition_stem):
        category = "leg_armor"
    elif category_root == "torso" and ("armour" in definition_stem or "armor" in definition_stem):
        category = "torso_armor"
    name = str(data.get("name") or definition_path.stem)
    animations = [str(item) for item in data.get("animations", [])]
    credits = data.get("credits", [])
    options: list[dict[str, Any]] = []

    layer_keys = [key for key in data if key.startswith("layer_")]
    layer_keys.sort(
        key=lambda key: int(key.split("_", 1)[1])
        if key.split("_", 1)[1].isdigit()
        else 999
    )
    for layer_key in layer_keys:
        layer = data[layer_key]
        if not isinstance(layer, dict):
            continue
        raw_path = layer.get(profile)
        if not isinstance(raw_path, str) or not raw_path.strip():
            continue
        rel = _safe_sprite_path(raw_path, definition_path)
        sprite_dir = spritesheets_root.joinpath(*PurePosixPath(rel).parts)
        if not all((sprite_dir / f"{animation}.png").is_file()
                   for animation in REQUIRED_ANIMATIONS):
            continue

        raw_z = layer.get("zPos", 0)
        try:
            z_pos = int(raw_z)
        except (TypeError, ValueError) as exc:
            raise ValueError(
                f"zPos harus integer pada {definition_path}:{layer_key}"
            ) from exc
        options.append({
            "id": f"{relative_definition.as_posix()}#{layer_key}:{profile}",
            "category": category,
            "type_name": type_name,
            "name": name,
            "layer": layer_key,
            "z_pos": z_pos,
            "profile": profile,
            "sprite_path": rel,
            "animations": animations,
            "credits": credits,
            "definition": relative_definition.as_posix(),
        })
    return options


def build_catalog(lpc_root: Path, profile: str = "male") -> dict[str, Any]:
    definitions_root = lpc_root / "sheet_definitions"
    spritesheets_root = lpc_root / "spritesheets"
    if not definitions_root.is_dir() or not spritesheets_root.is_dir():
        raise FileNotFoundError(
            "Universal LPC root harus berisi sheet_definitions/ dan spritesheets/: "
            f"{lpc_root}"
        )
    if profile not in PROFILES:
        raise ValueError(f"Profil tidak dikenal: {profile}")

    options: list[dict[str, Any]] = []
    for definition in sorted(definitions_root.rglob("*.json")):
        options.extend(
            _definition_options(definition, definitions_root, spritesheets_root, profile)
        )
    options.sort(
        key=lambda item: (
            item["category"], item["z_pos"], item["name"], item["id"]
        )
    )
    return {
        "schema_version": 2,
        "source": "LiberatedPixelCup/Universal-LPC-Spritesheet-Character-Generator",
        "profile": profile,
        "required_animations": list(REQUIRED_ANIMATIONS),
        "option_count": len(options),
        "options": options,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lpc-root", type=Path, default=Path(".cache/universal-lpc"))
    parser.add_argument("--profile", choices=PROFILES, default="male")
    parser.add_argument("--out", type=Path, default=Path("build/lpc_layer_catalog.json"))
    args = parser.parse_args()
    catalog = build_catalog(args.lpc_root, args.profile)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"OK: {args.out} ({catalog['option_count']} opsi, profile={args.profile})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
