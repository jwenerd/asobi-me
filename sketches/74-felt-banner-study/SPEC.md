# 74 — Felt Banner Study

- **Slug**: `74-felt-banner-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Five craft-felt pennants strung along a sagging linen cord over two puffy compound-felt clouds to showcase `Studio::Materials.felt`: heathered wool mottling, short curved quadratic micro-fibers, fuzzy displaced silhouettes (`edge_roughness: 0.35`), and crisp cream embroidery stitching fluttering in a travelling breeze wave.

## Visual Direction
- **Palette**: Soft linen (`#F2ECE4`), forest green (`#4A7C59`), mustard (`#D49B35`), terracotta (`#C65D47`), dusty rose (`#C27B86`), slate blue (`#4D6B8A`), cream felt (`#F9F6F0`)
- **Background**: `#F2ECE4`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Materials**: `Studio::Materials.felt` (individual pennants + compound `with_material` clouds)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.felt`, `Stage#polygon`, `Stage#with_material`, `Studio::Geometry.world_path`, `animate(every: 5.0)`
- **Motion / Loop duration**: `5.0s` seamless loop (`150` frames at 30 fps, `SEED = 7401`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 74-felt-banner-study`)
- [x] Static SVG (`bin/export 74-felt-banner-study`)
