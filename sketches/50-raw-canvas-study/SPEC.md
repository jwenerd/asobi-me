# 50 — Raw Canvas Study

- **Slug**: `50-raw-canvas-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Earth-pigment modernist abstract study built to inspect the `:raw_canvas` preset (unprimed `#D7C7AE` raw duck, heavy `0.72` weave, `1.25` thread scale, `0.60` tooth displacement, and `0.45` warm aging patina). High-contrast chalk gesso, charcoal, raw sienna, and deep indigo blocks spotlight rough canvas grain and edge break.

## Visual Direction
- **Palette**: Charcoal (`#262320`), raw sienna (`#B55A38`), chalk gesso (`#F2ECE0`), deep indigo (`#2D3F5E`)
- **Background**: `canvas_effect: :raw_canvas` (`#D7C7AE` unprimed raw canvas)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:raw_canvas)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.arch`, `Studio::Geometry.pill`, `Studio::Geometry.arc_points`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Bold overlapping abstract arches, slabs, and charcoal monolith
  - Drifting chalk orb, raw sienna counterbalance, orbiting charcoal ring, and sweeping brushstroke arc (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 5001`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 50-raw-canvas-study`)
- [x] Static SVG (`bin/export 50-raw-canvas-study`)
