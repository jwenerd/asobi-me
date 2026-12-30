# 119 — Psych Dunes Turntable

- **Slug**: `119-psych-dunes-turntable`
- **Collections**: Psychedelic, Voxel, Print, Motion
- **Series**: Molten Print Dunes
- **Created**: 2026-12-30
- **Status**: Active
- **Canvas / Paper**: `[270, 480]`

## Concept
A full-bleed dark velvet plum vertical screenprint featuring a sculpted octagonal medallion of continuous undulating voxel columns rotating slowly through a full 360° hypnotic turntable orbit. With no outer cream margin, the rich dark blacklight ink covers the entire 9:16 canvas while risograph paper grain softens oil-slick olive, burnt orange, electric magenta, and luminous mustard-gold spiral waves drifting safely inside Reel frame bounds.

## Visual Direction
- **Palette**: Full-bleed dark velvet blacklight screenprint:
  - Backdrop: `#1d0c24` (deep velvet plum edge-to-edge) with subtle aubergine halo (`#32143d`) and fine concentric mustard/magenta graphic rings
  - Basin base: `#2d1634` / `#1e0e25` / `#120716`
  - Elevation stops: `#281031` (plum valley) → `#566b2e` (oil-slick olive) → `#d95a26` (burnt tangerine) → `#d1297a` (electric magenta) → `#eba626` (marigold) → `#f7d64e` (mustard crest)
- **Canvas / Paper**: `[270, 480]` (`:reel`)
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.18, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, seed: 11901)` — full-bleed ink multiplied onto textured cream stock for rich velvety screenprint grain.

## Motion / Object-to-Art Design
- **Grid**: Octagonal-masked `10×10` lattice (`88` continuous vertical `Studio::Voxel` columns, 3 corner cells clipped per corner) seated atop a stepped octagonal prism base, sorted exactly back-to-front via `sort: :depth` and `sort_bias: -center_y * camera.sin_p`.
- **Camera**: Slow hypnotic orthographic turntable (`yaw = 35.0 + 360.0 * t`, breathing `pitch = 29.0 + 4.5 * sin(TAU * t)`, `scale: 15.6`, `origin: [0.0, 34.0]`).
- **Motion / Loop duration**: `16.0s` seamless loop (`480` frames at 30 fps) — spiraling molten waves rotating counter to the camera drift for deep lava-lamp hypnosis.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 119-psych-dunes-turntable`)
- [x] Static SVG keyframe (`bin/export 119-psych-dunes-turntable --at 4.0`)

## Notes & Iterations
- Concept origin: `ideas/concepts/molten-print-dunes.md`.
- v1: Initial build using `Studio::Voxel` octagonal column medallion rotating through a full 360° orbit with spiraling molten waves on a full-bleed dark velvet plum reel.
- v2: Visual polish after inspecting rasterized PNG — lowered `grain` (`0.60` → `0.18`), bled the velvet backdrop rect past canvas bounds (`296×506`) to eliminate edge registration stripes, boosted concentric gold/magenta/orange poster rings, closed column gaps (`COL_WIDTH: 0.995`), and zoomed `scale` (`13.8` → `15.6`, `MAX_H: 5.25`).
