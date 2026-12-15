# 45 — Newsprint Study

- **Slug**: `45-newsprint-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Broadsheet woodcut editorial study built to inspect the `:newsprint` preset (`#EAE4D7` newsprint stock, high `0.50` tooth grain, `0.40` aging, and `0.25` light crease). Bold masthead rules, column dividers, woodcut sunburst rays, and an oscillating graphic pendulum emphasize coarse matte ink absorption.

## Visual Direction
- **Palette**: Newsprint black (`#1D1B18`), muted crimson (`#B54336`), dusty teal (`#3E6B6E`)
- **Background**: `canvas_effect: :newsprint` (`#EAE4D7` newsprint stock)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:newsprint)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.world_path`, `Studio::Geometry.polar_point`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Broadsheet masthead rules, column dividers, and editorial bar blocks
  - Oscillating woodcut sunburst rays and rhythmic pendulum (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 4501`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 45-newsprint-study`)
- [x] Static SVG (`bin/export 45-newsprint-study`)
