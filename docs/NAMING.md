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
| RoomLayout | src/logic/ship/room_layout.gd | 03 | - (data ruangan) |
| RoomGrid | src/logic/ship/room_grid.gd | 03 | - (navigasi ruangan) |
| PlayerData | src/logic/core/player_data.gd | 03 | player |
| CameraRig | src/logic/core/camera_rig.gd | 03 | - (helper statis) |
| TouchGestureClassifier | src/logic/core/touch_gesture.gd | 03 | - (klasifikasi gestur) |
| RoomBase | src/world/room_base.gd | 03 | - (presentasi) |
| RoomBuilder | src/world/room_builder.gd | 03 | - (presentasi) |
| ShipWorld | src/world/ship_world.gd | 03 | - (presentasi) |
| DoorNode | src/world/door_node.gd | 03 | - (presentasi) |
| Ryu | src/actors/ryu.gd | 03 | - (presentasi) |
| Interactable | src/actors/interactable.gd | 03 | - (presentasi) |
| VirtualJoystickControl | src/ui/touch/virtual_joystick_control.gd | 03 | - (UI); nama diubah dari VirtualJoystick karena bentrok dengan class bawaan Godot 4.8 |
| TouchControls | src/ui/touch/touch_controls.gd | 03 | - (UI) |
| ActionButton | src/ui/touch/action_button.gd | 03 | - (UI) |
| FadeLayer | src/ui/overlays/fade_layer.gd | 03 | - (UI) |
| PauseOverlay | src/ui/overlays/pause_overlay.gd | 03 | - (UI) |

### Pengecualian typing
| File | Alasan |
|------|--------|
