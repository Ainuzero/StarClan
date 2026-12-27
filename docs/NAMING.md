# StarClan - Kontrak Nama

## E-1 Autoload (urutan di project.godot)
Skrip autoload TIDAK BOLEH memakai class_name.
- EventBus, DataDB, Loc, Settings, GameState, SceneRouter  (Fase 01)
- AssetLib (Fase 02) | TimeSystem (Fase 05) | AudioManager (dibuat Fase 01, diperluas Fase 18) | SaveManager (dasar Fase 01, final Fase 19)
Fase 01 (urutan lengkap di project.godot):
  EventBus, DataDB, Loc, Settings, GameState, SceneRouter, AudioManager, SaveManager
Fase 02 (urutan lengkap di project.godot):
  EventBus, DataDB, Loc, Settings, GameState, SceneRouter, AssetLib, AudioManager, SaveManager

## E-2 Penamaan
- class_name PascalCase, file snake_case sama (CargoGrid -> cargo_grid.gd)
- Konstanta UPPER_SNAKE
- Fungsi/variabel snake_case. Fungsi privat diawali "_"
- Signal kata kerja lampau (vitals_changed)
- ID konten = StringName snake_case (&"ruang_tengah")
- Kunci lokalisasi: "domain.subdomain.nama" (ui.hud.fuel)

## E-3 Room ID (tetap, jangan diubah)
kokpit, ruang_tengah, ruang_meeting, kamar_ryu, kamar_mandi_ryu, kamar_kru, kamar_mandi_kru, pentri, storage, ruang_mesin.

## E-4 Door ID
d_kokpit_tengah, d_tengah_meeting, d_tengah_pentri, d_tengah_kamar_ryu, d_tengah_kamar_kru, d_kamar_ryu_mandi, d_kamar_kru_mandi, d_tengah_storage, d_storage_mesin.

## E-5 Kunci sistem save (GameState.register_system)
time, player, vitals, cargo, flags, narrative, galaxy, crew, relationships, housing, surfaces, colonies, markets, ships, fleets, factions, wars, quests, rng.
## E-6 Sinyal dasar EventBus (Fase 01)
game_started(seed:int), game_loaded(slot:int), scene_change_requested(scene_id:StringName, spawn_id:StringName), room_entered(room_id:StringName), room_exited(room_id:StringName), interaction_requested(action_id:StringName, target_id:StringName), toast_requested(text_key:String, args:Array), settings_changed(key:StringName).
Fase berikutnya MENAMBAH sinyal sendiri di EventBus dan mencatatnya di NAMING.md (append-only, tabel).

### Sinyal tambahan (per fase)
| Sinyal | Fase |
|--------|------|

## E-7 Kelas logika (RefCounted, class_name) per fase
| Kelas | File | Fase | Kunci save |
|-------|------|------|------------|
| SeededRng | src/logic/core/seeded_rng.gd | 01 | rng |
| FlagStore | src/logic/core/flag_store.gd | 01 | flags |
| SystemBootstrap | src/logic/core/system_bootstrap.gd | 01 | - (bukan sistem save) |
| AssetLib (autoload) | src/autoload/asset_lib.gd | 02 | - (autoload tanpa class_name) |
| TileSetFactory | src/world/tileset_factory.gd | 02 | - (factory statis) |
| QualityProfile | src/logic/core/quality_profile.gd | 02 | - (konfigurasi statis) |
| Hd2dPost | src/fx/hd2d_post.gd | 02 | - (CanvasLayer presentasi) |
| RoomLayout | src/logic/ship/room_layout.gd | 03 | - |DIGARAPKAN 03b -> ShipLayout |
| RoomGrid | src/logic/ship/room_grid.gd | 03 | - |
| PlayerData | src/logic/core/player_data.gd | 03 | player |
| CameraRig | src/logic/core/camera_rig.gd | 03 | - |
| TouchGestureClassifier | src/logic/core/touch_gesture.gd | 03 | - |
| RoomBase | src/world/room_base.gd | 03 | - |DIGARAPKAN 03b -> ShipInterior |
| HudStyle | src/ui/hud_style.gd | 03 | - |
| ShipArt | src/world/ship_art.gd | 03 | - |
| ShipRooms | src/world/ship_rooms.gd | 03 | - |
| RoomBuilder | src/world/room_builder.gd | 03 | - |DIGARAPKAN 03b |
| ShipWorld | src/world/ship_world.gd | 03 | - |
| DoorNode | src/world/door_node.gd | 03 | - |
| Ryu | src/actors/ryu.gd | 03 | - |
| Interactable | src/actors/interactable.gd | 03 | - |
| TouchJoystick | src/ui/touch/touch_joystick.gd | 03 | - |
| TouchControls | src/ui/touch/touch_controls.gd | 03 | - |
| ActionButton | src/ui/touch/action_button.gd | 03 | - |
| FadeLayer | src/ui/overlays/fade_layer.gd | 03 | - |
| PauseOverlay | src/ui/overlays/pause_overlay.gd | 03 | - |
| ShipLayout | src/logic/ship/ship_layout.gd | 03b | - |
| ShipInterior | src/world/ship_interior.gd | 03b | - |
| go_to_room(cell:Vector2i) | 03 | signal | game_starter -> SceneRouter.goto_scene("room_id", "spawn_id") |
| ShipMapPanel | src/ui/panels/ship_map_panel.gd | 04 | - |
| PropFacing | src/logic/ship/prop_facing.gd | 04 | - |
| PinchZoom | src/logic/core/pinch_zoom.gd | 04 | - |

### Sinyal tambahan EventBus per fase
| Sinyal | Fase |
|--------|------|
| ship_fast_traveled(from_room:StringName, to_room:StringName, door_count:int) | 04 |

### Alat-alat Python (bukan class Godot)
| Tool | File | Fungsi |
|------|------|--------|
| Character Builder LPC | tools/build_character_lpc.py | Susun sheet karakter 128x128 (sel 16x32) dari spritesheet Universal LPC |
| Pipeline Ryu | tools/make_ryu.sh | build_character_lpc.py -> stylize_pixelart.py -> assets/art/characters/ryu/ |
| LPC Inspect | tools/lpc_inspect.py | Crop sel LPC + zoom untuk inspeksi visual |
| Aset Apollo/NASA | tools/gen_apollo_assets.py | Tileset kapal + 44 prop bergaya panel putih/pita oranye |
| Layout Ruangan | tools/gen_rooms.py | 8 layout ruangan Fase 04 + ship_layout.json + scene tipis |
| Data Fase 04 | tools/gen_phase04_data.py | interactables.json + loc id/en + asset_catalog |
| go_to_room(cell:Vector2i) | 03 | signal | game_starter -> SceneRouter.goto_scene("room_id", "spawn_id") |

### Pengecualian typing
| File | Alasan |
|------|--------|


| CharacterAppearance | src/logic/characters/character_appearance.gd | 06 | - |
| WardrobePanel | src/ui/panels/wardrobe_panel.gd | 06 | - |
