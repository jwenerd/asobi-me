# 65 — Hot-Press Botanical Citrus Study

- **Slug**: `65-hot-press-wash-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Editorial naturalist citrus study crafted for the crisp `:hot_press_wash` preset (`stock: :hot_press`, `pooling: 0.48`, `bloom: 0.22`, `granulation: 0.28`, `tooth: 0.22`): smooth cotton paper preserves delicate botanical edges while overlapping sage, emerald, and olive-gold leaves, plump warm tangerines, and blush-ivory blossoms reveal translucent watercolor glazing and tidy drying tide-lines.

## Visual Direction
- **Palette**: Hot-press cotton (`#FAF7F1`), olive bark (`#5B523B`), sage leaf (`#7CA46A`), botanical green (`#3D6E48`), olive-gold (`#94A852`), citrus tangerine (`#EA8C2A` / `#F2B438`), petal blush (`#F2CFC7` / `#E49A94`), stamen gold (`#E5A928`)
- **Background**: `canvas_effect: :hot_press_wash` (`:hot_press` `#FAF7F1` smooth botanical cotton)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects.resolve(:hot_press_wash)` (`stock: :hot_press`, `pooling: 0.48`, `bloom: 0.22`, `granulation: 0.28`, `tooth: 0.22`, `aging: 0.10`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects::Watercolor`, `Studio::Geometry.world_path`, `Studio::Geometry.tapered_ribbon`, `Studio::Geometry.polar_point`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Gently swaying arching olive-bark citrus branch and side twigs
  - Overlapping translucent botanical leaves in three glazed greens with delicate midribs
  - Three warm citrus fruits, three 5-petal blossoms with golden stamens, and drifting petals
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 6501`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 65-hot-press-wash-study`)
- [x] Static SVG (`bin/export 65-hot-press-wash-study`)
