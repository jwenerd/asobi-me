# 56 — Prismatic Sheet Study

- **Slug**: `56-prismatic-sheet-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-15
- **Status**: Active

## Concept
Fine-rib dispersion calibration study built to inspect the `:prismatic_sheet` preset (`pitch: 3.6`, `dispersion: 0.72`, `tilt: 0.38`): crisp high-contrast white, silver, aqua, and violet vertical slit bars, nested rotating diamond frames, and gliding horizontal chevrons cross ultra-fine vertical optical ribs, generating pronounced rainbow-edge fringes along high-contrast boundaries.

## Visual Direction
- **Palette**: Deep ground (`#0A0B12`), crisp white (`#F5F7FA`), silver (`#B8C2D4`), violet (`#B07CFF`), aqua (`#5EEAD4`)
- **Background**: `#0A0B12` preserved by `:prismatic_sheet`'s transparent optical sheet
- **Canvas / Paper**: `[360, 360]` (`:square` preset)
- **Texture / Effects**: `Studio::Effects.resolve(:prismatic_sheet)`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Geometry.world_path`, `Studio::Geometry.diamond`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Calibration square frame with hairline crosshairs and top/bottom optical slit ticks
  - Counter-gliding vertical slit bars and nested oscillating diamond frames
  - Opposing horizontal chevron trackers (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 5601`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 56-prismatic-sheet-study`)
- [x] Static SVG (`bin/export 56-prismatic-sheet-study`)
