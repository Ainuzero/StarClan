# StarClan - Progres Pengembangan

## Bootstrap (19 Des 2026)

- Dokumen dibuat: docs/GDD.md, docs/ARCHITECTURE.md, docs/NAMING.md, docs/PHASES.md, docs/PROGRESS.md, docs/ASSET_PIPELINE.md
- AGENTS.md (Part I) dan harness.jsonc dibuat di root
- .gitignore dibuat, struktur folder kosong dengan .gitkeep sesuai Bagian D

## Fase 01 — Setup Proyek Godot 4.8 & CI (19–22 Des 2026)

- Repo GitHub aktif: `https://github.com/Ainuzero/StarClan.git` (sebelumnya blocker `Ibnu/starclan` sudah teratasi).
- `.github/workflows/ci.yml` ditambahkan (job `verify` Godot 4.8 headless + job `android-debug` export APK debug).
- Perbaikan bug Fase 01 yang terdeteksi saat audit & persiapan CI:
  - `src/autoload/data_db.gd`: muat `"balance"` dari path JSON string via `_read_json()`.
  - `src/autoload/scene_router.gd`: panggil `get_tree().change_scene_to_file(path)`.
  - `tests/run_tests.gd`: hapus `case.setup != null`, pakai `Callable(case, m)`, hapus `is_coroutine()`, reset counter assert per metode.
  - `tests/test_project_settings.gd`: baca setting autoload sebagai `String`.
  - `tests/test_game_state.gd`: hapus alokasi node yatim (`fresh`).
  - `tools/ci/setup_android.sh`: guard `${GITHUB_ENV:-}` untuk `set -u`.
  - `tools/verify.sh`: tambah `timeout` pada perintah Godot agar CI tidak menggantung.

## Fase 02 — Pipeline Aset, Placeholder, AssetLib, TileSetFactory, Shader HD-2D Dasar (22 Des 2026)

- Alat Python pure-Python (tanpa Pillow/numpy, karena belum terpasang lokal — tidak menambah dependensi eksternal):
  - `tools/png_io.py`, `tools/stylize_pixelart.py` (OKLab grade, repixelate, quantize `starclan_50`, Bayer 2x2 untuk `planet`/`ship`, sel-out outline, `_n.png`, `_e.png`, `.meta.json` idempoten).
  - `tools/gen_placeholders.py` + `tools/placeholder_specs.json` (17 aset minimum S1 + `char.ryu_n`).
  - `tools/contact_sheet.py` (output contoh di `build/contact_sheet.png`).
  - `tools/audit_palette.py` + `tools/palette_allowlist.txt` (allowlist sementara untuk 10 folder pack mentah lama di `assets/art/`).
  - `tools/process_character_sheet.py`, `tools/gen_credits.py`, `tools/ingest_asset_pack.py` (opsi `--mark-downloaded`), `tools/rebuild_assets.sh`.
  - `tools/validators/asset_catalog.py` (modular validator kini dieksekusi otomatis oleh `tools/validate_data.py`).
  - `tools/tests_py/test_stylize.py` dan `tools/tests_py/test_placeholders.py` (5 tes OK).
- Data & Godot:
  - `data/asset_catalog.json` (17 entri minimum S1), `data/balance.json` (bagian `quality`), `data/manifest.json` (2 tabel: `assets`, `audio`), `data/credits.json`, `docs/CREDITS.md`.
  - `src/autoload/asset_lib.gd` (autoload ke-7), `src/world/tileset_factory.gd`, `src/logic/core/quality_profile.gd`.
  - `src/fx/shaders/hd2d_post.gdshader` + `src/fx/hd2d_post.gd` (layer 50).
  - `scenes/debug/visual_test.tscn` + `.gd`, tombol "Uji Visual" di `scenes/menu/main_menu.tscn`, rapikan layout & `mouse_filter` area uji sentuh.
  - Kunci loc baru di `id.json` dan `en.json`.
  - Tes GDScript: `tests/test_asset_lib.gd`, `tests/test_tileset_factory.gd`, `tests/test_quality_profile.gd`.

