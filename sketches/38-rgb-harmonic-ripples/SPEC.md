# 38 — RGB Harmonic Ripples

- **Slug**: `38-rgb-harmonic-ripples`
- **Collections**: Geometric & Fields
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Isolated study of the staggered harmonic sine chorus from [36-chromatic-slit-resonance](../36-chromatic-slit-resonance/SPEC.md): eleven full-bleed vertical filaments of detuned Red, Green, and Blue sine curves flex left and right in an unbroken 18-second standing-wave loop, passing a sideways amplitude ripple across the 9:16 void while weaving through bright white and CMY intersections.

## Visual Direction
- **Palette**: Pure additive RGB (`#ff2a3c`, `#1aff5c`, `#2b6bff`) summing to `#ffffff` and CMY crossovers at wave intersections
- **Background**: `Studio::Palettes.bg(:void)` (`#000000`)
- **Canvas / Paper**: `[270, 480]` (9:16 portrait — scales 4× cleanly to `1080 × 1920`; full-bleed `y ∈ [-256, 256]`)
- **Texture / Effects**: `blended(:screen)` per RGB channel layer, `glowing(0.85)`, `grain: true`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio::Geometry.world_path(points, smooth: true)`, `outlined`, `glowing`, `blended(:screen)`, `animate(every: 18.0)`
- **Layers / Systems**:
  - `11` sparse vertical strands spaced evenly across `x ∈ [-100, 100]` (`FIELD_WIDTH = 200.0`) with full-bleed vertical span (`Y_BLEED = 256.0`)
  - Three independent additive RGB channel layers (`Red`, `Green`, `Blue`) with per-channel spatial harmonic detuning (`SINE_CYCLES = 2.5`, `SINE_DETUNE = 0.22` → R: `2.28`, G: `2.50`, B: `2.72` cycles), `FRINGE_PHASE = 0.45` swing-timing offset, and `REST_RGB_SPLIT = 1.75` horizontal split
- **Motion / Loop duration**: `18.0s` seamless autonomous loop (`540` frames at 30 fps)
  - Perpetual standing-wave oscillation (`SINE_AMP = 13.0`, `SINE_SWING_CYCLES = 3.0` → exact `6.0s` period), gently cascaded vertically across columns (`SINE_Y_STAGGER = 0.28`), staggered temporally (`SINE_T_STAGGER = 0.56`) under a traveling sideways ripple envelope (`RIPPLE_CYCLES = 2.0`), strictly integer-periodic in `t` for an unbroken loop.
- **Interactivity / Audio**: None (pure autonomous generative loop)

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Void black background (`#000000`) with `grain: true`
  2. Red channel layer (`#ff2a3c`, `blended(:screen)`, `glowing(0.85)`)
  3. Green channel layer (`#1aff5c`, `blended(:screen)`, `glowing(0.85)`)
  4. Blue channel layer (`#2b6bff`, `blended(:screen)`, `glowing(0.85)`)
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"` — `Studio::Palettes.bg(:void)`, `Studio::Ease::TAU`, `Studio::Layout.positions`, `Studio::Geometry.world_path(points, smooth: true)`, `.reduce(:+)` composition.
  - All time-dependent oscillators use integer multipliers of `t` (`1.0`, `2.0`, `3.0`), guaranteeing identical geometry at `t = 0.0` and `t = 1.0`.
- **Frame budget**: `18.0 * 30 = 540` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe inspection:
    - `bin/export 38-rgb-harmonic-ripples --at 4.5 --force`
    - `bin/export 38-rgb-harmonic-ripples --at 9.0 --force`
    - `bin/export 38-rgb-harmonic-ripples --force` (`t = 0.0`)
  - Framing & safe zones: verify clean outer margins inside `±135` (`100 + 13 + 1.75 + 0.6 ≈ 115.35` max excursion) and full-bleed `±256` vertical coverage.
  - Loop seam: verify `t = 0.0` and `t = 1.0` match identically.

## Export Targets
- [x] Standalone HTML (`bin/export 38-rgb-harmonic-ripples`)
- [x] Static SVG keyframe (`bin/export 38-rgb-harmonic-ripples --at 9.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created from Act 4 (v4) of `36-chromatic-slit-resonance` as a standalone perpetual seamless loop.
- v1: Built 18.0s (540-frame) 9:16 portrait perpetual loop of 11 detuned RGB standing-wave S-curves (`2.28 / 2.50 / 2.72` vertical cycles, `SINE_AMP = 13.0`, `FRINGE_PHASE = 0.45`) with 3 standing-wave cycles (`6.0s` period) and 2 sideways ripple passes (`9.0s` period).
