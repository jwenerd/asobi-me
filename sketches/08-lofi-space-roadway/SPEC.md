# 08 — Lofi Space Roadway (4:3)

- **Slug**: `08-lofi-space-roadway`
- **Category**: `generative`
- **Created**: 2026-12-02
- **Status**: Active Live Session

## Concept
An infinite trapezoid highway of spaced solid horizontal planks alternating between maroon, purple, and green, gliding briskly toward the camera in 1-point perspective as if driving down a cosmic road at night. Individual planks sporadically and irregularly drift toward lighter muted shades as they approach, while a dark lofi field of pinpoint stars fills the sky, flanks the highway, and peeks right through the open gaps between planks with occasional gentle twinkles.

## Visual Direction
- **Palette**:
  - Maroon (`#6c1831` → luminous coral-rose `#ff88aa`)
  - Purple (`#472173` → luminous electric lilac `#d6abff`)
  - Green (`#155c40` → luminous glowing mint `#7cf5c4`)
  - Starlight accents (`#eee9f7`, `#c4d4f4`, `#d9c7ed`, `#efe2cc`)
- **Background**: Deep midnight space (`#07060f`)
- **Canvas / Paper**: `[400, 300]` (exact `4:3` aspect ratio)
- **Texture / Effects**: Perspective-beveled trapezoid planks, open starry gaps with natural occlusion parallax, soft horizon dissolve, native `glowing` bloom on sporadically flaring foreground/mid-road planks, subtle analog grain (`grain: true`)

## Motion / Object-to-Art Design
- **Core primitives**: `path(..., closed: true)`, `circle`, `rect`, `colored`, `opacity`, `glowing`, `move`, `animate`
- **Roadway**: `72` visible spaced perspective planks (`28%` plank, `72%` open starry gap) stretching deep toward a higher vanishing horizon (`HORIZON_Y = -52`), advancing `36` planks over a `9.6s` seamless loop (`3.75` planks/sec)
- **Irregular Fading**: Seeded per-plank irregular glow pops (`2–4` snappy asymmetric pulses per plank across the loop) so multiple planks continuously pop bright with perspective-scaled `glowing` bloom and settle back into deep matte tones
- **Starfield**: Stratified jittered grid across the full `4:3` canvas split into a pre-composed `STATIC_STARS` layer plus ~38% occasional twinklers (with delicate 4-point cross glints on brighter peaks), plus a single top-left hero star (`[-126, -96]`) that rests quietly and shimmers into one dramatic, very big glowing starburst once per loop (`t ≈ 0.54`)

## Export Targets
- [x] Standalone looping HTML (`bin/export 08-lofi-space-roadway`)
- [x] Static SVG keyframe (`bin/export 08-lofi-space-roadway --at 5.18`)
- [ ] 4:3 MP4 (`1200 × 900`, H.264 `yuv420p`)

## Notes & Iterations
- v5: Added a single top-left hero star (`[-126, -96]`) that rests as a quiet pinpoint and erupts once per loop (~5.2s) with organic flicker/shimmer harmonics, wide layered cosmic halos, 8-point tapered diffraction rays, and an incandescent core glow while leaving all background star shimmer intact.
- v4: Increased pop density and snappiness (`2–4` irregular fast-rise/crisp-fall glow pops per plank, lower glow threshold `mix > 0.16`, stronger perspective-scaled `glowing` radius, slightly livelier star twinkles) so glowing planks pop in and out continuously along the highway.
- v3: Amplified sporadic color shifts (`#6c1831 → #ff88aa`, `#472173 → #d6abff`, `#155c40 → #7cf5c4`), biased irregular flares nonlinearly toward foreground/mid-road planks, and added native perspective-scaled `glowing` bloom on flaring planks.
- v2: Raised horizon (`HORIZON_Y = -52`) and doubled visible depth span to `72` planks (`Z_FAR = 74.3`, `FAR_FADE_SPAN = 38.0`) so the trapezoid highway starts higher up and tapers cleanly toward a distant vanishing point while keeping the brisk `9.6s` (`3.75` planks/sec) seamless loop.
