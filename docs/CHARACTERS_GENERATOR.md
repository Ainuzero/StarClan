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


## LPC layer builder (CLI)

Ambil sumber Universal LPC ke cache (tidak menyalin UI Vite/Mithril):

```bash
bash tools/fetch_universal_lpc.sh
```

Bangun sheet karakter dari layer yang dipilih. Semua path layer relatif terhadap `spritesheets/` pada checkout LPC:

```bash
python3 tools/build_character_lpc.py \
  --lpc-root .cache/universal-lpc/spritesheets \
  --hair hair/idol/adult \
  --torso torso/clothes/longsleeve/longsleeve/male \
  --legs legs/pants/male \
  --armor legs/armour/plate/male \
  --boots feet/boots/basic/male \
  --out assets/art/characters/ryu/ryu_sheet.png \
  --preview build/ryu-preview.png
```

Gunakan `--no-cape` untuk melewati layer jubah. Pilihan folder harus memiliki `idle.png` dan `walk.png` dengan grid LPC minimal 8 kolom x 4 baris, sel 64x64. Builder menolak sumber yang lebih kecil agar arah/frame yang hilang tidak diam-diam menjadi transparan. Builder mempertahankan urutan layer bawah-ke-atas dan empat arah. Output wajib 768x256 (12 kolom x 4 baris, sel 64x64), sama dengan kontrak `AssetLib`: idle kolom 0-1, walk 2-9, interact 10-11. Sumber LPC walk yang dipakai saat ini memiliki empat pose (kolom 0,2,4,6); untuk mengisi delapan slot runtime, empat pose tersebut diulang dua kali. Frame LPC dipertahankan 64x64 tanpa diperkecil ke 16x32. Jalankan hanya setelah memastikan setiap layer memiliki lisensi/atribusi yang sesuai; metadata kredit upstream tetap sumber kebenaran.

### Batasan tahap ini
CLI sudah dapat memilih folder layer berbeda saat membangun sheet offline. UI lemari saat ini masih melakukan recolor runtime pada sheet komposit. Mengganti bentuk rambut/pakaian/armor secara langsung dari UI dan menghubungkan generator runtime ke NPC spawner masih pekerjaan berikutnya; jangan anggap fitur itu sudah tersedia.
