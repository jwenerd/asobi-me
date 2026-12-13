# 18 — Saguaro & Landing Bird

- **Slug**: `18-saguaro-bird`
- **Collections**: Botanical, Desert
- **Created**: 2026-12-07
- **Status**: Active

## Concept
An ultra-minimalist study in stillness and negative space: a single sculpted saguaro cactus stands alone on a pure white background while one small vermilion bird swoops in from off-frame, flares to land on the taller right arm with a subtle elastic recoil, rests quietly for a few peaceful seconds with a small head tilt and blink, and flutters gently away to complete a seamless 9-second loop.

## Visual Direction
- **Palette**: Crisp Minimalist Flat-Vector (Option 1A)
  - Background: pure white (`#ffffff`) with zero horizon or background clutter
  - Saguaro cactus: single flat desert botanical sage fill (`#4f7748`), pleat creases & spine ticks (`#2d4732`), whisper-faint contact shadow (`#e8ebe6`)
  - Bird (lone focal accent): vermilion-red (`#d94e34`), warm ochre breast highlight (`#ec8f45`), deep vermilion covert (`#b83c26`), charcoal-umber wing/tail/beak/feet (`#2a2423`), dark ink eye (`#1b1817`) with pure white catchlight
- **Background**: `#ffffff` (pure blank white)
- **Canvas / Paper**: `[360, 360]` (`:square`, 3× = 1080×1080)
- **Texture / Effects**: Crisp grainless flat-vector finish (`grain: false`) with clean negative space, pure flat sage fill (no highlights or 3D shading), fine vertical pleat lines, sparse outer spine ticks, and zero decorative props.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `SaguaroBird` module inside `sketches/18-saguaro-bird/sketch.rb` built on `lib/studio` (`Studio.sketch(preset: :square, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`).
  - Uses `Studio::Geometry.world_path`, `cubic_bezier`, and `tapered_ribbon`, plus `Asobi.circle`, `Asobi.ellipse`, and `Asobi.nothing`.
- **Layers / Systems**:
  - **Grounding Shadow**: A single whisper-faint elliptical contact shadow directly beneath the saguaro trunk base (`#e8ebe6`, `opacity(0.45)`).
  - **Flat-Vector Saguaro Cactus**: Asymmetric desert saguaro anchored near lower-center (`x = -6`, base `y = 124`, crown `y = -78`) with a lower left arm, a taller right arm, flat sage fill, vertical pleat lines, and sparse delicate spine ticks. The taller right arm pivots smoothly from its trunk joint to respond with a damped spring recoil whenever the bird lands or pushes off.
  - **Small Vermilion Bird**: Articulated vector songbird with plump vermilion body, ochre belly accent, tiny crown crest, expressive head/beak/eye (with head tilt and blink while perched), dynamic flapping/flaring/folded wings, pivoting tail, and tucked/extended/perched legs locked to the right arm tip.
- **Motion / Loop duration**: `9.0s` seamless loop (`270` frames at `30` fps, Option 2A):
  1. **Stillness (`0.00..0.12`)**: Empty saguaro standing calmly in pure white space.
  2. **Approach & Landing Flare (`0.12..0.34`)**: Bird enters from upper-left on a smooth cubic Bézier swoop with rhythmic wingbeats transitioning into a brief glide and upward braking wing flare.
  3. **Touchdown & Spring Recoil (`0.34..0.44`)**: Feet lock onto the right arm tip; the arm flexes downward (~`3.0°`) with damped harmonic rebound while the bird folds its wings and balances its tail.
  4. **Quiet Perch (`0.44..0.78`)**: ~3.1 seconds of calm stillness with gentle chest breath, one inquisitive head tilt, and a soft eye blink.
  5. **Takeoff & Exit (`0.78..0.94`)**: Brief anticipation crouch (giving the arm a light push-off flex), followed by brisk wingbeats climbing cleanly off-frame to the upper-right.
  6. **Return to Stillness (`0.94..1.00`)**: Arm finishes settling so `t = 0` and `t = 1` match identically.
- **Interactivity / Audio**: None — pure passive seamless looping sketch.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Pure white background (`on: "#ffffff"`, `grain: false`)
  2. Whisper-faint base contact shadow (`render_shadow`)
  3. Saguaro cactus: left arm, elastic right arm, main trunk with vertical pleats & sparse spine ticks (`render_saguaro`)
  4. Articulated vermilion bird: far wing, legs/feet, tail, body & ochre breast, near wing, head/beak/eye (`render_bird`)
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: SaguaroBird::BG_WHITE, grain: false, seed: 1801)` with pure deterministic math (`Studio::Ease`, `Studio::Geometry`) and `Studio.compose` / `.sum(Asobi.nothing)`.
- **Frame budget**: `9.0s × 30 fps = 270` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Hero keyframe export at `--at 3.0` (braking flare / landing approach) and `--at 5.0` (quiet perched stillness), plus primary `t = 0.0` SVG and standalone HTML.
  - Confirm pure `#ffffff` ground, crisp minimalist saguaro silhouette, locked foot-to-arm contact during spring recoil, clean off-frame entry/exit, and exact loop seam at `t = 0` / `t = 1`.

## Export Targets
- [x] Standalone HTML (`bin/export 18-saguaro-bird`)
- [x] Static SVG keyframe (`bin/export 18-saguaro-bird --at 5.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `18-saguaro-bird` from locked thread spec (1A Crisp Minimalist Flat-Vector, 2A Seamless 9s Loop with Takeoff, 3A `[360, 360]` Square) with pure `#ffffff` ground, sculpted sage saguaro with elastic right arm recoil, and a vermilion bird that swoops in, lands, rests quietly, and flutters off-frame.
- v2: Removed the cylindrical highlight (`lit_rib`) and shadow (`shade_rib`) strips from the saguaro trunk and arms so the cactus renders as a clean, matte flat-vector sage silhouette with crisp pleat lines and sparse spine ticks.
