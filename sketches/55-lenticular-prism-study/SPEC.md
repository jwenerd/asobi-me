# 55 — Lenticular Prism Study

- **Slug**: `55-lenticular-prism-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Obsidian collectible-card relic study built to showcase `Studio::Effects::Lenticular` (`:lenticular` preset): a beveled dark-jewel card frame, counter-orbiting calibration markers, gliding horizontal geometric pills, and a slowly rotating faceted diamond monolith in ivory, gold, coral, and ice cyan slide across vertical cylindrical ribs, catching tactile parallax slices and delicate rainbow-edge chromatic dispersion along high-contrast borders.

## Visual Direction
- **Palette**: Obsidian (`#0B0D14`), ivory (`#F7F5EE`), gold (`#F4C95D`), coral (`#FF6B6B`), ice cyan (`#6CE5FF`), slate (`#48526B`)
- **Background**: `#0B0D14` preserved by `:lenticular`'s transparent optical sheet (`substrate: :none`)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects.resolve(:lenticular)` (`pitch: 5.0`, `parallax: 0.42`, `dispersion: 0.42`, `rib_sheen: 0.36`, `tilt: 0.25`, `orientation: :vertical`, `substrate: :none`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects::Lenticular`, `Studio::Geometry.world_path`, `Studio::Geometry.diamond`, `Studio::Geometry.pill`, `Studio::Geometry.polar_point`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Double-line beveled collectible-card border with notched corner diamonds and hairline edge ticks
  - Concentric calibration rings with counter-orbiting gold and cyan markers
  - Slowly rotating faceted diamond monolith and horizontal gliding pills crossing vertical optical ribs
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 5501`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 55-lenticular-prism-study`)
- [x] Static SVG (`bin/export 55-lenticular-prism-study`)
- [x] 4-variant PNG sweep (`bundle exec rake effects:verify_lenticular`)
