# 17 — Cobalt Pendulum Ripple

- **Slug**: `17-cobalt-pendulum-ripple`
- **Category**: `generative`
- **Created**: 2026-12-07
- **Status**: Active

## Concept
A minimal, editorial ink-on-paper kinetic study: a crisp cobalt-and-terracotta pendulum swings gracefully from a top drafting pivot across a warm paper ground, striking a fixed nadir basin twice per 4-second loop to radiate concentric cobalt ripples and terracotta impact waves.

## Visual Direction
- **Palette**: Editorial Risograph / Ink on Paper — primary cobalt ink (`#1b499e`), soft cobalt wash (`#6f96d1`), terracotta accent (`#c85a32`), and faint drafting hairline (`#d4cbb8`).
- **Background**: `Studio::Palettes.bg(:paper)` (`#faf6ee`, warm off-white paper)
- **Canvas / Paper**: `[360, 360]` (`:square`, 3× = `1080×1080`)
- **Texture / Effects**: Crisp geometric vector ink (clean strokes and flat fills, zero blur/watercolor bleed) paired with subtle paper `grain: true` and perceptual OKLab color blending (`Studio::Color.lerp`) from cobalt ink to cobalt wash as ripples expand.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch(preset: :square, on: Studio::Palettes.bg(:paper), grain: true, seed: 1701)` with modular pure helpers under `CobaltPendulumRipple` using `Studio::Ease`, `Studio::Color`, `Studio::Geometry`, and `Studio.compose`.
- **Layers / Systems**:
  - Background & drafting instrument plate (static): warm paper ground (`#faf6ee`), pivot crosshair at `[0, -132]`, vertical plumb hairline, calibration swing arc (`±38°`) with degree ticks at `±32°`, `±16°`, and `0°`, and a subtle basin registration ring at `[0, 48]`.
  - Concentric cobalt ripples (fixed nadir basin `[0, 48]`): 6 half-cycle staggered rings (`u = ((t * 2.0) + i / 6.0) % 1.0`) expanding from `r = 11` to `r = 114` via `:out_cubic`, thinning in stroke width and blending from `#1b499e` to `#6f96d1` while fading seamlessly to `0` at both ends.
  - Signature nadir strike & apex glints: a terracotta strike ripple (`Studio::Ease.attack_decay`) and nadir impact flare (`Studio::Ease.periodic_pulse`) ignite at `t = 0.0` and `t = 0.5`; crisp terracotta apex diamonds glint softly at the weightless turnarounds (`t = 0.25` and `t = 0.75`).
  - Velocity-weighted arc echo & foreground pendulum assembly: tapered cobalt-wash arc trail behind the bob proportional to `|cos(2πt)|`, horological counterweight tail with terracotta finial, cobalt rod, layered pivot pin, and cobalt bob with paper cutout and terracotta core.
- **Motion / Loop duration**: `4.0s` seamless square loop (`120` frames at `30` fps, well within the `900`-frame `Asobi::Reel` limit). Full pendulum period `theta(t) = 32° * sin(2πt)` with two symmetrical nadir strikes per cycle (`t = 0.0` and `t = 0.5`).
- **Interactivity / Audio**: None (pure looping gallery & video study).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Warm paper ground (`#faf6ee`, `grain: true`) + static drafting calibration plate (`#d4cbb8`).
  2. Fixed-basin concentric cobalt ripples (`#1b499e` → `#6f96d1`).
  3. Terracotta nadir strike ring, nadir pulse, and weightless apex glints (`#c85a32`).
  4. Velocity-weighted cobalt-wash arc echo along the pendulum trajectory.
  5. Foreground pendulum rod, terracotta counterweight, pivot pin, and cobalt/terracotta bob.
- **Architecture & determinism**: `require_relative "../../lib/studio"`, pure deterministic math (`Studio::Ease`, `Studio::Color`, `Studio::Geometry.world_path`, `Studio::Geometry.diamond`), zero top-level RNG.
- **Frame budget**: `4.0s * 30 fps = 120 frames <= 900` frame `Asobi::Reel` cap.
- **Visual QA checkpoints**:
  - Keyframes: `--at 0.0` (nadir strike), `--at 1.0` (right apex weightless pause), `--at 2.0` (return nadir strike), `--at 3.0` (left apex weightless pause).
  - Verify balanced margins inside `[360, 360]`, crisp ink contrast on warm paper, and zero seam across `t = 1.0 → 0.0`.

## Export Targets
- [x] Standalone HTML (`bin/export 17-cobalt-pendulum-ripple`)
- [x] Static SVG keyframes (`--at 0.0`, `--at 1.0`, `--at 2.0`, `--at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Implemented `CobaltPendulumRipple` as a minimal 4.0s `:square` (`[360, 360]`, 120 frames) editorial ink-on-paper loop with warm paper grain, cobalt-to-wash OKLab concentric ripples from the fixed nadir basin, terracotta nadir strike shockwaves, weightless apex glints, velocity-weighted arc echo, and a horological pendulum assembly; verified via `bin/rubocop`, `bundle exec rake test`, and headless `bin/export`.
