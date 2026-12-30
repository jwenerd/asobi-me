# 131 — East Broadway Lantern Night

- **Slug**: `131-granville-broadway-night`
- **Collections**: Architecture, Voxel, Print
- **Series**: Granville, OH — 24 Hours on Broadway
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Nightfall in the **Granville, OH — 24 Hours on Broadway** borderless full-bleed series: a cozy locked 3/4 voxel street slice of historic East Broadway brick storefronts with burgundy and forest-green awnings, glowing golden shop windows, and vintage iron globe streetlamps casting warm pools across the brick sidewalk beneath twinkling indigo village stars and `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Indigo village night (`#131936` → `#1e244c` → `#31325a` → `#4a3c60`), warm night-lit brick (`#9e4b44`), painted sage shopfront (`#4d786b`), cream clapboard trim (`#ebe2cf`), burgundy & forest awnings (`#8a2e3e` / `#2f5d4e`), glowing amber windows & globe streetlamps (`#f9d66e` / `#f2a84b`).
- **Background**: Full-bleed oversized indigo sky (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 13101)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 orthographic street-front diorama (`pitch: 21.0°`, `yaw: 24.0°`, `scale: 18.0`, `origin: [0.0, 62.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Breathing golden halos around vintage globe lamps, warm gentle storefront window glow, twinkling pixel stars, and soft drifting firefly specks.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 131-granville-broadway-night`)
- [x] Static SVG keyframe (`bin/export 131-granville-broadway-night --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/granville-broadway-night.md` ([Granville, OH — 24 Hours on Broadway](../../ideas/concepts/granville-twenty-four-hours.md)).
- v1: Initial locked 3/4 East Broadway brick storefronts with awnings, glowing amber windows, vintage globe streetlamps, twinkling stars, and full-bleed `risograph(..., boil: 6)`.
- v2: Visual polish — zoomed camera (`scale: 19.8`, `origin: [0.0, 68.0]`) to frame the cozy street slice more boldly.
