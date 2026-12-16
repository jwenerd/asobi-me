# 82 — Craft & Botanical Basket Study

- **Slug**: `82-craft-botanical-basket-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-16
- **Status**: Active

## Concept
A tactile studio still life uniting `:cardboard_fluted`, `:wicker_woven`, and `:moss_botanical`: rotated corrugated craft cardboard panels frame a swaying woven wicker planter overflowing with a seam-free compound `stage.with_material(...)` botanical moss mound.

## Visual Direction
- **Palette**: Craft cream (`#F4EFE6`), corrugated kraft, warm wicker (`#C6935B`), botanical moss greens, charcoal ink (`#3A2D22`)
- **Background**: `#F4EFE6`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Textures**: `:cardboard_fluted`, `:wicker_woven`, `:moss_botanical`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.texture`, `Stage#rect`, `Stage#path`, `Stage#with_material`, `animate(every: 5.0)`
- **Motion / Loop duration**: `5.0s` seamless loop (`150` frames at 30 fps, `SEED = 8201`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 82-craft-botanical-basket-study`)
- [x] Static SVG (`bin/export 82-craft-botanical-basket-study`)
