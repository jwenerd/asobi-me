# 13 — Starfield Mugs

- **Slug**: `13-starfield-mugs`
- **Category**: `generative`
- **Created**: 2026-12-05
- **Status**: Active

## Concept
A nostalgic Windows 3.1 Starfield Simulation reimagined with glowing ceramic mugs warping straight toward the camera through deep midnight space. Every mug shares the same crisp vector silhouette—cylindrical body, curved handle, dark coffee rim, glossy highlight, and curling steam wisps—while cycling through vibrant Midnight Neon glazes as they emerge from the vanishing point, accelerate past streaking stars, and punctuate each loop with a dramatic close-pass hero flyby.

## Visual Direction
- **Palette**: `Studio::Palettes::MIDNIGHT_NEON` (`#ffd166` gold, `#ff4d6d` coral, `#00f5d4` mint, `#9b5de5` violet, `#f15bb5` magenta) for mug glazes, paired with crisp starlight white (`#f4f7ff`), icy cyan star streaks (`#8ce8ff`), deep espresso coffee fill (`#1c1118`), and translucent luminous steam (`#e6f4ff`)
- **Background**: `Studio::Palettes.bg(:night)` (`#070812`)
- **Canvas / Paper**: `[270, 480]` (9:16 Instagram Reel / Story; scales 4x cleanly to `1080x1920`; vanishing point centered slightly above midline at `[0, -18]` with hero flyby framed inside the safe zone — clear of top 15% `y < -168`, bottom 22% `y > 134`, and right-edge UI rail `x > 85` in the lower half)
- **Texture / Effects**: Subtle `glowing` bloom on distant starfield streaks, vanishing-point nebula halo, and curling steam wisps; crisp specular highlights and soft rim contrast on mugs; `grain: true` for subtle CRT/film texture

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `MugSprite` / reusable mug builder producing a uniform silhouette from `asobi` primitives: rounded `rect` body, `ellipse` top rim & dark coffee oval, `arc` or thick `outlined` `ellipse` C-handle (consistent silhouette, optionally mirrored left/right for subtle variety without changing shape), crisp vertical `rect`/`line` specular glaze highlight, and 2–3 `path(..., smooth: true)` rising steam wisps that gently undulate with loop phase.
  - `StarStreak` helper projecting radial 3D star coordinates `(x, y, z)` into screen-space `circle` points and velocity-scaled radial `line` warp streaks.
  - True 3D perspective projection (`screen_x = vp_x + wx / z`, `screen_y = vp_y + wy / z`, `scale = focal / z`) with painter's-algorithm depth sorting (far `z` to near `z`) so foreground mugs cleanly occlude distant ones.
- **Layers / Systems**:
  - **Background**: Deep `:night` canvas with a soft low-opacity radial vanishing-point glow (`circle` + `blurred`/`glowing`) and 70–90 looping 3D warp stars with subtle twinkle and speed streaks.
  - **Midground**: ~26 depth-sorted ceramic mugs distributed across stratified radial angles and staggered `z`-depth phases, cycling evenly across all five `MIDNIGHT_NEON` glaze colors, fading in smoothly at maximum depth (`z_max`) so they never pop into existence abruptly.
  - **Foreground / Hero Moment**: Once per loop (peaking around `t = 4.4s`), a dedicated hero mug (warm `#ffd166` gold glaze with `#ff4d6d` rim accent and glowing steam) glides extra close through the center-left Reel safe zone (`x ~ -28`, `y ~ -10`, scaled prominently) before warping smoothly off-frame.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at 30 fps). Every star and mug wraps its normalized depth `u = (u0 + cycles * progress) % 1.0` with integer `cycles` per 8s loop (`1` for mugs, `1` or `2` for stars) and integer harmonic periods for steam curl, guaranteeing a mathematically seamless seam at `t = 0` and `t = 8.0s`.
- **Interactivity / Audio**: None (pure autonomous screensaver loop for clean 9:16 Reel capture and hands-free playback).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Faint vanishing-point cosmic haze (`circle` with `opacity` + `glowing` centered at `[0, -18]`) on `Studio::Palettes.bg(:night)`
  2. Depth-projected 3D starfield (far twinkling dots -> mid/near radial streak `line`s with `glowing` accents)
  3. Painter-sorted stream of ~26 `MIDNIGHT_NEON` mugs (`z` descending -> ascending scale), each with fade-in near vanishing point, crisp silhouette, specular highlight, and undulating steam wisps
  4. Hero close-pass mug integrated into the depth-sorted pass so it cleanly passes in front of midground mugs and peaks in the safe zone around `t = 4.4s`
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"` to access `Studio::Palettes::MIDNIGHT_NEON` and `Studio::Palettes.bg(:night)`.
  - Deterministic `::Random.new(SEED)` with stratified angular sectors (avoiding dead-center vanishing-point collisions where `wx, wy` are too close to `0`, and keeping mug tracks well-distributed across the 9:16 vertical field).
  - Combine collections with `.reduce(:+)` or `.sum(Asobi.nothing)` (never bare `.sum`).
  - Explicitly `.move(...)` every `path(...)` steam wisp relative to the mug's top rim (`Asobi.path` centers at `[0, 0]`).
  - End `sketch.rb` with `show animation, on: Studio::Palettes.bg(:night), grain: true` (and `paper: [270, 480]` / `canvas` sizing matching studio conventions).
- **Frame budget**: `8.0s * 30 fps = 240` frames (well within the `900`-frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 13-starfield-mugs --at 4.4 --force` (hero flyby peak) and `bin/export 13-starfield-mugs --at 0 --force` (loop seam baseline).
  - Framing & safe zones: Confirm hero mug at `t = 4.4s` and primary mug stream sit cleanly inside the 9:16 Reel safe zone (`y` between `-168` and `134`, avoiding lower-right `x > 85`), while near-camera mugs exit smoothly past canvas edges.
  - Contrast & effects: Confirm all 5 `MIDNIGHT_NEON` mug glazes, dark coffee rims, handles, specular highlights, and glowing steam wisps read crisply against `#070812` without muddy glow blowouts.
  - Loop seam: Verify `t = 0` and `t = 8.0s` (or frame `0` vs `239`) align seamlessly with zero star/mug popping or steam phase discontinuity.

## Export Targets
- [x] Standalone HTML (`bin/export 13-starfield-mugs`)
- [x] Static SVG keyframe (`bin/export 13-starfield-mugs --at 4.4`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`.
- v1: Implemented 3D perspective starfield and 26-mug `MIDNIGHT_NEON` warp stream plus once-per-loop hero close-pass flyby (`t = 4.4s`) in `sketch.rb`. During browser visual QA, decoupled radial angle from depth phase (`shuffle!` / golden-ratio stratification) to eliminate spiral clumping, added 72 subtle deep-space background stars for 9:16 corner richness, batched glowing star streaks into a single filter pass, and tightened near-camera fade so foreground mugs stay solid opaque while on screen. RuboCop clean (`0` offenses), headless SVG/HTML exports verified.
