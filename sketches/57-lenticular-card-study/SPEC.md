# 57 — Lenticular Card Study

- **Slug**: `57-lenticular-card-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Vintage collectible-card emblem study built to inspect the `:lenticular_card` preset (`pitch: 7.5`, `parallax: 0.68`, `rib_sheen: 0.55`, `substrate: :dark_foil`): a bold gold and ivory double card border, layered compass-star crest, twin counter-orbiting moons, and gliding stripe bands showcase coarse vintage lenticular ribs and strong horizontal parallax slicing over dark metallic foil.

## Visual Direction
- **Palette**: Dark foil (`#0B0E16`), gold (`#F4C95D`), ivory (`#F6F2E7`), ice cyan (`#6CE5FF`), coral (`#FF7A6B`)
- **Background**: `canvas_effect: :lenticular_card` (`:dark_foil` `#0B0E16` radial metallic backing)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:lenticular_card)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.star_spike`, `Studio::Geometry.diamond`, `Studio::Geometry.polar_point`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Gold and ivory collectible-card border with corner pips and divider rules
  - Oscillating 8-point compass-star crest and twin orbiting cyan/coral moons
  - Opposing horizontal stripe bands crossing bold `7.5` pitch ribs (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 5701`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 57-lenticular-card-study`)
- [x] Static SVG (`bin/export 57-lenticular-card-study`)
