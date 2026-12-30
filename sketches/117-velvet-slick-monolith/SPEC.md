# 117 — Velvet Slick Monolith

- **Slug**: `117-velvet-slick-monolith`
- **Collections**: Psychedelic, Voxel, Print
- **Series**: Molten Print Dunes
- **Created**: 2026-12-30
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
A framed square risograph print capturing a locked 3/4 isometric monolith of undulating molten voxel columns — evoking the hypnotic, viscous calm of a 1960s/70s lava lamp without the glass cylinder or floating droplets. An uncoated cream paper margin frames a deep velvet plum print window where oil-slick olive, burnt orange, blacklight magenta, and luminous mustard-gold contour bands heave slowly across a continuous `10×10` column sea.

## Visual Direction
- **Palette**: 60s/70s blacklight elevation contour ramp (interpolated in OKLab, shaded toward deep velvet plum `#190a1f`):
  - Print margin stock: `:cream` (`#F5EFE4`) via `Studio::Effects.risograph`
  - Print window void: `#221029` (deep velvet plum)
  - Plinth base: `#2d1633` / `#1f0e25` / `#140818`
  - Elevation stops: `#2a1232` (plum valley) → `#5b6e32` (oil-slick olive) → `#d65827` (burnt orange) → `#c92a76` (blacklight magenta) → `#e8a329` (marigold) → `#f5d24c` (mustard crest)
  - Registration hairlines & corner crop marks: `#3b1c42` / `#c89124`
- **Canvas / Paper**: `[360, 360]` (`:square`)
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.18, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, seed: 11701)` — static paper tooth and subtle plate misregistration (no stop-motion `boil`).

## Motion / Object-to-Art Design
- **Grid**: `10×10` continuous vertical `Studio::Voxel` columns seated flush atop a dark stepped plinth slab (`anchor: :bottom`), sorted exactly back-to-front with `sort: :depth` and `sort_bias: -center_y * camera.sin_p`.
- **Camera**: Locked orthographic `pitch: 28.0°`, `yaw: 38.0°`, `scale: 19.4`, `origin: [0.0, 56.0]`.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps) driven by 3 layered integer-cycle trigonometric waves (diagonal swell, opposing cross-ripple, and slow radial breathing bulge).
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 117-velvet-slick-monolith`)
- [x] Static SVG keyframe (`bin/export 117-velvet-slick-monolith --at 3.0`)

## Notes & Iterations
- Concept origin: `ideas/concepts/molten-print-dunes.md`.
- v1: Initial build using `Studio::Voxel` 10×10 column grid with exact ground-depth sorting (`sort: :depth`, `sort_bias: -center_y * camera.sin_p`), OKLab blacklight elevation contour bands, cream poster margin, and `Studio::Effects.risograph`.
- v2: Visual polish after inspecting rasterized PNG — lowered `grain` (`0.55` → `0.18`) and `misregistration` (`0.35` → `0.24`) so the dark velvet plum stays lush rather than speckled, closed column gaps (`COL_WIDTH: 0.995`), thickened plinth (`1.02`), and zoomed `CAMERA` (`scale: 19.4`, `origin: [0.0, 56.0]`, `MAX_H: 5.45`).
