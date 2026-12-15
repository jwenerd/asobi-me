# 49 — Linen Canvas Study

- **Slug**: `49-linen-canvas-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Painterly mid-century still-life built to inspect the `:linen_canvas` preset (warm `#E6DCCB` linen, `0.65` weave prominence, `1.15` coarse thread scale, `0.50` paint tooth, `0.22` aging, and stretcher-bar framing). Opaque cerulean, terracotta, olive, and ochre shapes reveal anisotropic warp/weft dimples across broad painted planes.

## Visual Direction
- **Palette**: Cerulean (`#3D6080`), terracotta (`#BE5A3E`), olive (`#5E734E`), ochre (`#E0A838`), tabletop (`#C7A984`)
- **Background**: `canvas_effect: :linen_canvas` (`#E6DCCB` linen base)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:linen_canvas)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.arch`, `Studio::Geometry.pill`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Still-life vessels (cerulean pitcher, olive vessel, terracotta bowl, and ochre lemons)
  - Swaying botanical sprig and softly drifting warm sunlight highlight (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 4901`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 49-linen-canvas-study`)
- [x] Static SVG (`bin/export 49-linen-canvas-study`)
