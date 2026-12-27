#!/usr/bin/env python3
"""Stage a bounded set of Universal LPC sprite layers as Godot runtime assets."""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import sys
from pathlib import Path
from typing import Any

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_lpc_layer_catalog import PROFILES, build_catalog

DEFAULT_SPRITE_PATHS = {
    "body": "body/bodies/male",
    "head": "head/heads/human/male",
    "eyes": "eyes/human/adult/default",
    "hair": "hair/idol/adult",
    "torso": "torso/clothes/longsleeve/longsleeve/male",
    "legs": "legs/pants/male",
    "leg_armor": "legs/armour/plate/male",
    "feet": "feet/boots/basic/male",
    "gloves": "arms/hands/gloves/male",
}
DEFAULT_CATEGORIES = (
    "body,head,eyes,hair,torso,torso_armor,legs,leg_armor,feet,"
    "hands,gloves,cape,headwear,accessories,neckwear,weapon,shield"
)


def stage_runtime_assets(
    lpc_root: Path,
    profile: str,
    output_root: Path,
    categories: set[str],
    max_per_category: int,
) -> dict[str, Any]:
    catalog = build_catalog(lpc_root, profile)
    grouped: dict[str, list[dict[str, Any]]] = {}
    for option in catalog["options"]:
        if option["category"] not in categories:
            continue
        grouped.setdefault(option["category"], []).append(option)

    staged: list[dict[str, Any]] = []
    defaults: dict[str, str] = {}
    sprite_root = lpc_root / "spritesheets"
    runtime_root = output_root / "assets" / "art" / "characters" / "lpc_layers"

    for category in sorted(grouped):
        options = sorted(
            grouped[category],
            key=lambda item: (
                item["sprite_path"] != DEFAULT_SPRITE_PATHS.get(category),
                item["name"].casefold(),
                item["id"],
            ),
        )
        # Keep the preferred base option even if it falls outside the cap.
        preferred = DEFAULT_SPRITE_PATHS.get(category)
        selected = options[:max_per_category]
        if preferred:
            preferred_items = [item for item in options if item["sprite_path"] == preferred]
            for item in preferred_items:
                if item not in selected:
                    selected = ([item] + selected)[:max_per_category]
        for option in selected:
            digest = hashlib.sha1(option["id"].encode("utf-8")).hexdigest()[:12]
            target_dir = runtime_root / category
            target_dir.mkdir(parents=True, exist_ok=True)
            runtime_files: dict[str, str] = {}
            for animation in ("idle", "walk"):
                source = sprite_root / option["sprite_path"] / f"{animation}.png"
                if not source.is_file():
                    raise FileNotFoundError(f"Aset layer hilang: {source}")
                target = target_dir / f"{digest}_{animation}.png"
                shutil.copy2(source, target)
                runtime_files[animation] = (
                    "res://" + target.relative_to(output_root).as_posix()
                )
            enriched = dict(option)
            enriched["runtime"] = runtime_files
            staged.append(enriched)
            if preferred and option["sprite_path"] == preferred:
                defaults[category] = option["id"]

    # If no preferred path exists for a category, choose its first stable option.
    for category in sorted(grouped):
        if category not in defaults:
            candidates = [item for item in staged if item["category"] == category]
            if candidates:
                defaults[category] = candidates[0]["id"]

    result = {
        "schema_version": 1,
        "source": catalog["source"],
        "profile": profile,
        "required_animations": catalog["required_animations"],
        "option_count": len(staged),
        "categories": sorted({item["category"] for item in staged}),
        "options": sorted(
            staged,
            key=lambda item: (
                item["category"], item["z_pos"], item["name"], item["id"]
            ),
        ),
    }
    data_dir = output_root / "data"
    data_dir.mkdir(parents=True, exist_ok=True)
    (data_dir / "lpc_layer_catalog.json").write_text(
        json.dumps(result, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    (data_dir / "lpc_layer_defaults.json").write_text(
        json.dumps({"profile": profile, "selection": defaults}, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lpc-root", type=Path, default=Path(".cache/universal-lpc"))
    parser.add_argument("--profile", choices=PROFILES, default="male")
    parser.add_argument("--output-root", type=Path, default=Path("."))
    parser.add_argument("--categories", default=DEFAULT_CATEGORIES)
    parser.add_argument("--max-per-category", type=int, default=16)
    args = parser.parse_args()
    if args.max_per_category < 1:
        parser.error("--max-per-category minimal 1")
    categories = {value.strip() for value in args.categories.split(",") if value.strip()}
    result = stage_runtime_assets(
        args.lpc_root, args.profile, args.output_root, categories, args.max_per_category
    )
    print(
        f"OK: {result['option_count']} opsi LPC dikemas ke "
        f"{args.output_root / 'assets/art/characters/lpc_layers'}"
    )
    print("Kategori:", ", ".join(result["categories"]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
