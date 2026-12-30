# 124 — Sonoran Dawn Ridge

- **Slug**: `124-sonoran-dawn-ridge`
- **Collections**: Desert, Botanical, Voxel, Print, Motion
- **Series**: Sonoran 24 Hours
- **Created**: 2026-12-30
- **Status**: Active

## Concept
First light in the **Sonoran 24 Hours** borderless full-bleed 3D series: a sculpted desert ridge island carrying stepped mauve-lavender peaks and three proud multi-armed voxel saguaro cacti rotates smoothly through a full 360° orbit beneath a rose-peach dawn sky. Hand-pulled `risograph` grain with `boil: 6` lends warm ~5 fps zine shimmer across the entire edge-to-edge print.

## Visual Direction
- **Palette**: Rose-lavender dawn sky (`#3f355c` → `#63486e` → `#8a5b7a` → `#be7577` → `#df937a` → `#f4cfa0`), pale dusty sage saguaros with warm apricot highlights, muted mauve-slate mountain tiers, and cool plum-indigo shadows (`#2b223e`).
- **Background**: Full-bleed oversized dawn sky bands (zero border, zero margin).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 12401)`.

## Motion / Object-to-Art Design
- **Camera**: Smooth 360° orthographic turntable (`yaw = 25.0 + 360.0 * t`, breathing `pitch = 20.0 + 3.5 * sin(TAU * t)`, `scale: 18.0`, `origin: [0.0, 56.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Subtle breathing sunrise halo, gentle drifting dawn mist ribbons across the horizon, and full 360° desert ridge rotation.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 124-sonoran-dawn-ridge`)
- [x] Static SVG keyframe (`bin/export 124-sonoran-dawn-ridge --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/sonoran-dawn-ridge.md` ([Sonoran 24 Hours](../../ideas/concepts/sonoran-twenty-four-hours.md)).
- v1: Initial build with rotating 3D desert island, stepped peaks, 3 multi-armed saguaros, and full-bleed `risograph(..., boil: 6)`.
- v2: Sculpted distinct sweeping triple-peak eastern saddle with sloped `wedge` shoulders catching sunrise.
