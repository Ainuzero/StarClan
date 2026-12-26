# Phase 03 Plan — Interior World (Ryu)

**Room A: Kokpit (20x12)**  
- Main window on north wall, 3 consoles (navigasi, radar, status_kapal), pilot seat, back door (`d_kokpit_tengah`), 3 cyan lamps.  
- Interactables: `konsol_nav`, `konsol_radar`, `konsol_status`, `kursi_pilot`, `pandang_luar`.  
- Layout: floor_a/b/wall_top/wall_front/...; walls auto-generated; props: sofa, meja rendah, papan misi, konsol hiburan, tanaman, lampu lantai.  
- Slot kru: sofa (santai, cap 3), meja (santai, cap 2), papan_misi (kerja, cap 1).

**Room B: Ruang Tengah (24x14)** – hub  
- Doors: `d_kokpit_tengah` (north), `d_meeting` (east), `d_pentri` (south), `d_kamar_ryu` (west), `d_kamar_kru` (west only if target has layout).  
- Furniture: sofa (relax cap3), meja (relax cap2), papan_misi (work cap1), konsol hiburan.  
- Slots: sofa (relax cap3), meja (relax cap2), papan_misi (cap1).  
- Interactables: sofa(duduk), papan_misi(papan_misi), konsol_hiburan(hiburan).

**Pathfinding**  
- AStarGrid2D, diagonal forbidden, empty cells → walkable path.  
- `RoomLayout.validate()` checks consistent row size, every door present in ship_doors, side-by-side consistency.  
- PauseOverlay shows Android Back / Menu Overlay when game paused.

**ShipWorld & Ryu**  
- ShipWorld class handles enter_room(cell, spawn_id): fade out old room → load new room via ResourceLoader → RoomBuilder.build → place Ryu at spawn → CameraRig.compute → fade in.  
- DoorNode animates door open/closed when crossing.  
- Camera2D child on Ryu: zoom 1, no smoothing, margin 8px.  
- TouchGestureClassifier feeds tap/drag/long_press events; deadzone 0.2, tap_ms 250, tap_px 8, long_ms 500.  
- VirtualJoystick (left-bottom radius 28) supports multitouch; ActionButton right-bottom 40×40; menu button 28×28.  
- FadeLayer & PauseOverlay overlay.

**Data files**  
- `data/rooms/<id>.json`: {size:[w,h], tileset:"tileset.ship", floor:[rows], walls:[rows], props:[...], doors:[...], spawns:[{name:..., [x,y]}, slots:[{id,...}], lights:[...], ambient:"hex"}  
- `data/ship_layout.json`, `ship_doors.json`, `rooms/{kokpit,ruang_tengah}.json`, `interactables.json`, `balance.json (+ player.*, camera.*, touch.*)`, `asset_catalog.json`, `manifest.json`.  

**Classes/Signals**  
- New classes: `RoomLayout`, `RoomGrid`, `PlayerData`, `CameraRig`, `TouchGestureClassifier`, `ShipWorld`, `DoorNode`, `Ryu`, `Interactable`, `FadeLayer`, `PauseOverlay`.  
- Signals added: `go_to_room(cell:Vector2i)`, `moved_to_cell(cell:Vector2i)`, `current_interactable() -> Interactable`.  

**Verification**  
- Test GDScript: test_room_layout.gd, test_room_grid.gd, test_player_data.gd, test_camera_rig.gd, test_touch_gesture.gd, test_ship_world.gd.  
- Validate data rooms against legenda.  
- CI APK generation; manual visual check of kokpit & ruang tengah.

---

## Tasks
- [ ] Implement RoomBase/RoomGrid logic (Part A).
- [ ] Build RoomBuilder/RoomLayout (Part B).
- [ ] Create ShipWorld + DoorNode (Part C/D).
- [ ] Add Ryu character body/head/hair/face/torso/weapon frames.
- [ ] Integrate main_menu.tscn → ShipWorld.enter_room("kokpit","default").
- [ ] Save generated characters to slot_XX.json.
- [ ] Visual QA of interior rooms.
