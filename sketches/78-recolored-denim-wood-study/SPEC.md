# 78 — Recolored Photographic Textures Study

- **Slug**: `78-recolored-denim-wood-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-16
- **Status**: Active

## Concept
A 2×2 kinetic swatch showcase demonstrating how full-color photographic CC0 textures can be freely recolored into unexpected studio palettes using `desaturate: true` with `blend: :soft_light` / `:multiply`: magenta `:denim_twill`, teal `:wood_oak_grain`, cobalt `:marble_veined`, and matcha `:cork_fine`.

## Visual Direction
- **Palette**: Warm gallery cream (`#F7F3EC`), magenta denim (`#D9467A`), teal oak (`#2B8A8E`), cobalt marble (`#5B86D6`), matcha cork (`#7EA653`)
- **Background**: `#F7F3EC`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Textures**: `:denim_twill`, `:wood_oak_grain`, `:marble_veined`, `:cork_fine` (`desaturate: true` recoloring)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.texture`, `Stage#rect`, `stroke_mode: :separate`, `animate(every: 5.0)`
- **Motion / Loop duration**: `5.0s` seamless loop (`150` frames at 30 fps, `SEED = 7801`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 78-recolored-denim-wood-study`)
- [x] Static SVG (`bin/export 78-recolored-denim-wood-study`)
