# 79 — Chromatic Texture Morph Study

- **Slug**: `79-chromatic-clay-morph-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-16
- **Status**: Active

## Concept
Three orbiting sculptural forms (`:clay_plaster`, `:leather_pebbled`, and `:sponge_porous`) smoothly morph through a perceptual OKLab color cycle (`Studio::Color.sample`) every frame, demonstrating live animated texture recoloring with 3D radial lighting while each JPEG image stays hoisted once in the exported HTML.

## Visual Direction
- **Palette**: Charcoal stage (`#18181D`), cycling OKLab hues (`#D95F43`, `#E5A93B`, `#5C9A6E`, `#3D82B8`, `#9B5CA8`), warm ivory outline (`#F4EFE8`)
- **Background**: `#18181D`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Textures**: `:clay_plaster`, `:leather_pebbled`, `:sponge_porous` (animated `color:` + `desaturate: true` + `lighting: 0.46`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.texture`, `Studio::Color.sample`, `Stage#circle`, `Stage#with_material`, `Stage#rect`, `animate(every: 6.0)`
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 7901`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 79-chromatic-clay-morph-study`)
- [x] Static SVG (`bin/export 79-chromatic-clay-morph-study`)