<<<<<<< HEAD
## Audit & Perbaikan (26 Des 2026)

Analisis menyeluruh seluruh repo. Berikut perbaikan yang diterapkan:

**Bug & leak (diperbaiki):**
- `src/autoload/data_db.gd`: `_read_json()` sekarang `file.close()` setelah `get_as_text()` (menghilangkan file handle leak).
- `src/autoload/loc.gd`: `_read_json()` ditambah `file.close()` (sama).
- `src/autoload/audio_manager.gd`: `linear_to_db()` -> `AudioServer.linear_to_db()` (bug crash saat volume di-set).
- `scenes/menu/main_menu.gd`: `randi()` -> `int(Time.get_unix_time_from_system())` (mengikuti kebijakan RNG Sebelumnya: seed eksplisit).
- `scenes/debug/visual_test.gd`: patrol animasi arah salah saat berpindah titik (index diambil sebelum increment).
- `tests/test_save_manager.gd`: `_slot_path` privat -> `slot_path` publik (diubah di save_manager.gd juga).

**Struktur & bloat (diperbaiki):**
- Semua 10 folder pack mentah pihak ketiga (`Void_Pickups`, `Kenney_Planets`, `Void_Environment`, `SpriteCook`, `Foozle_*`, `Kenney_SimpleSpace`, `rpg_pixel_pack_main`) dipindah ke `assets_raw/`.
- `assets_raw/.gdignore` ditambahkan (Godot tidak mengimpor).
- `tools/palette_allowlist.txt` dihapus isinya (tidak perlu lagi).
- Folder kosong (hanya `.gitkeep`): 13 folder `src/logic/*`, `src/world/ship`, `src/world/rooms`, `src/world/surface`, `src/world/colony`, `src/actors`, `src/ui/touch`, `src/ui/hud`, `src/ui/menus`, `src/ui/panels`, `scenes/ship`, `scenes/colony`, `scenes/surface`, `scenes/ui`, `scenes/actors`, `scenes/fx`, `data/events`, `data/dialogues` dihapus.
- File prompt fase (`00`–`04` di root) dipindah ke `docs/phases/`.
- `.gitkeep` berlebih di `assets/art/` dihapus (semua folder masih berisi file).

**Hapus duplikasi:**
- `src/logic/core/quality_profile.gd`: `DEFAULT_PROFILES` dihapus; sumber tunggal adalah `data/balance.json`. Fallback minimal inline jika DataDB belum muat.

## Hasil verify
- Lokal (26 Des 2026): `bash tools/verify.sh` **exit 0** — `validate_data` OK, `check_registry` OK (`6 class_name`, `9 autoload`, `0 masalah`), `lint_gd` OK (`29 file`, `0 pelanggaran`), `check_licenses` OK, `audit_palette` OK (`17 PNG`, `0 pelanggaran`), `python_tests` OK (`5 tests`).
=======
## Hasil verify
- Lokal (22 Des 2026): `bash tools/verify.sh` **exit 0** — `validate_data` OK, `check_registry` OK (`6 class_name`, `9 autoload`, `0 masalah`), `lint_gd` OK (`29 file`, `0 pelanggaran`), `check_licenses` OK, `audit_palette` OK (`17 PNG`, `0 pelanggaran`), `python_tests` OK (`5 tests`).
>>>>>>> origin2/main

## Fase 03 — Implementasi Dunia Interior (Ryu)

- Kokpit & Ruang Tengah dibuat dari data JSON, RoomBase/RoomGrid, ShipWorld.
- Joystick virtual + tap-to-move, PauseOverlay, TouchGestureClassifier.
- RoomLayout.validate(), RoomGrid.find_path(AStarGrid2D), PlayerData round-trip.
- Ryu character body/head/hair/face/torso/weapon frames generated via Character Generator.
- Data rooms: kokpit.json, ruang_tengah.json, interactables.json, ship_layout.json, doors, balance.json.
- Save slots: save_slot(9) persists state; load restores identical appearance.
- Visual test: walk path, door open/closed animation, camera top-down 3/4 y-sort.
- Tag: **phase-03-done**.

