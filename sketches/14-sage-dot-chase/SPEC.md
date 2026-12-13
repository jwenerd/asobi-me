# 14 — Sage Dot Chase

- **Slug**: `14-sage-dot-chase`
- **Collections**: Geometric & Fields
- **Created**: 2026-12-05
- **Status**: Active

## Concept
A lively 9:16 botanical plotter matrix on warm light sage paper where 1 to 11 staggered chase paths step crisply across a 16×28 dot grid—gliding along straight 90° runs before breaking into irregular stair-step kinks—while each activated dot swells gently and fades over an elongated 15–17 dot tail back into the muted sage resting field.

## Visual Direction
- **Palette**:
  - Background ground: Light sage green `#dde6d6`
  - Resting base dots: Muted sage `#b7c5ae`
  - Chase Path 1 (Terracotta): `#d9532f`
  - Chase Path 2 (Deep Forest Teal): `#1f6f5b`
  - Chase Path 3 (Golden Ochre): `#d99b26`
  - Chase Path 4 (Warm Rust): `#b8442a`
  - Chase Path 5 (Pine Green): `#2f7d4b`
  - Chase Path 6 (Burnt Amber): `#e08222`
  - Chase Path 7 (Slate Teal): `#2b5c6b`
  - Chase Path 8 (Coral Clay): `#c96045`
  - Chase Path 9 (Moss Green): `#4e7a3d`
  - Chase Path 10 (Marigold): `#c7881c`
  - Chase Path 11 (Plum Ink): `#7a3e54`
  - Trail falloff & crossings: Perceptual OKLab decay (`Studio::Color.lerp(active_hex, "#b7c5ae", decay, space: :oklab)`); overlapping trails blend smoothly toward the fresher hit and lift slightly with `Studio::Color.tint(..., 0.14)`
- **Background**: `#dde6d6` (light sage green)
- **Canvas / Paper**: `[270, 480]` (9:16 Instagram Reel, scaling 4× to `1080×1920`; keep peak 3-path convergence inside the central Reel safe zone `y ∈ [-168, 134]` and clear of the lower-right UI rail `x > 85`)
- **Texture / Effects**: Subtle organic paper grain (`grain: 0.03`), crisp vector circles with smooth scale swell on the leading active dot (`r = 2.65` resting → `4.35` active head, capped at `4.8` on crossings), no heavy neon blur/glow

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch(preset: :reel, on: "#dde6d6", grain: 0.03, seed: 1401)` using `stage.grid(cols: 16, rows: 28, margin_x: 18, margin_y: 28)` (`448` dots on a ~`15.6 × 15.7` square pitch), `Asobi.circle`, `Studio::Color.lerp` (`space: :oklab`), `Studio::Color.tint`, and `nothing.animate(every: 12.0) { |_pic, t| ... }` composed via `Studio.compose(...)`
- **Layers / Systems**:
  1. Light sage paper ground (`#dde6d6`, `grain: 0.03`)
  2. `16×28` dot matrix (`448` grid positions) rendered each frame from resting baseline + active trail decay
  3. Eleven deterministic 90° Manhattan chase path generators (4–8 step straight runs alternating with 2–4 step irregular 90° stair-step kinks, avoiding self-overlap and tight 1-cell U-turn pockets)
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps), ~11 steps/sec (`0.09s` per step) with a 15–17 dot smooth fading tail (`TRAIL_LIFE = 1.72s`, power `1.25` falloff evaluated via circular modulo time delta `(sec - hit_time) % 12.0` for an exact seamless loop seam). Staggered concurrency schedule creates natural quiet gaps ramping up to a richly woven 11-trail peak:
  - `0.0s–1.7s`: 1–3 paths active (Terracotta, Teal, Ochre)
  - `1.7s–5.0s`: Ramps progressively from 4 → 10 active paths across all four quadrants
  - `5.0s–6.8s`: All 11 paths active simultaneously (Hero Convergence around `t ≈ 6.0s`)
  - `6.8s–10.15s`: Staggered step-down from 10 → 2 active paths as earlier trails drain back to sage
  - `10.15s–12.0s`: Final tails fade smoothly into a brief quiet breath before Terracotta's opening run
- **Interactivity / Audio**: None (autonomous `generative` Reel loop)

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Light sage ground (`#dde6d6`) with `grain: 0.03`
  2. Resting `16×28` sage dot matrix (`#b7c5ae`, `r = 2.65`)
  3. Active fading trail dots (OKLab decay back to `#b7c5ae`), crossing highlight blends, and leading active dot scale swells (`r = 4.35`, up to `4.8` on crossings)
- **Architecture & determinism**: Uses `Studio.sketch(preset: :reel, on: "#dde6d6", grain: 0.03, seed: 1401)` with `stage.rng(...)` across the 11 path keys, `stage.grid(...)`, `Studio::Color`, `Studio.compose(...)`, and recent-adjacency penalties to avoid tight 1-cell U-turn pockets.
- **Frame budget**: `12.0s × 30 fps = 360 frames <= 900` frame `Asobi::Reel` cap (`448` simple circles per frame).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 14-sage-dot-chase --at 6.0 --force` (3-path hero window) plus `--at 1.0` (1-path calm gap) and `--at 0` (loop seam)
  - Framing & safe zones: crisp even outer margins (`margin_x: 18, margin_y: 28`), uniform square dot pitch, and peak crossings inside `y ∈ [-168, 134]`
  - Contrast & effects: clear separation between `#b7c5ae` resting dots and all 3 botanical accents on `#dde6d6`, smooth OKLab tail falloff with no banding
  - Loop seam: verify `t = 0.0` and `t = 11.97` wrap smoothly via circular modulo time delta with zero jump

## Export Targets
- [x] Standalone HTML (`bin/export 14-sage-dot-chase`)
- [x] Static SVG keyframe (`bin/export 14-sage-dot-chase --at 6.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`.
- v1: Built `sketch.rb` (`16×28` sage matrix, 3 staggered botanical paths, OKLab fade tails & crossing highlights); refined trail decay (`TRAIL_LIFE = 1.02s`, power `1.35`) and added recent-adjacency penalty to eliminate tight corner U-turns during browser QA.
- v2: Scaled up to 7 staggered botanical chase paths (`1 → 7 → 1` concurrency ramp with quiet gaps) and lengthened trails to `TRAIL_LIFE = 1.32s` (power `1.30`, ~11–13 visible fading dots); verified via `bin/rubocop`, `bin/export`, and browser QA (`0` JS console errors).
- v3: Expanded to 11 staggered botanical chase paths (`1 → 11 → 1` concurrency, adding coral clay, moss green, marigold, and plum ink) and lengthened trails to `TRAIL_LIFE = 1.72s` (power `1.25`, ~15–17 visible fading dots); rebalanced starting quadrants after browser QA to spread into upper-right and lower-right cleanly (`0` JS console errors).
