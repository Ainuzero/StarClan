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
time, player, vitals, cargo, flags, narrative, galaxy, nav, crew, relationships, housing, surfaces, colonies, markets, ships, fleets, factions, wars, quests, rng.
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
| GameClock | com/example/logic/survival/GameClock.kt | 05 | time |
| PlayerStats | src/logic/survival/player_stats.gd | 05/06 | player_stats |
| ShipVitals | src/logic/survival/ship_vitals.gd | 05/06 | vitals |
| PityProbe | src/logic/survival/pity_probe.gd | 05/06 | - |
| PityState / PityService | com/example/logic/survival/PitySystem.kt | 05 | pity |
| BadLuckTracker / EventFloor | com/example/logic/survival/PitySystem.kt | 05 | bad_luck |
| TimeController | com/example/logic/survival/TimeController.kt | 05 | - |
| HudStrip / RyuDetailPopup | com/example/ui/hud/HudStrip.kt & overlays/RyuDetailPopup.kt | 05 | - |
| ItemDef | src/logic/cargo/item_def.gd | 06 | - |
| ItemStack | src/logic/cargo/item_stack.gd | 06 | - |
| CargoGrid | src/logic/cargo/cargo_grid.gd | 06 | cargo |
| ItemEffects | src/logic/cargo/item_effects.gd | 06 | - |
| CargoRuntime | src/logic/cargo/cargo_runtime.gd | 06 | - |
| RecipeDef | src/logic/crafting/recipe_def.gd | 06 | - |
| CraftingService | src/logic/crafting/crafting_service.gd | 06 | - |
| FuzzyFinder | src/logic/crafting/fuzzy_finder.gd | 06 | - |
| CargoPityProbe | src/logic/survival/cargo_pity_probe.gd | 06 | - |
| PityProbeFactory | src/logic/survival/pity_probe_factory.gd | 06 | - |
| DayRunner | src/logic/survival/day_runner.gd | 06 | - |
| CargoPanel | src/ui/panels/cargo_panel.gd | 06 | - |
| CraftingPanel | src/ui/panels/crafting_panel.gd | 06 | - |
| ItemTooltip | src/ui/panels/item_tooltip.gd | 06 | - |
| BagHudButton | src/ui/hud/bag_hud_button.gd | 06 | - |
| ToastLayer | src/ui/overlays/toast_layer.gd | 07 | - |
| ChoicePanel | src/ui/panels/choice_panel.gd | 07 | - |
| DaySummaryPanel | src/ui/panels/day_summary_panel.gd | 07 | - |
| ShipStatusPanel | src/ui/panels/ship_status_panel.gd | 07 | - |
| UpgradePanel | src/ui/panels/upgrade_panel.gd | 07 | - |
| MaintenancePanel | src/ui/panels/maintenance_panel.gd | 07 | - |
| MealPanel | src/ui/panels/meal_panel.gd | 07 | - |
| JournalPanel | src/ui/panels/journal_panel.gd | 07 | - |
| LoreLog | src/logic/ship/lore_log.gd | 07 | lore_log |
| ShipUpgrades | src/logic/ship/ship_upgrades.gd | 07 | ship_upgrades |
| ShipUpgradeService | src/logic/ship/ship_upgrade_service.gd | 07 | - |
| MaintenanceService | src/logic/ship/maintenance_service.gd | 07 | - |
| InteractionRouter | src/world/interaction_router.gd | 07 | - |
| SleepHandler | src/world/handlers/sleep_handler.gd | 07 | - |
| HygieneHandler | src/world/handlers/hygiene_handler.gd | 07 | - |
| CookingHandler | src/world/handlers/cooking_handler.gd | 07 | - |
| MealHandler | src/world/handlers/meal_handler.gd | 07 | - |
| CargoConsoleHandler | src/world/handlers/cargo_console_handler.gd | 07 | - |
| ShipStatusHandler | src/world/handlers/ship_status_handler.gd | 07 | - |
| MaintenanceHandler | src/world/handlers/maintenance_handler.gd | 07 | - |
| UpgradeHandler | src/world/handlers/upgrade_handler.gd | 07 | - |
| ComfortHandler | src/world/handlers/comfort_handler.gd | 07 | - |
| EntertainmentHandler | src/world/handlers/entertainment_handler.gd | 07 | - |
| PlanetData | src/logic/galaxy/planet_data.gd | 08a | - |
| StarSystemData | src/logic/galaxy/star_system_data.gd | 08a | - |
| SectorData | src/logic/galaxy/sector_data.gd | 08a | - |
| GalaxyData | src/logic/galaxy/galaxy_data.gd | 08a | galaxy |
| NavState | src/logic/galaxy/nav_state.gd | 08a | nav |
| NameGenerator | src/logic/galaxy/name_generator.gd | 08a | - |
| GalaxyGraph | src/logic/galaxy/galaxy_graph.gd | 08a | - |
| GalaxyGenerator | src/logic/galaxy/galaxy_generator.gd | 08a | - |
| TravelService | src/logic/galaxy/travel_service.gd | 08a | - |
| TravelPityProbe | src/logic/galaxy/travel_pity_probe.gd | 08a | - |
| StarMapPanel | src/ui/panels/star_map_panel.gd | 08a | - |
| SystemPanel | src/ui/panels/system_panel.gd | 08a | - |
| RadarPanel | src/ui/panels/radar_panel.gd | 08a | - |
| NavigationHandler | src/world/handlers/navigation_handler.gd | 08a | - |
| RadarHandler | src/world/handlers/radar_handler.gd | 08a | - |
| EventFloor | src/logic/survival/event_floor.gd | 08b | - |
| BadLuckTracker | src/logic/survival/bad_luck_tracker.gd | 08b | - |
| EffectToken | src/logic/narrative/effect_token.gd | 08b | - |
| NarrativeHost | src/logic/narrative/narrative_host.gd | 08b | - |
| GameNarrativeHost | src/logic/narrative/game_narrative_host.gd | 08b | - |
| ConditionEvaluator | src/logic/narrative/condition_evaluator.gd | 08b | - |
| EffectRunner | src/logic/narrative/effect_runner.gd | 08b | - |
| EventDef | src/logic/narrative/event_def.gd | 08b | - |
| NarrativeSession | src/logic/narrative/narrative_session.gd | 08b | - |
| NarrativeEngine | src/logic/narrative/narrative_engine.gd | 08b | - |
| QuestDef | src/logic/narrative/quest_def.gd | 08b | - |
| QuestLog | src/logic/narrative/quest_log.gd | 08b | quests |
| EventSelector | src/logic/narrative/event_selector.gd | 08b | - |
| NarrativeState | src/logic/narrative/narrative_state.gd | 08b | narrative |
| NarrativeService | src/logic/narrative/narrative_service.gd | 08b | - |
| EventPanel | src/ui/panels/event_panel.gd | 08b | - |
| QuestPanel | src/ui/panels/quest_panel.gd | 08b | - |
| QuestBoardHandler | src/world/handlers/quest_board_handler.gd | 08b | - |
| WardrobeHandler | src/world/handlers/wardrobe_handler.gd | 07/wardrobe | - |

### Sinyal Fase 06 (EventBus)
- `cargo_changed(delta: Dictionary)`
- `item_used(item_id: StringName, result: Dictionary)`
- `item_crafted(recipe_id: StringName, qty: int)`

### Sinyal Fase 07 (EventBus)
- `sleep_completed(day: int)`
- `meal_eaten(item_id: StringName, companions: Array)`
- `maintenance_done(kind: StringName, amount: float)`
- `upgrade_applied(upgrade_id: StringName, level: int)`
- `lore_unlocked(fragment_id: StringName)`

### Sinyal Fase 08A (EventBus)
- `system_arrived(system_id: StringName, first_visit: bool)`
- `jump_completed(from_id: StringName, to_id: StringName)`
- `system_scanned(system_id: StringName)`

### Sinyal Fase 08B (EventBus)
- `event_started(event_id: StringName)`
- `event_finished(event_id: StringName, outcome: StringName)`
- `quest_updated(quest_id: StringName, state: StringName)`
- `toast_effects(lines: Array)`
