# 130 — Granville Inn Golden Dusk

- **Slug**: `130-granville-inn-sunset`
- **Collections**: Architecture, Voxel, Print
- **Series**: Granville, OH — 24 Hours on Broadway
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Golden hour in the **Granville, OH — 24 Hours on Broadway** borderless full-bleed series: a warm locked 3/4 voxel diorama of The Granville Inn (1924) in Tudor Revival sandstone with dark walnut half-timbered gables, steep mossy slate roofs, glowing amber leaded windows, and fiery burnt-orange autumn maples set against a coral-to-apricot Ohio dusk sky with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Golden-dusk sky (`#4b345c` → `#8d4e62` → `#d47458` → `#f0a45e` → `#f7ce7a`), warm Bryn Du sandstone (`#d6b286`), dark walnut half-timbering (`#4d362c`), mossy slate roof (`#43515c`), glowing amber windows (`#f8d268`), fiery autumn maples (`#db6334` / `#e8a836`).
- **Background**: Full-bleed oversized golden-dusk sky (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 13001)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 orthographic diorama (`pitch: 22.0°`, `yaw: 32.0°`, `scale: 17.6`, `origin: [0.0, 62.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Subtle chimney smoke curl drifting upward, gentle warm window-glow pulse, and golden autumn maple leaves drifting quietly across the manor.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 130-granville-inn-sunset`)
- [x] Static SVG keyframe (`bin/export 130-granville-inn-sunset --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/granville-inn-sunset.md` ([Granville, OH — 24 Hours on Broadway](../../ideas/concepts/granville-twenty-four-hours.md)).
- v1: Initial locked 3/4 Tudor Revival sandstone manor with amber windows, chimney smoke curl, autumn maples, and full-bleed `risograph(..., boil: 6)`.
- v2: Visual QA fix — swapped front gable `wedge` facings (`:neg_x` / `:pos_x`) so the mossy slate gable forms a crisp Tudor peak.
