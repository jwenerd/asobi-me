# 148 — Mirage Maroon Bells

- **Slug**: `148-mirage-maroon-bells`
- **Collections**: Winter, Psychedelic, Surreal, Motion, Colorado
- **Created**: 2027-01-01
- **Status**: Active

## Concept
Early dawn breaks over Aspen's iconic twin striated pyramidal peaks above Maroon Lake. Snow-rimmed grass tufts and dark alpine pines frame the shoreline while banded rose-taupe and lavender rock faces meet buttercream snow couloirs—until you notice the lake reflection drifting softly out of phase with the summits above.

## Visual Direction
- **Palette**: Locked **Chapter 1 — Dawn** (`140`) ramp + Colorado rock extension: sky `#bcc2f5` → `#e8cfe6` → `#ffd6c4` → `#ffb898`; snow crests `#fff2d1` / `#aeead5` / `#c2efe0`; striated rock faces `#b98ca8`, `#cabcf4`, `#c96f6b`; lake bands `#b8afe8` / `#aeead5` / `#8ea8ff`; deep ink `#3f3569` / `#5c518f`; sunrise accent `#ff9157`.
- **Background**: Multi-strip OKLab vertical dawn sky (`MB.sky_bands`) with a softly wobbling low sun halo behind the saddle between the twin peaks.
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed borderless; shoreline horizon near `y = 26`).
- **Texture / Effects**: Clean vector (`canvas_effect:` none, zero boil); subtle translucent horizontal lake-ripple bands across the inverted reflection.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Series::MirageBasin` (`sky_bands`, `terrain_ribbon`, `contour_band`, `wobbly_sun`, `swaying_pine`, `cloud_wisp`) + angular striated peak polygons (`Studio::Geometry.world_path`).
- **Layers / Systems**:
  - Dawn sky bands + drifting flat peach cloud wisps + wobbling saddle sun.
  - Twin pyramidal Maroon Bells silhouettes with alternating horizontal snow/rock strata bands.
  - Inverted lake reflection copy clipped/layered below the shoreline, oscillating horizontally out of phase with the real summits.
  - Calm undulating lake surface ribbons crossing over the reflection.
  - Flanking kelp-swaying shoreline pines and foreground snowy grass tufts (`#e5ffba` / `#fff2d1`).
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps); integer-cycle harmonic breathing (`1x`, `2x`).
- **Interactivity / Audio**: None (silent ambient gallery loop compatible with live polyptych clock sync).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Dawn sky bands, clouds, and wobbly saddle sun.
  2. Distant lavender shoulder ridges.
  3. Twin Maroon Bells peaks with striated rose-taupe/snow couloir bands (subtle independent vertical breathing).
  4. Maroon Lake base gradient + out-of-phase inverted peak reflection + translucent horizontal ripple ribbons.
  5. Shoreline snowbank contour, kelp-swaying pines, and foreground snowy grass tufts.
- **Architecture & determinism**: Requires `../../series/mirage-basin/shared` (`Series::MirageBasin`). Deterministic `::Random.new(148_001)`. Combine `Asobi::Art` collections with `.reduce(Asobi.nothing, :+)`.
- **Frame budget**: `12.0s * 30 = 360` frames.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 148-mirage-maroon-bells --at 0 --force` and `--at 3.0 --force`
  - Framing & safe zones: Twin peaks clearly readable above center with generous sky breathing room; full-bleed water/snow banks leave zero gaps at edges.
  - Contrast & effects: Rose-taupe strata and buttercream snow couloirs separate cleanly against peach sky; reflection drift reads as subtly uncanny without breaking silhouette recognition.
  - Loop seam: Verify `t = 0` and `t = 12.0` match seamlessly across reflection phase, water ripples, and pine sway.

## Export Targets
- [x] Standalone HTML (`bin/export 148-mirage-maroon-bells`)
- [x] Static SVG keyframe (`bin/export 148-mirage-maroon-bells --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Standalone companion to `series/mirage-basin/` (`140–143`), sharing its Dawn palette and `Series::MirageBasin` primitives.
- v2 polish: varied irregular couloir strata and livelier cloud drift.
