# 105 — Chauvet Torchlight Frieze

- **Slug**: `105-chauvet-torchlight-frieze`
- **Collections**: Tactile
- **Created**: 2026-12-19
- **Status**: Active

## Concept
A moody Paleolithic cave-wall frieze inspired by Chauvet Cave's charcoal drawings, painted across pale weathered calcite rock that fades into deep cavern shadow. Beneath a warm, flickering hearth torch, a charging woolly bison, two galloping wild horses, and a leaping antlered stag animate through rough 10 fps stepped charcoal gallop cycles with overlapping ghost limbs, while a once-per-loop firelight surge expands across the stone to lift glowing embers and briefly reveal recessed outer silhouettes and a faint red-ochre hand stencil.

## Visual Direction
- **Palette**: Chauvet charcoal & weathered calcite monochrome with firelight warmth:
  - Deep cavern shadow / ground: `#0D0A08` (warm smoky edges `#1C130C`)
  - Illuminated warm weathered limestone: `#C6B292` (highlight `#D2C0A2`, midtone `#A68F71`, crevice `#6B5642`)
  - Primary manganese charcoal pigment: `#1A1715` (smudged mid-charcoal `#3A322C`, faint ghost echo `#5C5046`)
  - Subtle burnt umber / mineral shading: `#5E3826`
  - Sacred red-ochre accent (dot clusters & marginal hand stencil): `#A84125`
  - Torchlight glow & rising embers: core `#FFD07A`, flame wash `#E88A38`, deep ember `#C44D1E`
