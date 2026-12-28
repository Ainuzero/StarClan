# Wardrobe UI Redesign — Implementation Notes

Date: 27 December 2026  
Branch: feat/mobile-wardrobe-outfit-presets  
Target: Godot 4.8, Android, logical viewport 480×270 (landscape-first)

## Reference material

The redesign uses the three visual images supplied in this conversation as design references:

- The first image defines the target composition: framed navy/slate Wardrobe, live character preview on the left, outfit/custom selection on the right, and a compact footer.
- The second UI kit sheet defines modular nine-slice panels, tabs, action buttons and close/zoom states.
- The third UI kit sheet defines item/preset cards, normal/selected category icons, status badges and decorative accents.

The uploaded PDF “Masih tetap gini, coba bantu aku design ulang wardrobe” is the issue log and implementation guide. Its first page documents the legacy problems; pages 2–6 describe the desired interaction, responsive layout, assets, performance and integration checklist.

The supplied UI sheets use a dark presentation background and are reference sheets, not transparent production textures. Therefore, the implementation includes a clean vector recreation of their visual language in assets/ui/wardrobe/wardrobe_ui_atlas.svg. The SVG is an atlas of individual reusable elements, not a flattened screenshot of the whole menu.

## Root causes observed in the previous implementation

1. Item cards used a horizontal row with a 42 px thumbnail plus a text label, while the logical landscape viewport divided the picker into three or four columns. The remaining label width could become too narrow; word wrapping could split names into almost vertical letters.
2. The preview panel stacked labels directly with the character sprite, and the general status text occupied the content/footer boundary. This made the preview feel crowded and competed with the character.
3. Tabs and category controls consumed too much vertical space for the compact 480×270 logical viewport.
4. The footer exposed only Cancel and Apply, with no in-place reset to the opening snapshot.
5. Preset thumbnails were generated synchronously while the UI was being created, which could cause a visible opening hitch on mobile.

## Changes made in this revision

- Rebuilt the visual system around a vector UI atlas. Panels, cards, tabs, buttons, close/zoom controls and category icons are separate atlas regions.
- Applied atlas-backed StyleBoxTexture styles with nine-slice margins to panel/card/button components. The whole Wardrobe screen is still assembled from Godot Controls and live LPC textures.
- Compressed the header, tabs and footer. Status feedback now stays in the footer instead of appearing below the character sprite.
- Set the landscape split to 32% preview / 68% picker. Portrait fallback keeps a shorter preview panel above the picker.
- Rebuilt item cards vertically: LPC thumbnail above a single-line label. Wrapping is disabled; long names are ellipsized and remain available as a tooltip. This directly addresses the letter-by-letter wrapping shown in the PDF.
- Kept three item columns at the default 480 logical landscape width, two in portrait and four only on wider logical viewports.
- Category controls use vector icon regions in normal/selected states and remain horizontally scrollable. The category list itself still comes from CharacterAppearance.get_layer_categories().
- Added Reset (restore the opening snapshot without closing) and Reset Color. Cancel/X restore the opening appearance; Apply commits the working appearance.
- Preset thumbnail generation is deferred and spread across frames. Existing static thumbnail and item texture caches remain in place.
- The preset matching and LPC preview continue to use the existing CharacterAppearance data/composition API.

## Important implementation boundaries

- LPC categories and item records are produced by tools/stage_lpc_runtime.py during the Android CI workflow, not committed as a static catalogue. Do not hard-code item IDs into the UI.
- The staging script currently includes body, head, eyes, hair, torso, torso_armor, legs, leg_armor, feet, hands, gloves, cape, headwear, accessories, neckwear, weapon, and shield (bounded by the staging profile). Wardrobe reads the generated catalogue at runtime.
- The existing color implementation supports four global channels: hair, skin, suit and armor. This does not imply that every LPC item has independent recoloring support.
- Character preview continues to use the existing 64×64 LPC frame and nearest-neighbor filtering.
- The SVG atlas is the UI skin; actual character/item thumbnails remain generated or loaded from LPC runtime data.

## Verification and known limitations

- GitHub Actions verify and android-debug jobs are required checks for GDScript parsing/tests, LPC staging/smoke test and Android Debug export.
- A successful CI build does not confirm visual correctness on a physical phone. The APK still needs a manual Android check for landscape and portrait layout, touch targets, long item names, scrolling, Cancel/Reset/Apply and frame pacing.
- If a sprite/icon crop or nine-slice margin needs tuning, update the SVG atlas and ATLAS_REGIONS in wardrobe_panel.gd together. Keep UI parts modular; do not flatten the whole menu.
