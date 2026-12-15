# 63 — Watercolor Koi Pond Study

- **Slug**: `63-watercolor-wash-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Luminous cold-press watercolor koi pond study built to showcase `Studio::Effects::Watercolor` (`:watercolor` preset): translucent cerulean and teal pond washes glaze over dimpled cotton paper while two articulated koi in vermilion-orange and butter-gold weave through softly rippling water, drifting notched lily pads, and a breathing rose lotus.

## Visual Direction
- **Palette**: Cold-press cotton (`#F7F3EA`), pond teal (`#4D96A8` / `#78BCC6`), vermilion koi (`#D9593D` / `#A83A28`), butter-gold koi (`#E8B23A` / `#C77A28`), lily sage (`#4D8C57` / `#70AA72`), lotus rose (`#E6768A` / `#F2A7B5`)
- **Background**: `canvas_effect: :watercolor` (`:cold_press` `#F7F3EA` cotton paper)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects.resolve(:watercolor)` (`stock: :cold_press`, `pooling: 0.55`, `bloom: 0.45`, `granulation: 0.45`, `tooth: 0.50`, `aging: 0.18`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects::Watercolor`, `Studio::Geometry.world_path`, `Studio::Geometry.arc_points`, `Studio::Geometry.polar_point`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Layered translucent cerulean/teal pond water washes and expanding ripple rings
  - Two sinuous swimming koi with articulated curved spines, dorsal markings, and translucent tails
  - Three gently bobbing notched lily pads and a breathing rose-pink lotus blossom
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 6301`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 63-watercolor-wash-study`)
- [x] Static SVG (`bin/export 63-watercolor-wash-study`)
- [x] 4-variant PNG sweep (`bundle exec rake effects:verify_watercolor`)
