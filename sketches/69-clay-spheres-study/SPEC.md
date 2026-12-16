# 69 — Clay Spheres Study

- **Slug**: `69-clay-spheres-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Three hand-molded clay spheres bounce in a phase-offset squash-and-stretch loop to demonstrate `Studio::Materials.clay` backed by the seamless `:clay_plaster` image texture, 3D radial diffuse lighting, mineral speckles, and organic edge displacement: comparing static terracotta (`boil_fps: nil`), 6 fps claymation ochre (`boil_fps: 6`, `edge_roughness: 0.38`), and outlined sage via `stroke_mode: :separate`.

## Visual Direction
- **Palette**: Warm cream backdrop (`#F6EFE6`), sand ground band (`#EAE0D2`), terracotta (`#C96A4B`), ochre (`#D99B38`), sage (`#6F8F72`), charcoal outline (`#2A1E1A`)
- **Background**: `#F6EFE6`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Materials**: `Studio::Materials.clay` (`Texture` subclass using `:clay_plaster`, `blend: :soft_light`, `lighting: 0.48..0.50`, `boil_fps: nil / 6`, `stroke_mode: :separate`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.clay`, `Studio::Textures`, `Stage#circle`, `Studio.compose`, `animate(every: 4.0)`
- **Motion / Loop duration**: `4.0s` seamless loop (`120` frames at 30 fps, `SEED = 6901`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 69-clay-spheres-study`)
- [x] Static SVG (`bin/export 69-clay-spheres-study`)
