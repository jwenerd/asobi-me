# Luminous Dot Field — Autonomous Loop

- **Slug**: `10-luminous-dot-field-loop`
- **Collections**: Geometric & Fields
- **Created**: 2026-12-03
- **Status**: Active

## Concept
An autonomous, seamlessly looping 30-second variation of `09-luminous-dot-field` with no audio or microphone input. The dense 4:3 matrix of 300 minimalist slate circles breathes continuously between pure white paper and rich backlit pitch washes, punctuated by irregular coprime silk-shimmer gusts, deep twilight contrast dips, glowing localized ember pools, and four rotating constellations of staggered firefly echoes.

## Visual Direction
- **Palette**: Monochrome slate (`#3e4752`) at rest; temperature spectrum in motion (vermilion / coral / amber → chartreuse / emerald / cyan → cobalt / violet)
- **Background**: Pure white (`#ffffff`) breathing smoothly into rich backlit editorial washes, frosted twilight depth veils, and deep berry/twilight contrast dips on irregular pulses
- **Canvas / Paper**: `[400, 300]`
- **Texture / Effects**: `glowing`, soft layered optical halos, native SVG linear & radial backlit gradients, `grain: true`

## Object-to-Art / Motion Design
- **Core primitives / Ruby classes**: Single continuous `animate(every: 30.0)` loop composing up to 7 flat layers (`bg_pitch_wash`, `bg_volume_veil`, `bg_beat_dip`, `dot_grid`, `shimmer_layer`, `ember_neighborhoods`, `firefly_echoes`), skipping inactive layers per frame for lean SVG output
- **Arrangements**: `20 × 15` centered 4:3 grid (`300` circles), 8 diagonal temperature bands, and `4` deterministic seeded constellation variants (`seed: 42 + i * 97`) each placing ~78 non-overlapping firefly intersections across 4 size/halo tiers plus cardinal/diagonal ember neighborhoods around 10 Hero Super-Dots
- **Motion / Loop duration**: `30.0s` seamless loop (`900` frames @ `30 fps`, the maximum 30 fps loop supported by `Asobi::Reel::MAX_FRAMES`), driven by coprime harmonic curves (`1, 2, 3, 5, 7, 11` cycles/loop) and `12` irregularly spaced wrap-around pulse events (`1.30s`–`4.35s` intervals; `0.60s` Dramatic Beat Dip, `0.72s` Ember Neighborhood bloom, `0.96s` 4-tier Firefly Echo cascade)
- **Interactivity / Audio**: None — purely autonomous time-based loop

## Export Targets
- [x] Standalone HTML (`bin/export 10-luminous-dot-field-loop`)
- [x] Static SVG keyframe (`bin/export 10-luminous-dot-field-loop --at 5.45`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Replaced live audio/beat triggers (`by(:mic, ...)`, `on_beat(:mic)`) from `09-luminous-dot-field` with periodic coprime polyrhythm drivers and a 12-event irregular wrap-around pulse schedule across a 30.0s (`900`-frame @ `30 fps`) cycle.
- Event at `29.45s` wraps smoothly across `30.0s -> 0.0s` using modular elapsed time `(seconds - ev[:at]) % LOOP_SECONDS` so no pulse is clipped at the loop boundary.
