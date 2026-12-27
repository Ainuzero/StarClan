# StarClan - Progres Pengembangan

## Bootstrap (19 Des 2026)

- Dokumen dibuat: docs/GDD.md, docs/ARCHITECTURE.md, docs/NAMING.md, docs/PHASES.md, docs/PROGRESS.md, docs/ASSET_PIPELINE.md
- AGENTS.md (Part I) dan harness.jsonc dibuat di root
- .gitignore dibuat, struktur folder kosong dengan .gitkeep sesuai Bagian D

## Fase 01 — Setup Proyek Godot 4.8 & CI (19–22 Des 2026)

- Repo GitHub aktif: `https://github.com/Ainuzero/StarClan.git`.
- `.github/workflows/ci.yml` ditambahkan (job `verify` Godot 4.8 headless + job `android-debug` export APK debug).
- Perbaikan bug Fase 01 yang terdeteksi saat audit & persiapan CI:
  - `src/autoload/data_db.gd`: muat `"balance"` dari path JSON string via `_read_json()`.
  - `src/autoload/scene_router.gd`: panggil `get_tree().change_scene_to_file(path)`.
  - `tests/run_tests.gd`: `Callable(case, m)`, reset counter assert per metode.
  - `tests/test_project_settings.gd`: baca setting autoload sebagai `String`.
  - `tests/test_game_state.gd`: hapus alokasi node yatim (`fresh`).
  - `tools/ci/setup_android.sh`: guard `${GITHUB_ENV:-}` untuk `set -u`.
  - `tools/verify.sh`: tambah `timeout` pada perintah Godot agar CI tidak menggantung.

## Fase 02 — Pipeline Aset, Placeholder, AssetLib, TileSetFactory, Shader HD-2D Dasar (22 Des 2026)

- Alat Python pure-Python (tanpa Pillow/numpy — tidak menambah dependensi eksternal):
  - `tools/png_io.py`, `tools/stylize_pixelart.py` (OKLab grade, repixelate, quantize `starclan_50`, Bayer 2x2, sel-out outline, `_n.png`, `_e.png`, `.meta.json` idempoten).
  - `tools/gen_placeholders.py` + `tools/placeholder_specs.json` (17 aset minimum S1 + `char.ryu_n`).
  - `tools/contact_sheet.py`, `tools/audit_palette.py` + `tools/palette_allowlist.txt`.
  - `tools/process_character_sheet.py`, `tools/gen_credits.py`, `tools/ingest_asset_pack.py`, `tools/rebuild_assets.sh`.
  - `tools/validators/asset_catalog.py` (dijalankan otomatis oleh `tools/validate_data.py`).
  - `tools/tests_py/test_stylize.py` dan `tools/tests_py/test_placeholders.py`.
- Data & Godot:
  - `data/asset_catalog.json`, `data/balance.json` (bagian `quality`), `data/manifest.json`, `data/credits.json`, `docs/CREDITS.md`.
  - `src/autoload/asset_lib.gd` (autoload ke-7), `src/world/tileset_factory.gd`, `src/logic/core/quality_profile.gd`.
  - `src/fx/shaders/hd2d_post.gdshader` + `src/fx/hd2d_post.gd` (layer 50).
  - `scenes/debug/visual_test.tscn` + `.gd`, tombol "Uji Visual" di `scenes/menu/main_menu.tscn`.
  - Kunci loc baru di `id.json` dan `en.json`.
  - Tes GDScript: `test_asset_lib.gd`, `test_tileset_factory.gd`, `test_quality_profile.gd`.

## Audit & Perbaikan (26 Des 2026)

**Bug & leak (diperbaiki):**
- `src/autoload/data_db.gd`: `_read_json()` sekarang `file.close()` (menghilangkan file handle leak).
- `src/autoload/loc.gd`: `_read_json()` ditambah `file.close()` (sama).
- `src/autoload/audio_manager.gd`: `linear_to_db()` -> `AudioServer.linear_to_db()` (bug crash).
- `scenes/menu/main_menu.gd`: `randi()` -> `int(Time.get_unix_time_from_system())`.
- `scenes/debug/visual_test.gd`: patrol animasi arah salah (index diambil sebelum increment).
- `tests/test_save_manager.gd`: `_slot_path` privat -> `slot_path` publik.

