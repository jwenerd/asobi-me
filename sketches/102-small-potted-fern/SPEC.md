# 102 — Small Potted Fern

- **Slug**: `102-small-potted-fern`
- **Collections**: Editorial, Botanical
- **Created**: 2026-12-19
- **Status**: Active

## Concept
A quiet cabin-morning botanical still life printed like an indie risograph zine on warm newsprint stock, designed as a companion piece to `104-ceramic-coffee-mug`. Set in a three-quarter hero view on a halftone tabletop, a matching dipped stoneware planter (speckled cream upper band, wavy forest-green lower glaze, and raw burnt-sienna foot seated on a shallow drip saucer) cradles airy Boston-style fern fronds that arch gracefully upward into the sunlit portrait frame, swaying in a soft morning breeze.

## Visual Direction
- **Palette**: Same earthy cabin-morning risograph ink palette as `104-ceramic-coffee-mug` — forest green (`#214E3D` / `#16362A` / `#3F6F5B`), burnt sienna (`#B9522B` / `#8A3416` / `#D47A53`), espresso soil (`#2C241E`), and warm cream highlights (`#F6F0E2`) on newsprint stock (`#EFE7D6`).
- **Background**: `Studio::Effects.risograph` with `stock: :newsprint` (`#EFE7D6`)
- **Canvas / Paper**: `[270, 480]` (`:reel`, 4× = `1080×1920`)
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.45, grain: 0.65, ink_bleed: 0.30, stock: :newsprint, paper_aging: 0.26, boil: 3)` plus selective `Studio::Materials.halftone` shading on the tabletop, diagonal window beams, cast shadow, and right shadow side of the dipped glaze.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio::Geometry.world_path`, `cubic_point`, `cubic_tangent`, `arc_points`, `ellipse_points`, `tapered_ribbon`, `Studio::Materials.halftone`, `Studio::Effects.risograph`, `Studio.compose`, and `asobi` primitives (`rect`, `ellipse`, `circle`, `square`, `line`).
- **Layers / Systems**:
  - Background wall wash, faint wainscot line, halftone tabletop slab (`TABLE_Y = 82.0`), and burnt-sienna tabletop lip.
  - Drifting diagonal sunlit windowpanes and soft halftone cast shadow (strictly inside `x <= 108` so riso misregistration never bleeds past the border).
  - Shallow ceramic drip saucer (`ellipse` using diameters) with curved ambient-occlusion shadow cradling the matching raw burnt-sienna foot ring.
  - Matching dipped stoneware planter with smooth cubic Bézier lower belly curves, speckled cream upper band, wavy burnt-sienna glaze-break line, dipped forest-green lower glaze, halftone shadow band, wheel-throwing ribs, and dark espresso potting soil opening (`ellipse` diameters matching the pot rim).
  - 6–7 airy Boston-style arching fern fronds fanning outward and upward (`y` from `+18` up to `-185`): back fronds in softer forest green / muted burnt sienna for riso depth, hero front fronds in rich forest green with paired tapered pinnae leaflets along smooth cubic Bézier rachis stems.
  - Subtle sunlit dust motes clustered in the diagonal morning beam and thin zine registration border with ink swatches.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at 30 fps) — asynchronous periodic breeze sway on each frond (slight phase lag from base to tip), gentle cast-shadow breathing on the tabletop, soft diagonal window-light drift, and floating dust motes.
- **Interactivity / Audio**: None (pure ambient looping zine poster).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Newsprint wall wash, faint wainscot line & halftone tabletop slab (`TABLE_Y = 82.0`) with burnt-sienna lip and forest-green edge
  2. Drifting diagonal sunlit windowpanes (soft halftone, no sharp mullion line)
  3. Halftone cast shadow (kept inside `x <= 108`) & saucer contact shadow
  4. Ceramic drip saucer with burnt-sienna under-lip, green rim stripe, inner well, and curved foot AO arc
  5. Back fern fronds (softer muted green / burnt-sienna overprint depth) emerging from the soil opening
  6. Matching dipped stoneware planter (`foot_ring` tucked behind curved 3/4 `base_arc`, cubic Bézier lower belly, speckled cream top, dipped green lower band, halftone shadow crescent, wheel-throwing ribs, sunlit highlight slashes)
  7. Three-quarter planter rim (`ellipse` diameters) & dark espresso potting soil with subtle pebble/speckle texture
  8. Foreground hero Boston-style arching fern fronds with paired leaflets swaying smoothly in the morning breeze
  9. Drifting dust motes clustered along the diagonal sunbeam
  10. Thin zine registration border, corner ticks, and bottom-left ink swatch marks
- **Architecture & determinism**: `::Random.new(1943)` for speckles, soil pebbles, and dust motes; `.reduce(:+)` / `Studio.compose` for art combining; `ellipse(w, h)` always called with diameters (never radii).
- **Frame budget**: `8.0 * 30 = 240` frames (`<= 900` frames).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 102-small-potted-fern --at 2 --force` and primary `bin/export 102-small-potted-fern --force`
  - Framing & safe zones: fronds stay cleanly inside the `248×458` poster border; balanced vertical silhouette matching `104-ceramic-coffee-mug`
  - Contrast & effects: crisp ink legibility across the overlapping fronds and speckled cream pot; halftone shadow strictly inside the right border
  - Loop seam: periodic `Studio::Ease::TAU * t` phase wraps cleanly between `t = 1` and `t = 0`

## Export Targets
- [x] Standalone HTML (`bin/export 102-small-potted-fern`)
- [x] Static SVG keyframe (`bin/export 102-small-potted-fern --at 2`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as a companion piece to `sketches/104-ceramic-coffee-mug/`.
- v1: Built companion `:reel` (`270×480`) risograph zine poster in the exact forest-green / burnt-sienna / espresso / cream palette on `:newsprint` stock with matching dipped stoneware planter, curved 3/4 foot ring seated in a drip saucer, potting soil pebbles, 7 arching Boston-style fern fronds (3 muted back + 4 crisp front) with paired tapered leaflets swaying on an `8.0s` seamless morning-breeze loop, halftone tabletop/cast shadow, dappled fern shadow accents, and clustered sunlit dust motes.
