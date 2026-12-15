# 53 — Screenprint Study

- **Slug**: `53-screenprint-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Bold Bauhaus gig-poster silkscreen built to inspect the `:screenprint` preset (`#F8F6F0` bright uncoated stock, crisp `0.35` registration, punchy `0.65` screen tooth, minimal `0.15` ink bleed, and `0.05` aging). High-contrast vermilion, cobalt, mustard, and charcoal blocks showcase crisp silkscreen ink edges and bold overprint geometry.

## Visual Direction
- **Palette**: Vermilion (`#D93829`), cobalt (`#1D549F`), mustard (`#EAB308`), charcoal (`#1A1918`)
- **Background**: `canvas_effect: :screenprint` (`#F8F6F0` bright stock)
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:screenprint)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.arch`, `Studio::Geometry.pill`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Cobalt block, mustard arch, vermilion footer bar, and bold charcoal diagonal stripes
  - Drifting vermilion disc, shifting cobalt triangle, rotating charcoal bar, and orbiting mustard marker (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 5301`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 53-screenprint-study`)
- [x] Static SVG (`bin/export 53-screenprint-study`)
