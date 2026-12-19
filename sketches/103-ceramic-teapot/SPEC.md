# 103 — Ceramic Teapot

- **Slug**: `103-ceramic-teapot`
- **Collections**: Editorial, Culinary
- **Created**: 2026-12-19
- **Status**: Active

## Concept
The third piece in the cabin-morning risograph zine triptych alongside `104-ceramic-coffee-mug` and `102-small-potted-fern`. Framed in a three-quarter hero view on warm newsprint stock, a classic rounded ceramic teapot — speckled cream upper dome, wavy burnt-sienna glaze break, forest-green lower belly, domed lid with a round knob, curved S-spout on the left, and hollow 3/4 ear handle on the right — rests directly on a halftone tabletop with delicate ribbons of steam curling upward from the spout tip into the sunlit portrait space.

## Visual Direction
- **Palette**: Exact earthy cabin-morning risograph ink palette matching the series — forest green (`#214E3D` / `#16362A` / `#3F6F5B`), burnt sienna (`#B9522B` / `#8A3416` / `#D47A53`), espresso (`#2C241E`), and warm cream highlights (`#F6F0E2`) on newsprint stock (`#EFE7D6`).
- **Background**: `Studio::Effects.risograph` with `stock: :newsprint` (`#EFE7D6`)
- **Canvas / Paper**: `[270, 480]` (`:reel`, 4× = `1080×1920`)
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.45, grain: 0.65, ink_bleed: 0.30, stock: :newsprint, paper_aging: 0.26, boil: 3)` plus selective `Studio::Materials.halftone` shading on the tabletop, diagonal window beams, cast shadow, and right shadow side of the dipped glaze.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio::Geometry.world_path`, `cubic_point`, `arc_points`, `tapered_ribbon`, `Studio::Materials.halftone`, `Studio::Effects.risograph`, `Studio.compose`, and `asobi` primitives (`rect`, `ellipse`, `circle`, `square`, `line`).
- **Layers / Systems**:
  - Newsprint wall wash, faint wainscot line, halftone tabletop slab (`TABLE_Y = 82.0`), burnt-sienna lip, and forest-green edge.
  - Drifting diagonal sunlit windowpanes and soft halftone cast shadow strictly inside `x <= 108`.
  - Classic rounded **ceramic teapot** resting directly on the halftone tabletop (no saucer, giving grounded variety next to the mug and fern):
    - Raw burnt-sienna curved 3/4 foot ring with tight curved contact shadow hugging the front underside.
    - Plump rounded belly (`cubic_point` curves from mouth shoulder out wide and down into the curved `base_arc`) with speckled cream upper dome, wavy burnt-sienna glaze break, forest-green lower glaze, halftone shadow crescent, wheel-throwing ribs, and left sunlit highlight slashes.
    - **Classic curved S-spout** on the left side with a flared open oval spout tip angled upward, crisp burnt-sienna rim bevel, dark espresso inner opening, and subtle root attachment fillet.
    - **True hollow 3/4 ear handle** on the right side (flatter top flare, steeper lower return, sunlit crest highlight, burnt-sienna underside warmth, recessed inner shadow, wall attachment fillets) letting wall/horizon/halftone tabletop show straight through.
    - **Domed ceramic lid** nestled cleanly in the circular neck gallery with a subtle recessed shadow seam and round burnt-sienna/cream knob on top.
  - **Curling steam ribbons**: 4–5 slender phase-offset risograph steam wisps rising gracefully from the left spout tip (plus 1 tiny delicate wisp near the lid seam) up into the tall portrait frame, alongside clustered sunlit dust motes in the diagonal beam.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at 30 fps).
- **Interactivity / Audio**: None (pure ambient looping zine poster).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Newsprint wall wash, faint wainscot line & halftone tabletop slab (`TABLE_Y = 82.0`) with burnt-sienna lip and forest-green edge
  2. Drifting diagonal sunlit windowpanes (soft halftone, no sharp mullion line)
  3. Halftone cast shadow (kept inside `x <= 108`) & tight curved foot contact shadow directly on the tabletop
  4. Hollow 3/4 ear handle on the right (wall, horizon, and halftone tabletop show cleanly through)
  5. Classic curved S-spout on the left (base fused with ceramic glaze fillet, beveled oval spout opening)
  6. Rounded dipped stoneware teapot body (`foot_ring` tucked behind curved 3/4 `base_arc`, speckled cream upper dome, wavy burnt-sienna glaze break, dipped forest-green lower belly, halftone shadow crescent, wheel-throwing ribs, sunlit highlight slashes)
  7. Right handle attachment fillets & left spout base shadow seam
  8. Neck rim gallery, domed ceramic lid with shadow groove, and round lid knob
  9. Graceful curling steam wisps rising from the spout tip (+ subtle lid wisp)
  10. Drifting dust motes clustered along the diagonal sunbeam & zine registration border with ink swatches
- **Architecture & determinism**: `::Random.new(1944)` for speckles and dust motes; `ellipse(w, h)` always called with diameters (never radii).
- **Frame budget**: `8.0 * 30 = 240` frames (`<= 900` frames).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 103-ceramic-teapot --at 2 --force` and primary `bin/export 103-ceramic-teapot --force`
  - Framing & safe zones: spout tip, handle, and rising steam stay cleanly inside `248×458` poster border
  - Perspective checks: curved 3/4 foot ring seated directly on the tabletop, hollow handle loop shows background clearly, S-spout opening reads naturally in 3/4 view
  - Loop seam: periodic `Studio::Ease::TAU * t` phase wraps cleanly between `t = 1` and `t = 0`

## Export Targets
- [x] Standalone HTML (`bin/export 103-ceramic-teapot`)
- [x] Static SVG keyframe (`bin/export 103-ceramic-teapot --at 2`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `grill-me` as the third piece in the cabin-morning risograph zine triptych alongside `104-ceramic-coffee-mug` and `102-small-potted-fern`.
- v1: Built `:reel` (`270×480`) risograph zine poster matching the cabin-morning triptych — plump rounded dipped stoneware teapot resting directly on the halftone tabletop (curved 3/4 raw-clay foot ring + contact shadow), curved left S-spout with oval beveled opening, true hollow 3/4 ear handle with wall attachment fillets, domed ceramic lid with round burnt-sienna knob, four curling steam ribbons rising from the spout tip (+ subtle lid wisp), and clustered sunlit dust motes on an `8.0s` seamless loop. Passed `bin/rubocop` (0 offenses) and `bin/export` (`--at 2` and primary).
- v2: Anchored the spout steam ribbons directly at the oval opening with an angled leftward puff (`spout_kick:`), seated the delicate lid wisp cleanly at the right lid rim groove, aligned the spout's burnt-sienna glaze dip at `y = 77` with the belly dip line, deepened the lid groove shadow (`lid_ao`), and softened/clustered dust motes gracefully around the rising steam beam.
- v3: Removed occluded back arcs from `neck_rim`, `lid_groove`, and `knob_collar` (drawing visible front-facing arcs only) and split the dome outline behind the knob so `Studio::Effects.risograph` multiply blending never X-rays hidden lines through the cream lid or knob.
- v4: Dropped the faint right-side lid steam wisp so the tall spout steam owns the negative space cleanly, and added a subtle warm burnt-sienna rim accent on the oval spout opening to tie it visually to the lid knob and glaze break line.
