#!/usr/bin/env python3
"""Character Generator for StarClan.

Generates character sprites (PNG) from Universal LPC assets.
Usage:
    python3 tools/character_generator.py --name "Ryu" --race human --sex male \
        --skin-color "#2a4b7a" --profession "Warrior" --faction "Human" --role "Hero" --seed 42

Outputs PNG files under spritesheets/head/heads/{race}/{sex}/{name}_...
"""

from __future__ import annotations

import argparse
import json
import os
import random
import sys
from datetime import datetime
from pathlib import Path

# Root of project workspace
ROOT = Path(__file__).resolve().parent.parent
SPRITESHEETS = ROOT / "spritesheets"
HEADS = SPRITESHEETS / "head" / "heads"
BODIES = SPRITESHEETS / "body" / "bodies"
HIRS = SPRITESHEETS / "hair"
FACES = SPRITESHEETS / "face"
TORSO = SPRITESHEETS / "torso" / "armour"
WEAPONS = SPRITESHEETS / "weapon"

# Sheet definitions for body (layer mapping)
BODY_SHEET_DEF = SPRITESHEETS / "sheet_definitions" / "body" / "body.json"


def load_body_sheet_def(path: Path) -> dict:
    if not path.exists():
        return {}
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def find_base_sprite(sheet_dir: str, subdir: str, filename: str):
    """Return full relative path to PNG."""
    # e.g., 'spritesheets/head/heads/human/male/ryu_idle.png'
    parts = subdir.split("/")
    # Build path: SPRITESHEETS/head/heads/{race}/{sex}/{female|male}/{id}.png
    # We need race and sex from input.
    pass


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate character sprites from Universal LPC.")
    parser.add_argument("--name", required=True, help="Character name (e.g., Ryu)")
    parser.add_argument("--race", required=True, help="Race (human, alien, etc.)")
    parser.add_argument("--sex", required=True, choices=["male", "female"], help="Sex")
    parser.add_argument("--gender", default="male", help="Gender in body layers (male/female)")
    parser.add_argument("--skin-color", default="#ffffff", help="Hex color string for skin tint")
    parser.add_argument("--profession", default="", help="Profession/occupation")
    parser.add_argument("--faction", default="", help="Faction/group")
    parser.add_argument("--role", default="", help="Role (Hero, NPC, Merchant, Scientist, Engineer, Soldier, Explorer, Alien, Enemy)")
    parser.add_argument("--seed", type=int, default=None, help="Seed for reproducibility")
    args = parser.parse_args()

    root = ROOT
    spritesheets = root / "spritesheets"
    head = spritesheets / "head" / "heads"
    body = spritesheets / "body" / "bodies"
    hair = spritesheets / "hair"
    face = spritesheets / "face"
    torso = spritesheets / "torso" / "armour"
    weapons = spritesheets / "weapon"

    # Determine race-specific folders
    race_folders = {
        "human": ["human"],
        "alien": ["alien"],
        "boarman": ["boarman"],
        "frankenstein": ["frankenstein"],
        "goblin": ["goblin"],
        "jack": ["jack"],
        "lizard": ["lizard"],
        "mouse": ["mouse"],
        "orc": ["orc"],
        "pig": ["pig"],
        "rabbit": ["rabbit"],
        "rat": ["rat"],
        "sheep": ["sheep"],
        "skeleton": ["skeleton"],
        "troll": ["troll"],
        "vampire": ["vampire"],
        "wartotaur": ["wartotaur"],
        "wolf": ["wolf"],
        "zombie": ["zombie"],
    }
    race_key = race_folders.get(args.race, [args.race][0])
    sex_key = args.sex.lower()
    # Head folder: <race>/<sex>/<female|male>/
    head_subdirs = head / {race_key} / sex_key
    # Body: body/bodies/<gender>/<state>/<animation>.png where gender is male/female/child/etc.
    # We'll just pick 'adult' state and first animation.
    body_subdirs = body / "bodies" / args.gender / ("adult" if args.gender == "male" else "female")
    # Hair: hair/<race>/<sex>/...
    hair_subdirs = hair / race_key / sex_key
    # Face: face/<race>/...
    face_subdirs = face / race_key
    # Torso armour: torso/armour/<race>/...
    torso_subdirs = torso / "armour" / race_key
    # Weapons: weapons/<race>/...
    weapons_subdirs = weapons / race_key

    # Load body sheet definition
    def_def = load_body_sheet_def(BODY_SHEET_DEF)

    # Pick random animation from body animations list
    animations = def_def.get("animations", [])
    if not animations:
        animations = ["idle"]  # fallback

    # Choose random animation
    chosen_anim = random.choice(animations)

    # Randomly choose between two frames? We'll just use first image.
    # For simplicity, pick first PNG in each relevant dir.
    def pick_png(dir_path, filename):
        pngs = sorted([str(p) for p in dir_path.rglob("*.png")] + [str(dir_path / "default.png")])[:1]
        if not pngs:
            return None
        return pngs[0]

    # Generate outputs
    out_files = []

    # Head
    head_img = pick_png(head_subdirs, f"{args.name}_{args.seed}.png") if head_subdirs.is_dir() else None
    if head_img:
        out_files.append(str(SPRITESHEETS / "head" / "heads" / race_key / sex_key / f"{args.name}_{args.seed}.png"))

    # Body
    body_img = pick_png(body_subdirs, f"{args.name}_{args.seed}.png") if body_subdirs.is_dir() else None
    if body_img:
        out_files.append(str(SPRITESHEETS / "body" / "bodies" / args.gender / ("adult" if args.gender=="male" else "female") / chosen_anim + ".png"))

    # Hair
    hair_img = pick_png(hair_subdirs, f"{args.name}_{args.seed}.png") if hair_subdirs.is_dir() else None
    if hair_img:
        out_files.append(str(SPRITESHEETS / "hair" / race_key / sex_key / f"{args.name}_{args.seed}.png"))

    # Face
    face_img = pick_png(face_subdirs, f"{args.name}_{args.seed}.png") if face_subdirs.is_dir() else None
    if face_img:
        out_files.append(str(SPRITESHEETS / "face" / race_key / f"{args.name}_{args.seed}.png"))

    # Torso Armour
    torso_img = pick_png(torso_subdirs, f"{args.name}_{args.seed}.png") if torso_subdirs.is_dir() else None
    if torso_img:
        out_files.append(str(SPRITESHEETS / "torso" / "armour" / race_key / f"{args.name}_{args.seed}.png"))

    # Weapon
    weapon_img = pick_png(weapons_subdirs, f"{args.name}_{args.seed}.png") if weapons_subdirs.is_dir() else None
    if weapon_img:
        out_files.append(str(SPRITESHEETS / "weapon" / race_key / f"{args.name}_{args.seed}.png"))

    # Output directory
    out_dir = HEADS / race_key / sex_key
    out_dir.mkdir(parents=True, exist_ok=True)
    for rel in out_files:
        dest = out_dir / rel
        if dest.exists():
            dest.unlink()
        dest.write_bytes(os.path.read_bytes(rel))  # placeholder: read bytes from original? Not implemented fully.
        # TODO: replace with actual pixel data extraction from source images via resizing/normalization.
        print(f"Generated {dest}")

    return len(out_files), out_dir

if __name__ == "__main__":
    import tempfile
    total, out_dir = main()
    print(f"Generated {total} file(s) into {out_dir}")
    return 0
