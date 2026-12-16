# 70 — Alpine Snow & Frost Study

- **Slug**: `70-snow-body-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-15
- **Status**: Active

## Concept
An arctic twilight alpine landscape showcasing all three snow and frost textures together with `Studio::Materials.snow`: faceted `:ice_crystal` peaks topped with `:snow_powder` snowcaps, rolling `:frost_snow_ice` and `:snow_powder` drift hills, gently swaying evergreen pines, and a seam-free compound `stage.with_material(...)` snowbank twinkling at `boil_fps: 4` beneath drifting `quality: :light` snowflakes.

## Visual Direction
- **Palette**: Arctic twilight (`#16263B`), ice crystal peaks (`#5A88B4`), frost drift (`#B6D4EE`), powder snow (`#E3F0FA` / `#F3F8FC`), pine teal (`#1F3C54` / `#2A4F6B`), moon cream (`#F5EEDB`)
- **Background**: `#16263B`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Materials & Textures**: `Studio::Materials.texture` (`:ice_crystal`, `:frost_snow_ice`, `:snow_powder`) + `Studio::Materials.snow` (`boil_fps: 4`, `quality: :light` flakes)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.texture`, `Studio::Materials.snow`, `Stage#with_material`, `Stage#polygon`, `Stage#path`, `Stage#circle`, `animate(every: 4.0)`
- **Motion / Loop duration**: `4.0s` seamless loop (`120` frames at 30 fps, `SEED = 7001`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 70-snow-body-study`)
- [x] Static SVG (`bin/export 70-snow-body-study`)
