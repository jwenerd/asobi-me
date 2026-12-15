# 43 — Aged Paper Study

- **Slug**: `43-aged-paper-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Illuminated celestial astrolabe and manuscript diagram built to inspect the `:aged_paper` preset (`parchment` stock, heavy discoloration `0.55`, moderate crumple `0.35`, and fine fiber grain `0.40`). Iron-gall ink rings, sepia degree ticks, and muted gold astrolabe rings soak naturally into foxed parchment.

## Visual Direction
- **Palette**: Iron-gall ink (`#221912`), sepia (`#5A3D24`), muted gold (`#B88A3B`), sage ink (`#4D5D46`)
- **Background**: `canvas_effect: :aged_paper` (`#E8D9BC` parchment stock)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:aged_paper)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.world_path`, `Studio::Geometry.polar_point`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Double manuscript border, corner diamonds, concentric astrolabe rings, and 36 degree ticks
  - Rotating hexagonal zodiac dial, alidade pointer, orbiting lunar disc, and inner planetary orb (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 4301`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 43-aged-paper-study`)
- [x] Static SVG (`bin/export 43-aged-paper-study`)
