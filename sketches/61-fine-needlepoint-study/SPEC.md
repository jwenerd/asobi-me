# 61 — Fine Needlepoint Compass Medallion Study

- **Slug**: `61-fine-needlepoint-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Heirloom geometric compass-star medallion designed for the tight 18-count `:fine_needlepoint` preset (`fabric: :ecru`, `pitch: 5.0`, `relief: 0.52`, `weave: 0.45`): crisp Williamsburg blue, cranberry rose, sage, and antique gold threads resolve intricate counter-rotating octagram points and quilt borders onto fine ecru canvas.

## Visual Direction
- **Palette**: Fine ecru (`#F7F4EC`), Williamsburg blue (`#2C4F7C`), cranberry rose (`#A93A52`), sage (`#537A5A`), antique gold (`#D4A238`), deep navy (`#1D2C42`)
- **Background**: `canvas_effect: :fine_needlepoint` (`:ecru` `#F7F4EC` tight Aida cloth)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects.resolve(:fine_needlepoint)` (`fabric: :ecru`, `pitch: 5.0`, `relief: 0.52`, `weave: 0.45`, `aging: 0.10`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects::CrossStitch`, `Studio::Geometry.star_spike`, `Studio::Geometry.polar_point`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Double-ruled quilt sampler border with corner rosettes and scalloped pips
  - Breathing stepped diamond/octagon frame
  - Counter-rotating 8-point cardinal compass stars and orbiting gold/cranberry pips
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 6101`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 61-fine-needlepoint-study`)
- [x] Static SVG (`bin/export 61-fine-needlepoint-study`)
