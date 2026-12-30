# 133 — Union Station Midday Plaza

- **Slug**: `133-denver-union-station-noon`
- **Collections**: Architecture, Voxel, Print
- **Series**: Denver, CO — 24 Hours in the Mile High City
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Midday in the **Denver, CO — 24 Hours in the Mile High City** borderless full-bleed series: a locked 3/4 voxel vignette of Denver Union Station in sunny LoDo, showcasing its Beaux-Arts cream limestone pavilion, grand arched windows, flanking red-brick wings, green plaza trees, and rhythmic aqua fountain jets under a bright Colorado blue sky with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Crisp Colorado blue sky (`#2f83c4` → `#64addb` → `#b2ddf0` → `#eef4ed`), cream Beaux-Arts limestone (`#f0e8d8`), historic LoDo red brick (`#a84b3e`), slate-charcoal mansard trim (`#3c4754`), bright aqua fountain tiles (`#48c7c2`), vibrant emerald plaza trees (`#519152`).
- **Background**: Full-bleed oversized sunny sky (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 13301)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 orthographic diorama (`pitch: 20.0°`, `yaw: 22.0°`, `scale: 17.6`, `origin: [0.0, 62.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Rhythmic aqua fountain jet pulses in the plaza and slow drifting high-altitude clouds.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 133-denver-union-station-noon`)
- [x] Static SVG keyframe (`bin/export 133-denver-union-station-noon --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/denver-union-station-noon.md` ([Denver, CO — 24 Hours in the Mile High City](../../ideas/concepts/denver-twenty-four-hours.md)).
- v1: Initial locked 3/4 voxel Union Station Beaux-Arts pavilion, LoDo brick wings, green plaza trees, pulsing aqua fountains, and full-bleed `risograph(..., boil: 6)`.
