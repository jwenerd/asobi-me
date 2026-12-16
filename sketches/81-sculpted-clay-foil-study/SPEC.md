# 81 — Sculpted Clay & Foil Study

- **Slug**: `81-sculpted-clay-foil-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-16
- **Status**: Active

## Concept
A gallery pedestal composition showcasing `:clay_raw_sculpt`, `:foil_crumpled`, and `:concrete_smooth`: architectural concrete arch and plinth anchor three sculpted clay forms (terracotta, boiling sage at 6 fps, and slate pill) beneath orbiting gold and silver crumpled foil crests.

## Visual Direction
- **Palette**: Dark gallery (`#1C1B20`), smooth concrete (`#C6C4BE` / `#8D8B86`), sculpted terracotta (`#C86446`), sage (`#6A8E70`), slate (`#5278A8`), gold foil (`#E6BC58`), silver foil (`#C8D6E5`)
- **Background**: `#1C1B20`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Textures**: `:clay_raw_sculpt`, `:foil_crumpled`, `:concrete_smooth`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.texture`, `Stage#with_material`, `Stage#circle`, `Stage#rect`, `Stage#polygon`, `animate(every: 5.0)`
- **Motion / Loop duration**: `5.0s` seamless loop (`150` frames at 30 fps, `SEED = 8101`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 81-sculpted-clay-foil-study`)
- [x] Static SVG (`bin/export 81-sculpted-clay-foil-study`)
