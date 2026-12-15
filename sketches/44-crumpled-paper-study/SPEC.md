# 44 — Crumpled Paper Study

- **Slug**: `44-crumpled-paper-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Architectural drafting grid and folded origami kite geometry built to inspect the `:crumpled_paper` preset (`cream` stock with deep `0.70` crease relief and `0.20` subtle aging). Parallel drafting lines and crisp diagonal folds highlight how heavy crease ridges physically warp ink strokes.

## Visual Direction
- **Palette**: Dark ink (`#1C1A18`), vermilion (`#C94A34`), slate blue (`#4B6478`)
- **Background**: `canvas_effect: :crumpled_paper` (`#F5EFE4` cream stock)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:crumpled_paper)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.world_path`, `Studio::Geometry.rotate_point`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Architectural parallel drafting grid and diagonal reference axes
  - Breathing and gently tilting folded origami kite in slate blue and vermilion (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 4401`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 44-crumpled-paper-study`)
- [x] Static SVG (`bin/export 44-crumpled-paper-study`)
