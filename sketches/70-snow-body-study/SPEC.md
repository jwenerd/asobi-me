# 70 — Snow Body Study

- **Slug**: `70-snow-body-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-15
- **Status**: Active

## Concept
A cheerful 3-tier snowman in a winter twilight scene built to demonstrate `Studio::Materials.snow` and compound `stage.with_material(...)` merging: three overlapping snowballs merge seam-free under one powdery snow filter and bumpy outline while 4-point ice crystals twinkle at `boil_fps: 4`, crisp coal/carrot/scarf details layer on top, and drifting background flakes use `quality: :light`.

## Visual Direction
- **Palette**: Winter twilight (`#1D2D44`), snow white (`#F3F8FC`), ice tint (`#CFE2F3`), stroke slate (`#8EA8C3`), winter red (`#D94E41`), carrot orange (`#E76F2E`)
- **Background**: `#1D2D44`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Materials**: `Studio::Materials.snow` (compound `with_material` + `boil_fps: 4` + `quality: :light` flakes)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.snow`, `Stage#with_material`, `Stage#circle`, `Studio::Geometry`, `animate(every: 4.0)`
- **Motion / Loop duration**: `4.0s` seamless loop (`120` frames at 30 fps, `SEED = 7001`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 70-snow-body-study`)
- [x] Static SVG (`bin/export 70-snow-body-study`)
