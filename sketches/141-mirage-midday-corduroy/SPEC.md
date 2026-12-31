# 141 — Mirage Midday Corduroy

- **Slug**: `141-mirage-midday-corduroy`
- **Collections**: Winter, Psychedelic, Surreal, Motion
- **Series**: Mirage Basin
- **Created**: 2026-12-30
- **Status**: Active

## Concept
High noon turns a classic wide groomed cruiser into a hypnotic field of buttercream and mint ribbons beneath a crisp periwinkle sky. Orange slalom gates punctuate the fall line while a lone skier carves clean turns down the center—yet the corduroy furrows subtly breathe laterally like calm ocean swells, causing the skier's carving wake to curl briefly uphill in soft mirage arcs.

## Visual Direction
- **Palette**: Bright pastel-acid midday ramp — periwinkle sky `#8ea8ff` fading to airy sky-blue `#c8dcff`, blinding buttercream highlights `#fff9df`, crisp mint shadow grooves `#9ee8cf`, soft aqua-lavender mid-bands `#b9d2ff`, deep violet-indigo gate shadows `#4c438a`, vivid tangerine slalom gates `#ff7a2f`, and a cobalt/coral skier silhouette (`#2d3173`, `#ff5d73`).
- **Background**: High-key crisp periwinkle-to-ice-blue sky band occupying the top ~26% of the frame behind a softly undulating distant ridge line.
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed borderless; perspective corduroy run fans from a slightly off-center upper saddle down past the bottom edge).
- **Texture / Effects**: Clean vector (`canvas_effect:` none, zero boil); rhythmic alternating corduroy ribbon widths create natural optical shimmer without harsh strobe.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: Shared `Series::MirageBasin` wavy terrain builder and perspective fall-line rib generator (`world_path`), crisp tapered slalom poles with fluttering triangular panels, and a compact articulated carving skier helper.
- **Layers / Systems**:
  - Periwinkle sky with a few smooth, flattened lenticular cloud ribbons drifting slowly sideways.
  - Distant wavy snow ridges framing the upper saddle where the cruiser drops into view.
  - Perspective corduroy field: ~18–22 curved vertical/diagonal ribbon bands fanning toward the foreground, shaded alternating buttercream/mint/pale-periwinkle, each displaced by a slow traveling transverse sine wave so the slope breathes like silk swells.
  - Alternating tangerine and periwinkle-violet slalom gates anchored directly onto the moving corduroy surface, swaying subtly with the wave slope.
  - Hero lone skier looping smoothly down an S-curve corridor between gates (re-emerging cleanly from the upper saddle or cycling gracefully across a seamless phase loop—e.g. two staggered skier passes timed at half-loop separation so the slope is always active and seamless).
  - Persistent wavy ribbon wake trailing behind the skier, subtly inheriting the terrain's lateral swell so old segments bend slightly uphill.
  - Side snow-bank borders with tiny soft-violet pines framing left and right edges.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps). Two evenly spaced seamless passes or one full periodic S-turn cycle with integer-cycle wave breathing (`1x`, `2x` per loop).
- **Interactivity / Audio**: None (silent ambient gallery loop compatible with live polyptych clock sync).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Periwinkle sky bands and slow flat lenticular clouds.
  2. Distant ridge silhouettes framing the top saddle.
  3. Full-bleed breathing corduroy ribbon field (alternating buttercream & mint curved strips).
  4. Side edge banks and miniature violet-tinted pines.
  5. Soft curved carving wakes inheriting the lateral terrain wave.
  6. Slalom gates with angled violet shadows and fluttering panels.
  7. Hero carving skier(s) aligned tangentially to the S-curve path with leaning body angle.
- **Architecture & determinism**: Requires `../../lib/studio` and `../../series/mirage-basin/shared` (`Series::MirageBasin`). Deterministic `::Random.new(141_002)`; combine `Asobi::Art` collections via `.reduce(:+)` / `.sum(Asobi.nothing)`.
- **Frame budget**: `12.0s * 30 = 360` frames.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 141-mirage-midday-corduroy --at 3.0 --force` and `--at 6.0 --force`
  - Framing & safe zones: Corduroy fan fills the full lower 74% with no exposed gaps at corners during max lateral swell.
  - Contrast & effects: Tangerine gates and dark indigo skier read instantly against bright buttercream/mint stripes; avoid moiré flicker by keeping ribbon thickness well above 4px in foreground.
  - Loop seam: Verify `t = 0` and `t = 12.0` match seamlessly for wave phase, cloud drift, and skier position/wake.

## Export Targets
- [x] Standalone HTML (`bin/export 141-mirage-midday-corduroy`)
- [x] Static SVG keyframe (`bin/export 141-mirage-midday-corduroy --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Second plate in `series/mirage-basin/`; shifts temperature from warm peach dawn to bright crisp midday periwinkle while introducing lateral corduroy wave motion.
- Spec created via `series-grill`.
- v1 built & polished via `series-build` (curved saddle crest, inward framing trail pines, warm-edged carving wake glow, real-valued saddle clamp past `v = 1.0`).
- v1.1: layered slalom gate shadows & base dots underneath skiers/wakes.
- v1.2: upgraded wake to cycling OKLab **Prismatic Slipstream** gradient ribbon (`Series::MirageBasin.gradient_ribbon`).
