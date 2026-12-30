# 118 — Mustard Horizon Tide

- **Slug**: `118-mustard-horizon-tide`
- **Collections**: Psychedelic, Voxel, Print
- **Series**: Molten Print Dunes
- **Created**: 2026-12-30
- **Status**: Active
- **Canvas / Paper**: `[480, 270]`

## Concept
A widescreen 60s/70s psychedelic screenprint vista gazing low across a wide, undulating sea of molten voxel columns toward a giant flat mustard-gold sun-disc sliced by retro horizontal sky stripes. Framed inside a warm uncoated newsprint margin, distant rows soften into dusty plum-magenta haze while burnt orange and blacklight magenta swells heave slowly in calm liquid waves.

## Visual Direction
- **Palette**: 60s/70s blacklight sunset poster (OKLab elevation ramp fading softly toward dusty plum-rose horizon haze):
  - Poster margin stock: `:newsprint` (`#EAE4D7`) via `Studio::Effects.risograph`
  - Sky gradient bands (inside `428×216` clipped print window): `#210e2a` → `#3a163d` → `#5d1f45` → `#8a2f43`
  - Retro sliced sun-disc: `#f2c33e` (mustard gold)
  - Elevation stops: `#281131` (plum valley) → `#596c31` (oil-slick olive) → `#d65827` (burnt orange) → `#c92a76` (blacklight magenta) → `#e8a329` (marigold) → `#f5d24c` (mustard crest)
  - Atmospheric distance target: `#7d2b45`
- **Canvas / Paper**: `[480, 270]` (`:widescreen`)
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.26, grain: 0.18, ink_bleed: 0.16, stock: :newsprint, paper_aging: 0.22, seed: 11801)` — static paper tooth and plate misregistration.

## Motion / Object-to-Art Design
- **Grid**: `15×8` continuous vertical `Studio::Voxel` columns extending toward the horizon, sorted strictly back-to-front by row depth (`sort: :depth` with `sort_bias: -center_y * camera.sin_p`).
- **Camera**: Low monumental horizon with mild perspective (`pitch: 14.0°`, `yaw: 0.0°`, `scale: 22.0`, `perspective: 26.0`, `origin: [0.0, 62.0]`).
- **Motion / Loop duration**: `14.0s` seamless loop (`420` frames at 30 fps) — broad horizontal traveling ridges blended with slow diagonal interference swells; subtle breathing pulse on the sun-disc halo.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 118-mustard-horizon-tide`)
- [x] Static SVG keyframe (`bin/export 118-mustard-horizon-tide --at 3.5`)

## Notes & Iterations
- Concept origin: `ideas/concepts/molten-print-dunes.md`.
- v1: Initial build using `Studio::Voxel` 15×8 perspective ocean gazing toward a retro sliced mustard sun-disc inside a clipped newsprint risograph window.
- v2: Visual polish after inspecting rasterized PNG — toned down `grain` (`0.52` → `0.18`), lifted the sliced sun-disc (`sun_y: -36.0`) with layered halo rings so all 3 sky slices breathe above the crests, closed column widths (`1.24×1.28`), and brightened top-face lighting (`light: [0.0, 0.58, -0.82]`).
