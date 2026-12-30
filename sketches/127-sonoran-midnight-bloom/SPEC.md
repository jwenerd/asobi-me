# 127 — Sonoran Midnight Bloom

- **Slug**: `127-sonoran-midnight-bloom`
- **Collections**: Desert, Botanical, Voxel, Print, Motion
- **Series**: Sonoran 24 Hours
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Midnight in the **Sonoran 24 Hours** borderless full-bleed 3D series: silver moonlight washes over stepped violet-slate voxel mountains and a serene grove of deep teal saguaros crowned with tiny pale cream night blossoms. Twinkling pixel stars and a glowing full moon hang over the full-bleed indigo velvet sky as the desert island completes a hushed 360° orbit with gentle `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Velvet indigo night sky (`#10152e` → `#171d3e` → `#1f244c` → `#2d2952` → `#3c3158` → `#49365a`), cool slate-violet mountains with pale lavender-silver tops, deep pine-teal saguaros, luminous cream night-blooms (`#f7efd8`), pale moonlight moon disc (`#f6efd8`), and twinkling ivory/gold pixel stars.
- **Background**: Full-bleed oversized indigo sky bands (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 12701)`.

## Motion / Object-to-Art Design
- **Camera**: Smooth 360° orthographic turntable (`yaw = 32.0 + 360.0 * t`, breathing `pitch = 21.0 + 3.0 * sin(TAU * t)`, `scale: 18.2`, `origin: [0.0, 58.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Tranquil 360° orbit, staggered pixel-star twinkles, breathing moon halo, and softly blooming pale cream crown blossoms on the hero saguaro.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 127-sonoran-midnight-bloom`)
- [x] Static SVG keyframe (`bin/export 127-sonoran-midnight-bloom --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/sonoran-midnight-bloom.md` ([Sonoran 24 Hours](../../ideas/concepts/sonoran-twenty-four-hours.md)).
- v1: Initial build with rotating 3D moonlit indigo desert grove, blooming pale cream saguaros, pixel stars, and full-bleed `risograph(..., boil: 6)`.
- v2: Sculpted distinct curved crescent ridge of sloped `wedge` peaks cradling the blooming saguaro grove under the moon.
