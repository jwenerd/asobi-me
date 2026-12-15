# 42 — Risograph Print Study

- **Slug**: `42-risograph-print-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Bold 3-ink risograph poster study built to stress-test `Studio::Effects::Risograph`: overlapping geometric shapes and stylized botanical leaves in Fluorescent Pink, Riso Blue, and Sunflower Yellow with crisp dark-charcoal corner registration crosshairs showcase CMY plate misregistration halos, overprint `multiply` color mixing, organic ink bleed, and stochastic soy-ink halftone dropout on uncoated stock.

## Visual Direction
- **Palette**: Fluorescent Pink (`#FF48B0`), Riso Blue (`#0078BF`), Sunflower Yellow (`#FFB511`), dark charcoal (`#22201E`)
- **Background**: `Studio::Effects.risograph(misregistration: 0.5, grain: 0.55, ink_bleed: 0.25, stock: :cream, seed: 4201)` (`#F5EFE4` uncoated cream stock)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects::Risograph` hybrid SVG pipeline (uncoated fiber stock + optional aging, CMY plate `feOffset` misregistration + `multiply` overprint, `feDisplacementMap` ink bleed, stochastic soy-ink alpha dropout tooth, matte paper overlay)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects.risograph`, `Studio::Geometry.arch`, `Studio::Geometry.pill`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Overlapping 3-ink geometric fields (Riso Blue arch, Fluorescent Pink disc, Sunflower Yellow sun & tilted pill)
  - Swaying dark-charcoal botanical stem, overlapping pink/blue leaves, and rotating seal (`6.0s` seamless loop)
  - Crisp `#22201E` corner registration crosshairs and poster frame
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 4201`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export sketches/42-risograph-print-study`)
- [x] Static SVG (`bin/export sketches/42-risograph-print-study`)
- [x] Loop MP4 (`bin/render-loop --render sketch/42-risograph-print-study`)
- [x] 4-variant PNG sweep (`bundle exec rake effects:verify_risograph`)
