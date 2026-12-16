# 85 — Felt Dusk Horizon

- **Slug**: `85-felt-dusk-horizon`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-16
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
Layered wool-felt diorama remix of `64-wet-on-wet-study`: overlapping twilight indigo, dusty plum, coral rose, and apricot sky cutouts stack over a warm cream backing while a glowing butter-gold felt moon, seamlessly drifting compound 3-puff clouds, two cut-felt mountain ridges, and a deep teal lake with shimmering pill reflections breathe across a 6-second seamless loop.

## Visual Direction
- **Palette**: Warm cream backing (`#F1E9D8`), twilight indigo (`#3D4C7A`), dusty plum (`#7E547A`), coral rose (`#D46D74`), apricot glow (`#E8A65C`), butter moon (`#F7E39C`), cloud rose (`#E28D8C`), cloud plum (`#95698B`), misty far ridge (`#6B6B8D`), near ridge (`#434C6E`), lake teal (`#486A84`), lake deep (`#354B6B`), diorama shadow (`#241B2D`)
- **Background**: Warm cream board (`#F1E9D8`)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: Per-layer tinted `Studio::Materials.texture(:wool_felt, blend: :soft_light)` cutouts with varied grain angles, subtle `lighting:` (`0.14–0.28`), fuzzy `edge_roughness:` (`0.26–0.38`), compound `stage.with_material` clouds, and soft offset diorama drop shadows (clean fuzzy edges, no stitching)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Materials.texture(:wool_felt)`, `stage.with_material`, `stage.ellipse`, `stage.circle`, `stage.path`, `Studio::Geometry.world_path`, `Studio::Geometry.pill`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Back-to-front stacked felt sky bands (indigo, plum, coral, apricot) with gentle vertical breathing on indigo and coral bands
  - Softly pulsing apricot felt halo and butter-gold felt moon with subtle drop shadow
  - Three seamlessly wrapping compound 3-puff felt clouds (`stage.with_material` for unified fuzzy silhouettes)
  - Far and near smooth cut-felt mountain ridges with offset diorama depth shadows
  - Layered teal and deep-indigo felt lake cutouts with 7 shimmering butter-gold and coral felt pill reflections
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 8501`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export 85-felt-dusk-horizon`)
- [x] Static SVG (`bin/export 85-felt-dusk-horizon`)

## Notes & Iterations
- v1: Remixed `64-wet-on-wet-study` shapes, dusk palette, and 6.0s seamless loop into a stacked `:wool_felt` cutout diorama with subtle offset shadows and fuzzy felt edges.
