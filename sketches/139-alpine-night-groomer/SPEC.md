# 139 — Night Skiing Groomer

- **Slug**: `139-alpine-night-groomer`
- **Collections**: Winter, Voxel, Print
- **Series**: Alpine Lift Press
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Part of the **Alpine Lift Press** borderless full-bleed voxel ski series: a deep velvet-indigo night-skiing run scored with cool ice-blue corduroy snow grooves, illuminated by tall steel floodlight towers casting warm golden pools onto the slope while a bright red snowcat groomer glides smoothly across the illuminated trail beneath twinkling alpine stars with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Velvet alpine night (`#101630` → `#171f42` → `#212852` → `#34345c`), moonlit snow (`#dfe8f5` / `#a6b9d4` / `#5d7091`), corduroy grooves (`#7b98bd`), dark pine edges (`#1e3d3d`), steel floodlight towers (`#485469`), warm floodlight gold (`#ffe285`), snowcat red (`#e8463e`).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 13901)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 orthographic slope slice (`pitch: 21.0°`, `yaw: 26.0°`, `scale: 18.0`, `origin: [0.0, 62.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Red snowcat gliding calmly back and forth along the run, warm floodlight halos breathing softly, twinkling pixel stars, and light drifting snowfall.

## Export Targets
- [x] Standalone HTML (`bin/export 139-alpine-night-groomer`)
- [x] Static SVG keyframe (`bin/export 139-alpine-night-groomer --at 4.0`)

## Notes & Iterations
- Concept origin: `ideas/concepts/alpine-lift-press.md`.
- v1: Initial locked 3/4 night-skiing slope scored with corduroy grooves, twin floodlight towers, gliding red snowcat groomer, and twinkling stars with full-bleed `risograph(..., boil: 6)`.
- v2: Visual polish — softened layered floodlight halos so light glows warmly against the velvet indigo sky.
