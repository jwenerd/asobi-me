# 41 — Woven Canvas Study

- **Slug**: `41-woven-canvas-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Mid-century color-field and botanical painting study built to stress-test `Studio::Effects::Canvas`: bold opaque acrylic/oil shapes in cobalt, cadmium ochre, burnt sienna, and sage sit atop primed linen weave with anisotropic warp/weft normal-map lighting, paint-on-tooth edge displacement, top weave specular dimples, and subtle stretcher-bar framing.

## Visual Direction
- **Palette**: Cobalt (`#2E5283`), cadmium ochre (`#DDA13B`), burnt sienna (`#B94E35`), sage (`#5B7A5E`), dark umber (`#33261D`)
- **Background**: `Studio::Effects.canvas(fabric: :linen, weave: 0.6, tooth: 0.5, frame: :stretcher, aging: 0.2, seed: 4101)` (`#E6DCCB` linen base)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects::Canvas` hybrid SVG pipeline (orthogonal warp/weft `feTurbulence` + `feDiffuseLighting`, opaque `normal` paint-on-tooth displacement, `soft-light` top weave specular pass, stretcher/easel border framing)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects.canvas`, `Studio::Geometry.arch`, `Studio::Geometry.pill`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Broad overlapping opaque color fields (cobalt arch, sage pill block, ochre slab, burnt sienna arch)
  - Drifting ochre sun disc and gently swaying dark-umber botanical stem with leaves (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 4101`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export sketches/41-woven-canvas-study`)
- [x] Static SVG (`bin/export sketches/41-woven-canvas-study`)
- [x] Loop MP4 (`bin/render-loop --render sketch/41-woven-canvas-study`)
- [x] 4-variant PNG sweep (`bundle exec rake effects:verify_canvas`)
