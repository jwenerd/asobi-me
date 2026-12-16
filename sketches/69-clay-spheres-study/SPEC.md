# 69 — Clay Spheres Study

- **Slug**: `69-clay-spheres-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Three hand-molded polymer clay spheres bounce in a phase-offset squash-and-stretch loop to demonstrate `Studio::Materials.clay`: comparing a static terracotta sphere (`boil_fps: nil`), a 6 fps stop-motion claymation ochre sphere (`boil_fps: 6`, `edge_roughness: 0.4`), and a sage sphere pairing a fuzzy clay silhouette with a crisp vector outline via `stroke_mode: :separate`.

## Visual Direction
- **Palette**: Warm cream backdrop (`#F6EFE6`), sand ground band (`#EAE0D2`), terracotta (`#C96A4B`), ochre (`#D99B38`), sage (`#6F8F72`), charcoal outline (`#2A1E1A`)
- **Background**: `#F6EFE6`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Materials**: `Studio::Materials.clay` (`space: :object`, `edge_roughness: 0.25..0.40`, `boil_fps: nil / 6`, `stroke_mode: :separate`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.clay`, `Stage#circle`, `Studio.compose`, `animate(every: 4.0)`
- **Motion / Loop duration**: `4.0s` seamless loop (`120` frames at 30 fps, `SEED = 6901`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 69-clay-spheres-study`)
- [x] Static SVG (`bin/export 69-clay-spheres-study`)