- **Background**: Deep cavern darkness (`#0D0A08`) behind a full-bleed weathered calcite limestone wall slab
- **Canvas / Paper**: `[480, 270]` (16:9 widescreen panoramic cave-wall frieze; keep hero animal silhouettes comfortably inside `x: -205..205`, `y: -102..98` so cavern shadow framing breathes around the herd)
- **Texture / Effects**: `Studio::Materials.texture(:plaster_matte, color: "#C6B292", blend: :multiply, tile_size: 540.0, angle: -7.0, intensity: 0.78)` for a seamless, non-repeating warm limestone cave wall, layered with procedural rock fissures, mineral shading, asymmetric craggy rock-shadow pockets & upward raking ledge shadows, `glowing` convective ember streaks, and `grain: true` for tactile stone grit.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch(preset: :widescreen, on: "#0D0A08", grain: true, seed: 32_000)` (`480×270`), `Studio.compose`, `Studio::Materials.texture`, `Studio::Geometry` (`world_path`, `tapered_ribbon`, `tapered_capsule`, `arc_points`, `ellipse_points`, `rotate_point`, `cubic_point`), `Studio::Ease` (`TAU`, `clamp`, `lerp`, `window`, `frame_index`, `stepped_state`), `Studio::Color` (`lerp`, `tint`, `shade`), and `asobi` primitives (`rect`, `circle`, `ellipse`, `path`, `line`, `blurred`, `glowing`, `opacity`, `blended`). Organize reusable anatomy builders as clean helpers/value classes (`CaveHorse`, `CaveBison`, `CaveStag`, `HandStencil`) rendering rough multi-pass charcoal silhouettes, rubbed belly/shoulder smudges, and overlapping ghost limbs.
- **Layers / Systems**:
  - **Cavern Rock Backdrop**: Textured calcite stone wall (`:clay_raw_sculpt`), irregular limestone ridge shadows, hairline mineral cracks, and faint ochre tally dot clusters.
  - **Recessed Shadow Echoes**: Faint, low-opacity outer charcoal contours (distant horse heads, trailing horns, and a subtle negative-stencil red-ochre handprint tucked in the lower-left shadow margin) that emerge only when the torchlight flares wide.
  - **Hero Stampeding Frieze**: Composed across the lit wall moving right-to-left (or left-to-right consistently — lock all hero animals charging left-to-right so the eye reads naturally from the pair of wild Chauvet horses on the left, into the massive central-right charging woolly bison, up toward the leaping antlered stag on the upper-right, with trailing overlapping limbs echoing Chauvet's proto-cinematic multi-leg drawings).
  - **Torchlight & Ember Atmosphere**: Multi-harmonic flickering firelight pools anchored near bottom-center/left (`[ -30, 118 ]` with organic sway), dynamic radial darkness vignette around the outer cave frame, and 18–24 deterministic glowing ember sparks drifting upward on staggered seamless wrap paths.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at 30 fps; `<= 900` frame cap):
  - **Stepped 10 fps animal gallop (`hold_frames: 3` -> `80` discrete steps/loop)**:
    - Two wild Chauvet horses (mid-left, staggered in depth & phase by 3 poses): 8-pose gallop cycle (`10` exact strides per 8s loop), tossing manes, articulated front/hind leg phases, and trailing faint ghost legs from `pose - 1`.
    - Charging woolly bison (hero center-right): 10-pose heavy thundering stride (`8` exact strides per 8s loop), lowering horned head, humped shoulder heave, shaggy beard/belly charcoal strokes, and ghost horn/hoof echoes.
    - Leaping antlered stag (upper-right): 8-pose bounding leap (`10` exact bounds per 8s loop) with arching neck, branching charcoal antlers, and stretched hind legs.
    - Subtle 4-state hand-drawn charcoal contour boil (`80 % 4 == 0`, 10 fps) nudging secondary outline strokes by `±0.6–1.1 px` for tactile hand-drawn life.
  - **Continuous 30 fps torchlight flicker & hero beat**:
    - Organic flame flicker from integer-harmonic sine waves (`n = 1, 3, 5, 7, 11, 13` × `TAU * t`) shifting torch radius, warmth, and shadow edge smoothly across `t ∈ [0, 1)`.
    - **Signature once-per-loop hero beat** (`Studio::Ease.window(sec, start_s: 3.4, in_s: 0.55, hold_s: 0.75, out_s: 1.25)`, peaking at `sec = 4.2s` / `t = 0.525`): the torch surges brightly upward, expanding the warm amber pool across the calcite wall, briefly revealing the outer shadow echoes and marginal red-ochre handprint, and lifting an accelerated swirl of bright glowing embers across the frieze.
- **Interactivity / Audio**: None (pure self-contained auto-playing loop).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Deep cavern ground (`#0D0A08`) and full-canvas weathered calcite limestone slab (`Studio::Materials.texture(:clay_raw_sculpt, ...)`, `boil_fps: 0`)
  2. Limestone contour ridges, geological fissures, and subtle mineral shading washes (`blurred`)
  3. Faint outer charcoal animal echoes, Paleolithic red-ochre dot clusters, and marginal negative-stencil handprint (visibility modulated by torch-flare envelope)
  4. Warm hearthlight base wash (ambient amber/ochre illumination pools on the stone face, driven by flicker + hero flare)
  5. Hero stampeding frieze (back-to-front: rear wild horse -> foreground wild horse -> leaping antlered stag -> hero charging woolly bison), each built with soft smudged charcoal/umber under-fill, crisp overlapping multi-pass charcoal contour strokes, stepped 10 fps running limbs, and previous-pose ghost limb echoes
  6. Deep cavern shadow vignette frame (layered translucent dark cave-edge rings that breathe inversely with the torch flicker and widen open during the `4.2s` flare beat)
  7. Rising glowing ember sparks (`glowing`, seamless periodic upward drift with gentle horizontal curl, brightening during the hero flare)
- **Architecture & determinism**:
  - Single deterministic seed (`SEED = 32_000`, `::Random.new(SEED)`) for rock fissures, mineral speckles, ochre dot clusters, ember trajectories, and the 4-state charcoal boil lookup table.
  - Precompute static rock geometry, fissures, and boiled stroke offsets outside the `animate` block so per-frame SVG generation stays fast and consistent.
  - Use `Studio.compose(...)` / `.reduce(:+)` (never bare `.sum`) when combining `Asobi::Art` arrays, and `Studio::Geometry.world_path` for all anchored charcoal contours and limbs.
