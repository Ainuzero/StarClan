# StarClan - Arsitektur

## C-01 Renderer
Compatibility (gl_compatibility) untuk desktop & mobile.

## C-02 Viewport dasar
480x270. Stretch mode canvas_items, aspect keep, scale_mode integer.
Di layar ~20:9 akan ada bar samping; clear color = biru-ungu gelap ruang angkasa.

## C-03 Tekstur default
Nearest, tanpa mipmap. snap_2d_transforms_to_pixel = true.

## C-04 Tile dasar
16 px. Semua tile ruangan/planet 16 px. Karakter 16x32 px (Ryu ~30 px tinggi, kru 26-29 px).
Aset 32x32 TIDAK dipakai langsung untuk tile; di-repixelate ke 16 oleh tools/stylize_pixelart.py, atau dipakai sebagai objek besar (kapal, planet, ikon besar).

## C-05 Kamera
Top-down 3/4 ala Stardew (Camera2D, zoom 1 karena stretch, limit per ruangan, tanpa smoothing sub-pixel; posisi dibulatkan). Y-sort aktif. Dinding punya sisi depan (tinggi), karakter origin di kaki.

## C-06 Look HD-2D (pendekatan Godot 2D)
Palet terkunci, outline selektif, CanvasModulate waktu, PointLight2D lampu/konsol, normal map opsional, Parallax2D jendela/planet, tilt-shift & vignette via 1 shader screen-space, partikel CPU ringan. TANPA bloom berlebihan. Tiga tier kualitas (rendah/sedang/tinggi).

## C-07 Data-driven
Semua konten di res://data/*.json, dibaca lewat DataDB. Manifest: data/manifest.json (hasil tools/gen_manifest.py). JANGAN scan folder saat runtime (aman untuk export).

## C-08 Export Android
include_filter="*.json,*.txt,*.cfg" (JSON bukan resource Godot, tanpa filter tidak ikut APK).

## C-09 Logika permainan
Kelas RefCounted murni (tanpa Node, tanpa akses autoload) di src/logic/. Node hanya untuk presentasi. Alasan: bisa diuji headless & deterministik.

## C-10 RNG
Semua keacakan gameplay lewat SeededRng (src/logic/core/seeded_rng.gd) yang state-nya ikut disimpan.

## C-11 Save
Setiap sistem punya to_dict() -> Dictionary dan from_dict(d: Dictionary) -> void, didaftarkan ke GameState lewat register_system(key, obj). Schema versi di SaveManager (Fase 19).

## C-12 Verifikasi
CI-first. Godot belum tentu bisa jalan lokal di HP. Sumber kebenaran = GitHub Actions (Godot 4.8 headless + export APK debug). Lokal: python tools + bila ada godot, jalankan juga.

## C-13 Multi-partner
Tidak ada konstanta MAX_PARTNER / hardcap. Batas fisik hanya dari HOUSING (kamar/kabin/base), bukan dari jumlah pasangan. Pasangan tanpa tempat tinggal tetap valid (tinggal di base/stasiun, kunjungan terjadwal).

## C-14 Performa
Target 60 FPS di HP kelas menengah; Engine.max_fps default 60 (opsi 30/60/120). Budget: <= 8 PointLight2D aktif (tinggi), <= 4 (sedang), 0-2 (rendah). Memuat ruangan lewat ResourceLoader.load_threaded_request.

## D - Struktur folder res://

