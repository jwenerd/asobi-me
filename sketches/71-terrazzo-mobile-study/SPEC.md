# 71 — Terrazzo Mobile Study

- **Slug**: `71-terrazzo-mobile-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-15
- **Status**: Active

## Concept
A Calder-inspired hanging kinetic mobile paired with a gliding terrazzo cutout window below to contrast `Studio::Materials.terrazzo` coordinate spaces: the four swinging geometric slabs (`space: :object`) carry their angular aggregate stone chips through every pendular tilt, while the figure-8 drifting disc below (`space: :world`) reveals a stationary sheet of terrazzo chips locked to the canvas.

## Visual Direction
- **Palette**: Minimalist gallery cream (`#FAF7F2`), brass rods (`#9B7B3E`), warm & cool aggregate stone chips (`#D96B43`, `#2E5A6B`, `#E2B34B`, `#2A9D8F`, `#3A3633`)
- **Background**: `#FAF7F2`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Materials**: `Studio::Materials.terrazzo` (`space: :object` on mobile slabs vs `space: :world` on gliding window disc)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.terrazzo`, `Stage#with_material`, `Stage#circle`, `Stage#rect`, `Studio::Geometry`, `animate(every: 6.0)`
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 7101`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 71-terrazzo-mobile-study`)
- [x] Static SVG (`bin/export 71-terrazzo-mobile-study`)
