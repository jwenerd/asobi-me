# 152 — Mirage Willow Moose

- **Slug**: `152-mirage-willow-moose`
- **Collections**: Winter, Psychedelic, Surreal, Motion, Colorado
- **Created**: 2027-01-01
- **Status**: Active

## Concept
Early morning light spills across an unnamed high-country willow flat in the Colorado Rockies. A lone female moose (cow) stands calmly ankle-deep in a snow-rimmed creek bordered by undulating drifts and distant layered spruce—while bare winter willow stems sway out of phase like underwater kelp and soft concentric creek ripples glide *inward* toward her legs instead of radiating away.

## Visual Direction
- **Palette**: Locked **Chapter 1 — Dawn** (`140`) ramp + willow extension: sky `#bcc2f5` → `#e8cfe6` → `#ffd6c4` → `#ffb898`; snowbanks `#fff2d1`, `#aeead5`, `#c2efe0`, `#cabcf4`; creek water `#b8afe8` / `#8ea8ff` / `#aeead5`; willow stems `#6e5aa8` / `#c96f6b`; cow moose silhouette `#3f3569` with subtle `#ffd6c4` back-rim; breath mist `#fff5dc`; sun halo `#fff0d1` / `#ff9157`.
- **Background**: Soft OKLab dawn sky bands with a gentle low sun halo behind distant rounded peaks.
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed borderless; cow moose profile anchored slightly right-of-center in midground creek).
- **Texture / Effects**: Clean vector (`canvas_effect:` none, zero boil); subtle translucent inward-moving ripple rings around the moose's legs.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Series::MirageBasin` (`sky_bands`, `terrain_ribbon`, `contour_band`, `wobbly_sun`, `swaying_pine`) + clean vector moose-cow profile (long legs, high shoulder hump, broad muzzle, gentle ears, zero antlers) + curved swaying willow stems.
- **Layers / Systems**:
  - Dawn sky bands and soft wobbling low sun halo.
  - Distant pale lavender mountain ridge and soft spruce treeline.
  - Layered snowbanks framing a wide curving frozen-edge creek basin.
  - Concentric translucent ripple ovals contracting *inward* toward the moose's ankles.
  - Hero female moose cow standing calmly with subtle breathing head nod and floating wobbling buttercream breath-mist pill.
  - Flanking slender bare willow stems swaying slowly out of phase like kelp.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps); smooth integer-cycle ripples (`2x`), willow sway (`1x`), and gentle head/breath cycle (`1x`).
- **Interactivity / Audio**: None (silent ambient gallery loop compatible with live polyptych clock sync).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Dawn sky bands and wobbling sun halo.
  2. Distant lavender ridges and muted spruce silhouettes.
  3. Midground snowbank contours and curving creek surface.
  4. Inward-gliding concentric water ripple rings.
  5. Hero female moose cow silhouette (with subtle `#ffd6c4` dawn rim highlight) + lingering breath-mist pill.
  6. Foreground snow lip and kelp-swaying bare willow stems.
- **Architecture & determinism**: Requires `../../series/mirage-basin/shared` (`Series::MirageBasin`). Deterministic `::Random.new(156_001)`. Combine `Asobi::Art` collections with `.reduce(Asobi.nothing, :+)`.
- **Frame budget**: `12.0s * 30 = 360` frames.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 152-mirage-willow-moose --at 0 --force` and `--at 6.0 --force`
  - Framing & safe zones: Unmistakable moose cow silhouette (distinct shoulder hump, long legs, broad snout, **no antlers**) pops clearly against bright `#fff2d1` / `#aeead5` snow & creek.
  - Contrast & effects: Bare willow stems frame edges without hiding the moose's face or legs.
  - Loop seam: Verify `t = 0` and `t = 12.0` match seamlessly across inward ripples, breath mist, and willow sway.

## Export Targets
- [x] Standalone HTML (`bin/export 152-mirage-willow-moose`)
- [ ] Static SVG keyframe (`bin/export 152-mirage-willow-moose --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Standalone companion to `series/mirage-basin/` (`140–143`), sharing its Dawn palette. Renumbered from `156`.
- v2 polish: articulated tapered legs, rounder cow ears, bowed willows, grounded horizon pines, and tinted breath mist.
