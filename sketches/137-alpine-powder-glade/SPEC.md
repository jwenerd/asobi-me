# 137 — Powder Glade Turntable

- **Slug**: `137-alpine-powder-glade`
- **Collections**: Winter, Voxel, Print, Motion
- **Series**: Alpine Lift Press
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Part of the **Alpine Lift Press** borderless full-bleed voxel ski series: a sculpted octagonal alpine snow knoll rotating smoothly through a full 360° turntable, dotted with stepped frosted evergreens, rocky slate outcrops, crisp ice-blue carved S-turn ski tracks, and gently drifting snowfall against a pale golden-blue winter sky with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Crisp winter morning sky (`#4e89ba` → `#85b6d8` → `#c4dce8` → `#f4ecd8`), bright snow (`#ffffff` / `#e8f2fa` / `#9ab3cc`), deep spruce (`#2f614f` / `#4f846b`), cool ice-blue carve tracks (`#78b2d6`), slate outcrops (`#627282`).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 13701)`.

## Motion / Object-to-Art Design
- **Camera**: Smooth 360° orthographic turntable (`yaw = 32.0 + 360.0 * t`, breathing `pitch = 23.0 + 3.0 * sin(TAU * t)`, `scale: 18.2`, `origin: [0.0, 56.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Full 360° knoll orbit + two-layer drifting pixel snowfall.

## Export Targets
- [x] Standalone HTML (`bin/export 137-alpine-powder-glade`)
- [x] Static SVG keyframe (`bin/export 137-alpine-powder-glade --at 4.0`)

## Notes & Iterations
- Concept origin: `ideas/concepts/alpine-lift-press.md`.
- v1: Initial 360° rotating snow knoll with frosted evergreens, carved ice-blue S-turn ski tracks, slate boulders, and pixel snowfall with full-bleed `risograph(..., boil: 6)`.