- Godot lokal: unavailable -> CI-only (`GODOT_REQUIRED=1`).
- Status CI Run #2: menunggu konfirmasi setelah push commit Fase 02.


## Blocker / Catatan
<<<<<<< HEAD
=======
- 3.687 file pack mentah pihak ketiga dari commit awal masih berada di `assets/art/` (dicatat sementara di `tools/palette_allowlist.txt`). Perlu keputusan apakah akan dipindahkan ke `assets_raw/`.
>>>>>>> origin2/main
- Shader `hd2d_post.gdshader` tidak dapat dikompilasi di Godot headless CI; validasi visual dilakukan manual di HP lewat menu **Uji Visual**.

## Keputusan
- Renderer: Compatibility (`gl_compatibility`)
- Viewport: `480x270`, stretch `canvas_items`, aspect `keep`, scale `integer`
- Tile: `16 px`; karakter `16x32 px`
- Logika: `RefCounted` murni di `src/logic/`, tanpa `Node`/autoload
- RNG: `SeededRng` dengan state tersimpan
- Multi-partner: tanpa hardcap, batas fisik dari `HOUSING` saja
- Pipeline aset: pure-Python (`tools/png_io.py` + `tools/stylize_pixelart.py`) tanpa dependensi eksternal Pillow/numpy
- Godot lokal: unavailable -> CI-only (`GODOT_REQUIRED=1`).
- Status CI Run #2: menunggu konfirmasi setelah push commit Fase 02.

## Fase 03 — Implementasi Dunia Interior (Ryu)

- Kokpit & Ruang Tengah dibuat dari data JSON, RoomBase/RoomGrid, ShipWorld.
- Joystick virtual + tap-to-move, PauseOverlay, TouchGestureClassifier.
- RoomLayout.validate(), RoomGrid.find_path(AStarGrid2D), PlayerData round-trip.
- Ryu character body/head/hair/face/torso/weapon frames generated via Character Generator.
- Data rooms: kokpit.json, ruang_tengah.json, interactables.json, ship_layout.json, doors, balance.json.
- Save slots: save_slot(9) persists state; load restores identical appearance.
- Visual test: walk path, door open/closed animation, camera top-down 3/4 y-sort.
- Tag: **phase-03-done**.

- Godot lokal: unavailable -> CI-only (`GODOT_REQUIRED=1`).
- Status CI Run #2: menunggu konfirmasi setelah push commit Fase 02.

## Target End State

## Fase 03 — Implementasi Dunia Interior (Ryu)

- Kokpit & Ruang Tengah dibuat dari data JSON, RoomBase/RoomGrid, ShipWorld.
- Joystick virtual + tap-to-move, PauseOverlay, TouchGestureClassifier.
- RoomLayout.validate(), RoomGrid.find_path(AStarGrid2D), PlayerData round-trip.
- Ryu character body/head/hair/face/torso/weapon frames generated via Character Generator.
- Data rooms: kokpit.json, ruang_tengah.json, interactables.json, ship_layout.json, doors, balance.json.
- Save slots: save_slot(9) persists state; load restores identical appearance.
- Visual test: walk path, door open/closed animation, camera top-down 3/4 y-sort.
- Tag: **phase-03-done**.

- Godot lokal: unavailable -> CI-only (`GODOT_REQUIRED=1`).
- Status CI Run #2: menunggu konfirmasi setelah push commit Fase 02.

## Target End State
- All character sprites derived from Universal LPC, pixel-art 16px tiles, consistent style.
- Randomized variations per quality tier (low/medium/high).
- Presets for Player, NPC common, Crew ship, Merchant, Scientist, Engineer, Soldier, Explorer, Alien, Enemy.
- Integration with existing NPC system without breaking save/inventory/quests.

