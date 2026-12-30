# 136 — Summit Express Gondola

- **Slug**: `136-alpine-summit-lift`
- **Collections**: Winter, Voxel, Print
- **Series**: Alpine Lift Press
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Part of the **Alpine Lift Press** borderless full-bleed voxel ski series: a crisp 3/4 view of a steep snow-covered peak split by a diagonal steel lift cable carrying vintage alpine-red and mustard-gold gondola cabins climbing smoothly past frosted evergreens toward a tiny summit ski-patrol hut beneath a bright winter sky with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Crisp alpine sky (`#2b7ec4` → `#5ca3dc` → `#9cd0ee` → `#eef5f9`), bright powder snow (`#f7fbff` / `#dceaf5` / `#8eaac7`), dark granite cliff (`#526273`), deep spruce pines (`#2f614f` / `#467d62`), vintage gondola red (`#d9433d`) and mustard (`#f0bc3c`).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 13601)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 orthographic view (`pitch: 20.0°`, `yaw: 24.0°`, `scale: 17.8`, `origin: [0.0, 62.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Gondola cabins traveling steadily along the cable plus light falling snow specks and drifting alpine clouds.

## Export Targets
- [x] Standalone HTML (`bin/export 136-alpine-summit-lift`)
- [x] Static SVG keyframe (`bin/export 136-alpine-summit-lift --at 4.0`)

## Notes & Iterations
- Concept origin: `ideas/concepts/alpine-lift-press.md`.
- v1: Initial locked 3/4 snowy peak, steel lift towers, diagonal cable, gliding red & mustard gondolas, frosted evergreens, and summit patrol hut with full-bleed `risograph(..., boil: 6)`.
