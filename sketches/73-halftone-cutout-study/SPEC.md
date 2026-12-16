# 73 — Halftone Cutout Study

- **Slug**: `73-halftone-cutout-study`
- **Collections**: Studies, Materials
- **Created**: 2026-12-15
- **Status**: Active

## Concept
A pop-art graphic poster on textured newsprint pairing `Studio::Materials.halftone` with `canvas_effect: :paper`: three bold overlapping cutouts (a large circle, a 5-point star, and a sweeping wave band) orbit and cross smoothly while their contrasting rotated Ben-Day dot screens (`15°`, `45°`, `75°`) remain locked to the page (`space: :world`).

## Visual Direction
- **Palette**: Newsprint (`#F8F1E5`), crimson screen (`#E63946`), navy screen (`#1D3557`), amber screen (`#E88D2A`), poster ink (`#1A1918`)
- **Background**: `canvas_effect: :paper` over `#F8F1E5`
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Materials**: `Studio::Materials.halftone` (`space: :world` `<pattern>` screens stacked underneath `Studio::Effects.paper`)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.halftone`, `Studio::Effects.paper`, `Stage#circle`, `Stage#polygon`, `Stage#path`, `animate(every: 4.0)`
- **Motion / Loop duration**: `4.0s` seamless loop (`120` frames at 30 fps, `SEED = 7301`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 73-halftone-cutout-study`)
- [x] Static SVG (`bin/export 73-halftone-cutout-study`)