**Struktur & bloat (diperbaiki):**
- 10 folder pack mentah pihak ketiga dipindah ke `assets_raw/`; `assets_raw/.gdignore` ditambahkan.
- `tools/palette_allowlist.txt` dikosongkan (tidak perlu lagi).
- 20+ folder kosong (hanya `.gitkeep`) dihapus.
- File prompt fase (`00`–`04`) dipindah ke `docs/phases/`.

**Hapus duplikasi:**
- `src/logic/core/quality_profile.gd`: `DEFAULT_PROFILES` dihapus; sumber tunggal `data/balance.json`.

## Fase 03 — Implementasi Dunia Interior (Ryu) (26 Des 2026)

**Logika (PART A):**
- `src/logic/ship/room_layout.gd` (RoomLayout) — muat & validasi JSON ruangan, `validate() -> Array[String]`.
- `src/logic/ship/room_grid.gd` (RoomGrid) — AStarGrid2D, diagonal dilarang, `find_path()`.
- `src/logic/core/player_data.gd` (PlayerData) — kunci save "player", to_dict/from_dict.
- `src/logic/core/camera_rig.gd` (CameraRig) — batas kamera, ruangan kecil dikunci di tengah.
- `src/logic/core/touch_gesture.gd` (TouchGestureClassifier) — tap/drag/long_press.

**Dunia (PART B):**
- `src/world/room_base.gd` (RoomBase) — Floor/Walls/Objects/Lights/Overlay, y-sort.
- `src/world/room_builder.gd` (RoomBuilder), `src/world/ship_world.gd` (ShipWorld), `src/world/door_node.gd` (DoorNode).

**Karakter & sentuh (PART C):**
- `src/actors/ryu.gd` (Ryu), `src/actors/interactable.gd` (Interactable).
- `src/ui/touch/{touch_joystick,touch_controls,action_button}.gd`.
- `src/ui/overlays/{fade_layer,pause_overlay}.gd`.

**Konten (PART D):**
- `data/ship_layout.json`, `data/ship_doors.json`, `data/rooms/{kokpit,ruang_tengah}.json`.
- `data/interactables.json` (8 baris), `data/balance.json` (+player/camera/touch).
- `data/loc/{id,en}.json` (+18 kunci interact & examine).
- `data/asset_catalog.json` (+11 prop baru), 11 PNG placeholder baru di `assets/art/props/ship/`.

**Scenes & tes:**
- `scenes/ship/room_base.tscn`, `scenes/ship/rooms/{kokpit,ruang_tengah}.tscn`, `scenes/actors/ryu.tscn`.
- `scenes/game/game_root.gd/.tscn` (host ShipWorld + Ryu + overlays).
- 6 tes GDScript baru + `tools/validators/rooms.py`.
- `src/autoload/scene_router.gd` (+`go_to_room`), `src/logic/core/system_bootstrap.gd` (+player).

**Tag:** `phase-03-done`

## Pipeline Build APK & Test Manual (26 Des 2026)

- Prosedur wajib tiap fase: Implementasi -> Verifikasi -> Build APK -> Install -> Launch -> Monitoring -> Laporan.
- Build lokal **GAGAL** (tidak didukung): Godot 4.8 Linux ARM64 butuh `/lib/ld-linux-aarch64.so.1` yang tidak ada di Termux-derived userspace.
- Build **berhasil via GitHub Actions CI** (run `51973920987` -> verify hijau, artifact `starclan-debug-apk`).
- Install & launch via Shizuku (`pm install` / `monkey`).
- Monitoring real-time: `read_logcat` dengan filter `package_name=com.starclan.game`.
- Detail: `docs/ANDROID_BUILD_TESTING.md`.

## Perbaikan dari Uji di Perangkat (27 Des 2026)

- **Kamera**: `limit_*` Camera2D tidak meng-clamp view -> ruangan 320x192 px tidak terpusat. Diganti: posisi kamera dihitung eksplisit tiap frame (`CameraRig.clamp_center`), kamera dimiliki ShipWorld.
- **Ryu dari Universal LPC**: sheet 128x128 (sel 16x32) disusun dari 8 layer LPC — jubah (merah gelap) -> body -> head -> hair **idol** (CC0, rambut comma ala idol) -> longsleeve (hitam) -> pants (hitam) -> armour lutut (perak) -> boots (perak). Warna kulit -> palet "taupe" (Asia), rambut -> palet "black". Tool: `tools/build_character_lpc.py` + `tools/make_ryu.sh`, lalu di-style ke `starclan_50`.
- **Lisensi**: `universal_lpc` didaftarkan di `docs/ASSET_LICENSES.csv` (OGA-BY 3.0, kredit wajib). Hair idol sendiri CC0.
- **Joystick**: 3 bug diperbaiki —
  1. Control di dalam CanvasLayer tidak mewarisi ukuran viewport (anchor tak berlaku) -> size 0x0 -> **tidak menerima event GUI sama sekali**. Sekarang area 120x120 px eksplisit.
  2. `position` di-reset di `_ready()` -> joystick muncul di **kiri-atas**. Parent kini men-set position setelah `add_child`.
  3. Tap-to-move: CanvasLayer tidak punya `_gui_input`; sekarang ada `TouchSurface` (Control 480x270, `MOUSE_FILTER_PASS`) sebagai catcher.
