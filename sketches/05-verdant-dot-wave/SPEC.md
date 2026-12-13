# 05 — Verdant Dot Wave

- **Slug**: `05-verdant-dot-wave`
- **Collections**: Geometric & Fields
- **Created**: 2026-11-29
- **Status**: Active Live Session

## Concept
A calm `12 × 12` grid of small solid forest-green circles suspended on a deep pine-black background, each gently jittering side by side on its own slow, slightly irregular rhythm. After holding in solid forest green for 10 seconds, a soft curved color wave sweeps across the grid into a matching warm sunlit gold, settles briefly, and rolls back to forest green in a seamless 18-second loop.

## Visual Direction
- **Palette**: Forest green (`#3f9c62`) sweeping to matching warm sunlit gold (`#d6ab56`)
- **Background**: Deep pine-black (`#080c0a`)
- **Canvas / Paper**: `[320, 320]`
- **Texture / Effects**: Subtle film grain (`grain: true`), slight radius breath along the passing wave crest

## Motion / Object-to-Art Design
- **Core primitives**: `circle`, `colored`, `move`, `animate`
- **Grid layout**: `12 × 12` (144 small solid circles, `DOT_RADIUS = 3.2`, `SPACING = 20.0`)
- **Motion / Loop duration**: `every: 18` seconds seamless loop
  - **Side-by-side jitter**: Deterministic per-dot integer harmonic sums (`fx1`, `fx2`, `fy1`) with seeded phases and amplitudes so adjacent circles drift slowly and slightly randomly without colliding
  - **0s – 10s**: Solid forest green hold
  - **10s – 13.5s**: Curved left-to-right color wave sweeps to warm sunlit gold
  - **13.5s – 14.5s**: Brief settle in warm gold
  - **14.5s – 18s**: Rolling color wave sweeps back to solid forest green

## Export Targets
- [x] Standalone looping HTML (`bin/export 05-verdant-dot-wave`)
- [ ] Static SVG keyframe (`bin/export 05-verdant-dot-wave --at 11.75`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Initial version: 12×12 forest-green jitter grid with 10s hold and curved sunlit-gold wave sweep.
