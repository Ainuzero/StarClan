#!/usr/bin/env bash
set -euo pipefail

# Mengambil aset visual & skrip kurasi penting dari branch wardrobe
# ke branch aktif (neo-star-clan) tanpa menarik folder mentah / bloat.

SRC_REF="origin/feat/mobile-wardrobe-outfit-presets"

echo "[neo-star-clan] Memastikan ref $SRC_REF tersedia..."
git fetch origin feat/mobile-wardrobe-outfit-presets

PATHS=(
  "assets/art/ships/apollo"
  "assets/art/characters/ryu/ryu_sheet.png"
  "assets/art/characters/ryu/ryu_sheet_n.png"
  "assets/art/characters/crew_generic/crew_generic_sheet.png"
  "assets/art/portraits/ryu_netral.png"
  "assets/art/tiles/ship/tileset_ship.png"
  "assets/art/fx/dust.png"
  "assets/art/fx/light_cone.png"
  "assets/art/fx/shadow_blob.png"
  "assets/ui/wardrobe/wardrobe_action_icons.svg"
  "assets/ui/wardrobe/wardrobe_ui_atlas.svg"
  "src/fx/hd2d_post.gd"
  "src/fx/shaders/hd2d_post.gdshader"
  "src/logic/characters/character_appearance.gd"
  "src/logic/core/camera_rig.gd"
  "src/logic/core/pinch_zoom.gd"
  "src/logic/core/touch_gesture.gd"
  "src/ui/hud_style.gd"
  "src/ui/overlays/fade_layer.gd"
  "src/ui/overlays/pause_overlay.gd"
  "src/ui/touch/action_button.gd"
  "src/ui/touch/touch_controls.gd"
  "src/ui/touch/touch_joystick.gd"
  "src/world/door_node.gd"
  "src/world/tileset_factory.gd"
  "tools/build_character_lpc.py"
  "tools/build_lpc_layer_catalog.py"
  "tools/stage_lpc_runtime.py"
)

echo "[neo-star-clan] Menyalin ${#PATHS[@]} path aset/modul kurasi..."
for p in "${PATHS[@]}"; do
  if git cat-file -e "${SRC_REF}:${p}" 2>/dev/null; then
    git checkout "${SRC_REF}" -- "${p}"
    echo "  + ${p}"
  else
    echo "  ! Dilewati (tidak ditemukan di ${SRC_REF}): ${p}"
  fi
done

echo "[neo-star-clan] Selesai. Cek perubahan dengan: git status"
