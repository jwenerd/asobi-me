# 142 — Mirage Alpenglow Bowl

- **Slug**: `142-mirage-alpenglow-bowl`
- **Collections**: Winter, Psychedelic, Surreal, Motion
- **Series**: Mirage Basin
- **Created**: 2026-12-30
- **Status**: Active

## Concept
An open above-treeline alpine powder bowl catches the last vivid sweep of alpenglow below an oversized low sun. Two tiny skiers drop in together, carving synchronized liquid S-turns across layered rose, tangerine, and violet snow contours. Long after they pass, the sun disk continues to ripple outward in soft concentric rings and their fresh powder tracks keep undulating across the slope like wakes pulled through warm honey.

## Visual Direction
- **Palette**: Electric pastel-acid alpenglow ramp — coral-violet upper sky `#8a56ac` to tangerine horizon `#ff884d`, melting buttercream sun `#ffea9f`, sunlit rose-peach crests `#ffb3a7`, warm apricot transitions `#ff9671`, cool periwinkle mid-bowl `#9e95e8`, deep violet-plum troughs `#4d2d73`, and crisp mint/cream ski tracks (`#b8f5dc`, `#fff2cf`) with bold dark-plum/tangerine skier silhouettes.
- **Background**: Wide layered twilight-to-tangerine horizon gradient occupying the upper ~32%, anchored by an oversized low sun whose edges gently breathe in 3–4 translucent concentric bands.
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed borderless; sweeping concave bowl arcs wrap across the entire frame to pull focus toward the central S-turn corridor).
- **Texture / Effects**: Clean vector (`canvas_effect:` none, zero boil); soft translucent sun-reflection sheen bands drifting across the snow hollows.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: Shared `Series::MirageBasin` concave bowl contour ribbons, layered sun-halo rings, tapered ribbon wake helper (`Studio::Geometry.tapered_ribbon` with `caps: :both` or smooth closed ribbon), and synchronized tiny skier silhouettes with subtle powder-plume puffs.
- **Layers / Systems**:
  - Coral-violet to tangerine sky with a large low sun disk wobbling in subtle organic harmonic rings (zero harsh distortion—dreamy liquid lens feel).
  - Far serrated-yet-softened alpine amphitheater ridge silhouettes catching bright buttercream rim highlights.
  - 7–8 sweeping concave powder-bowl snow bands descending toward the bottom edge; harmonic vertical breathing ripples softly outward from the bowl's center.
  - Subtle twin sun-reflection pools shimmering in the mid-bowl troughs (the quiet "slightly off" reflection behavior).
  - Two synchronized S-turn ribbon tracks etched across the bowl, built from parametric curves whose lateral undulation propagates smoothly downward like honey wakes even behind where the skiers already passed.
  - Two tiny skiers (one mint jacket, one buttercream/coral) riding smoothly down the living ribbon paths, throwing small soft translucent powder spray arcs at each turn apex.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps). Synchronized skiers traverse the visible bowl phase cleanly (multiple staggered loop passes or smooth cyclic wrapping masked cleanly behind the upper lip and below the foreground ridge).
- **Interactivity / Audio**: None (silent ambient gallery loop compatible with live polyptych clock sync).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Alpenglow sky bands (violet → coral → tangerine).
  2. Oversized wobbling sun disk and concentric translucent halo rings.
  3. Distant amphitheater rim peaks with buttercream ridge highlights.
  4. Concave powder bowl contour bands in rose, peach, periwinkle, and deep plum.
  5. Shimmering twin sun-reflection highlights inside snow troughs.
  6. Living undulating mint/buttercream S-turn ribbon tracks.
  7. Pair of tiny carving skiers with subtle translucent turn-apex powder puffs and foreground plum snow lip.
- **Architecture & determinism**: Requires `../../lib/studio` and `../../series/mirage-basin/shared` (`Series::MirageBasin`). Deterministic `::Random.new(142_003)`; combine `Asobi::Art` collections via `.reduce(:+)` / `.sum(Asobi.nothing)`.
- **Frame budget**: `12.0s * 30 = 360` frames.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 142-mirage-alpenglow-bowl --at 3.0 --force` and `--at 6.0 --force`
  - Framing & safe zones: Sun sits harmoniously near upper-center saddle; bowl curves hug left/right frame borders with zero gaps at peak trough motion.
  - Contrast & effects: Mint and buttercream ribbon tracks pop unmistakably against rose/violet troughs; tiny skiers remain legible against both sunlit crests and deep shadows.
  - Loop seam: Verify `t = 0` and `t = 12.0` align cleanly on sun rings, bowl ripples, track waves, and skier phases.

## Export Targets
- [x] Standalone HTML (`bin/export 142-mirage-alpenglow-bowl`)
- [x] Static SVG keyframe (`bin/export 142-mirage-alpenglow-bowl --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Third plate in `series/mirage-basin/`; emotional color peak of the day arc before cooling down into blue-hour dusk.
- Spec created via `series-grill`.
- v1 built & polished via `series-build` (96-step melting sun core, twin golden snow-trough reflection pools, tracks anchored cleanly below the saddle lip).
- v1.1: upgraded twin S-turn tracks to counter-flowing OKLab **Prismatic Slipstream** gradient ribbons (`Series::MirageBasin.gradient_ribbon`).
