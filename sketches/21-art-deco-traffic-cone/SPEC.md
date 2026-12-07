# 21 — Art Deco Traffic Cone

- **Slug**: `21-art-deco-traffic-cone`
- **Category**: `generative`
- **Created**: 2026-12-07
- **Status**: Active

## Concept
A vintage *New Yorker*–style Art Deco nocturne set on a rain-slicked city avenue: a finite line of five faceted geometric traffic cones recedes diagonally toward a stepped 1930s skyline beneath warm brass streetlamp cones, swaying in staggered gusts as slanted rain streaks, drifting geometric leaves, and sweeping shadow bands pass by on a 16-second seamless loop punctuated once per cycle by a dramatic sweeping coupe headlight beam and wake wobble.

## Visual Direction
- **Palette**: Deco Night Limited Print (inspired by `Studio::Palettes::SUMI_GOLD` on `:ink`)
  - Night sky & outer matte: deep ink (`#11131c`), stepped slate sky (`#1b2030`), skyline silhouette (`#161b2a`)
  - Wet avenue & sidewalk: dark asphalt (`#141826`), avenue slate (`#1c2233`), curb & paving lines (`#2a3247`)
  - Traffic cones: vermilion lit facet (`#d95626`), terracotta shadow facet (`#8c331c`), weighted base (`#3a2224`), reflective collars (`#f4e8c1` / `#b8ad8f`)
  - Accents & lighting: antique brass (`#e0b354`), muted brass (`#8f6f36`), warm cream (`#f4e8c1`), taillight crimson (`#e04832`), cast shadow ink (`#0b0d14`)
- **Background**: `#11131c` (`Studio::Palettes.bg(:ink)`)
- **Canvas / Paper**: `[360, 360]` (`:square`, 4× = 1440×1440)
- **Texture / Effects**: Vintage editorial print grain (`grain: true`), flat geometric facets, translucent brass light cones, and a crisp stepped Art Deco double-rule border cropping the inner `312×312` illustration viewport.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `ArtDecoTrafficCone` module inside `sketches/21-art-deco-traffic-cone/sketch.rb` reusing `lib/studio` (`Studio.sketch(preset: :square, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Color`, `Studio::Geometry`).
  - Uses `Studio::Geometry.world_path`, `Studio::Geometry.diamond`, `Studio::Geometry.star_spike`, and `Studio::Ease.periodic_pulse` for seam-safe envelopes.
- **Layers / Systems**:
  - **Stepped Deco Sky & Skyline**: Static stepped concentric sky arches, 1930s setback skyscraper silhouettes with warm lit window slits, and slowly twinkling 4-point Deco stars.
  - **Avenue, Curb & Brass Streetlamps**: Perspective curb, paving joints, dashed road stripes converging to `[56, -12]`, and two receding Deco streetlamps casting translucent warm brass light cones.
  - **Five Faceted Traffic Cones**: Finite line of 5 geometrically scaled cones receding from `[-96, 126]` toward `[24, 14]`, each built from a weighted base, two-tone lit/shaded trapezoidal facets, dual reflective cream collars, and an angular cast shadow.
  - **Passing Night Atmosphere**: Sweeping diagonal shadow bands across the pavement, 22 slanted Deco rain streaks on integer wrap cycles, and 10 tumbling diamond/kite geometric leaves & paper shards drifting across the avenue.
  - **Once-Per-Loop Surprise Accent (`t ≈ 0.62..0.78`, peak `t = 0.69` / `11.0s`)**: A sweeping twin warm-brass headlight wedge slices diagonally across the wet street, briefly flashing each cone's reflective collars bright cream, swinging cast shadows, and sending a crisp damped wobble down the line of cones before a crimson taillight glint streaks toward the vanishing point.
- **Motion / Loop duration**: `16.0s` seamless loop (`480` frames at `30` fps):
  - Varied ambient wind gusts (`t ≈ 0.18`, `t ≈ 0.44`) + continuous breath (`2` cycles/loop) ripple down the 5 cones with staggered phase.
  - Integer-harmonic rain, shadow-band, and leaf wrap cycles guarantee an invisible seam at `t = 0 / 1`.
- **Interactivity / Audio**: None — pure atmospheric seamless looping sketch.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Deep ink backdrop (`on: "#11131c"`, `grain: true`)
  2. Stepped Deco sky arches, twinkling 4-point stars, and 1930s Manhattan skyline silhouettes
  3. Perspective wet avenue, sidewalk, curb, dashed road centerline, and sweeping ambient shadow bands
  4. Receding brass streetlamp posts and translucent triangular light cones
  5. Background drifting leaves + back-to-front line of 5 faceted traffic cones with dynamic cast shadows
  6. Once-per-loop sweeping twin brass headlight wedge + vanishing taillight glint
  7. Foreground slanted Deco rain streaks and drifting leaves/papers
  8. Outer deep-ink editorial matte + stepped antique brass & cream Art Deco corner frame
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: ArtDecoTrafficCone::INK_NIGHT, grain: true, seed: 2101)`, deterministic `::Random.new(2101)` for stars, rain, and leaves.
- **Frame budget**: `16.0s × 30 fps = 480` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Hero keyframe export at `--at 11` (`t ≈ 0.6875`, peak headlight beam & cone wobble) plus primary `t = 0.0` SVG and standalone HTML.
  - Verify `[360, 360]` editorial framing, crisp stepped Deco border clipping, clear 5-cone perspective rhythm, limited-palette contrast, and seamless loop closure.

## Export Targets
- [x] Standalone HTML (`bin/export 21-art-deco-traffic-cone`)
- [x] Static SVG keyframe (`bin/export 21-art-deco-traffic-cone --at 11`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `21-art-deco-traffic-cone` from locked Issue #62 concept thread (`1C` -> `1B` pure atmospheric night breeze, `2B` `[360, 360]` square editorial spot, `3B` Deco Night palette, 16-second loop with once-per-loop sweeping Deco coupe headlight beam and cone wake wobble).
