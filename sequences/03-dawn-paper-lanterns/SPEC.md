# 03 — Dawn Paper Lanterns

- **Slug**: `03-dawn-paper-lanterns`
- **Preset**: `square` (`[360, 360]` → `1080×1080`, `24` fps)
- **Canvas / Paper**: `[360, 360]` (1:1 Square, `scale: 3`)
- **FPS**: `24`
- **Duration**: `7.0s` (`168` frames, 2 scenes × `3.0s` + 2 explicit `0.5s` crossfade bridges, seamless mega-loop)
- **Poster**: `{ scene: :rising_lanterns, t: 0.25 }`
- **Created**: 2026-12-07
- **Status**: Active

## Concept
A compact, atmospheric 2-scene looping motion study contrasting warm organic upward drift with crisp radial celestial geometry. Layered flat 2D paper lanterns with soft translucent candle halos float steadily upward over deep indigo ink (`#0e1326`), then crossfade smoothly into counter-rotating concentric geometric gold starlight rings against a slightly lifted pre-dawn twilight sky (`#191d36`) before dissolving seamlessly back into rising lanterns.

## Visual Direction
- **Style & Finish**: Layered flat 2D shapes with soft translucent candle halos and subtle paper grain (`grain: 0.02`) so the lanterns and starlight feel luminous over indigo ink.
- **Palette** (inspired by `Studio::Palettes::SUMI_GOLD` over indigo ink):
  - Skies (6-digit hex for OKLab blending): Scene 1 Deep Indigo `#0e1326` → Scene 2 Pre-Dawn Twilight `#191d36`
  - Warm highlights & gold: Flame White `#fff8df`, Candle Cream `#f4e8c1`, Paper Gold `#e0b354`
  - Lantern paper & accents: Amber Vermilion `#c85a32`, Terracotta Glow `#d96846`, Deep Lacquer `#8c3b2b`, Cap Ink `#4a221d`, Twilight Slate `#2b2d42`
- **Composition & Motion**:
  - **Intimate constellation**: 9 handcrafted paper lanterns distributed across 3 depth layers (3 far, 3 mid, 3 near/hero) with parallax vertical wrap, gentle sine breeze sway, subtle candle flicker, and delicate trailing silk tassels.
  - **Symmetry-locked astrolabe**: 3 concentric counter-rotating geometric gold starlight rings (outer 12-fold CW `+30°/loop`, middle 8-fold CCW `-45°/loop`, inner 6-fold CW `+60°/loop`) plus a counter-rotating 8-point central dawn star built with `Studio::Geometry.star_spike`, `Studio::Geometry.diamond`, and fine segmented orbital arcs.

## Scenes & Transitions
1. **RisingLanterns** (`3.0s` × `1` = `3.0s` / `72`f, `#0e1326`) — 9 warm paper lanterns across 3 depth layers drifting steadily upward with seamless vertical wrapping, gentle breeze sway, translucent candle halos, distant twinkling stars, and rising golden embers over deep indigo ink.
2. → **Crossfade** (`0.5s` / `12`f, `:in_out_cubic`) — Smooth optical dissolve with OKLab sky interpolation (`#0e1326` → `#191d36`) as rising lantern glow blossoms into golden geometry.
3. **StarlightRings** (`3.0s` × `1` = `3.0s` / `72`f, `#191d36`) — 3 concentric counter-rotating geometric gold starlight rings with fine dashed orbital arcs, diffraction star spikes, amber diamond inlays, and pulsing luminous core nodes over pre-dawn indigo twilight.
4. → **Crossfade** (`0.5s` / `12`f, `:in_out_cubic`) — Explicit closing crossfade (`#191d36` → `#0e1326`) keeping the mega-loop tight and seamless back into **RisingLanterns**.

## Build Plan & Verification
- **Module namespace & file layout**:
  - Namespace: `DawnPaperLanterns`
  - Sequence definition: `sequences/03-dawn-paper-lanterns/sequence.rb`
  - Scenes: `sequences/03-dawn-paper-lanterns/scenes/{rising_lanterns,starlight_rings}.rb`
- **Verification checkpoints**:
  - RuboCop lint clean (`bin/rubocop sequences/03-dawn-paper-lanterns`)
  - Studio test suite green (`bundle exec rake test`)
  - Headless export clean (`bundle exec bin/export 03-dawn-paper-lanterns`) generating `preview.html`, `player.html`, `preview.svg`, and `.preview-meta.json`

## Export Targets
- [x] Timeline HTML preview & gallery player (`bundle exec bin/export 03-dawn-paper-lanterns`)
- [x] Gallery poster SVG (`exports/sequences/03-dawn-paper-lanterns/preview.svg`)
- [ ] Rendered MP4 video (`bin/render-sequence 03-dawn-paper-lanterns --force`)

## Notes & Iterations
- v1: Built 2-scene `:square` (`1080×1080`, `24` fps, `7.0s` / `168` frames) seamless loop (`RisingLanternsScene` → `0.5s :crossfade` → `StarlightRingsScene` → `0.5s :crossfade`) with layered flat 2D paper lanterns, translucent candle halos, `grain: 0.02`, OKLab indigo-to-twilight shift, and symmetry-locked counter-rotating gold starlight rings.
- v2: Added a subtle multi-layered warm terracotta glow ring (`#d96846`) framing both the brightest foreground hero lantern in `RisingLanternsScene` (pulsing gently with candle flicker) and the central dawn star emblem in `StarlightRingsScene` (pulsing in sync with `TAU * t`), keeping the loop seam exact.
