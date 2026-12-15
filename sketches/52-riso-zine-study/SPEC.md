# 52 — Riso Zine Study

- **Slug**: `52-riso-zine-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Punk DIY zine collage poster built to inspect the `:riso_zine` preset (`newsprint` stock, heavy `0.65` misregistration, gritty `0.75` halftone dropout, `0.40` ink bleed, `0.30` aging, and `boil: 3` stop-motion jitter). Starburst spikes, tilted cutouts, and bold dot clusters spotlight energetic plate drift and boiling ink tooth.

## Visual Direction
- **Palette**: Fluorescent Pink (`#FF48B0`), Riso Blue (`#0078BF`), Sunflower Yellow (`#FFB511`), zine black (`#1D1B18`)
- **Background**: `canvas_effect: :riso_zine` (`#EAE4D7` newsprint stock, `boil: 3`)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:riso_zine)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.star_spike`, `Studio::Geometry.pill`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Tilted Riso Blue & Sunflower Yellow cutouts, halftone dot cluster, and zigzag rule
  - Rotating 12-spike Fluorescent Pink starburst, counter-rotating square stamp, and pulsing zine bars (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 5201`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 52-riso-zine-study`)
- [x] Static SVG (`bin/export 52-riso-zine-study`)
