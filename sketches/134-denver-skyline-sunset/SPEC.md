# 134 — Cash Register Alpenglow

- **Slug**: `134-denver-skyline-sunset`
- **Collections**: Architecture, Space, Voxel, Print
- **Series**: Denver, CO — 24 Hours in the Mile High City
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Golden dusk in the **Denver, CO — 24 Hours in the Mile High City** borderless full-bleed series: Denver's iconic curved-crown **Wells Fargo Center ("Cash Register Building")** stands proudly beside stepped slate-glass downtown skyscrapers against purple-coral Front Range mountain peaks and a fiery marigold sunset with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Front Range alpenglow (`#35234a` → `#552e56` → `#6d385c` → `#9e4858` → `#bf5456` → `#eb8546` → `#f7c55e`), curved white Cash Register concrete (`#f4efe4` / `#c2bbc4`), slate-teal glass towers (`#3e5c70` / `#5a7c8c`), distant purple peaks (`#6a4969`), warm amber office windows (`#f9d66e`), crimson spire beacons (`#f04848`).
- **Background**: Full-bleed oversized alpenglow sky + Front Range ridge silhouette (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 13401)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 orthographic skyline diorama (`pitch: 18.0°`, `yaw: 28.0°`, `scale: 17.8`, `origin: [0.0, 68.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Slow pulsing crimson aviation beacons, gently breathing amber office lights, and drifting alpenglow cloud ribbons.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 134-denver-skyline-sunset`)
- [x] Static SVG keyframe (`bin/export 134-denver-skyline-sunset --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/denver-skyline-sunset.md` ([Denver, CO — 24 Hours in the Mile High City](../../ideas/concepts/denver-twenty-four-hours.md)).
- v1: Initial locked 3/4 voxel Denver skyline with curved-crown Cash Register Building, Front Range alpenglow peaks, aviation beacon, and full-bleed `risograph(..., boil: 6)`.
- v2: Visual polish — added warm glowing 2×2 amber office windows to the front teal midrise tower.
