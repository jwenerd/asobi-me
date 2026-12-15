# 59 — Cross-Stitch Sampler Study

- **Slug**: `59-cross-stitch-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Cheerful kawaii sprout-in-pot and orbiting honeybee sampler built to showcase `Studio::Effects::CrossStitch` (`:cross_stitch` preset): bold terracotta, leafy green, crimson, and golden shapes snap onto a 14-count warm ivory Aida grid (`pitch: 7.5`), turning every animated curve into plump, shaded X-stitches with visible corner needle-holes and soft cotton-floss sheen.

## Visual Direction
- **Palette**: Warm ivory Aida (`#F4EFE2`), terracotta (`#C85A3A`), clay (`#DF7452`), leaf green (`#3E8440` / `#78BF5A`), honeybee gold (`#F2BE36`), heart crimson (`#D64550`), espresso (`#2E221D`)
- **Background**: `canvas_effect: :cross_stitch` (`:ivory` `#F4EFE2` basket-weave Aida cloth)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects.resolve(:cross_stitch)` (`fabric: :ivory`, `pitch: 7.5`, `relief: 0.65`, `weave: 0.55`, `aging: 0.18`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects::CrossStitch`, `Studio::Geometry.world_path`, `Studio::Ease.window`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Dotted folk sampler frame with four crimson corner hearts
  - Bobbing terracotta pot with blinking kawaii face and swaying twin-leaf sprout
  - Orbiting golden honeybee with fluttering wings snapping stitch-by-stitch across the grid
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 5901`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 59-cross-stitch-study`)
- [x] Static SVG (`bin/export 59-cross-stitch-study`)
- [x] 4-variant PNG sweep (`bundle exec rake effects:verify_cross_stitch`)
