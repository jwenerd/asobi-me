# 135 — Blucifer & DIA at Night

- **Slug**: `135-denver-blucifer-night`
- **Collections**: Architecture, Space, Voxel, Print
- **Series**: Denver, CO — 24 Hours in the Mile High City
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Midnight in the **Denver, CO — 24 Hours in the Mile High City** borderless full-bleed series: a dramatic locked 3/4 voxel tribute to Denver's legendary rearing electric cobalt-blue **Mustang ("Blucifer")** with fiercely **glowing crimson-red eyes**, set boldly before the softly illuminated white peaked tensile tent roof of Denver International Airport under a starry indigo plains sky with `boil: 6` risograph shimmer.

## Visual Direction
- **Palette**: Midnight high-plains sky (`#0e122b` → `#161c3d` → `#22254e` → `#342f59`), electric cobalt Mustang (`#1e5cd6` / `#4794ff` / `#13347d`), fiercely glowing crimson eyes (`#ff2e3b` / `#ff7a70`), illuminated DIA white peaked tents (`#f5f3ed` / `#c8cde0` with warm interior base glow `#f5c86b`), dark slate pedestal (`#282c3e`), twinkling ivory/gold stars.
- **Background**: Full-bleed oversized indigo sky (zero border).
- **Canvas / Paper**: `[360, 360]` (`:square`, full-bleed).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 13501)`.

## Motion / Object-to-Art Design
- **Camera**: Locked 3/4 heroic view (`pitch: 15.0°`, `yaw: 24.0°`, `scale: 18.8`, `origin: [0.0, 68.0]`).
- **Motion / Loop duration**: `16.0s` seamless silent loop (`480` frames at 30 fps = `80` `boil: 6` steps). Hypnotic pulsing crimson halo around Blucifer's eyes, warm-to-cool glow shimmer inside DIA's peaked tents, twinkling stars, and a tiny distant plane beacon gliding slowly across the night sky.
- **Interactivity / Audio**: None (silent ambient loop).

## Export Targets
- [x] Standalone HTML (`bin/export 135-denver-blucifer-night`)
- [x] Static SVG keyframe (`bin/export 135-denver-blucifer-night --at 4.0`)

## Notes & Iterations
- Graduated from `ideas/sketches/denver-blucifer-night.md` ([Denver, CO — 24 Hours in the Mile High City](../../ideas/concepts/denver-twenty-four-hours.md)).
- v1: Initial locked 3/4 voxel rearing Blucifer Mustang with glowing crimson eyes before DIA's peaked white tent roof, distant blinking plane, and full-bleed `risograph(..., boil: 6)`.
- v2: Visual polish — tightened red eye halo so Blucifer's cobalt horse head stays razor-crisp and added dark architectural window piers + richer amber warmth along DIA's terminal base.