- **Frame budget**: `8.0 * 30 = 240` frames (`<= 900` `Asobi::Reel` cap). Exact integer stride alignment at 10 fps (`80` stepped frames: `80 / 8 = 10` horse/stag cycles, `80 / 10 = 8` bison cycles, `80 / 4 = 20` boil cycles).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 105-chauvet-torchlight-frieze --at 4.2 --force` (torch-flare hero peak showing full herd, outer echoes, handprint, and bright embers) and `--at 0 --force` (calm moody baseline flicker).
  - Framing & readability: verify all 4 hero animals have unmistakable Paleolithic silhouettes (bison shoulder hump & curved horns, Chauvet horse arched necks/manes, stag branching antlers) with clear separation and zero awkward overlaps.
  - Contrast & lighting: verify charcoal contours read sharply against the illuminated calcite wall while outer cave margins drop naturally into moody darkness without muddying the herd.
  - Loop seam: verify stepped pose indices, boil state, flame flicker harmonics, and ember wrap positions align seamlessly between `t -> 1.0` and `t = 0.0`.

## Export Targets
- [x] Standalone HTML (`bin/export 105-chauvet-torchlight-frieze`)
- [x] Static SVG keyframe (`bin/export 105-chauvet-torchlight-frieze --at 4.2`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`.
- v1: Implemented `sketches/105-chauvet-torchlight-frieze/sketch.rb` (`480×270` widescreen, `8.0s` / `240` frames at 30 fps, seed `32_000`) with `:clay_raw_sculpt` weathered calcite wall, procedural rock ledges/fissures/speckles, recessed shadow echoes, negative-stencil red-ochre handprint, ochre dot clusters, 4 hero animals on 10 fps stepped gallop cycles with ghost limbs and 4-state charcoal boil (2 Chauvet wild horses, charging woolly bison, leaping antlered stag), harmonic flickering torchlight pools, dynamic cavern shadow vignette, `4.2s` hero flare beat, and 22 rising glowing embers. Grouped SVG blur/glow filters (70 -> 14 `<filter>` nodes/frame; `113.8 KB` SVG keyframes; `21.1 MB` 240-frame standalone HTML with the `:clay_raw_sculpt` `<image>` hoisted once into shared HTML defs). Passed `bin/rubocop` (0 offenses) and `bin/export` (`--at 4.2`, `--at 0`, and primary).
- v2: Softened the cavern vignette and hearth flicker per review — replaced the double black strobe rings with a single wide-open translucent edge ring (`540×330`, width `96`, opacity `0.22–0.50`), pushed and lightened the upper corner rock overhangs (`opacity 0.24–0.26`), calmed flicker harmonics to slower `2x`/`5x`/`8x` waves with smaller torch/vignette swings, and raised baseline visibility on the hand stencil, ochre dots, and shadow echoes. Passed `bin/rubocop` (0 offenses) and `bin/export` (`--at 4.2`, `--at 0`, and primary).
- v3: Replaced the geometric oval vignette with asymmetric craggy rock-shadow pockets extending past the frame (`build_cavern_shadows` — ceiling, left alcove tapering open by the hearth/hand stencil, deeper right cavern wall, upper-right rocky bulge) plus subtle upward-cast raking shadows above `LEDGE_PATHS` (`build_raking_ledge_shadows`, with ridge crests lit from below) so firelight reads organically against rough limestone. Passed `bin/rubocop` (0 offenses) and `bin/export` (`--at 4.2`, `--at 0`, and primary).
- v4: Applied all 5 visual QA upgrades — (1) switched wall texture to full-canvas seamless `:plaster_matte` (`tile_size: 540.0`, `angle: -7.0`) with warmer limestone/smoky-umber palette to eliminate repeating vertical bands; (2) spread hero animal positions (`rear_horse` `[-166, -34]`, `lead_horse` `[-112, 26]`, `bison` `[34, 14]`, `stag` `[168, -48]`) to clear all nose/tail, hoof/hoof, and horn/hoof collisions across all 80 stepped poses; (3) added `charcoal_ribbon` and rewrote `articulated_limb` with `Studio::Geometry.tapered_ribbon` from tucked hip pivots so legs taper organically from muscular haunches to delicate hooves, upgraded bison head/lyre horns/estompe shoulder & beard shading, horse arched mane wash & irregular tufts, and stag two-antler rack with dynamic bounding `STAG_GAIT`; (4) replaced scattered polka-dot embers with 19 tiny elongated convective hearth sparks drifting up-right; (5) replaced ambiguous upper-center echoes with a recognizable faint Chauvet woolly rhinoceros palimpsest and boosted red-ochre stencil/dot baseline richness. Passed `bin/rubocop` (0 offenses) and `bin/export` (`--at 4.2`, `--at 0`, and primary).