- **Tombol Aksi**: selalu terlihat; label "Aksi" (`ui.action.default`) saat tanpa target, menyala + label prompt saat ada target. Alpha idle 0.8.
- **Sprite Ryu**: `centered = false` (dokumentasi Godot: sprite centered bisa terdistorsi untuk pixel art) + `offset.y = -26` supaya kaki sejajar dengan CollisionShape2D di y=+6.
- **API Godot 4 yang salah (ditemukan saat runtime di perangkat)**:
  - `AnimatedSprite2D.has_animation()` **tidak ada** -> cek lewat `SpriteFrames.has_animation()`.
  - `Camera2D.current` -> **Camera2D.enabled**.
  - `Tween.tween_callable()` -> **Tween.tween_callback()**.
  - `AStarGrid2D.region_size` -> **AStarGrid2D.region** (Rect2i) + `get_id_path()` untuk cell ID.

## Fase 04 — Seluruh Ruangan Saber S-STR01, Topologi Pintu, Peta Mini (27 Des 2026)

**Topologi & peta:**
- `src/logic/ship/ship_topology.gd` (ShipTopology) — graf dari `data/ship_layout.json` + `data/ship_doors.json`:
  `neighbors()`, `path()` (BFS), `door_between()`, `rooms()`, `is_dead_end()`, `door_count()`.
- `src/ui/panels/ship_map_panel.gd` (ShipMapPanel) — peta mini 10 ruangan (skema kotak sesuai topologi),
  ruangan saat ini disorot & diklik-disabled; tap ruangan -> `ShipWorld.fast_travel()`.
- `src/world/ship_world.gd` — `fast_travel(target_room)` (fade -> pindah -> emit
  `EventBus.ship_fast_traveled(from, to, door_count)`), `door_count_to()`, `input_locked`.
- `src/autoload/event_bus.gd` — sinyal `ship_fast_traveled(from_room, to_room, door_count)`.
- `src/ui/touch/touch_controls.gd` — tombol "M" (MapButton) membuka peta mini (dipakai ulang di Fase 05).

**Pintu geser:**
- `src/world/door_node.gd` — Node2D (bukan Area2D): tile `door_closed`/`door_open` dari tileset kapal,
  membuka saat Ryu <= 24 px, memutar `sfx.door` (diam bila id belum ada), lalu `ShipWorld.enter_room()`.
  Mendukung `locked_flag` (disiapkan di data; tidak ada pintu terkunci default).
- `src/world/room_base.gd` — `_build_doors()` membaca `data/ship_doors.json` untuk menentukan
  ruangan & spawn tujuan tiap pintu.

**Data 10 ruangan:**
- `data/rooms/{ruang_meeting,pentri,kamar_ryu,kamar_mandi_ryu,kamar_kru,kamar_mandi_kru,storage,ruang_mesin}.json`
  dibuat oleh `tools/gen_rooms.py` (pintu PAS dengan ruang_tengah; 6+ prop dekorasi per ruangan; 3-6 lampu).
- `data/ship_layout.json` -> 10 ruangan. `data/ship_layout.json` + `tools/gen_phase04_data.py`
  untuk interactables (41 baris), loc id/en (99 kunci), asset_catalog (55 baris).
- `data/interactables.json` — 41 interactable (id, room, action, prompt_key, examine_key).

**Slot aktivitas (S5) & validator:**
- `tools/validators/rooms.py` — ditambah cek kapasitas minimum slot per aktivitas
  (tidur 4, makan 5, mandi 2, kerja 8, santai 5, rapat 6) + interactable harus milik ruangan yang dikenal.
- `tests/test_ship_topology.gd`, `tests/test_all_rooms.gd`, `tests/test_slot_capacity.gd`,
  `tests/test_ship_world.gd` (diperluas: fast travel & door_count = 3).

