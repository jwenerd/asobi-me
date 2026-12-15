# 47 — CRT Green Study

- **Slug**: `47-crt-green-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Phosphor-green sonar and radar scope built to inspect the `:crt_green` preset (`#39FF88` monochrome phosphor tint, `0.60` scanlines, `0.65` bloom, `0.30` rolling hum bar, and `0.12` flicker). Graduated fading sweep wedges and pulsing target blips showcase phosphor halation persistence.

## Visual Direction
- **Palette**: Bright phosphor trace (`#F0FFF5`), mid trace (`#B6E8C8`), graticule (`#4F7A5E`) tinted via `:crt_green`
- **Background**: `canvas_effect: :crt_green` (`#040D07` green glass void)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:crt_green)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.arc_points`, `Studio::Geometry.polar_point`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Concentric sonar range rings, crosshairs, and 36 radial compass ticks
  - 360° rotating sweep arm with 10-step fading phosphor wedge and 4 reactive target blips (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 4701`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 47-crt-green-study`)
- [x] Static SVG (`bin/export 47-crt-green-study`)
