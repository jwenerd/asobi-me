# 138 — A-Frame Base Lodge

- **Slug**: `138-alpine-aframe-lodge`
- **Collections**: Winter, Architecture, Voxel, Print
- **Series**: Alpine Lift Press
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Part of the **Alpine Lift Press** borderless full-bleed voxel ski series: a cozy locked 3/4 alpine diorama showcasing a steep-pitched timber A-frame ski chalet nestled into snowdrifts beside a glowing outdoor stone firepit, upright red & teal skis leaning on the deck, warm amber loft windows, and a pale chimney smoke curl rising into crisp coral-indigo alpenglow dusk with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Alpine alpenglow dusk (`#272d4e` → `#4a3c63` → `#8a546a` → `#d47a66` → `#f5be8e`), bright dusk-lit snow (`#f5f2f5` / `#cbd5e6` / `#7d8ea8`), cedar A-frame timber (`#a66d46` / `#7d4f32`), charcoal slate pitched roof with snow trim (`#3c4754` / `#f7fbff`), glowing amber chalet windows (`#f9d66e`), crackling firepit embers (`#ff6e3a` / `#ffe078`), deep frosted pines (`#2f5e4e`).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 13801)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 orthographic diorama (`pitch: 22.0°`, `yaw: 30.0°`, `scale: 17.8`, `origin: [0.0, 62.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Flickering cozy firepit ember pulse, rising chimney smoke curl, soft breathing amber window glow, and sparse falling dusk snowflakes.

## Export Targets
- [x] Standalone HTML (`bin/export 138-alpine-aframe-lodge`)
- [x] Static SVG keyframe (`bin/export 138-alpine-aframe-lodge --at 4.0`)

## Notes & Iterations
- Concept origin: `ideas/concepts/alpine-lift-press.md`.
- v1: Initial locked 3/4 timber A-frame chalet with glowing windows, leaning skis, stone firepit, chimney smoke curl, and full-bleed `risograph(..., boil: 6)`.
- v2: Visual QA fix — closed center ridge gap between snow-capped A-frame roof wedges, trimmed timber core neatly inside eaves, and seated chimney solidly into the back roof slope.
