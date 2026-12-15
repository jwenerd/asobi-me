# 54 — RGB Harmonic Ripples (CRT PVM)

- **Slug**: `54-rgb-harmonic-ripples-pvm`
- **Collections**: Geometric & Fields, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Faithful Sony PVM cathode-ray variation of [38-rgb-harmonic-ripples](../38-rgb-harmonic-ripples/SPEC.md): eleven full-bleed vertical filaments of detuned Red, Green, and Blue standing-wave sine curves flex through an unbroken 18-second ripple loop behind a broadcast `:crt_pvm` phosphor screen with crisp scanlines, tight chromatic convergence, dual-pass halation bloom, a subtle rolling hum bar, and curved-glass vignette.

## Visual Direction
- **Palette**: Pure additive RGB (`#ff2a3c`, `#1aff5c`, `#2b6bff`) summing to `#ffffff` and CMY crossovers at wave intersections
- **Background**: `Studio::Palettes.bg(:void)` (`#000000`) frame ground, composited onto `:crt_pvm`'s `#070A0E` dark glass substrate with `#121D28` radial phosphor glow
- **Canvas / Paper**: `[270, 480]` (9:16 portrait `:reel` preset — scales 4× cleanly to `1080 × 1920`; full-bleed `y ∈ [-256, 256]` clipped to stage bounds)
- **Texture / Effects**: `canvas_effect: :crt_pvm` (`phosphor: :rgb`, `scanlines: 0.65`, `bloom: 0.35`, `chromatic: 0.18`, `hum_bar: 0.08`, `flicker: 0.04`, `vignette: 0.35`), per-channel `blended(:screen)` and restrained `glowing(0.30)` (dialed down from `38`'s `0.85`), film `grain` disabled (`nil`) so PVM scanlines and halation stay razor-sharp

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch(preset: :reel, on: BACKGROUND, seed: SEED, controls: false, canvas_effect: :crt_pvm)`, `Studio::Geometry.world_path(points, smooth: true)`, `Studio::Layout.positions`, `Studio.compose`, `outlined`, `glowing(0.30)`, `blended(:screen)`, `animate(every: 18.0)`
- **Layers / Systems**:
  - `:crt_pvm` dark glass backing (`#070A0E` + `#121D28` radial tube glow)
  - `11` sparse vertical strands spaced evenly across `x ∈ [-100, 100]` (`FIELD_WIDTH = 200.0`) with full-bleed vertical span (`Y_BLEED = 256.0`, `SAMPLE_STEPS = 36`, `STROKE_WIDTH = 1.25`)
  - Three independent additive RGB channel layers (`Red`, `Green`, `Blue`) preserving `38-rgb-harmonic-ripples`'s harmonic tuning: `SINE_CYCLES = 2.5`, `SINE_DETUNE = 0.22` (R: `2.28`, G: `2.50`, B: `2.72` cycles), `FRINGE_PHASE = 0.45`, `REST_RGB_SPLIT = 1.75`, `BREATH_DRIFT = 0.60`, `SINE_AMP = 13.0`, `SINE_Y_STAGGER = 0.28`, `SINE_T_STAGGER = 0.56`
  - `:crt_pvm` beam filter (tight `0.18` RGB convergence fringe, `0.35` dual-pass halation bloom, `0.04` deterministic per-frame luminance flicker) and optical overlay (`0.65` scanlines, `0.08` looping hum bar, `0.35` cathode vignette + diagonal glass sheen)
- **Motion / Loop duration**: `18.0s` seamless autonomous loop (`540` frames at 30 fps)
  - Strictly integer-periodic oscillators (`SINE_SWING_CYCLES = 3.0` → `6.0s` standing-wave period; `RIPPLE_CYCLES = 2.0` → `9.0s` sideways amplitude ripple period; `1.0` breath cycle) paired with `:crt_pvm`'s seamless `t ∈ [0, 1)` wrapping hum bar.
- **Interactivity / Audio**: Silent, non-interactive autonomous loop (`controls: false`)

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. `:crt_pvm` substrate (`#070A0E` glass backing + `#121D28` radial phosphor glow)
  2. Red channel layer (`#ff2a3c`, `STROKE_WIDTH = 1.25`, `glowing(0.30)`, `blended(:screen)`)
  3. Green channel layer (`#1aff5c`, `STROKE_WIDTH = 1.25`, `glowing(0.30)`, `blended(:screen)`)
  4. Blue channel layer (`#2b6bff`, `STROKE_WIDTH = 1.25`, `glowing(0.30)`, `blended(:screen)`)
  5. `:crt_pvm` emissive beam filter (`mix-blend-mode:screen`, chromatic fringe, dual-pass bloom, deterministic flicker) and `pointer-events="none"` overlay (`0.65` scanlines, rolling hum bar, vignette, diagonal glass sheen)
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"` — use `Studio.sketch(preset: :reel, on: Studio::Palettes.bg(:void), seed: 5401, controls: false, canvas_effect: :crt_pvm)` (replacing `38`'s bare `show` so `Studio::Effects` compositing runs across `bin/export`, `bin/live`, and `Studio::LoopRenderer`).
  - Use `Studio::Ease::TAU`, `Studio::Layout.positions`, `Studio::Geometry.world_path(points, smooth: true)`, and `Studio.compose(...)` / `.reduce(:+)`.
  - All time-dependent wave oscillators use integer multipliers of `t` (`1.0`, `2.0`, `3.0`), and `:crt_pvm`'s hum bar wraps seamlessly over `t ∈ [0, 1)` with deterministic per-frame flicker.
- **Frame budget**: `18.0 * 30 = 540` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe inspection:
    - `bin/export 54-rgb-harmonic-ripples-pvm --at 4.5 --force`
    - `bin/export 54-rgb-harmonic-ripples-pvm --at 9.0 --force`
    - `bin/export 54-rgb-harmonic-ripples-pvm --force` (`t = 0.0` + standalone `.html`)
  - Framing & safe zones: verify clean outer margins inside `±135` (`100 + 13 + 1.75 + 0.6 ≈ 115.35` max excursion) and full-bleed vertical coverage cleanly clipped inside `[-135, -240, 270, 480]`.
  - Contrast & effects: verify `:crt_pvm` scanlines (`0.65`), subtle vignette/glass sheen, and dual-pass bloom remain crisp over the `glowing(0.30)` additive RGB strands without washing out CMY/white intersections or adding film grain.
  - Loop seam: verify `t = 0.0` and `t = 1.0` geometry and rolling hum bar wrap seamlessly.

## Export Targets
- [x] Standalone HTML (`bin/export 54-rgb-harmonic-ripples-pvm`)
- [x] Static SVG keyframe (`bin/export 54-rgb-harmonic-ripples-pvm --at 9.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as a `:crt_pvm` variation of `38-rgb-harmonic-ripples`.
- v1: Built 18.0s (540-frame) 9:16 portrait `:crt_pvm` variation of `38-rgb-harmonic-ripples` (`SEED = 5401`) using `Studio.sketch(preset: :reel, controls: false, canvas_effect: :crt_pvm)`, per-channel `glowing(0.30)`, and film `grain` disabled; verified with `bin/rubocop`, `--at 4.5` / `--at 9.0` keyframes, and primary `.html`/`.svg` export.
