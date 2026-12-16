# 75 — Ceramic & Stone Study

- **Slug**: `75-ceramic-and-stone-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-16
- **Status**: Active

## Concept
A modernist gallery still life showcasing the **Clay & Ceramics** and **Stone & Mineral** CC0 image textures via `Studio::Materials.texture`: a full-color `:terracotta_raw` amphora with 3D diffuse lighting, a sage-tinted `:ceramic_porcelain` bowl, a `:plaster_matte` backdrop arch, a `:terrazzo_speckled` plinth slab, and a `:marble_veined` sphere gliding through `space: :world`.

## Visual Direction
- **Palette**: Warm gallery stone (`#F3EFE8`), raw terracotta, sage porcelain (`#B6CCB8`), matte plaster (`#EFE6D8`), ivory veined marble, speckled terrazzo, charcoal ink (`#3A312B`)
- **Background**: `#F3EFE8`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Textures**: `:terracotta_raw`, `:ceramic_porcelain`, `:marble_veined`, `:plaster_matte`, `:terrazzo_speckled`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.texture`, `Stage#path`, `Stage#rect`, `Stage#circle`, `Stage#with_material`, `animate(every: 5.0)`
- **Motion / Loop duration**: `5.0s` seamless loop (`150` frames at 30 fps, `SEED = 7501`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 75-ceramic-and-stone-study`)
- [x] Static SVG (`bin/export 75-ceramic-and-stone-study`)
