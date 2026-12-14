# 37 — RGB Turbulent Filaments

- **Slug**: `37-rgb-turbulent-filaments`
- **Collections**: Geometric & Fields
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Isolated study of the chaotic fluid-turbulence phase from [36-chromatic-slit-resonance](../36-chromatic-slit-resonance/SPEC.md): eleven full-bleed vertical filaments of additive Red, Green, and Blue light continuously squiggle, cross, and braid across a 9:16 void in an unbroken 30-second polyrhythmic loop, flashing cyan, yellow, magenta, and pure white where chaotic waves intersect.

## Visual Direction
- **Palette**: Pure additive RGB (`#ff2a3c`, `#1aff5c`, `#2b6bff`) summing to `#ffffff` and CMY crossovers on overlap
- **Background**: `Studio::Palettes.bg(:void)` (`#000000`)
- **Canvas / Paper**: `[270, 480]` (9:16 portrait — scales 4× cleanly to `1080 × 1920`; full-bleed `y ∈ [-256, 256]`)
- **Texture / Effects**: `blended(:screen)` per RGB channel layer, `glowing(0.85)`, `grain: true`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio::Geometry.world_path(points, smooth: true)`, `outlined`, `glowing`, `blended(:screen)`, `animate(every: 30.0)`
- **Layers / Systems**:
  - `11` sparse vertical strands spaced evenly across `x ∈ [-100, 100]` (`FIELD_WIDTH = 200.0`) with full-bleed vertical span (`Y_BLEED = 256.0`)
  - Three independent additive RGB channel layers (`Red`, `Green`, `Blue`) with resting horizontal split (`BASE_RGB_SPLIT = 4.6`), gentle horizontal breathing (`BREATH_DRIFT = 1.6`), and channel-specific spatial frequency multipliers (`freq_mul`) + phase offsets (`phase_bias`)
- **Motion / Loop duration**: `30.0s` seamless autonomous loop (`900` frames at 30 fps)
  - Perpetual unbroken fluid turbulence (`TURB_AMP = 35.0`) driven by 4 integer-periodic spatial/temporal harmonics (`4t`, `6t`, `9t`, `12t`), phase-warped oscillation speed swells (`warp` at `4t`), traveling spatial pocket modulation (`3t`), coprime amplitude swells (`5t`), and a periodic high-frequency burst envelope (`2t` + `3t`) so every parameter wraps identically between `t = 0.0` and `t = 1.0`.
- **Interactivity / Audio**: None (pure autonomous generative loop)

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Void black background (`#000000`) with `grain: true`
  2. Red channel layer (`#ff2a3c`, `blended(:screen)`, `glowing(0.85)`)
  3. Green channel layer (`#1aff5c`, `blended(:screen)`, `glowing(0.85)`)
  4. Blue channel layer (`#2b6bff`, `blended(:screen)`, `glowing(0.85)`)
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"` — `Studio::Palettes.bg(:void)`, `Studio::Ease::TAU`, `Studio::Layout.positions`, `Studio::Geometry.world_path(points, smooth: true)`, deterministic `::Random.new(SEED)` (`SEED = 3709`), `.reduce(:+)` composition.
  - All time-dependent terms use exact integer multipliers of `t` (`2t`, `3t`, `4t`, `5t`, `6t`, `9t`, `12t`), guaranteeing zero jump across the `t = 1.0 -> 0.0` loop boundary.
- **Frame budget**: `30.0 * 30 = 900` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe inspection:
    - `bin/export 37-rgb-turbulent-filaments --at 7.5 --force`
    - `bin/export 37-rgb-turbulent-filaments --at 15.0 --force`
    - `bin/export 37-rgb-turbulent-filaments --force` (`t = 0.0`)
  - Framing & safe zones: clean left/right negative space inside `±135` (`100 + 35 = 135`, peak excursions cushioned by `amp_mod` & `pocket`) and full-bleed `±256` vertical coverage.
  - Loop seam: verify `t = 0.0` and `t = 1.0` produce identical coordinates.

## Export Targets
- [x] Standalone HTML (`bin/export 37-rgb-turbulent-filaments`)
- [x] Static SVG keyframe (`bin/export 37-rgb-turbulent-filaments --at 15.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created from Act 3 of `36-chromatic-slit-resonance` as a standalone perpetual seamless loop.
- v1: Built 30.0s (900-frame) 9:16 portrait perpetual loop of 11 full-bleed additive RGB turbulent filaments with integer-periodic harmonics, phase-warped speed swells, pocket modulation, and periodic burst waves.
