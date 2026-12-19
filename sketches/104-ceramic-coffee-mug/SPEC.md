# 104 — Ceramic Coffee Mug

- **Slug**: `104-ceramic-coffee-mug`
- **Collections**: Editorial, Culinary
- **Created**: 2026-12-19
- **Status**: Active

## Concept
A cozy cabin-morning still life printed like an indie risograph zine on warm newsprint stock. Framed in a three-quarter hero view, a handmade speckled wide-bellied stoneware mug with a chunky handle rests on a ceramic saucer and table edge, anchored by a warm diagonal window shadow stretching across the paper. Tall portrait framing gives generous vertical room above the rim so curling wisps of steam can unfurl upward through the sunlit morning beam.

## Visual Direction
- **Palette**: Earthy cabin-morning risograph ink palette — forest green (`#214E3D` / `#16362A` / `#3F6F5B`), burnt sienna (`#B9522B` / `#8A3416` / `#D47A53`), espresso (`#2C241E`), and warm cream highlights (`#F6F0E2`) on newsprint stock (`#EFE7D6`).
- **Background**: `Studio::Effects.risograph` with `stock: :newsprint` (`#EFE7D6`)
- **Canvas / Paper**: [270, 480] (`:reel`, 4× = 1080×1920)
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.45, grain: 0.65, ink_bleed: 0.30, stock: :newsprint, paper_aging: 0.26, boil: 3)` plus selective `Studio::Materials.halftone` shading on the tabletop, window sunbeams, cast shadow, and right shadow side of the dipped glaze.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio::Geometry.world_path`, `arc_points`, `tapered_ribbon`, `Studio::Materials.halftone`, `Studio::Effects.risograph`, `Studio.compose`, and `asobi` primitives (`rect`, `ellipse`, `circle`, `square`, `line`).
- **Arrangements**: Layered handmade still-life stack with deterministic stoneware speckles and orbiting dust motes.
- **Motion / Loop duration**: `LOOP_SECONDS = 8.0` seamless loop (240 frames at 30 fps) — six phase-offset curling steam wisps rising upward, subtle breathing coffee shimmer, slow diagonal window-light drift and shadow shift, and floating dust motes.
- **Interactivity / Audio**: None (pure ambient looping zine poster).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Newsprint wall wash & halftone tabletop slab with burnt-sienna lip and forest-green edge
  2. Drifting diagonal sunlit windowpanes & mullion line
  3. Halftone cast shadow & saucer contact shadow
  4. Ceramic saucer with burnt-sienna under-lip and green rim stripe
  5. Chunky curved stoneware handle with dipped green base
  6. Wide-bellied wheel-thrown mug body (cream upper band with speckles, dipped green lower glaze, halftone shadow crescent, raw burnt-sienna foot ring, wheel-throwing ribs, sunlit highlight slashes)
  7. Three-quarter ceramic rim, dark espresso surface, crema arc, and animated shimmer
  8. Six curling risograph steam wisps rising through the upper portrait space
  9. Drifting dust motes inside the sunbeam
  10. Thin zine registration border, corner ticks, and ink swatch marks
- **Architecture & determinism**: `::Random.new(1942)` for speckles and dust motes.
- **Frame budget**: `8.0 * 30 = 240` frames (`<= 900` frames).
- **Visual QA checkpoints**: framing/margins, palette contrast, loop seam, and `--at 2` keyframe export.

## Export Targets
- [x] Standalone HTML (`bin/export 104-ceramic-coffee-mug`)
- [x] Static SVG keyframe (`bin/export 104-ceramic-coffee-mug --at 2`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Initial build from `ideas/sketches/ceramic-coffee-mug.md` — `:reel` (`270×480`) earthy cabin-morning risograph zine poster in forest green, burnt sienna, and newsprint with halftone shading, speckled stoneware mug, chunky handle, saucer, diagonal window light/shadow, animated coffee shimmer, dust motes, and six phase-offset curling steam wisps on an `8.0s` seamless loop. Passed `bin/rubocop` (0 offenses) and `bin/export` (`--at 2` and primary).
- v2: Fixed `ellipse(w, h)` diameter sizing for the full-width traditional mug rim (`112×34`), wide espresso opening (`92×22`), saucer (`156×42`), and contact shadows; smoothed the stoneware body silhouette into a classic cylindrical mug (no spout overshoot); cleaned the handle attachment; kept the halftone cast shadow inside the poster frame; and removed the stray diagonal mullion line while keeping the exact forest-green / burnt-sienna / newsprint risograph palette.
- v3: Matched the mug base and raw-clay foot ring to the 3/4 elliptical perspective of the rim and saucer (`base_arc`, `foot_bot_arc`), tucked `foot_ring` cleanly behind the glazed base seam, curved the glaze dip line and wheel-throwing ribs around the cylinder, and added a tight curved ambient-occlusion shadow hugging the front of the foot ring inside the saucer well.
- v4: Polished the print margins (`long_shadow` pulled inside `x <= 108` so even riso misregistration stays inside the border), replaced the lower wall corner bends with smooth cubic Bézier side curves (`Studio::Geometry.cubic_point`), added top-crest highlight and lower-bend shadow to the C-handle, slightly boosted the left green glaze highlight slash, and clustered drifting dust motes along the diagonal sunlit window beam.
- v5: Replaced the opaque cream `handle_hole` patch with a true hollow thick C-shaped cubic Bézier handle (`outlined` ink/cream strokes + burnt-sienna warmth, sunlit crest highlight, and subtle recessed inner shadow), so the wall, wainscot, tabletop edge, burnt-sienna lip, and halftone tabletop dots show cleanly straight through the handle loop.
- v6: Refined the handle into a slightly-above 3/4 ear profile (flatter top shoulder near the rim with a fuller ceramic flare, steeper downward return to the tapering belly breaking the `TABLE_Y` horizon tangent) and added subtle curved glaze/shadow attachment fillets (`build_handle_attachments`) on the mug's right wall so the roots fuse cleanly in 3D.
