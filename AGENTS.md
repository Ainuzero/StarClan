# StarClan - Panduan Agen

Game Android 2D pixel art (Godot 4.8-stable, GDScript static typing). Bahasa komunikasi: Indonesia.
Bacaan lanjut (buka hanya bila perlu): docs/GDD.md, docs/ARCHITECTURE.md, docs/NAMING.md, docs/PHASES.md, docs/PROGRESS.md.
Aset & pipeline: docs/ASSET_PIPELINE.md. File fase aktif: docs/phases/ (salinan prompt fase).

## Aturan emas

1. Siklus tiap tugas: Explore -> Plan -> Code -> Verify -> Commit. Jangan lompat.
2. Sebelum selesai: `bash tools/verify.sh` harus exit 0. Jangan matikan/ubah tes agar lolos; perbaiki penyebabnya.
3. Logika game = RefCounted murni di src/logic/ (tanpa Node/autoload). Node hanya presentasi.
4. Static typing ketat. Autoload tanpa class_name. ID = StringName snake_case.
5. Konten di data/*.json lewat DataDB. Teks UI lewat Loc.t(). Aset lewat AssetLib + asset_catalog.json.
6. Cek docs/NAMING.md sebelum membuat class_name/signal/path baru; catat yang baru (append).
7. RNG gameplay hanya lewat SeededRng. Setiap sistem punya to_dict()/from_dict() dan tes round-trip.
8. Jangan force-push. Jangan commit keystore/rahasia. Jangan menambah dependensi/addon tanpa alasan tertulis di PROGRESS.md.
9. Jangan mengarang hasil: bila tidak bisa menjalankan sesuatu (mis. Godot lokal), katakan dan andalkan CI.
10. Romansa tanpa adegan eksplisit. Tidak ada hardcap jumlah pasangan.

## Perintah

- Verifikasi penuh: `bash tools/verify.sh` (butuh python3; Godot opsional lokal, wajib di CI).
- Data: `python3 tools/validate_data.py` | Manifest: `python3 tools/gen_manifest.py`
- Registry nama: `python3 tools/check_registry.py` | Lint typing: `python3 tools/lint_gd.py`
- Aset: `python3 tools/stylize_pixelart.py --help`, `python3 tools/gen_placeholders.py`
- Godot (jika ada): `godot --headless --path . --import` lalu `godot --headless --path . res://tests/test_runner.tscn`

## Struktur ringkas

src/autoload (singleton) | src/logic (RefCounted, diuji) | src/world, src/actors, src/ui, src/fx (presentasi)
scenes/ | data/ | assets/ | assets_raw/ (diabaikan Godot) | tests/ | tools/ | docs/

## Resolusi & tampilan

Viewport 480x270, stretch canvas_items, aspect keep, scale integer. Tile 16 px. Karakter 16x32. Filter Nearest. Compatibility renderer.

## Git

Commit kecil bermakna, pesan format "feat(fase-NN): ..." / "fix(...)". Setelah fase selesai: tag phase-NN-done. Update docs/PROGRESS.md.

## Character Generator

See `tools/character_generator.py`, `scripts/generate_characters.sh`, and `docs/CHARACTERS_GENERATOR.md`. The system uses Universal LPC spritesheets as primary source and generates PNG characters based on inputs (name, race, sex, skin-color, profession, faction, role). Each generated character is saved to `user://saves/slot_XX.json` for persistence across game load. See `PROJECT_STATUS.txt` for status.

## Build APK, install, dan test manual (WAJIB tiap fase)

Detail lengkap: `docs/ANDROID_BUILD_TESTING.md`. Ringkas:

1. `bash tools/verify.sh` harus exit 0.
2. Build APK: **wajib via GitHub Actions** (Godot lokal tidak jalan di Termux). `git push origin main` -> CI jalan, atau `gh workflow run ci.yml -R Ainuzero/StarClan --ref main`.
3. Artifact CI: nama `star-clan-phase-NN-debug-apk`. Jangan commit APK ke Git.
4. Install: `gh run download <run-id> -n star-clan-phase-NN-debug-apk` lalu `pm install -r -d build/android/starclan-debug.apk` (Shizuku). Jangan hapus data aplikasi tanpa izin.
5. Launch: `monkey -p com.starclan.game -c android.intent.category.LAUNCHER 1`, lalu cek proses hidup + `logcat -d -b crash` kosong.
6. Monitoring: `read_logcat` (package_name `com.starclan.game`) selama pengguna tes. Jangan tutup game, jangan rebuild, jangan ubah kode kecuali diminta.
7. Laporan akhir fase wajib berisi: bukti command + exit code, lokasi & ukuran APK, status install, status launch, status monitoring, file yang diubah, kendala.
8. Berhenti dan tunggu persetujuan pengguna sebelum masuk fase berikutnya.

Paket: `com.starclan.game`, app name `StarClan`, arm64-v8a, debug signing.

