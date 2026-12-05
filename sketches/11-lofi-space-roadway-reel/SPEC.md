# 11 — Lofi Space Roadway (Instagram Reel 9:16)

- **Slug**: `11-lofi-space-roadway-reel`
- **Category**: `generative`
- **Created**: 2026-12-04
- **Status**: Active Live Session

## Concept
Vertical **9:16** Instagram Reel variation of [08-lofi-space-roadway](../08-lofi-space-roadway/SPEC.md). An infinite trapezoid highway of spaced solid horizontal planks alternating between maroon, purple, and green, gliding briskly toward the camera in 1-point perspective from a balanced 40% horizon (`HORIZON_Y = -48`) with generous starry upper sky, crisp starry flanks, and a once-per-loop flaring starburst hero star positioned safely in the upper-left Instagram Reels safe zone.

## Visual Direction
- **Palette**:
  - Maroon (`#6c1831` → luminous coral-rose `#ff88aa`)
  - Purple (`#472173` → luminous electric lilac `#d6abff`)
  - Green (`#155c40` → luminous glowing mint `#7cf5c4`)
  - Starlight accents (`#eee9f7`, `#c4d4f4`, `#d9c7ed`, `#efe2cc`)
- **Background**: Deep midnight space (`#07060f`)
- **Canvas / Paper**: `[270, 480]` (exact `9:16` vertical portrait — scales 4× cleanly to `1080 × 1920` for Instagram Reel)
- **Texture / Effects**: Perspective-beveled trapezoid planks, open starry gaps with natural occlusion parallax, soft horizon dissolve, native `glowing` bloom on sporadically flaring foreground/mid-road planks, subtle analog grain (`grain: true`)

## Motion / Object-to-Art Design
- **Core primitives**: `path(..., closed: true)`, `circle`, `rect`, `colored`, `opacity`, `glowing`, `blurred`, `move`, `animate`
- **Roadway**: `72` visible spaced perspective planks (`28%` plank, `72%` open starry gap) stretching from a balanced horizon (`HORIZON_Y = -48`, `PERSP_Y = 720`, `PERSP_W = 260`), advancing `36` planks over a `9.6s` seamless loop (`3.75` planks/sec)
- **Irregular Fading**: Seeded per-plank irregular glow pops (`2–4` snappy asymmetric pulses per plank across the loop) so multiple planks continuously pop bright with perspective-scaled `glowing` bloom and settle back into deep matte tones
- **Starfield**: `9 × 16` stratified jittered grid (`30 × 30` cells matching the 4:3 density) split into a pre-composed `STATIC_STARS` layer plus ~38% occasional twinklers, plus a single upper-left safe-zone hero star (`[-68, -138]`) that rests quietly and erupts into a luminous starburst once per loop (`t ≈ 0.54`)

## Export Targets & Instagram Reel Upload
- [x] Standalone looping HTML (`bin/export 11-lofi-space-roadway-reel`)
- [x] Static SVG keyframe (`bin/export 11-lofi-space-roadway-reel --at 5.18`)
- [x] Instagram Reel MP4 (`1080 × 1920`, 30 fps, `38.4s` seamless 4× loop, H.264 `yuv420p`)

## Notes & Iterations
- Branched from `08-lofi-space-roadway` with exact `9:16` vertical framing (`[270, 480]`), balanced `HORIZON_Y = -48` (~40% from top), steeper `PERSP_Y = 720` / `PERSP_W = 260` roadway geometry, and Instagram safe-zone hero star placement (`[-68, -138]`, max ray arm `40px`).
