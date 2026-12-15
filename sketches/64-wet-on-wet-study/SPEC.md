# 64 — Wet-on-Wet Dusk Horizon Study

- **Slug**: `64-wet-on-wet-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Atmospheric dusk landscape study crafted for the heavy `:wet_on_wet` preset (`stock: :rough`, `pooling: 0.72`, `bloom: 0.82`, `granulation: 0.62`, `tooth: 0.65`): overlapping indigo, dusty plum, coral rose, and apricot sky washes bleed organically into rough cotton paper while a glowing moon, drifting cloud blooms, misty ridges, and shimmering lake reflections dissolve softly along wet capillary edges.

## Visual Direction
- **Palette**: Rough cotton (`#F1E9D8`), twilight indigo (`#3D4C7A`), dusty plum (`#7E547A`), coral rose (`#D46D74`), apricot glow (`#E8A65C`), butter moon (`#F7E39C`), misty slate (`#525B7E`), lake teal (`#486A84`)
- **Background**: `canvas_effect: :wet_on_wet` (`:rough` `#F1E9D8` hearty cotton paper)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects.resolve(:wet_on_wet)` (`stock: :rough`, `pooling: 0.72`, `bloom: 0.82`, `granulation: 0.62`, `tooth: 0.65`, `aging: 0.24`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects::Watercolor`, `Studio::Geometry.world_path`, `Studio::Geometry.pill`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Overlapping wet-on-wet sky gradient washes (indigo, plum, coral, apricot)
  - Breathing butter-gold moon with soft halo and seamlessly drifting cloud blooms
  - Layered misty mountain silhouettes and shimmering lake dusk reflections
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 6401`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 64-wet-on-wet-study`)
- [x] Static SVG (`bin/export 64-wet-on-wet-study`)
