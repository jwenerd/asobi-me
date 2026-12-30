# 129 — Buxton Inn Midday Porch

- **Slug**: `129-granville-buxton-inn-noon`
- **Collections**: Architecture, Voxel, Print
- **Series**: Granville, OH — 24 Hours on Broadway
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Midday in the **Granville, OH — 24 Hours on Broadway** borderless full-bleed series: a bright, cheerful locked 3/4 voxel diorama of Ohio's historic Buxton Inn (1812), celebrating its iconic red-timbered Federal facade, crisp two-story white-columned front porch, black shuttered windows, flower boxes, and brick sidewalk under a vibrant robin's-egg Ohio sky with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Sunny Ohio blue sky (`#3c95c9` → `#76bce0` → `#bce0ee` → `#eef4e8`), classic Buxton brick-red clapboard (`#b6443a`), crisp porch white (`#f8f4ec`), slate-charcoal shutters & roof (`#3b4652`), vibrant emerald hedges (`#4d8848`), terracotta brick walk (`#c26a52`), marigold & coral window boxes (`#f0b844` / `#ee6d52`).
- **Background**: Full-bleed oversized sunny sky (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 12901)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 orthographic diorama (`pitch: 23.0°`, `yaw: 34.0°`, `scale: 17.6`, `origin: [0.0, 62.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Drifting summer cumulus clouds, gently swaying hanging inn sign accent, and calm sunlit breeze shimmer.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 129-granville-buxton-inn-noon`)
- [x] Static SVG keyframe (`bin/export 129-granville-buxton-inn-noon --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/granville-buxton-inn-noon.md` ([Granville, OH — 24 Hours on Broadway](../../ideas/concepts/granville-twenty-four-hours.md)).
- v1: Initial locked 3/4 Federal inn diorama with two-story white-columned porch, red clapboards, flower boxes, and full-bleed `risograph(..., boil: 6)`.
- v2: Visual QA fix — added pitched slate roof cap on the L-wing and grounded the swaying hanging Buxton sign neatly at the front-right lawn corner.
