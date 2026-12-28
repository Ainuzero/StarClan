# Wardrobe Icon-First Redesign

## Visual direction
The Wardrobe interface now follows the supplied Wardrobe UI Kit and composition reference: dark navy/slate modular panels, teal active states, restrained gold accents, a live LPC character preview on the left, and a visual selection surface on the right.

The main Wardrobe screen intentionally has no persistent words or item-name labels. It uses:
- A wardrobe emblem and close icon in the header.
- Sprite-only segmented tabs for outfit presets and custom appearance.
- LPC-generated character thumbnails for outfit presets.
- LPC item thumbnails in a larger vertical card layout.
- Existing category icon pairs for normal and selected states.
- Color swatches without a text heading.
- Sprite-only reset, cancel, apply and zoom actions.

Tooltips retain descriptive names for discoverability without adding permanent text to the visual layout.

## Assets
- `assets/ui/wardrobe/wardrobe_ui_atlas.svg`: nine-slice panel/card/tab/button artwork and category icon pairs.
- `assets/ui/wardrobe/wardrobe_action_icons.svg`: modular 32×32 sprite atlas for wardrobe emblem, outfit tab, custom tab, reset, cancel, apply and palette accent glyph.

These are source SVG sprite assets and remain modular; the UI is assembled with Godot Controls and live LPC textures, not flattened into a screenshot.

## Interaction
- Outfit preset cards show only the generated character sprite; the selected card uses the teal selected frame.
- Custom category navigation uses icon pairs; category names remain available as tooltips.
- Item cards show the LPC item texture without text; the selected item uses the selected card frame and item name remains in its tooltip.
- Zoom, reset, cancel, apply and close use icons with tooltips.
- Existing working-copy, preview, reset, cancel and apply flow remains in place.

## Layout and performance
- Landscape remains preview-left / picker-right.
- Portrait remains preview-above / picker-below.
- Item grid remains responsive: two columns in portrait, three at the default compact landscape viewport, four only on wider logical viewports.
- Item and preset sprites use nearest-neighbor filtering.
- Existing LPC texture and preset thumbnail caches are retained.
- Preset thumbnail generation remains deferred.

## Known verification boundary
CI can validate GDScript parsing, LPC staging, smoke tests and Android export. It cannot prove the exact visual balance, touch feel or icon legibility on a physical Infinix GT 30 Pro. Manual device review is still required.
