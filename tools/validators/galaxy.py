#!/usr/bin/env python3
"""Validator for galaxy procedural generation data (galaxy_params, biomes, factions, syllables, balance)."""

from __future__ import annotations

import json
from pathlib import Path

REQUIRED_BIOMES = {"gurun", "es", "vulkanik", "hutan_alien", "samudra", "batuan", "gas_raksasa"}
REQUIRED_FACTIONS = {"faksi_solaria", "faksi_vanguard", "faksi_astralis", "faksi_sintetik", "faksi_pemberontak"}


def _load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def validate(root: Path, loc_id: dict, loc_en: dict, _catalog_ids: set[str]) -> list[str]:
    errors: list[str] = []
    data_dir = root / "data"

    # 1. galaxy_params.json
    params_path = data_dir / "galaxy_params.json"
    if not params_path.exists():
        errors.append("Missing data/galaxy_params.json")
    else:
        params = _load_json(params_path)
        if int(params.get("system_count", 0)) < 120:
            errors.append("galaxy_params.json system_count must be >= 120")
        if int(params.get("sector_count", 0)) < 8:
            errors.append("galaxy_params.json sector_count must be >= 8")
        if str(params.get("start_system", "")) != "sys_0001":
            errors.append("galaxy_params.json start_system must be 'sys_0001'")

    # 2. biomes.json
    biomes_path = data_dir / "biomes.json"
    if not biomes_path.exists():
        errors.append("Missing data/biomes.json")
    else:
        biomes = _load_json(biomes_path)
        for b_name in REQUIRED_BIOMES:
            if b_name not in biomes:
                errors.append(f"biomes.json missing required biome '{b_name}'")
            else:
                b_dict = biomes[b_name]
                n_key = str(b_dict.get("name_key", ""))
                if n_key not in loc_id or n_key not in loc_en:
                    errors.append(f"Biome '{b_name}' name_key '{n_key}' missing in loc")
                if "danger" not in b_dict:
                    errors.append(f"Biome '{b_name}' missing danger rating")

    # 3. factions.json
    factions_path = data_dir / "factions.json"
    if not factions_path.exists():
        errors.append("Missing data/factions.json")
    else:
        facs = _load_json(factions_path)
        for f_name in REQUIRED_FACTIONS:
            if f_name not in facs:
                errors.append(f"factions.json missing required faction '{f_name}'")
            else:
                f_dict = facs[f_name]
                n_key = str(f_dict.get("name_key", ""))
                d_key = str(f_dict.get("desc_key", ""))
                if n_key not in loc_id or n_key not in loc_en:
                    errors.append(f"Faction '{f_name}' name_key '{n_key}' missing in loc")
                if d_key not in loc_id or d_key not in loc_en:
                    errors.append(f"Faction '{f_name}' desc_key '{d_key}' missing in loc")

    # 4. name_syllables.json
    syll_path = data_dir / "name_syllables.json"
    if not syll_path.exists():
        errors.append("Missing data/name_syllables.json")
    else:
        syll = _load_json(syll_path)
        for bucket in ("prefixes", "mids", "suffixes"):
            if not syll.get(bucket):
                errors.append(f"name_syllables.json missing non-empty '{bucket}'")

    # 5. balance.json
    bal_path = data_dir / "balance.json"
    if bal_path.exists():
        bal = _load_json(bal_path)
        if not bal.get("jump"):
            errors.append("balance.json missing 'jump' section")
        if not bal.get("radar"):
            errors.append("balance.json missing 'radar' section")

    return errors
