# 46 — CRT Amber Study

- **Slug**: `46-crt-amber-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Retro amber-phosphor telemetry terminal built to inspect the `:crt_amber` preset (`#FFB03B` monochrome phosphor tint, `0.65` scanlines, `0.55` halation bloom, rolling hum bar `0.30`, and subtle flicker `0.12`). Dual scrolling waveform traces, animated telemetry meters, and a blinking block cursor showcase monochrome luminance mapping.

## Visual Direction
- **Palette**: High-luminance terminal trace (`#FFF8E8`), secondary readout (`#D4C6AA`), grid (`#6B6150`) tinted via `:crt_amber`
- **Background**: `canvas_effect: :crt_amber` (`#0E0903` amber glass void)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:crt_amber)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Terminal bezel, oscilloscope graticule, and status readout bars
  - Scrolling dual-harmonic waveforms, 12-channel animated bar meter, and 4 Hz blinking cursor (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 4601`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 46-crt-amber-study`)
- [x] Static SVG (`bin/export 46-crt-amber-study`)
