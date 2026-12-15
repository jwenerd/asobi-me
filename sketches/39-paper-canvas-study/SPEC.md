# 39 — Paper Canvas Study

- **Slug**: `39-paper-canvas-study`
- **Collections**: Studies, Tactile
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Minimalist architectural and botanical geometry study built to stress-test `Studio::Effects::Paper` surface coupling: overlapping flat mid-tone fills in muted terracotta, sage, and ochre soak into the cream paper stock and tea-stained discoloration via `multiply`, while crisp dark ink concentric rings, drafting crosshairs, registration ticks, and a smoothly orbiting pendulum arc visibly bend across physical crease ridges.

## Visual Direction
- **Palette**: Dark ink (`#1E1B18`), muted terracotta (`#C85A3A`), sage (`#5B7A62`), ochre (`#D9A441`)
- **Background**: `Studio::Effects.paper(stock: :cream, discoloration: 0.45, crumple: 0.55, grain: 0.35, seed: 3901)` (`#F5EFE4` base stock)
- **Canvas / Paper**: `[360, 360]` (`:square` preset — scales 3× to `1080 × 1080`)
- **Texture / Effects**: `Studio::Effects::Paper` 4-pass hybrid SVG coupling (substrate tooth/discoloration/foxing/creases, ink multiply + crease displacement, soft-light top crease specular pass, viewport clip)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `Studio::Effects.paper`, `Studio::Geometry.arch`, `Studio::Geometry.world_path`, `Studio.compose`, `animate(every: 6.0)`
- **Layers / Systems**:
  - Mid-tone overlapping architectural/botanical blocks (terracotta disc, sage arch, ochre botanical ellipse)
  - Crisp `#1E1B18` drafting frame, crosshairs, concentric measurement rings, and corner registration ticks
  - Orbiting dark-ink pendulum arm, counterweight ring, and swinging arc (`6.0s` seamless loop)
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps, `SEED = 3901`)
- **Interactivity / Audio**: Silent, non-interactive

## Export Targets
- [x] Standalone HTML (`bin/export sketches/39-paper-canvas-study`)
- [x] Static SVG (`bin/export sketches/39-paper-canvas-study`)
- [x] Loop MP4 (`bin/render-loop --render sketch/39-paper-canvas-study`)
- [x] 4-variant PNG sweep (`bundle exec rake effects:verify_paper`)
