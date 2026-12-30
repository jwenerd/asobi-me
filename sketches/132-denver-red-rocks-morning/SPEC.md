# 132 — Red Rocks First Light

- **Slug**: `132-denver-red-rocks-morning`
- **Collections**: Desert, Architecture, Voxel, Print
- **Series**: Denver, CO — 24 Hours in the Mile High City
- **Created**: 2026-12-30
- **Status**: Active

## Concept
First light in the **Denver, CO — 24 Hours in the Mile High City** borderless full-bleed series: a locked 3/4 voxel vignette of Red Rocks Amphitheatre with towering angled crimson-sandstone monoliths cradling stepped amphitheater benches, evergreen foothills pines, and a crisp rose-apricot sunrise sky with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Foothills dawn sky (`#3e3860` → `#63486e` → `#9a6074` → `#cf7a6e` → `#f4be8a` → `#fce2ad`), deep crimson-terracotta monoliths (`#b84b3b` / `#d4694a`), warm timber-sandstone tiers (`#c7a484`), dark foothills pines (`#335444`).
- **Background**: Full-bleed oversized dawn sky (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 13201)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 orthographic diorama (`pitch: 22.0°`, `yaw: 24.0°`, `scale: 17.6`, `origin: [0.0, 62.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Breathing morning sun halo, gentle drifting dawn clouds, and soft shimmering stage-edge lights.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 132-denver-red-rocks-morning`)
- [x] Static SVG keyframe (`bin/export 132-denver-red-rocks-morning --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/denver-red-rocks-morning.md` ([Denver, CO — 24 Hours in the Mile High City](../../ideas/concepts/denver-twenty-four-hours.md)).
- v1: Initial locked 3/4 voxel Red Rocks Amphitheatre with angled crimson monoliths, stepped seating, foothills pines, stage lights, and full-bleed `risograph(..., boil: 6)`.
