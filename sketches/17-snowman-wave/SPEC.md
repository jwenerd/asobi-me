# 17 — Snowman Wave

- **Slug**: `17-snowman-wave`
- **Collections**: Characters, Winter
- **Created**: 2026-12-07
- **Status**: Active

## Concept
A cozy, ultra-minimal winter twilight square plate: a small 3-ball snowman with a crimson-and-gold striped scarf, carrot nose, coal face, and jaunty charcoal top hat stands near the crest of a smooth snow hill beneath a glowing crescent moon and softly twinkling stars, steadily waving its right twig arm hello back and forth as three parallax layers of snow drift down on a seamless 4-second loop.

## Visual Direction
- **Palette**: Cozy Starry Winter Twilight (Option 1A)
  - Sky: deep midnight-indigo (`#0f1933`) with subtle twilight horizon glow (`#192d57`)
  - Moon & starlight: pale-gold crescent moon (`#fff4cc`, `glowing`), twinkling pinprick stars (`#e8f1ff`, `#fff4cc`)
  - Snow & snowman: crisp snow-white (`#f7fbff`) with soft cool ice-blue shading (`#dcebfa`, `#bdd6ef`, `#a7c4e2`, `#89acd2`)
  - Warm accents: crimson scarf & hat ribbon (`#d94b4b`), warm gold stripes & buckle (`#f4c95d`), carrot orange nose (`#f07c2e` / `#c95d18`)
  - Coal, hat & twigs: coal ink (`#1e2436`), moonlit charcoal hat (`#2c3654`, rim `#566791`), moonlit twig wood (`#946948`, `#6f4b32`, highlight `#b88c68`)
- **Background**: `#0f1933` (deep winter midnight-indigo)
- **Canvas / Paper**: `[360, 360]` (`:square`, 3× = 1080×1080)
- **Texture / Effects**: Crisp grainless storybook vector finish (`grain: false`), `glowing` crescent moon with soft layered moonlight halo, smooth 3-step radial moonlight shading on snowballs, and clean opacity depth across three snowfall parallax tiers.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `SnowmanWave` module inside `sketches/17-snowman-wave/sketch.rb` reusing `lib/studio` (`Studio.sketch(preset: :square, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`).
  - Uses `Studio::Geometry.world_path`, `tapered_ribbon`, `pill`, and `star_spike`, plus `Asobi.moon`, `Asobi.circle`, `Asobi.ellipse`, and `Asobi.nothing`.
  - Deterministic seeding via `stage.rng(:stars)`, `stage.rng(:snow_back)`, `stage.rng(:snow_mid)`, and `stage.rng(:snow_front)`.
- **Layers / Systems**:
  - **Sky & Celestials**: Midnight-indigo backdrop with subtle horizon lift, 38 deterministic twinkling stars (dots + subtle 4-point glints), and an upper-left `glowing` crescent moon (`[-112, -114]`).
  - **Ultra-Minimal Hill (Option 3B)**: Single smooth convex snow hill (`hill_y(x) = 74.0 + 0.00095 * x^2`) with soft cool-blue lower slope shading and a grounded contact shadow directly under the snowman — zero extra props (no trees, cabins, or background ridges).
  - **Small 3-Ball Snowman**: Perched centered near the hill crest (`~103px` tall inside the `360px` square), featuring 3 moonlight-shaded snowballs, resting left twig arm, articulated waving right twig arm with 3 forked twig fingers, coal buttons & face, carrot nose, crimson-and-gold scarf with gently fluttering tail, and slightly tilted charcoal top hat dusted with a puff of fresh snow.
  - **3-Layer Toroidal Parallax Snowfall**: Distant back flakes (`tile_h = 198.0`, `49.5 px/s`), midground flakes (`tile_h = 264.0`, `66.0 px/s`), and crisp foreground flakes (`tile_h = 396.0`, `99.0 px/s`) with integer-cycle horizontal sine sway.
- **Motion / Loop duration**: `4.0s` seamless loop (`120` frames at `30` fps, Option 2B — Minimal Steady Wave):
  - **Waving Arm**: `2` complete smooth sine wave cycles per `4.0s` loop (`wave_phase = t * 2.0 * TAU`), pivoting at the right shoulder (`-44° ± 16°`) with natural phase-lagged forearm follow-through (`±15°`) so the forked twig hand waves hello smoothly back and forth.
  - **Secondary Calm Life**: Subtle `±2.5°` counter-sway on the left arm, gentle `±1.4px` scarf-tail flutter (`2` cycles), integer-harmonic star twinkle (`1–2` cycles), and soft `1`-cycle moonlight halo breath.
  - **Seamless Snowfall**: Periodic vertical tiling (`tile_h`) ensures every layer falls at its own parallax speed while wrapping identically between `t = 0` and `t = 1`.
- **Interactivity / Audio**: None — pure passive seamless looping sketch.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Midnight-indigo sky (`on: "#0f1933"`, `grain: false`) + subtle twilight horizon band
  2. Twinkling deterministic starfield (`render_stars`)
  3. Upper-left `glowing` crescent moon + soft breathing halo (`render_moon`)
  4. Back parallax snowfall layer (`render_snow_layer` — `:back`)
  5. Single convex snow hill + cool-blue slope shading + snowman contact shadow (`render_hill`)
  6. Small 3-ball snowman: resting left twig arm, articulated waving right twig arm, shaded snowballs, coal buttons, crimson-and-gold scarf, face & carrot nose, tilted top hat (`render_snowman`)
  7. Midground parallax snowfall layer (`render_snow_layer` — `:mid`)
  8. Foreground crisp snowfall layer (`render_snow_layer` — `:front`)
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: SnowmanWave::SKY_DEEP, grain: false, seed: 1701)`, isolated `stage.rng(...)` streams, `Studio.compose` / `.sum(Asobi.nothing)` composition.
- **Frame budget**: `4.0s × 30 fps = 120` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Hero keyframe export at `--at 0.5` (`t = 0.125`, expressive outer wave peak) plus primary `t = 0.0` mid-wave SVG and standalone HTML.
  - Confirm square `[360, 360]` framing, crisp contrast of snow and waving twig hand against `#0f1933`, small-snowman scale on the hill crest, zero extra props, and exact loop seam at `t = 0` / `t = 1`.

## Export Targets
- [x] Standalone HTML (`bin/export 17-snowman-wave`)
- [x] Static SVG keyframe (`bin/export 17-snowman-wave --at 0.5`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `17-snowman-wave` from locked thread spec (1A Cozy Starry Winter Twilight, 2B Minimal Steady 4s Wave, 3B Ultra-Minimal Plate) with `[360, 360]` square stage, glowing crescent moon, twinkling stars, smooth shaded snow hill, small 3-ball snowman with articulated waving twig arm, and 3-layer seamless toroidal snowfall.