**CATATAN ukuran ruangan:** `pentri` & `kamar_kru` dibuat 14x**12** (bukan 14x10) supaya pintu
`d_tengah_pentri` & `d_tengah_kamar_kru` (keduanya di y=10 pada ruang_tengah) bisa berpasangan —
syarat "posisi pintu harus cocok" mengungguli ukuran deskriptif. `kamar_ryu` juga menambah
`bunk_a` (kasur tamu) agar total kapasitas "tidur" mencapai 4.

**Gaya visual Apollo/NASA (permintaan pengguna):**
- `tools/gen_apollo_assets.py` — tileset kapal (64x32, 4x2 sel 16 px) + 44 prop bergaya
  panel putih + pita navy/oranye/merah + pintu hazard kuning-hitam, semua warna langsung
  dari palet `starclan_50` (audit_palette lolos tanpa quantize tambahan).
- `tools/make_apollo_assets.sh` — pipeline ASCII aset baru.

## Blocker / Catatan
- Shader `hd2d_post.gdshader` tidak dapat dikompilasi di Godot headless CI; validasi visual manual di HP.
- Build APK lokal tidak mungkin; selalu pakai CI (`gh workflow run ci.yml`).
- Merge conflict dari operasi git pernah menyisipkan marker `<<<<<<< HEAD` di beberapa file `.gd` (21 Des 2026) — sudah dibersihkan 26 Des 2026.

## Keputusan
- Renderer: Compatibility (`gl_compatibility`)
- Viewport: `480x270`, stretch `canvas_items`, aspect `keep`, scale `integer`
- Tile: `16 px`; karakter `16x32 px`
- Logika: `RefCounted` murni di `src/logic/`, tanpa `Node`/autoload
- RNG: `SeededRng` dengan state tersimpan
- Multi-partner: tanpa hardcap, batas fisik dari `HOUSING` saja
- Pipeline aset: pure-Python (`tools/png_io.py` + `tools/stylize_pixelart.py`) tanpa dependensi eksternal
- Build APK: CI-only (Godot lokal tidak jalan di Termux)
- Package: `com.starclan.game`, app name `StarClan`, arm64-v8a, debug signing

## Target End State
- All character sprites derived from Universal LPC, pixel-art 16px tiles, consistent style.
- Randomized variations per quality tier (low/medium/high).
- Presets for Player, NPC common, Crew ship, Merchant, Scientist, Engineer, Soldier, Explorer, Alien, Enemy.
- Integration with existing NPC system without breaking save/inventory/quests.


## Perbaikan UI Studio Karakter — Mobile-first (27 Des 2026)

- Mengganti layout dua kolom yang meluber menjadi panel penuh dengan margin aman dan susunan vertikal.
- Preview karakter dibuat ringkas di bagian atas; area konten memakai scroll vertikal dan menonaktifkan scroll horizontal.
- Memisahkan alur **Set Pakaian** dan **Custom** melalui tab yang mudah disentuh.
- Menambahkan preset Astronaut Suit, Battle Gear, Exoskeleton Gear, Murim / Wuxia, Star Explorer, dan Crew Casual.
- Preset memilih opsi LPC yang tersedia berdasarkan metadata nama/kategori, mengubah palet utama, lalu tetap dapat disunting manual.
- Custom mempertahankan pemilih warna rambut/kulit/pakaian/armor, pemilih tiap kategori layer, dan tombol acak.
- Catatan: preset menggunakan pencocokan metadata aset LPC yang berhasil distage pada build. Bila suatu kategori tidak memiliki aset yang cocok, kategori itu mempertahankan default; status menampilkan jumlah kategori yang cocok. Belum ada screenshot uji visual Android untuk semua rasio layar.


## Penyelarasan HUD dan Wardrobe — 27 Des 2026

- HUD eksplorasi diarahkan ke gaya minimalis: panel status karakter/lokasi yang ringkas di kiri atas, tombol peta dan menu sederhana di kanan atas, kontrol gerak tetap berada di bawah.
- Menyatukan palet HUD dan wardrobe: navy gelap lembut, panel slate-blue, teks terang yang tidak menyilaukan, dan aksen teal kalem.
- Wardrobe diperbarui dengan header "WARDROBE", preview lebih lapang, tab yang lebih mudah disentuh, dan kartu koleksi dengan aksen warna tiap preset.
- Tombol aksi dan panel diberi radius, jarak, serta kontras yang konsisten dengan HUD.
- Layout kartu preset memilih dua kolom pada viewport yang cukup lebar dan satu kolom pada viewport sempit.
- CI berjalan untuk memeriksa parsing script dan export Android. Pemeriksaan visual langsung di perangkat Android tetap diperlukan.


