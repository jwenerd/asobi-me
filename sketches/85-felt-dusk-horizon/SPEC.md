# 85 — Felt Dusk Horizon

- **Slug**: `85-felt-dusk-horizon`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-16
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
Layered wool-felt diorama remix of `64-wet-on-wet-study`: vibrant cobalt, orchid magenta, watermelon coral, and golden marigold sky cutouts stack over bright ivory backing while a luminous butter-yellow felt moon, seamlessly drifting compound 3-puff clouds, contrasting royal-violet and midnight-navy mountain ridges, and a bright turquoise-and-cerulean lake with shimmering gold and coral pill reflections breathe across a 6-second seamless loop.

## Visual Direction
- **Palette**: Bright ivory backing (`#FFF9EC`), electric cobalt (`#2E3BFF`), orchid magenta (`#A838C8`), punchy coral (`#FF4D6D`), golden marigold (`#FFB703`), sunny halo (`#FFE066`), butter moon (`#FFF7A8`), bubblegum cloud (`#FF85B3`), cream-peach cloud (`#FFF0C2`), lemon cloud (`#FFE66D`), royal violet far ridge (`#7B2CBF`), midnight navy near ridge (`#1D2D6E`), bright turquoise lake (`#00B4C8`), cerulean deep lake (`#0077B6`), lemon reflection (`#FFF275`), flamingo reflection (`#FF5E7E`), diorama shadow (`#1B1033`)
- **Background**: Bright ivory board (`#FFF9EC`)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: Per-layer tinted `Studio::Materials.texture(:wool_felt, blend: :soft_light)` cutouts with varied grain angles, flat vibrant dyeing (`lighting: 0.0`, `0.08` on moon), crisp `intensity: 0.72–0.80`, fuzzy `edge_roughness: 0.26–0.40`, compound `stage.with_material` clouds, and soft offset diorama drop shadows (clean fuzzy edges, no stitching)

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
- v2: Replaced muted dusk tones and dark radial `lighting:` vignettes with a bright, saturated, high-contrast craft-felt palette (electric cobalt, orchid, coral, marigold, royal violet, midnight navy, bright turquoise, cerulean, and lemon/coral pops) for lively separation between every layer.
