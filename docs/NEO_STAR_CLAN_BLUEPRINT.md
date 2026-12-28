# Neo Star Clan — Blueprint Arsitektur & Integrasi Master (Godot 4.8, Fase 01–08B)

Dokumen ini menjadi panduan tunggal untuk menyatukan seluruh sistem gameplay (`main`, Fase 05–08B) dan seluruh aset visual, karakter, Wardrobe LPC, serta kontrol sentuh (`feat/mobile-wardrobe-outfit-presets`) ke dalam branch bersih **`neo-star-clan`**.

## 1. Tujuan & Prinsip Desain
- **Engine tunggal**: Godot 4.8 (`GL Compatibility`, viewport `480×270` landscape, filter *nearest-neighbor*).
- **Tanpa bloat**: Hanya aset yang benar-benar dipakai game yang masuk ke `neo-star-clan` (tidak menarik `assets_raw/`, 3.000+ file pack mentah dari branch `freebuff/`, maupun sisa kerangka Kotlin/Gradle kosong).
- **Siap Android APK**: Setiap tahap harus lulus `tools/verify.sh` dan menghasilkan APK debug lewat GitHub Actions (`ci.yml`).
- **Siap cutover bersih ke `main`**: Setelah seluruh fitur hingga Fase 08B terintegrasi dan lolos uji APK di perangkat, branch lama dibersihkan dan isi `neo-star-clan` menjadi `main` baru (hanya setelah konfirmasi akhir pemilik repo).

## 2. Kurasi Aset Penting dari Seluruh Branch

| Sumber Branch | Aset / Modul yang Diambil | Tujuan di `neo-star-clan` |
|---|---|---|
| `main` (`5deb465`) | `src/autoload/*`, `src/logic/{core,survival,cargo,crafting,ship,galaxy,narrative}/*`, `src/ui/{hud,overlays,panels}/*`, `src/world/handlers/*`, `src/world/interaction_router.gd`, `data/*`, `scenes/ui/*`, `assets/art/icons/*`, `tests/*` | Mesin gameplay lengkap Fase 05–08B (51 item, 38 resep, 12 upgrade, 8 lore, 120 sistem galaksi, 48 event bercabang, 5 quest *Mercusuar Kejora*). |
| `feat/mobile-wardrobe-outfit-presets` (`917ad21`) | `assets/art/ships/apollo/*.png` (258 sprite 4-arah), `assets/art/characters/ryu/ryu_sheet.png`, `ryu_sheet_n.png`, `crew_generic_sheet.png`, `assets/art/portraits/ryu_netral.png`, `assets/art/tiles/ship/tileset_ship.png`, `assets/art/fx/{dust,light_cone,shadow_blob}.png`, `assets/ui/wardrobe/*.svg`, `src/fx/hd2d_post.gd` + `hd2d_post.gdshader` | Identitas visual penuh kapal Apollo *Saber S-STR01*, karakter spritesheet + normal map, FX HD-2D, dan ikon Wardrobe. |
| `feat/mobile-wardrobe-outfit-presets` (`917ad21`) | `scenes/menu/main_menu.{tscn,gd}`, `scenes/actors/ryu.tscn`, `src/ui/hud_style.gd`, `src/ui/overlays/{fade_layer,pause_overlay}.gd`, `src/ui/touch/*`, `src/ui/panels/{wardrobe_panel,ship_map_panel}.gd`, `src/logic/characters/character_appearance.gd`, `src/logic/core/{camera_rig,pinch_zoom,player_data,quality_profile,touch_gesture}.gd`, `src/world/{door_node,tileset_factory}.gd`, `tools/{build_character_lpc,build_lpc_layer_catalog,stage_lpc_runtime}.py` | Menu utama, kamera pan/zoom, kontrol sentuh, pintu geser otomatis, Wardrobe & pipeline Universal LPC. |
| `freebuff/05069bcded627cf627f61b2b` (`0f8b418`) | *Selective only* (nanti bila dibutuhkan): sprite planet `Kenney_Planets` & ikon pickup terpilih | Tidak di-merge mentah; hanya disalin per file jika dipakai oleh UI `StarMapPanel`/`SystemPanel`. |

## 3. Arsitektur Runtime Terpadu

1. **Alur Scene**:
   - `res://scenes/boot/boot.tscn` → memuat 10 autoload (`EventBus`, `DataDB`, `Loc`, `Settings`, `GameState`, `SceneRouter`, `AssetLib`, `TimeSystem`, `AudioManager`, `SaveManager`).
   - `res://scenes/menu/main_menu.tscn` → Game Baru / Lanjut / Pilih Slot / Pengaturan / Uji Visual.
   - `res://scenes/game/game_root.tscn` → memuat dunia kapal `Saber S-STR01` (`ShipWorld`, 10 ruangan, `DoorNode` otomatis, 258 prop Apollo, kanopi & outer line siluet Apollo sesuai blueprint `.aistudio`).
2. **Aktor & Kustomisasi**:
   - `Ryu` memakai `ryu_sheet.png` (+ normal map `ryu_sheet_n.png`) dan terhubung ke `CharacterAppearance` + `WardrobePanel`.
3. **HUD & Panel UI Terhubung**:
   - Permanen di layar: `TouchControls` (joystick + tombol aksi kontekstual), `TimeHUD` (jam, speed, bar O2/Hull/Stamina/Fuel + ikon Ryu), `BagHudButton` ("Tas").
   - Lewat `InteractionRouter`: `ChoicePanel`, `DaySummaryPanel`, `MealPanel`, `CargoPanel`, `CraftingPanel`, `ShipStatusPanel`, `UpgradePanel`, `MaintenancePanel`, `JournalPanel`, `StarMapPanel`, `SystemPanel`, `RadarPanel`, `ShipMapPanel`, `EventPanel`, `QuestPanel`, `WardrobePanel`.
4. **Pembersihan Duplikasi**:
   - Hapus `scripts/autoload/time_manager.gd` (pakai satu sumber: `TimeSystem`).
   - Hapus sisa kerangka Android Kotlin kosong (`app/`, `build.gradle.kts`, `settings.gradle.kts`, `gradlew`, `gradle/`, `.gradle/`).

## 4. Tahapan Eksekusi
- **Tahap 1**: Sinkronisasi aset kurasi via `bash tools/sync_neo_assets.sh` (tarik aset biner dari `origin/feat/mobile-wardrobe-outfit-presets` tanpa bloat).
- **Tahap 2**: Unifikasi 5 autoload (`data_db`, `event_bus`, `game_state`, `loc`, `save_manager`) dengan basis `main` + dukungan `CharacterAppearance`.
- **Tahap 3**: Upgrade `ShipWorld` & `Ryu` memakai `tileset_ship.png`, prop Apollo 4-arah, `DoorNode`, kanopi kokpit, siluet Apollo, dan `ryu_sheet.png`.
- **Tahap 4**: Hubungkan `main_menu.tscn`, `TouchControls`, `CameraRig`, `TimeHUD`, `BagHudButton`, `WardrobePanel`, dan seluruh panel Fase 06–08B ke `game_root.tscn`.
- **Tahap 5**: Bersihkan file Kotlin/Gradle mati & duplikat jam, lalu jalankan `tools/verify.sh` dan build APK di GitHub Actions.
- **Tahap 6 (Cutover, setelah konfirmasi user)**: Ganti `main` dengan isi `neo-star-clan` yang sudah lolos uji APK, lalu hapus branch lama yang sudah tidak dipakai.
