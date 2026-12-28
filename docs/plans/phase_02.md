# StarClan - Plan Fase 02: Pipeline Aset, Placeholder, AssetLib, TileSetFactory, Shader HD-2D Dasar

## Tujuan
1. Pipeline `stylize_pixelart.py` deterministik & idempoten (palet `starclan_50`, repixelate, OKLab grade HD-2D, sel-out outline, normal map `_n.png`, emisif `_e.png`, `.meta.json`).
2. Generator placeholder otomatis (`gen_placeholders.py` + `placeholder_specs.json`) agar semua ID aset minimum S1 tersedia dan lolos audit palet.
3. Autoload `AssetLib` (ke-7), `TileSetFactory`, `QualityProfile`, shader `hd2d_post.gdshader` + `Hd2dPost`, scene `scenes/debug/visual_test.tscn` + tombol "Uji Visual" di menu.
4. Validator katalog `tools/validators/asset_catalog.py` (dijalankan otomatis oleh `validate_data.py`), tes Python (`tools/tests_py/`) dan tes GDScript (`tests/`).

## Temuan Lingkungan & Risiko
- `Pillow` dan `numpy` **tidak terpasang** di Python lokal (`3.8.10`). Sesuai AGENTS.md aturan #8 (tidak menambah dependensi tanpa alasan) dan catatan prasyarat Fase 02 ("tulis fallback pure-Python seperlunya"), dibuat helper pure-Python **`tools/png_io.py`** berbasis stdlib (`struct` + `zlib`) untuk membaca/menulis PNG RGBA8 secara deterministik dan tanpa dependensi eksternal.
- **Shader tidak dapat dikompilasi di Godot headless CI** → validasi runtime shader/visual dilakukan lewat uji manual di `scenes/debug/visual_test.tscn` pada APK debug.
- **Aset mentah lama di `assets/art/`**: terdapat 10 folder pack mentah (3.687 file) dari commit sebelumnya yang belum dipindahkan ke `assets_raw/`. Untuk tidak menghapus file pengguna tanpa izin, folder tersebut didaftarkan sementara di `tools/palette_allowlist.txt` agar `audit_palette.py` tetap ketat (toleransi 0) untuk seluruh aset placeholder/pipeline StarClan di `assets/art/placeholders/`.
- **Kontrak warna palet OKLab**: konversi sRGB ↔ linear RGB ↔ OKLab diimplementasikan langsung di Python (`tools/stylize_pixelart.py`) memakai rumus Björn Ottosson.
- **Kompatibilitas Python 3.8 & 3.12**: gunakan `from __future__ import annotations` dan typing kompatibel 3.8+.

## Konflik Nama (dicek terhadap `docs/NAMING.md`)
- `AssetLib` (autoload, **tanpa** `class_name`) — slot #7 sesudah `Loc`/`Settings`/`SceneRouter`.
- `TileSetFactory` (`class_name`, `RefCounted`, `src/world/tileset_factory.gd`).
- `QualityProfile` (`class_name`, `RefCounted`, `src/logic/core/quality_profile.gd`).
- `Hd2dPost` (`class_name`, `CanvasLayer`, `src/fx/hd2d_post.gd`).
Tidak ada benturan dengan kelas/sinyal yang sudah terdaftar.

## Urutan Kerja (PART A -> B -> C)
1. **PART A (Alat Python):**
   - `tools/png_io.py` (stdlib PNG reader/writer RGBA8 + nearest resize + helper)
   - `tools/stylize_pixelart.py` (deteksi skala blok, repixelate, OKLab grade, quantize `starclan_50`, Bayer 2x2 untuk `planet`/`ship`, sel-out outline, `--normal`, `--emissive`, `.meta.json`, `--seed`, `--dry-run`)
   - `tools/placeholder_specs.json` + `tools/gen_placeholders.py` (semua ID minimum S1 -> `assets/art/placeholders/...`)
   - `tools/contact_sheet.py` (before | after berlabel x3 nearest -> `build/contact_sheet.png`)
   - `tools/audit_palette.py` + `tools/palette_allowlist.txt`
   - `tools/process_character_sheet.py` (hapus `#FF00FF`, deteksi grid, nearest 16x32, snap palet)
   - `tools/gen_credits.py` (CSV -> `docs/CREDITS.md` + `data/credits.json`)
   - `tools/ingest_asset_pack.py` (verifikasi CSV + opsi tandai `downloaded=yes`)
   - `tools/rebuild_assets.sh` (baca `data/asset_catalog.json`, stylize raw / generate placeholder)
   - `tools/validators/asset_catalog.py` + aktifkan eksekusi validator modular di `tools/validate_data.py`
   - `tools/gen_manifest.py` (daftarkan `"assets": "res://data/asset_catalog.json"` dan `"audio": "res://data/audio_catalog.json"`)
   - `tools/tests_py/test_stylize.py`, `tools/tests_py/test_placeholders.py`
   - `tools/verify.sh` (tambahkan `unittest discover` + `audit_palette.py`)
2. **PART B (Godot Data & Logika):**
   - `data/asset_catalog.json` (entri minimum S1, pack `placeholder`)
   - `data/balance.json` (bagian `"quality"`)
   - `data/manifest.json` (regenerasi via `gen_manifest.py`)
   - `src/autoload/asset_lib.gd` + registrasi autoload di `project.godot`
   - `src/world/tileset_factory.gd`
   - `src/logic/core/quality_profile.gd`
   - `tests/test_asset_lib.gd`, `tests/test_tileset_factory.gd`, `tests/test_quality_profile.gd`
3. **PART C (Visual & UI):**
   - `src/fx/shaders/hd2d_post.gdshader`
   - `src/fx/hd2d_post.gd`
   - `scenes/debug/visual_test.tscn` + `scenes/debug/visual_test.gd`
   - `scenes/menu/main_menu.tscn` + `scenes/menu/main_menu.gd` (tombol "Uji Visual" + rapikan ukuran tombol untuk viewport 480x270)
   - `data/loc/id.json` + `data/loc/en.json` (`ui.menu.visual_test`, `ui.visual.tier`, `ui.visual.postfx`)
   - Perbaikan bug Fase 01 yang terungkap dari inspeksi/CI
   - Update `docs/NAMING.md`, `docs/PROGRESS.md`, `docs/CREDITS.md`
