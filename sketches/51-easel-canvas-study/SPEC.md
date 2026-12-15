# 51 — Easel Canvas Study

- **Slug**: `51-easel-canvas-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Plein-air coastal twilight landscape built to inspect the `:easel_canvas` preset (`linen` fabric with `0.60` weave, `0.55` paint tooth, `0.25` aging, and the dark walnut studio perimeter & bottom easel ledge). Layered sunset bands, dark slate headlands, and shimmering water bars sit cleanly atop the easel lip.

## Visual Direction
- **Palette**: Twilight slate (`#6C7A96`), sunset amber (`#D98A54`, `#E6B373`), gold sun (`#F2C14E`), deep sea (`#314359`), headlands (`#425468`, `#283342`)
- **Background**: `canvas_effect: :easel_canvas` (`#E6DCCB` linen base + walnut easel ledge)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:easel_canvas)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.pill`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Layered sunset sky bands, coastal sea plane, and twin headland silhouettes
  - Gently drifting sun disc, twilight cloud pill, and shimmering horizon reflection bars (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 5101`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 51-easel-canvas-study`)
- [x] Static SVG (`bin/export 51-easel-canvas-study`)
