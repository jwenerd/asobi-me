# 62 — Midnight Sampler Celestial Moth Study

- **Slug**: `62-midnight-sampler-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Luminous folk-art lunar moth and crescent moon sampler built for the dark `:midnight_sampler` preset (`fabric: :navy`, `pitch: 8.0`, `relief: 0.72`, `weave: 0.62`): butter gold, coral rose, seafoam mint, lilac, and cream floss stitches stand out vividly against deep indigo-navy Aida cloth with dark corner pin-holes and cotton thread sheen.

## Visual Direction
- **Palette**: Deep navy Aida (`#1D273B`), butter gold (`#F7D560`), coral rose (`#E87A90`), seafoam mint (`#7CE0C3`), lilac (`#B89CF2`), cream floss (`#F6F1E3`)
- **Background**: `canvas_effect: :midnight_sampler` (`:navy` `#1D273B` dark Aida cloth)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects.resolve(:midnight_sampler)` (`fabric: :navy`, `pitch: 8.0`, `relief: 0.72`, `weave: 0.62`, `aging: 0.22`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects::CrossStitch`, `Studio::Geometry.arc_points`, `Studio::Geometry.star_spike`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Corner 4-point celestial embroidery stars and lilac border pips
  - Butter-gold crescent moon bobbing gently above the moth
  - Flapping lunar moth with patterned seafoam, coral, and lilac wings
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 6201`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 62-midnight-sampler-study`)
- [x] Static SVG (`bin/export 62-midnight-sampler-study`)
