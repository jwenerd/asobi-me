# 126 — Sonoran Sunset Saguaros

- **Slug**: `126-sonoran-sunset-saguaros`
- **Collections**: Desert, Botanical, Voxel, Print, Motion
- **Series**: Sonoran 24 Hours
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Golden hour in the **Sonoran 24 Hours** borderless full-bleed 3D series: inspired by `115-eight-bit-saguaro-sunset`, towering multi-armed voxel saguaros and jagged terracotta sandstone spires rotate slowly against a huge low marigold sun and fiery plum-to-coral twilight bands. Edge-to-edge `risograph` grain with `boil: 6` gives the desert dusk warm screenprint texture.

## Visual Direction
- **Palette**: Plum-to-marigold twilight sky (`#2b1a3d` → `#4c264a` → `#6e3252` → `#a34350` → `#c9554a` → `#ec8842` → `#f7c54e`), deep olive-pine saguaros warmed by amber lighting, rust-terracotta peaks shaded toward espresso-plum (`#241326`), and glowing low marigold sun (`#ffe67a`).
- **Background**: Full-bleed oversized twilight sky bands (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 12601)`.

## Motion / Object-to-Art Design
- **Camera**: Smooth 360° orthographic turntable (`yaw = 15.0 + 360.0 * t`, breathing `pitch = 19.0 + 3.5 * sin(TAU * t)`, `scale: 18.2`, `origin: [0.0, 58.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Full 360° rotation sweeping shadows around the bluffs, subtle breathing sun halo, and slow drifting dusk cloud streaks.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 126-sonoran-sunset-saguaros`)
- [x] Static SVG keyframe (`bin/export 126-sonoran-sunset-saguaros --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/sonoran-sunset-saguaros.md` ([Sonoran 24 Hours](../../ideas/concepts/sonoran-twenty-four-hours.md)).
- v1: Initial build with rotating 3D backlit terracotta bluff, hero saguaro pair, huge marigold sun, and full-bleed `risograph(..., boil: 6)`.
- v2: Sculpted distinct dramatic twin-spire cathedral mountain using tall angled `wedge` peaks flanking the sunset saddle.
