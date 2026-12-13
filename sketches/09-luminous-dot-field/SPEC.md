# Luminous Dot Field

- **Slug**: `09-luminous-dot-field`
- **Collections**: Geometric & Fields
- **Created**: 2026-12-03
- **Status**: Active

## Concept
A dense 4:3 matrix of 300 minimalist slate circles resting on pure white paper that transforms with live microphone audio into bold backlit color washes, dramatic twilight beat dips, glowing localized ember pools, silk-like row shimmer, and cascading multi-tier firefly super-dots anchored right on the grid.

## Visual Direction
- **Palette**: Monochrome slate (`#3e4752`) at rest; pitch-steered temperature spectrum in motion (vermilion / coral / amber on lows → chartreuse / emerald / cyan on mids → cobalt / violet on highs)
- **Background**: Pure white (`#ffffff`) at rest, shifting boldly into rich pitch-steered editorial gradients and snapping into a deep twilight/berry Dramatic Beat Dip on every beat
- **Canvas / Paper**: `[400, 300]`
- **Texture / Effects**: `glowing`, soft layered optical halos, native SVG linear & radial backlit gradients, `grain: true`

## Object-to-Art / Motion Design
- **Core primitives / Ruby classes**: Flat 7-part reactive stack (1 static top-level frame for partial DOM updates & 60fps playback): bold backlit paper gradient wash, volume depth veil, dramatic beat dip, `20 × 15` dot matrix (`circle`), chromatic silk shimmer layer, localized ember neighborhood layer, and 4 staggered firefly echo tiers anchored on grid intersections
- **Arrangements**: `20 × 15` centered 4:3 grid (`300` circles), 8 diagonal temperature bands, ~78 deterministic non-overlapping firefly intersections across 4 size/halo tiers (`seed: 42`), plus cardinal/diagonal ember neighborhoods around the 10 Hero Super-Dots
- **Motion / Loop duration**: Purely sound-reactive top-level frame (zero idle DOM rebuilds); `0.60s` Dramatic Beat Dip; `0.72s` Ember Neighborhood bloom; `0.96s` 4-tier staggered Firefly Echo cascade
- **Interactivity / Audio**:
  - `by(:mic, :pitch)` — rich saturated backlit paper gradient + monochrome-to-temperature dot gradient & soft halos
  - `by(:mic)` — backlit twilight depth veil on louder passages
  - `by(:mic, :mid)` — alternating row / diagonal chromatic silk shimmer
  - `on_beat(:mic)` — Dramatic Beat Dip (deep twilight/berry contrast snap), Localized Ember Neighborhoods radiating around each Hero Super-Dot, and 4 staggered Firefly Echo waves (Hero Super-Dots → Mid Echoes → Crisp Sparks → Afterglow)
  - *(Switch `AUDIO_SOURCE = :music` + add `play "track.mp3"` to drive from a bundled track)*

## Export Targets
- [x] Standalone HTML (`bin/export 09-luminous-dot-field`)
- [x] Static SVG keyframe (`bin/export 09-luminous-dot-field --at 0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Click or press any key on the sketch in the browser to grant microphone access and begin live audio reactivity.
- Replaced the full-canvas diagonal beat wave with Localized Ember Neighborhoods radiating around 10 Hero Super-Dots, expanded beat-triggered pop dots to ~78 intersections across 4 size/halo tiers, and deepened the background reactivity with bold pitch gradients plus a Dramatic Beat Dip.
