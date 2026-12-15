# 58 — Holo Foil Study

- **Slug**: `58-holo-foil-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Holographic foil medallion study built to inspect the `:holo_foil` preset (`pitch: 4.2`, `dispersion: 0.82`, `tilt: 0.65`, `substrate: :dark_foil`): a 16-point crystalline radial starburst, counter-rotating faceted diamond shards, and slow-breathing concentric rings catch heightened rainbow-edge dispersion and a sweeping diagonal iridescent sheen across dark metallic foil.

## Visual Direction
- **Palette**: Dark foil (`#0B0E16`), silver-white (`#F4F7FF`), prismatic mint (`#72F5D8`), violet (`#C68BFF`), warm gold (`#FFE07A`), steel (`#566382`)
- **Background**: `canvas_effect: :holo_foil` (`:dark_foil` `#0B0E16` radial metallic backing)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:holo_foil)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.star_spike`, `Studio::Geometry.diamond`, `Studio::Geometry.polar_point`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Calibrated circular foil bezel with 32 radial ticks
  - Slow-breathing mint, violet, and gold concentric holographic rings
  - Rotating 16-spike starburst, counter-orbiting diamond shards, and faceted hexagon prism core (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 5801`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 58-holo-foil-study`)
- [x] Static SVG (`bin/export 58-holo-foil-study`)