res://
  project.godot  export_presets.cfg  icon.svg  AGENTS.md  harness.jsonc  .gitignore  .gdignore (di assets_raw/)
  docs/   GDD.md ARCHITECTURE.md NAMING.md PHASES.md PROGRESS.md ASSET_LICENSES.csv CREDITS.md plans/ phases/
  tools/  verify.sh lint_gd.py validate_data.py check_registry.py check_licenses.py gen_manifest.py
          stylize_pixelart.py gen_placeholders.py ingest_asset_pack.py process_character_sheet.py palettes/
  tests/  test_runner.tscn run_tests.gd test_case.gd test_*.gd fixtures/
  data/   manifest.json balance.json items.json recipes.json ship_layout.json crew.json events/*.json
          dialogues/*.json galaxy_params.json biomes.json buildings.json goods.json ships.json factions.json
          asset_catalog.json loc/id.json loc/en.json
  src/
    autoload/  event_bus.gd data_db.gd loc.gd settings.gd game_state.gd scene_router.gd asset_lib.gd
               time_system.gd audio_manager.gd save_manager.gd
    logic/     core/ survival/ cargo/ crafting/ narrative/ galaxy/ crew/ romance/ surface/ colony/
               economy/ fleet/ politics/ war/
    world/     rooms/ ship/ surface/ colony/
    actors/    ryu.gd crew_actor.gd interactable.gd
    ui/        hud/ panels/ touch/ menus/
    fx/        shaders/ lighting/ particles/
  scenes/  boot/ menu/ game/ ship/rooms/ actors/ surface/ colony/ ui/ fx/
  assets/  art/{tiles,props,characters,ships,planets,ui,icons,fx} audio/{music,sfx} fonts/
  assets_raw/  (unduhan asli, ada .gdignore, TIDAK diimpor Godot)  _inbox/ tempat Ibnu menaruh zip unduhan

## F - Konvensi GDScript (static typing ketat)

- project.godot: debug/gdscript/warnings/untyped_declaration=2 (Error); unsafe_method_access & unsafe_property_access=1 (Warn).
  Bila ada false positive 4.8, catat di NAMING.md "Pengecualian typing", pakai @warning_ignore sempit.
- Semua var, const, parameter, return type, for-loop variable bertipe: for x: Type in arr. Array[Type], Dictionary[K, V].
- Signal bertipe. Connect dengan Callable (sinyal.connect(_on_x)), bukan string. Lepas koneksi ke autoload di _exit_tree.
- Tidak ada angka ajaib: konstanta atau data/balance.json (dibaca via DataDB.balance(&"kunci")).
- Fungsi <= 40 baris; file <= 400 baris; satu tanggung jawab per kelas.
- Komentar & teks UI Bahasa Indonesia; identifier Inggris/Indonesia konsisten sesuai NAMING.md.
- Tidak ada "TODO nanti" untuk logika inti. Fitur yang belum waktunya = jangan dibuat, bukan stub kosong.
- Error handling: push_error + return nilai aman; tidak boleh crash karena data JSON hilang (validate_data menangkap di CI).

## H - Aturan lintas fase

H-1 Antar fase tidak boleh ada konflik nama class/signal/resource path (cek NAMING.md sebelum membuat).
H-2 Setiap sistem inti punya tes deterministik (seed tetap). Simulasi acak = Monte Carlo dengan seed daftar tetap.
H-3 Aset: hanya dari katalog (data/asset_catalog.json). Aset non-placeholder wajib tercatat di docs/ASSET_LICENSES.csv (id, sumber, lisensi, kredit, wajib_kredit). tools/check_licenses.py menggagalkan verify bila tidak lengkap.
H-4 Teks UI selalu lewat Loc.t("kunci"). Kunci baru wajib ada di id.json DAN en.json.
H-5 Tiap fase memperbarui docs/PROGRESS.md (tanggal, hasil verify, blocker, keputusan).
H-6 Jangan ubah kontrak fase lama kecuali perlu; bila perlu, catat "BREAKING" di PROGRESS.md dan perbaiki semua pemakai + tes.
H-7 Kontrol sentuh: target sentuh >= 36x36 unit layar-dasar (480x270); tidak ada fungsi hover-only.
H-8 Jangan pernah menaruh keystore/kata sandi di repo. Keystore rilis lewat GitHub Secrets (lihat file XX).
