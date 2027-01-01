# 150 — Mirage Kebler Aspens

- **Slug**: `150-mirage-kebler-aspens`
- **Collections**: Winter, Psychedelic, Surreal, Motion, Colorado
- **Created**: 2027-01-01
- **Status**: Active

## Concept
A hushed high-country aspen grove in early winter where slender white-barked trunks rise in rhythmic vertical stripes out of deep, curving pastel snowdrifts scattered with fallen amber leaves. As golden dusk washes the sky, the trunks flex slowly out of phase like underwater reeds while a handful of golden leaves hover and drift gently *upward* in lazy harmonic arcs.

## Visual Direction
- **Palette**: Golden-dusk bridge between **Chapter 1 — Dawn** (`140`) and **Chapter 3 — Alpenglow** (`142`): sky `#6f5ca8` → `#cabcf4` → `#ffd6c4` → `#ffb898`; snow drifts `#fff2d1`, `#cabcf4`, `#aeead5`, `#6f5ca8`; pale aspen bark `#efe4ff` / `#fff4d4` with dark eye-knots `#3f3569` / `#5c518f`; golden-tangerine leaves `#ffd166`, `#ff9157`, `#ff7426`.
- **Background**: Soft violet-to-apricot dusk sky bands glowing cleanly behind the vertical rhythm of aspen trunks.
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed borderless; layered foreground-to-background forest depth with balanced open breathing spaces).
- **Texture / Effects**: Clean vector (`canvas_effect:` none, zero boil); subtle ground leaf speckles and translucent lavender trunk shadows.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Series::MirageBasin` (`sky_bands`, `terrain_ribbon`, `contour_band`, `cloud_wisp`) + curved tapered white-bark aspen trunk helper with eye-knot dashes.
- **Layers / Systems**:
  - Golden-dusk sky bands glowing behind faint distant ridge silhouettes.
  - Back-plane lavender aspen trunks flexing softly out of phase.
  - Layered undulating snowdrift bands (`#fff2d1` / `#aeead5` / `#cabcf4`) with scattered resting gold/tangerine leaf dots.
  - Hero midground & foreground white-barked aspen trunks swaying smoothly like kelp with subtle upper golden leaf canopy clusters.
  - 14–18 floating golden leaves gliding calmly *upward* along looping sinusoidal arcs instead of falling.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps); smooth integer-cycle sway and wrapped upward leaf motion.
- **Interactivity / Audio**: None (silent ambient gallery loop compatible with live polyptych clock sync).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Golden-dusk sky bands and distant ridge silhouette.
  2. Far-plane muted lavender swaying aspen trunks.
  3. Rolling snowdrift ribbons with subtle resting autumn leaf accents.
  4. Midground & foreground white-barked kelp-swaying aspen trunks with knot marks and sparse golden crown clusters.
  5. Floating golden leaves drifting gently upward across the scene.
- **Architecture & determinism**: Requires `../../series/mirage-basin/shared` (`Series::MirageBasin`). Deterministic `::Random.new(153_002)`. Combine `Asobi::Art` collections with `.reduce(Asobi.nothing, :+)`.
- **Frame budget**: `12.0s * 30 = 360` frames.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 150-mirage-kebler-aspens --at 0 --force` and `--at 6.0 --force`
  - Framing & safe zones: Trunk spacing creates a clean rhythmic vertical pattern without crowding the foreground snowdrifts.
  - Contrast & effects: Pale `#fff4d4` / `#efe4ff` trunks read distinctly against `#6f5ca8` upper sky and `#cabcf4` snow troughs; rising amber leaves pop cleanly.
  - Loop seam: Verify `t = 0` and `t = 12.0` match seamlessly across trunk sway, snow drift phase, and upward leaf wrap.

## Export Targets
- [x] Standalone HTML (`bin/export 150-mirage-kebler-aspens`)
- [ ] Static SVG keyframe (`bin/export 150-mirage-kebler-aspens --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Standalone companion to `series/mirage-basin/` (`140–143`), bridging Dawn and Alpenglow palettes. Renumbered from `153`.
- v2 polish: organic horizontal botanical aspen crowns, jittered bark eye-knots, and warmer lower rising leaves.
