# 48 — CRT PVM Study

- **Slug**: `48-crt-pvm-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Broadcast PVM calibration test card built to inspect the `:crt_pvm` preset (tight `0.18` RGB chromatic alignment, crisp `0.65` scanlines, restrained `0.35` bloom, and gentle `0.08` hum bar). SMPTE-inspired color bars, grayscale step wedges, and fine convergence crosshairs highlight Sony PVM sharpness.

## Visual Direction
- **Palette**: SMPTE bars (`#E8E8E8`, `#E5D238`, `#36D6E5`, `#44D458`, `#D642C6`, `#DF3B3B`, `#3B5CE0`), convergence white (`#F2F4F8`)
- **Background**: `canvas_effect: :crt_pvm` (`#070A0E` glass void)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:crt_pvm)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - 7-bar SMPTE color field, chroma sub-bars, 7-step luma wedge, and convergence reticle
  - Sweeping horizontal sync marker and Lissajous phase indicator (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 4801`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 48-crt-pvm-study`)
- [x] Static SVG (`bin/export 48-crt-pvm-study`)
