# 80 — Tinted Fabric Palette Mandala

- **Slug**: `80-tinted-fabric-palette-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-16
- **Status**: Active

## Concept
A kinetic color-wheel mandala showing how a single fabric texture can be recolored across an entire palette: six rotating `:linen_woven` petals and six counter-rotating `:knit_yarn` capsules span six studio hues around a center `:wool_felt` medallion whose color morphs smoothly across the full wheel.

## Visual Direction
- **Palette**: Warm paper (`#FAF6F0`), coral (`#E05A47`), amber (`#E89F3C`), sage (`#5B9A68`), cerulean (`#3B7EA1`), plum (`#7E5BA6`), rose (`#D46B8E`), ink (`#332B26`)
- **Background**: `#FAF6F0`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Textures**: `:linen_woven`, `:knit_yarn`, `:wool_felt` (multi-hue palette tinting + OKLab center morph)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.texture`, `Studio::Color.sample`, `Studio::Color.tint`, `Stage#path`, `Stage#with_material`, `Stage#circle`, `animate(every: 5.0)`
- **Motion / Loop duration**: `5.0s` seamless loop (`150` frames at 30 fps, `SEED = 8001`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 80-tinted-fabric-palette-study`)
- [x] Static SVG (`bin/export 80-tinted-fabric-palette-study`)
