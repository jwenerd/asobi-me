# 66 — Sumi-e Bamboo & Red Seal Study

- **Slug**: `66-sumi-wash-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Traditional ink-wash study crafted for the animated `:sumi_wash` preset (`stock: :washi`, `pooling: 0.62`, `bloom: 0.58`, `granulation: 0.68`, `tooth: 0.58`, `boil: 4`): graded charcoal sumi culms, calligraphic bamboo leaves, misty mountain washes, and a vivid vermilion hanko seal rest on warm handmade kozo washi with subtle 7.5 fps hand-painted boil.

## Visual Direction
- **Palette**: Warm kozo washi (`#EFE6D4`), deep sumi ink (`#1D2024`), medium ink (`#3E4349`), dilute mist grey (`#787D82`), vermilion hanko seal (`#C8372D`)
- **Background**: `canvas_effect: :sumi_wash` (`:washi` `#EFE6D4` handmade paper)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects.resolve(:sumi_wash)` (`stock: :washi`, `pooling: 0.62`, `bloom: 0.58`, `granulation: 0.68`, `tooth: 0.58`, `aging: 0.28`, `boil: 4`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects::Watercolor`, `Studio::Geometry.world_path`, `Studio::Geometry.tapered_ribbon`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Dilute sumi mountain ridge wash and drifting horizontal ink mist
  - Three swaying segmented bamboo culms with dark calligraphic node joints and pointed leaf clusters
  - Two drifting ink bamboo leaves and a crisp vermilion square hanko artist seal
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 6601`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 66-sumi-wash-study`)
- [x] Static SVG (`bin/export 66-sumi-wash-study`)
