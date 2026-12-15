# 60 — Linen Aida Folk Tapestry Study

- **Slug**: `60-linen-aida-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Scandinavian folk-art tulip and songbird study crafted for the chunky 11-count `:linen_aida` preset (`fabric: :linen`, `pitch: 9.5`, `relief: 0.78`, `weave: 0.72`): heavy crimson, pine green, mustard ochre, and slate-blue motifs sit proudly atop rustic oatmeal linen with pronounced woven thread relief and deep corner pin-holes.

## Visual Direction
- **Palette**: Oatmeal linen (`#E5DAC3`), crimson (`#B83636`), vermilion (`#D95843`), mustard ochre (`#DFA233`), pine (`#2E5E4E`), sage (`#4C8268`), slate blue (`#3A5878`)
- **Background**: `canvas_effect: :linen_aida` (`:linen` `#E5DAC3` coarse woven cloth)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects.resolve(:linen_aida)` (`fabric: :linen`, `pitch: 9.5`, `relief: 0.78`, `weave: 0.72`, `aging: 0.30`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects::CrossStitch`, `Studio::Geometry.world_path`, `Studio::Geometry.diamond`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Stepped Nordic corner diamonds and pine ground bar
  - Swaying crimson & ochre tulip with wide pine leaves
  - Bobbing slate-blue songbird perched beside the tulip
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 6001`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 60-linen-aida-study`)
- [x] Static SVG (`bin/export 60-linen-aida-study`)