## Rebuild Wardrobe 2D — 27 Des 2026

- Reworked WardrobePanel into a pixel-art / LPC 2D equipment interface.
- Character preview uses the existing composed 2D sprite sheet, cropped to a nearest-neighbor 64×64 frame.
- Outfit presets are presented as visual cards with generated LPC character thumbnails, names, descriptions, and coordinated accent borders.
- Custom tab now uses horizontally scrollable equipment categories and a responsive item thumbnail grid; item thumbnails use each LPC option's idle sprite sheet.
- Color controls are grouped into a compact palette row and share the HUD navy/slate/teal visual language.
- Layout adapts between landscape (preview left, picker right) and portrait (preview above, picker below); grid columns adapt for phone/tablet widths.
- Existing appearance apply/cancel flow and LPC composition API are retained.
- GitHub Actions verification is required before considering the implementation validated. Physical-device visual testing has not yet been performed.

## Wardrobe Mobile Refresh — 27 Desember 2026

- Referensi visual pengguna dijadikan dasar visual Wardrobe: panel sci-fi navy/slate, aksen teal/gold, preview karakter, tab preset/custom, kartu item LPC, dan footer Batal/Terapkan.
- Target perangkat: Infinix GT 30 Pro; layout memakai viewport logis Godot (bukan hard-code resolusi panel), dengan landscape dua panel dan fallback portrait.
- Blueprint rinci: `docs/WARDROBE_MOBILE_BLUEPRINT.md`.
- `src/ui/panels/wardrobe_panel.gd`:
  - Rasio preview landscape dinaikkan dari 32% ke 34%.
  - Cache statis thumbnail preset agar tidak dikomposisi ulang saat panel dibuka lagi.
  - Cache statis AtlasTexture item LPC agar resource yang sama tidak di-load berulang saat kategori di-refresh.
  - Item aktif diberi tanda centang; ukuran thumbnail item dinaikkan sedikit.
- Sumber tampilan tetap `CharacterAppearance` dan katalog Universal LPC yang di-stage oleh CI; tidak mengganti generator karakter atau lisensi aset.
- Belum diklaim lolos uji visual perangkat fisik. Verifikasi Godot/CI dan pengujian APK tetap wajib setelah commit.


## Wardrobe UI Redesign — Vector Asset & Mobile Layout — 27 Desember 2026

- Tiga gambar referensi pengguna menjadi panduan komposisi dan visual: frame sci-fi navy/slate, tab/kartu modular, ikon kategori normal/selected, dan tombol aksi.
- PDF redesign digunakan sebagai daftar diagnosis dan acceptance criteria: label item membungkus per huruf, label preview bertumpuk, tab terlalu tinggi, dan kebutuhan RESET.
- Menambahkan atlas vektor baru di assets/ui/wardrobe/wardrobe_ui_atlas.svg. Atlas berisi panel, kartu, tab, tombol, kontrol zoom, dan ikon kategori yang dipakai melalui AtlasTexture. Aset digambar ulang sebagai SVG bersih mengikuti referensi; bukan screenshot layar utuh yang dipakai sebagai UI.
- Menyusun ulang src/ui/panels/wardrobe_panel.gd: header/tab/footer lebih ringkas; preview landscape di kiri; kontrol zoom di bawah sprite; status dipindahkan ke footer; kartu item vertikal dengan ellipsis dan tooltip; tiga kolom pada viewport landscape 480 logical, dua kolom portrait, empat kolom hanya pada viewport logis lebih lebar; kategori diambil dinamis dari CharacterAppearance; menambahkan RESET, Reset Color, CANCEL dan APPLY; thumbnail preset dibuat deferred per frame dengan cache.
- Daftar kategori/item tetap berasal dari katalog LPC yang di-stage oleh CI. Sistem warna tetap menggunakan empat channel yang sudah tersedia: rambut, kulit, pakaian dan armor.
- Catatan desain dan troubleshooting ada di docs/WARDROBE_REDESIGN_NOTES.md.
- Build CI tidak menggantikan tes visual di perangkat fisik. Uji landscape/portrait, sentuh, scrolling, Cancel/Reset/Apply dan frame pacing tetap diperlukan.
