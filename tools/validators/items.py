#!/usr/bin/env python3
"""Schema and cross-reference validator for Fase 06 data/items.json, data/recipes.json, and data/balance.json."""

from __future__ import annotations

import json
import re
from pathlib import Path

VALID_CATEGORIES = {
    "resource", "material", "module", "food", "meal",
    "trade_good", "tool", "fuel", "oxygen", "repair",
    "gift", "key", "consumable",
}
VALID_STATIONS = {"bangku_mesin", "kompor", "fabricator_base", "bangku_upgrade"}
VALID_STATS = {"fuel", "oxygen", "hull", "stamina", "kenyang", "kebersihan", "stres", "moral"}
DSL_RE = re.compile(r"^\s*([a-z_]+)\s*(\+=|-=)\s*([0-9]+(?:\.[0-9]+)?)\s*$")


def _load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def validate(root: Path, loc_id: dict, loc_en: dict, catalog_ids: set[str]) -> list[str]:
    errors: list[str] = []
    items_path = root / "data" / "items.json"
    recipes_path = root / "data" / "recipes.json"
    balance_path = root / "data" / "balance.json"

    if not items_path.exists():
        return ["Missing data/items.json"]
    if not recipes_path.exists():
        return ["Missing data/recipes.json"]

    items_raw = _load_json(items_path)
    rows = items_raw.get("rows", [])
    if len(rows) < 45:
        errors.append(f"items.json has {len(rows)} items; minimum 45 required")

    item_map: dict[str, dict] = {}
    all_tags: set[str] = set()

    for idx, row in enumerate(rows):
        iid = str(row.get("id", ""))
        if not iid:
            errors.append(f"items.json row {idx} missing id")
            continue
        if iid in item_map:
            errors.append(f"Duplicate item id: {iid}")
        item_map[iid] = row
        for tg in row.get("tags", []):
            all_tags.add(str(tg))

    for iid, row in item_map.items():
        name_key = str(row.get("name_key", ""))
        desc_key = str(row.get("desc_key", ""))
        if name_key not in loc_id or name_key not in loc_en:
            errors.append(f"Item {iid} missing loc name_key '{name_key}' in id/en")
        if desc_key not in loc_id or desc_key not in loc_en:
            errors.append(f"Item {iid} missing loc desc_key '{desc_key}' in id/en")

        cat = str(row.get("category", ""))
        if cat not in VALID_CATEGORIES:
            errors.append(f"Item {iid} invalid category '{cat}'")

        size = row.get("size", [])
        if not (isinstance(size, list) and len(size) == 2 and int(size[0]) >= 1 and int(size[1]) >= 1):
            errors.append(f"Item {iid} invalid size {size}")

        if int(row.get("stack_max", 0)) < 1:
            errors.append(f"Item {iid} stack_max must be >= 1")
        if not (1 <= int(row.get("rarity", 0)) <= 5):
            errors.append(f"Item {iid} rarity out of 1..5")

        tags = row.get("tags", [])
        if not tags:
            errors.append(f"Item {iid} must have >= 1 tag")

        icon_id = str(row.get("icon", ""))
        if not icon_id or icon_id not in catalog_ids:
            errors.append(f"Item {iid} icon '{icon_id}' missing in asset_catalog.json")

        for eff in row.get("use", []):
            m = DSL_RE.match(str(eff))
            if not m or m.group(1) not in VALID_STATS:
                errors.append(f"Item {iid} invalid use DSL token '{eff}'")

        gift_tags = row.get("gift_tags", {})
        if not isinstance(gift_tags, dict):
            errors.append(f"Item {iid} gift_tags must be dict")
        else:
            for bucket in ("loved", "liked", "disliked"):
                for gtag in gift_tags.get(bucket, []):
                    if gtag not in all_tags:
                        errors.append(f"Item {iid} gift_tags.{bucket} references unknown tag '{gtag}'")
            if cat == "gift":
                if len(gift_tags.get("loved", [])) + len(gift_tags.get("liked", [])) < 1:
                    errors.append(f"Gift item {iid} must have >= 1 loved or liked tag")

    recipes_raw = _load_json(recipes_path)
    r_rows = recipes_raw.get("rows", [])
    if len(r_rows) < 35:
        errors.append(f"recipes.json has {len(r_rows)} recipes; minimum 35 required")

    recipe_ids: set[str] = set()
    for idx, r in enumerate(r_rows):
        rid = str(r.get("id", ""))
        if not rid:
            errors.append(f"recipes.json row {idx} missing id")
            continue
        if rid in recipe_ids:
            errors.append(f"Duplicate recipe id: {rid}")
        recipe_ids.add(rid)

        r_name_key = str(r.get("name_key", ""))
        if r_name_key not in loc_id or r_name_key not in loc_en:
            errors.append(f"Recipe {rid} missing loc name_key '{r_name_key}'")

        st = str(r.get("station", ""))
        if st not in VALID_STATIONS:
            errors.append(f"Recipe {rid} invalid station '{st}'")

        for io_kind in ("inputs", "outputs"):
            io_list = r.get(io_kind, [])
            if not io_list:
                errors.append(f"Recipe {rid} empty {io_kind}")
            for entry in io_list:
                ref_id = str(entry.get("item", ""))
                if ref_id not in item_map:
                    errors.append(f"Recipe {rid} {io_kind} references unknown item '{ref_id}'")
                if int(entry.get("qty", 0)) < 1:
                    errors.append(f"Recipe {rid} {io_kind} qty < 1")

        if int(r.get("minutes", 0)) < 1:
            errors.append(f"Recipe {rid} minutes < 1")

    if balance_path.exists():
        bal = _load_json(balance_path)
        cargo_bal = bal.get("cargo", {})
        if not cargo_bal:
            errors.append("balance.json missing 'cargo' section")
        else:
            for starter in cargo_bal.get("starter_items", []):
                s_id = str(starter.get("item", ""))
                if s_id not in item_map:
                    errors.append(f"balance.cargo.starter_items unknown item '{s_id}'")
        if not bal.get("crafting"):
            errors.append("balance.json missing 'crafting' section")

    return errors
