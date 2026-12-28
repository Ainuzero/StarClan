# StarClan (Android)

Native Android rewrite of **StarClan** (originally built in Godot 4.8-stable) using **Kotlin** and **Jetpack Compose**.

## What Was Ported

- **Boot & Main Menu**: Deep-space animated starfield, **New Game**, **Continue** (when a save exists), **Visual Test**, **Language toggle (`id` / `en`)**, and an interactive **multi-touch test area**.
- **Ship Interior (`Saber S-STR01`)**: Full 10-room continuous ship map loaded from `app/src/main/assets/data/ship_world.json` with nearest-neighbor pixel-art rendering (`floor_map.png`, hull rims, `prow.png`, `dish.png`, animated `thruster.png`, 3/4 wall faces, directional `apollo/*.png` props, Y-sorted rendering, dynamic radial lights, and HD-2D post-FX vignette/grading).
- **Player & Controls**: Animated 4-direction **Ryu** sprite (`ryu_sheet.png`), virtual joystick with `0.2` deadzone, tap-to-walk **A* pathfinding** (4-directional), two-finger pinch zoom with camera deadzone and world clamping, and contextual interaction prompts for all 38+ ship interactables.
- **Overlays**:
  - **Pause Overlay**: Resume, Save Game, Quality Tier (`rendah` / `sedang` / `tinggi`), Language toggle, and Main Menu.
  - **Ship Map Panel**: Schematic 10-room map highlighting the current room with one-tap fast travel.
  - **Wardrobe Character Studio**: Triggered from `lemari_ryu` / `lemari_kru`, featuring live HSV-ramp palette recoloring on the real `ryu_sheet.png`, rotation/zoom preview, 6 outfit presets, Hair/Skin/Suit/Armor color swatches, and local persistence.
- **Visual Test Scene**: Tileset showcase, prop showcase, `light_cone.png` FX, patrolling Ryu, live FPS counter, quality tier cycling, and Post-FX toggle.
- **Core Logic & Persistence**: `SeededRng`, `FlagStore`, `PlayerData`, `QualityProfile`, `ShipLayout`, `RoomGrid`, `PropFacing`, `TouchGestureClassifier`, `PinchZoom`, and local JSON saves in `filesDir/saves/slot_01.json`.

## Build

```bash
./gradlew assembleDebug
```
