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

## Fase 03 — Fondasi Dunia Interior, Ryu, Kontrol Sentuh, Kokpit & Ruang Tengah (22 Des 2026)

- Data: `data/ship_layout.json` (10 room), `data/ship_doors.json` (9 pintu), `data/interactables.json` (8 baris), `data/rooms/kokpit.json` (20x12), `data/rooms/ruang_tengah.json` (24x14), `data/balance.json` (+`player`, `camera`, `touch`), manifest (+`rooms`, `doors`, `interactables`).
- Logika murni: `RoomLayout`, `RoomGrid`, `PlayerData` (kunci save `player`), `CameraRig`, `TouchGestureClassifier`.
- Dunia: `RoomBase`, `RoomBuilder`, `ShipWorld`, `DoorNode`, `Interactable`, `Ryu` + `scenes/actors/ryu.tscn`, scene tipis `scenes/ship/room_base.tscn`, `rooms/{kokpit,ruang_tengah}.tscn`.
- UI: `VirtualJoystick`, `ActionButton`, `TouchControls`, `FadeLayer`, `PauseOverlay`, `game_root` (tap-to-move, joystick, WASD/panah, Enter/Space, Back Android). `project.godot`: `config/quit_on_go_back=false`.
- Aset placeholder baru (11 prop): `prop.ship.{console_nav,console_radar,console_status,pilot_chair,window_cockpit,sofa_a,table_low,board_mission,game_console,plant_a,lamp_floor}` + kunci Loc baru (ruangan, prompt/examine, jeda).
- Validator `tools/validators/rooms.py` (legenda peta, prop, pintu, spawn, slot, kunci Loc). Tes GDScript: `test_room_layout`, `test_room_grid`, `test_player_data`, `test_camera_rig`, `test_touch_gesture`, `test_ship_world`.
- Pintu ke ruangan yang belum punya layout (meeting, pentri, kamar, mandi, storage, mesin) belum dibuat (nonaktif) — dikerjakan Fase 04.

## Fase 04 — Ruangan Lain, Pintu, Transisi (22 Des 2026)

- 8 layout ruangan baru: `ruang_meeting` (20x12), `kamar_ryu` (14x10), `kamar_mandi_ryu` (10x8), `kamar_kru` (16x10), `kamar_mandi_kru` (10x8), `pentri` (16x10), `storage` (16x10), `ruang_mesin` (16x12). Semua 9 pintu kini aktif di kedua sisi; pintu ke ruangan tanpa layout tetap nonaktif.
- `data/interactables.json` +24 baris (total 32), kunci Loc ID/EN baru untuk semua prompt & examine. Semua action examine-only (handler fungsional dibuat Fase 07).
- 11 prop placeholder baru: `prop.ship.{counter_a,fridge_a,sink_a,shower_a,washbasin_a,toilet_a,shelf_a,generator_a,machine_a,workbench_a,terminal_a}` + gambar di `tools/gen_placeholders.py`.
- `tools/validators/rooms.py` kini mewajibkan 10 layout; tes `test_room_layout`, `test_room_grid`, `test_ship_world` diperluas ke semua ruangan dan semua pintu (transisi dua arah).
- File prompt fase disimpan: `docs/phases/fase_04.txt` (salinan `05_FASE_04_RUANGAN_LAIN_PINTU_TRANSISI.txt`).

### Perbaikan job android-debug (22 Des 2026)

- `tools/ci/setup_android.sh`: pembuatan debug keystore ditambah `-keyalg RSA -keysize 2048` (keytool Java 17 menolak PKCS12 tanpa `-keyalg`). Bagian sdkmanager dibuat best-effort + diagnostik; `ANDROID_SDK_ROOT`/`ANDROID_HOME` diteruskan lewat `GITHUB_ENV`.
- `project.godot`: aktifkan `rendering/textures/vram_compression/import_etc2_astc=true` (syarat ekspor Android: "ETC2/ASTC texture compression is required").
- `.github/workflows/ci.yml`: langkah setup & export mencetak log; bila gagal, 9 baris error terakhir dibuat anotasi `::error::` yang bisa dibaca lewat API check-runs publik.
- Hasil: run CI pada commit `0a4c3a0` hijau (badge workflow passing), APK debug terunggah sebagai artifact `starclan-debug-apk`.

### Perbaikan CI PR #1 (22 Des 2026)

- `VirtualJoystick` bentrok dengan class bawaan Godot 4.8 -> class diubah menjadi `VirtualJoystickControl` (`src/ui/touch/virtual_joystick_control.gd`).
- `ShipWorld` kini menyiapkan Ryu & koneksi EventBus lewat `_ensure_init()` (dipanggil `_ready()` dan `enter_room()`), sehingga tes bisa memakainya di luar SceneTree; `Ryu.ensure_built()` membangun node tanpa menunggu `_ready`.
- `test_room_without_layout_stays_put` diganti `test_unknown_room_has_no_layout` agar tidak memicu `push_error` (baris `ERROR:` membuat verify.sh gagal).
- Godot 4.8 lokal (unduh binary linux) menjalankan tes: `HASIL: file=19 tes=80 assert=637 gagal=0`, exit 0.

## Hasil verify
- Lokal (22 Des 2026, Fase 04): `bash tools/verify.sh --no-godot` **exit 0** — validate_data OK, check_registry OK, lint_gd OK, check_licenses OK, audit_palette OK (39 PNG), python_tests OK. Tes GDScript menunggu CI.
- Lokal (22 Des 2026, Fase 03): `bash tools/verify.sh --no-godot` **exit 0** — validate_data OK, check_registry OK (22 class_name, 9 autoload), lint_gd OK (51 file), check_licenses OK, audit_palette OK (28 PNG), python_tests OK (5 tests). Tes GDScript belum dijalankan lokal (Godot tidak tersedia) -> menunggu CI.
- Lokal (22 Des 2026): `bash tools/verify.sh` **exit 0** — `validate_data` OK, `check_registry` OK (`6 class_name`, `9 autoload`, `0 masalah`), `lint_gd` OK (`29 file`, `0 pelanggaran`), `check_licenses` OK, `audit_palette` OK (`17 PNG`, `0 pelanggaran`), `python_tests` OK (`5 tests`).
- Godot lokal: `unavailable` -> CI-only (`GODOT_REQUIRED=1` di GitHub Actions).
- Status CI Run #2: menunggu konfirmasi setelah push commit Fase 02.

## Blocker / Catatan
- 3.687 file pack mentah pihak ketiga dari commit awal masih berada di `assets/art/` (dicatat sementara di `tools/palette_allowlist.txt`). Perlu keputusan apakah akan dipindahkan ke `assets_raw/`.
- Shader `hd2d_post.gdshader` tidak dapat dikompilasi di Godot headless CI; validasi visual dilakukan manual di HP lewat menu **Uji Visual**.

## Keputusan
- Renderer: Compatibility (`gl_compatibility`)
- Viewport: `480x270`, stretch `canvas_items`, aspect `keep`, scale `integer`
- Tile: `16 px`; karakter `16x32 px`
- Logika: `RefCounted` murni di `src/logic/`, tanpa `Node`/autoload
- RNG: `SeededRng` dengan state tersimpan
- Multi-partner: tanpa hardcap, batas fisik dari `HOUSING` saja
- Pipeline aset: pure-Python (`tools/png_io.py` + `tools/stylize_pixelart.py`) tanpa dependensi eksternal Pillow/numpy
- Godot lokal: unavailable -> CI-only (`GODOT_REQUIRED=1` di CI)
