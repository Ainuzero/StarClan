#!/usr/bin/env python3
"""Build a deterministic, license-aware catalog from Universal LPC sheet definitions.

The catalog is metadata only. It never copies upstream sprites into the game.
An option is selectable only when its referenced sprite folder contains idle.png
and walk.png for the requested body profile.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

PROFILES = ("male", "muscular", "female", "teen", "pregnant", "child")
REQUIRED_ANIMATIONS = ("idle", "walk")


def _definition_options(definition_path: Path, definitions_root: Path,
                        spritesheets_root: Path, profile: str) -> list[dict[str, Any]]:
    try:
        data = json.loads(definition_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise ValueError(f"Definisi tidak valid: {definition_path}: {exc}") from exc

    type_name = str(data.get("type_name") or definition_path.parent.name)
    name = str(data.get("name") or definition_path.stem)
    animations = [str(a) for a in data.get("animations", [])]
    credits = data.get("credits", [])
    options: list[dict[str, Any]] = []

    for layer_key in sorted((k for k in data if k.startswith("layer_")),
                            key=lambda k: int(k.split("_", 1)[1]) if k.split("_", 1)[1].isdigit() else 999):
        layer = data[layer_key]
        if not isinstance(layer, dict):
            continue
        rel = layer.get(profile)
        if not isinstance(rel, str) or not rel.strip():
            continue
        rel = rel.strip().strip("/")
        sprite_dir = spritesheets_root / rel
        present = [anim for anim in REQUIRED_ANIMATIONS
                   if (sprite_dir / f"{anim}.png").is_file()]
        if len(present) != len(REQUIRED_ANIMATIONS):
            continue
        options.append({
            "id": f"{definition_path.relative_to(definitions_root).as_posix()}#{layer_key}:{profile}",
            "category": type_name,
            "name": name,
            "layer": layer_key,
            "z_pos": int(layer.get("zPos", 0)),
            "profile": profile,
            "sprite_path": rel,
            "animations": animations,
            "credits": credits,
            "definition": definition_path.relative_to(definitions_root.parent).as_posix(),
        })
    return options


def build_catalog(lpc_root: Path, profile: str = "male") -> dict[str, Any]:
    definitions_root = lpc_root / "sheet_definitions"
    spritesheets_root = lpc_root / "spritesheets"
    if not definitions_root.is_dir() or not spritesheets_root.is_dir():
        raise FileNotFoundError(
            f"Universal LPC root harus berisi sheet_definitions/ dan spritesheets/: {lpc_root}"
        )
    if profile not in PROFILES:
        raise ValueError(f"Profil tidak dikenal: {profile}")

    options: list[dict[str, Any]] = []
    for definition in sorted(definitions_root.rglob("*.json")):
        options.extend(_definition_options(definition, definitions_root, spritesheets_root, profile))
    options.sort(key=lambda item: (item["category"], item["z_pos"], item["name"], item["id"]))
    return {
        "schema_version": 1,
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
    args.out.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"OK: {args.out} ({catalog['option_count']} opsi, profile={args.profile})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
