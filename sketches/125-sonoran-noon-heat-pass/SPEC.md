# 125 — Sonoran Noon Heat Pass

- **Slug**: `125-sonoran-noon-heat-pass`
- **Collections**: Desert, Botanical, Voxel, Print, Motion
- **Series**: Sonoran 24 Hours
- **Created**: 2026-12-30
- **Status**: Active

## Concept
High noon in the **Sonoran 24 Hours** borderless full-bleed 3D series: a sun-baked desert canyon island of stepped ochre-and-sandstone peaks and a proud grove of multi-armed voxel saguaros rotates smoothly beneath a blazing pale sky aqua zenith and overhead cream sun. Tactile ~5 fps `risograph` `boil: 6` shimmer gives crisp overhead shadows warm printmaking life.

## Visual Direction
- **Palette**: Bleached high-noon sky aqua (`#5db2bc` → `#7bc7ce` → `#9fd6d6` → `#c8e0d6` → `#e8e4cc` → `#f6dfc1`), pale ochre & sandstone peaks, vibrant olive-sage saguaros, crisp warm-slate shadows (`#354d52`), and blazing butter-cream overhead sun (`#fff4cf`).
- **Background**: Full-bleed oversized aqua-to-sand sky bands (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 12501)`.

## Motion / Object-to-Art Design
- **Camera**: Smooth 360° orthographic turntable (`yaw = 40.0 + 360.0 * t`, breathing `pitch = 24.0 + 3.0 * sin(TAU * t)`, `scale: 18.2`, `origin: [0.0, 56.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Full 360° orbit, drifting pale desert cumulus pills, and gentle overhead heat-shimmer pulse.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 125-sonoran-noon-heat-pass`)
- [x] Static SVG keyframe (`bin/export 125-sonoran-noon-heat-pass --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/sonoran-noon-heat-pass.md` ([Sonoran 24 Hours](../../ideas/concepts/sonoran-twenty-four-hours.md)).
- v1: Initial build with rotating 3D bleached-aqua desert island, saguaros, drifting cumulus pills, and full-bleed `risograph(..., boil: 6)`.
- v2: Sculpted distinct wide Monument-Valley flat-topped mesa plateau + detached sentinel butte with sloped `wedge` edge.
