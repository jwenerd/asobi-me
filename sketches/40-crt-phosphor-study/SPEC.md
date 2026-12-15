# 40 — CRT Phosphor Study

- **Slug**: `40-crt-phosphor-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Clean vector oscilloscope and Lissajous harmonic study built to stress-test `Studio::Effects::Crt`: bright cyan, magenta, and warm-white thin vector waveforms glow against a dark phosphor-glass backing via `screen` blending, revealing RGB chromatic fringe, dual-pass halation bloom, horizontal scanlines, per-frame luminance flicker, and a seamlessly looping rolling hum bar.

## Visual Direction
- **Palette**: Phosphor cyan (`#5CE1E6`), phosphor magenta (`#FF4D8D`), warm white (`#F4F7FA`), calibration grid (`#2A6B78`)
- **Background**: `Studio::Effects.crt(phosphor: :rgb, scanlines: 0.55, bloom: 0.5, chromatic: 0.45, hum_bar: 0.3, flicker: 0.1, seed: 4001)` (`#070A0E` glass void)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects::Crt` hybrid SVG pipeline (cathode backing glow, RGB channel offset / monochrome phosphor matrix, dual Gaussian bloom, deterministic flicker, `<pattern>` scanlines, seamless rolling hum bar, tube vignette & glass sheen)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects.crt`, `Studio::Geometry.world_path`, `Studio::Geometry.polar_point`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Calibration scope frame, coordinate grid, concentric reticle rings, and radial tick marks
  - Phase-morphing 3:2 cyan and 5:4 magenta Lissajous harmonic waveforms
  - Tracked phosphor beam dot and orbiting reticle marker (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 4001`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export sketches/40-crt-phosphor-study`)
- [x] Static SVG (`bin/export sketches/40-crt-phosphor-study`)
- [x] Loop MP4 (`bin/render-loop --render sketch/40-crt-phosphor-study`)
- [x] 4-variant PNG sweep (`bundle exec rake effects:verify_crt`)
