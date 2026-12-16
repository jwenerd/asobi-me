# 77 — Natural Materials & Paper Study

- **Slug**: `77-natural-materials-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-16
- **Status**: Active

## Concept
A tactile studio collage uniting the remaining **Natural & Tactile**, **Ice**, and **Paper & Print** CC0 textures via `Studio::Materials.texture`: real `:wood_oak_grain` timber blocks, rotating `:cork_fine` disc, porous yellow `:sponge_porous` cube, shimmering `:ice_crystal` prism (`boil_fps: 4`), and layered `:paper_kraft_fibrous`, `:paper_handmade_beige`, and `:paper_drawing_coarse` cutouts.

## Visual Direction
- **Palette**: Warm paper backdrop (`#EFECE6`), kraft brown, handmade beige, terracotta paper (`#D96B52`), natural oak, cork, sunny sponge (`#F2C94C`), ice cyan (`#9ED9F7`)
- **Background**: `#EFECE6`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Textures**: `:wood_oak_grain`, `:cork_fine`, `:sponge_porous`, `:ice_crystal`, `:paper_kraft_fibrous`, `:paper_handmade_beige`, `:paper_drawing_coarse`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.texture`, `Stage#rect`, `Stage#circle`, `Stage#polygon`, `animate(every: 5.0)`
- **Motion / Loop duration**: `5.0s` seamless loop (`150` frames at 30 fps, `SEED = 7701`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 77-natural-materials-study`)
- [x] Static SVG (`bin/export 77-natural-materials-study`)
