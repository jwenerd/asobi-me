# 128 — Broadway Morning & St. Luke's

- **Slug**: `128-granville-st-lukes-morning`
- **Collections**: Architecture, Voxel, Print
- **Series**: Granville, OH — 24 Hours on Broadway
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Morning in the **Granville, OH — 24 Hours on Broadway** borderless full-bleed series: a locked 3/4 voxel vignette of St. Luke's Episcopal Church (1837), showcasing its crisp cream-white Greek Revival temple, monumental Doric columns, sandstone foundation, brick village sidewalk, and leafy green shade trees beneath a fresh central Ohio morning sky with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Crisp morning blue-to-cream sky (`#6ca6d4` → `#9ec9e6` → `#dbe9ec` → `#f7ecd4`), warm cream clapboard (`#f7f2e6`), Ohio sandstone foundation (`#d8b896`), muted slate roof (`#526470`), red-brown brick sidewalk (`#b8634a`), lush morning shade trees (`#5c8d56` / `#78ab64`).
- **Background**: Full-bleed oversized morning sky (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 12801)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 orthographic diorama (`pitch: 22.0°`, `yaw: 33.0°`, `scale: 17.5`, `origin: [0.0, 62.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Breathing morning sun glow, slow-drifting soft clouds, and delicate falling morning leaf specks.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 128-granville-st-lukes-morning`)
- [x] Static SVG keyframe (`bin/export 128-granville-st-lukes-morning --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/granville-st-lukes-morning.md` ([Granville, OH — 24 Hours on Broadway](../../ideas/concepts/granville-twenty-four-hours.md)).
- v1: Initial locked 3/4 Greek Revival voxel vignette with Doric columns, sandstone base, brick sidewalk, shade trees, and full-bleed `risograph(..., boil: 6)`.
- v2: Visual QA fix — swapped roof pediment `wedge` facings (`:neg_x` / `:pos_x`) so the slate roof forms a crisp classic Greek Revival A-gable.
