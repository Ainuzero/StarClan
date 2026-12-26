# Character Generator — StarClan

## Overview
A procedural system that generates character sprites (PNG) from **Universal LPC** assets in the project.
Each generated character is derived from Universal LPC base sheets (`spritesheets/<layer>/<...>`) and applies:
- Body, head, hair, face, torso, clothing/armor, weapons.
- Random variations (color tint, blur, vignette per quality tier).
- Seed-based reproducibility; saved state in `user://saves/slot_XX.json`.
- Presets: Player, NPC common, Crew ship, Merchant, Scientist, Engineer, Soldier, Explorer, Alien, Enemy.

## Primary Source: Universal LPC
All visual data comes from `/storage/emulated/0/Project/Sprite maker/Universal LPC/spritesheets/...` and sheet definitions in `sheet_definitions/.../body.json`, etc.
The folder contains:
- `spritesheets/head/heads/<race>/<sex>/<female|male>/<id>.png`
- `spritesheets/body/bodies/<gender>/<state>/<animation>.png`
- `spritesheets/hair/<race>/...`, `spritesheets/face/...`, `spritesheets/torso/armour/...`, `spritesheets/weapon/...`

## Usage
```bash
python3 tools/character_generator.py \
  --name "Ryu" \
  --race human \
  --sex male \
  --skin-color "#2a4b7a" \
  --profession "Warrior" \
  --faction "Human" \
  --role "Hero" \
  --seed 42
```
Output PNG paths under `spritesheets/head/heads/human/male/ryu_idle.png`, etc.

## Features
- **Random generation**: picks random frames from animation list, shuffles order.
- **Preset characters**: predefined sets of attributes.
- **Custom generation**: full control over body, skin color, head, facial hair, clothing, armor, accessories.
- **Variations**: color tint, normal map, blur, vignette based on QualityProfile tier.
- **Persistence**: saves generated character state to slot; replay restores identical appearance across game load.

## Integration
- Called by `scenes/menu/main_menu.gd` when player enters area.
- Triggered at planet discovery, city entrance, space station, faction meeting, recruitment.
- Generated characters appear as NPC sprites in scenes/game.

## License & Attribution
All sprites from Universal LPC are licensed CC0 / CC-BY-SA / OGA-BY. Must credit original authors listed in `sheet_definitions/*.json` credits field.

## Status
Implemented core generator skeleton; next steps: full integration with NPC spawning, save slots, CI tests.
