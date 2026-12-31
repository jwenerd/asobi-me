# 140 — Mirage Dawn Chairlift

- **Slug**: `140-mirage-dawn-chairlift`
- **Collections**: Winter, Psychedelic, Surreal, Motion
- **Series**: Mirage Basin
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Early morning light spills across a familiar fixed-grip chairlift climbing a diagonal ridge above Mirage Basin. The scene reads like a calm alpine opening bell—pale peach sky, buttercream snow crests, mint and lavender contour bands—until you notice the steel haul cable rippling softly like a slack silk ribbon, one chair quietly riding backward, and the chair shadows drifting slightly ahead of the riders along the breathing slopes.

## Visual Direction
- **Palette**: Pastel-acid dawn ramp — peach zenith `#ffd8c4` to soft apricot `#ffb89a`, buttercream snow crests `#fff4d4`, pale mint mid-slopes `#b9f2dc`, cool lavender ridges `#c9b8f5`, violet trough shadows `#6f5ca8`, slate-violet towers `#443a6e`, muted tangerine accents `#ff8243`, and mint/coral tiny ski jackets (`#38d9a9`, `#ff6b6b`, `#5c7cfa`).
- **Background**: Smooth vertical dawn sky band transitioning from pale periwinkle-lavender top (`#c8c6f2`) through soft peach (`#ffd8c4`) to warm apricot horizon (`#ffb38f`).
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed borderless; diagonal lift spans lower-left to upper-right with breathing room around the top terminal crest).
- **Texture / Effects**: Clean vector (`canvas_effect:` none, zero boil); subtle translucent violet ribbon shadows and soft glowless layered horizon bands.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: Shared `Series::MirageBasin` terrain ribbon builder (`world_path(..., smooth: true, closed: true)`), tapered steel lift towers, hanging 2-seat chairs with tiny ski pairs, and periodic sine phase helpers from `Studio::Ease`.
- **Layers / Systems**:
  - Sky gradient bands with a flat cream-apricot dawn sun arc rising just behind the far ridge (subtle concentric halo rings).
  - 5–6 layered wavy mountain ridge ribbons descending toward the viewer with traveling low-amplitude harmonic phase shifts (crests ripple gently like slow liquid silk).
  - Lift tower silhouettes (far, mid, near) anchored seamlessly to the underlying terrain height function so towers subtly breathe with the ridge beneath them.
  - Haul cable curve spanning tower sheaves with a gentle standing-wave transverse ripple (the "slightly off" slack-string motion).
  - 6–8 looping chairs spaced evenly along the diagonal cable; every 3rd chair faces backward (`mirror_x`), and tiny dangling skis swing lightly out of phase.
  - Projected violet chair shadows on the foreground snow band, offset horizontally ahead of their chair's true projection to heighten the uncanny drift.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps). Chairs advance by an integer number of chair spacings over `12.0s` so the loop closes imperceptibly; all terrain, cable, and sway oscillations use integer cycles (`1x`, `2x`, `3x` per loop).
- **Interactivity / Audio**: None (silent ambient gallery loop compatible with live polyptych clock sync).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Dawn sky bands and gently breathing pastel sun arc.
  2. Distant peak silhouettes and undulating lavender/mint ridge ribbons.
  3. Midground snowfield contour bands with tiny background tree clusters.
  4. Steel lift towers, sheaves, and rippling uphill/downhill haul cables.
  5. Projected drifted violet chair shadows hugging the foreground wave contour.
  6. Ascending/descending fixed-grip chairs (one in three reversed), tiny skiers, and foreground buttercream snow wave.
- **Architecture & determinism**: Requires `../../lib/studio` and `../../series/mirage-basin/shared` (`Series::MirageBasin`). Deterministic `::Random.new(140_001)` for jacket colors/tree placement; combine all `Asobi::Art` arrays with `.reduce(:+)` / `.sum(Asobi.nothing)`.
- **Frame budget**: `12.0s * 30 = 360` frames (well under the `900`-frame cap).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 140-mirage-dawn-chairlift --at 3.0 --force` and `--at 0 --force`
  - Framing & safe zones: Full-bleed edges with zero gap at bottom/sides even at maximum wave trough amplitude; lift line clears corners gracefully.
  - Contrast & effects: Dark slate-violet towers and chairs pop clearly against buttercream/mint ridges; backward chair silhouette is readable on close look without shouting.
  - Loop seam: Verify `t = 0` and `t = 12.0` match seamlessly in chair spacing, cable standing wave, and ridge phase.

## Export Targets
- [x] Standalone HTML (`bin/export 140-mirage-dawn-chairlift`)
- [x] Static SVG keyframe (`bin/export 140-mirage-dawn-chairlift --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Anchor plate for `series/mirage-basin/` — validate `Series::MirageBasin` palette, ribbon geometry, and clean-vector feel here before building plates `141..143`.
- Spec created via `series-grill`.
- v1 built & polished via `series-build` (refined tower shadows/snow collars, aligned cables to orange sheaves, detailed drifted chair shadows, smoother sun rings).
