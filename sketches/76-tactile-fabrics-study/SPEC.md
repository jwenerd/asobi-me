# 76 — Tactile Fabrics Study

- **Slug**: `76-tactile-fabrics-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-16
- **Status**: Active

## Concept
Five hanging patchwork swatches waving softly in a studio breeze to demonstrate all five **Fabric & Craft** CC0 textures via `Studio::Materials.texture`: full-color `:denim_twill` with gold dashed stitching, coral-tinted `:linen_woven`, mustard `:knit_yarn`, fuzzy forest `:wool_felt`, and pebbled saddle-brown `:leather_pebbled`.

## Visual Direction
- **Palette**: Warm linen backdrop (`#F5EFE7`), indigo denim, coral linen (`#D97562`), mustard knit (`#E2B14B`), forest felt (`#4A7C59`), saddle leather (`#8C5132`)
- **Background**: `#F5EFE7`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Textures**: `:denim_twill`, `:linen_woven`, `:knit_yarn`, `:wool_felt`, `:leather_pebbled`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.texture`, `Stage#path`, `Stage#rect`, `Stage#polygon`, `stroke_mode: :separate`, `animate(every: 5.0)`
- **Motion / Loop duration**: `5.0s` seamless loop (`150` frames at 30 fps, `SEED = 7601`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 76-tactile-fabrics-study`)
- [x] Static SVG (`bin/export 76-tactile-fabrics-study`)
