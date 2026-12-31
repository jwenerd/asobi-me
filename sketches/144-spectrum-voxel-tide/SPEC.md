# 144 — Spectrum Voxel Tide

- **Slug**: `144-spectrum-voxel-tide`
- **Collections**: Geometric & Fields, Voxel, Minimalist, Motion
- **Created**: 2026-12-30
- **Status**: Active

## Concept
A full-bleed `16×16` grid of jewel-like voxel squares mapped across the full color spectrum wheel, viewed from a very high near-overhead camera angle so each block subtly reveals its shaded side walls as it rises and falls. Breathing cellular clusters gently trade height and softly drift along neighboring hues in a calm, organic tide, keeping every color of the spectrum visible on every frame against a void-black ground with crisp dark crevice seams.

## Visual Direction
- **Palette**: Continuous HSV/HSL color spectrum wheel mapped by polar angle from the grid center (matching the reference wheel: red at top `-90°`, yellow right, green bottom-right, cyan bottom, blue bottom-left, magenta top-left, blending inward toward a soft bright white center and intensifying to full saturation toward the outer perimeter). Side/front voxel walls are derived per cell via `Studio::Voxel.tones(hex, top_tint: 0.04, lit_tint: 0.0, shade_amount: 0.42, shade_target: "#050508")`.
- **Background**: `Studio::Palettes.bg(:void)` (`#000000`) with a subtle dark crevice stroke (`"#08080c"`, `stroke_width: 0.7`) separating each raised block so the colors read like luminous tiles floating in void space.
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed `16×16` edge-to-edge layout; minimal outer margin only as needed so the tallest near-edge top faces never clip outside the canvas).
- **Texture / Effects**: None (clean crisp vector geometry — pure boxy spectrum focus).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio::Voxel.camera`, `Studio::Voxel.scene`, `Studio::Voxel.tones`, `scene.box` (variable-height extruded squares), `Studio::Ease::TAU`, `Studio::Color.rgb_to_hex`.
- **Layers / Systems**:
  - Single-subject composition: `16×16` (`256`) variable-height voxel columns packed tightly into a centered square slab.
  - Per-cell polar wheel mapping: `(angle, radius)` relative to grid center determines base hue `h0` (red at top) and base saturation `s0` (desaturated white core transitioning smoothly into vivid outer hues).
  - Breathing cluster field: superposed periodic trigonometric waves (spatial × temporal harmonics driven by `TAU * t`, integer temporal cycles `1, 2, 3`) create soft roving clusters of neighboring cells that rise and fall together and exchange subtle hue/lightness offsets (`±18°`–`24°` bounded drift plus a slow global spectrum phase shift option or balanced local exchange so the full color wheel remains populated at every frame).
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps), pure ambient motion.
- **Interactivity / Audio**: None (pure ambient looping study).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Void black background (`#000000`) filling `[360, 360]`.
  2. Full-bleed `16×16` `Studio::Voxel` scene of variable-height `box` columns with high near-overhead orthographic camera (`pitch: 72.0`–`76.0`, slight `yaw: 0.0` or `4.0`–`6.0` tuned so front/side walls clearly show elevation changes without obscuring neighboring square tops), sorted cleanly back-to-front by `Studio::Voxel::Scene`.
  3. Subtle dark crevice strokes (`stroke: "#08080c"`, `stroke_width: 0.6`–`0.8`) along voxel edges for crisp depth separation.
- **Architecture & determinism**:
  - Pure deterministic math — no unseeded randomness; optional fixed cell micro-phase offsets from `::Random.new(144_001)` or deterministic grid coordinates.
  - Build a local HSV/HSL → `#hex` helper (zero new gem dependencies) and convert via `Studio::Color.rgb_to_hex` or direct hex formatting; pass per-frame per-cell tones to `Studio::Voxel.tones`.
  - Use `Studio::Ease::TAU` and integer temporal frequencies (`1x`, `2x`, `3x` per loop) for exact periodic seamlessness (`state(0) == state(1)`).
  - Scale voxel footprint (`cell_size` with tiny inset/gap) and `origin` so the projected `16×16` slab fills `[360, 360]` nearly edge-to-edge while preserving clean corner framing for maximum voxel height (`max_h`).
  - Keep `t` normalized in `[0, 1)` over `duration: 12.0`, rendering each frame cleanly inside `Studio.sketch` (`motion` block) or `Asobi` loop.
- **Frame budget**: `12.0 * 30 = 360` frames (well under the `900`-frame cap); `256` boxes per frame (~`512–768` SVG polygons per frame depending on yaw) stays fast and lightweight for live preview and headless export.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 144-spectrum-voxel-tide --at 0 --force` and `--at 3.0 --force` / `--at 6.0 --force` / `--at 9.0 --force` to confirm evolving clusters and visible depth variation across the loop.
  - Framing & safe zones: confirm the `16×16` block fills the `1:1` frame edge-to-edge with zero top/bottom/side clipping even at peak near-edge voxel height.
  - Color coverage: verify red, yellow, green, cyan, blue, magenta, and soft white center are all simultaneously readable at every sampled timestamp.
  - Depth legibility: confirm the high camera angle exposes thin shaded vertical walls on raised clusters without hiding adjacent top squares.
  - Loop seam: confirm `t = 0.0` and `t = 1.0` match identically (pure integer harmonic multiples of `TAU * t`).

## Export Targets
- [x] Standalone HTML (`bin/export 144-spectrum-voxel-tide`)
- [x] Static SVG keyframe (`bin/export 144-spectrum-voxel-tide --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`.
- Inspired by the uploaded HSV color spectrum wheel (red top, yellow right, green bottom-right, cyan bottom, blue bottom-left, magenta top-left, soft white core).
- v1: Implemented `sketch.rb` with a full-bleed `16×16` `Studio::Voxel` slab (`pitch: 72.0`, `yaw: 0.0`, `scale: 21.8`, `origin: [0.0, 9.0]`, `CELL_SIZE: 0.94`, `MIN_H: 0.38`, `MAX_H: 2.45`), polar HSV wheel matching the reference image, `Studio::Voxel.tones` shaded walls against `#000000` with `#08080c` crevice strokes, and a `12.0s` (`360` frames) seamless harmonic cluster-breathing loop with bounded hue drift. Passed `bin/rubocop` (0 offenses) and headless `bin/export` (`--at 0`, `3.0`, `6.0`, `9.0`, and primary).
- v2: Removed uncorrelated per-cell `phase` jitter from `w4` and eliminated `0`/`1` wave clamping so neighboring blocks move as smooth, coherent clusters; switched to `stroke: :none` with wider uniform gaps (`CELL_SIZE: 0.89`), raised `MIN_H` to `0.65`, lowered `CAM_PITCH` to `70.0`, `CAM_SCALE` to `20.8`, tilted `CAM_LIGHT` overhead (`[-0.25, 0.92, 0.28]`), and darkened front walls directly via `Studio::Color.shade` (`0.38` / `0.62` toward `#05060b`) to eliminate double-stroke slivers and boost depth contrast. Feathered the white center via `:smoothstep` saturation and damped `hue_drift` near the core; promoted `Studio::Color.hsv_to_hex` into `lib/studio/color.rb`.
