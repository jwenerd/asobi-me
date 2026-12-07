# 21 — Art Deco Traffic Cone

- **Slug**: `21-art-deco-traffic-cone`
- **Category**: `generative`
- **Created**: 2026-12-07
- **Status**: Active

## Concept
A vintage *New Yorker*–style Art Deco nocturne set on a rain-slicked city avenue: a finite line of five faceted geometric traffic cones recedes diagonally toward a stepped 1930s skyline beneath tall brass streetlamp cones, swaying in staggered gusts as slanted rain streaks, drifting geometric leaves, and sweeping shadow bands pass by on a 16-second seamless loop punctuated once per cycle by a dramatic Art Deco lightning flash illuminating the entire city and wet road.

## Visual Direction
- **Palette**: Deco Night Limited Print (inspired by `Studio::Palettes::SUMI_GOLD` on `:ink`)
  - Night sky & outer matte: deep ink (`#11131c`), stepped slate sky (`#1b2030`), skyline silhouette (`#161b2a`)
  - Wet avenue & sidewalk: dark asphalt (`#141826`), avenue slate (`#1c2233`), curb & paving lines (`#2a3247`)
  - Traffic cones: vermilion lit facet (`#d95626`), terracotta shadow facet (`#8c331c`), weighted base (`#342024`), reflective collars (`#f4e8c1` / `#b8ad8f`)
  - Accents & lighting: antique brass (`#e0b354`), muted brass (`#8f6f36`), warm cream (`#f4e8c1`), storm silver (`#dbe4f2`), flash cream (`#fff8e4`), cast shadow ink (`#090b12`)
- **Background**: `#11131c` (`Studio::Palettes.bg(:ink)`)
- **Canvas / Paper**: `[360, 360]` (`:square`, 4× = 1440×1440)
- **Texture / Effects**: Crisp clean vector finish (`grain: false`), flat geometric facets, translucent brass light cones, and a stepped Art Deco double-rule border cropping the inner `312×312` illustration viewport.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `ArtDecoTrafficCone` module inside `sketches/21-art-deco-traffic-cone/sketch.rb` reusing `lib/studio` (`Studio.sketch(preset: :square, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Color`, `Studio::Geometry`).
  - Uses `Studio::Geometry.world_path`, `Studio::Geometry.diamond`, `Studio::Geometry.star_spike`, and `Studio::Ease.periodic_pulse` for seam-safe envelopes.
- **Layers / Systems**:
  - **Stepped Deco Sky & Skyline**: Static stepped concentric sky arches, 1930s setback skyscraper silhouettes with warm lit window slits, and slowly twinkling 4-point Deco stars.
  - **Avenue, Curb & Tall Brass Streetlamps**: Perspective left/right curbs, paving joints, and dashed center traffic line all converging to `[74, -12]`, plus two tall (`1.5×` height) receding Deco streetlamps casting wide translucent warm brass light cones.
  - **Five Faceted Traffic Cones**: Finite line of 5 geometrically scaled cones receding from `[-94, 124]` toward `[43, 13]` along the same perspective vanishing point `[74, -12]`, each built from a weighted base, two-tone lit/shaded trapezoidal facets, dual reflective cream collars, and an angular cast shadow.
  - **Passing Night Atmosphere**: Sweeping diagonal shadow bands across the pavement, 22 slanted Deco rain streaks on integer wrap cycles, and 10 tumbling diamond/kite geometric leaves & paper shards drifting across the avenue.
  - **Once-Per-Loop Surprise Accent (`t ≈ 0.68..0.75`, primary peak `t = 0.6875` / `11.0s` + re-strike at `t = 0.722`)**: A sharp double-flicker geometric Art Deco lightning bolt slices behind the skyline, washing the entire sky in storm-silver, rim-lighting every skyscraper roof, flooding the wet road and curb with specular glare, catching the falling rain streaks, and flashing all 5 cones and shadows with a subtle thunder-gust shudder.
- **Motion / Loop duration**: `16.0s` seamless loop (`480` frames at `30` fps):
  - Varied ambient wind gusts (`t ≈ 0.19`, `t ≈ 0.45`) + continuous breath (`2` cycles/loop) ripple down the 5 cones with staggered phase.
  - Integer-harmonic rain, shadow-band, and leaf wrap cycles guarantee an invisible seam at `t = 0 / 1`.
- **Interactivity / Audio**: None — pure atmospheric seamless looping sketch.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Deep ink backdrop (`on: "#11131c"`, `grain: false`)
  2. Stepped Deco sky arches, twinkling 4-point stars, and once-per-loop lightning sky wash + forked Deco bolt
  3. 1930s Manhattan skyline silhouettes
  4. Perspective wet avenue, sidewalk, curb, dashed road centerline, and sweeping ambient shadow bands
  5. Lightning city-rim highlights, full-road glare wash, and wet-asphalt specular sheen
  6. Tall (`1.5×`) receding brass streetlamp posts and translucent triangular light cones
  7. Background drifting leaves + back-to-front line of 5 faceted traffic cones with dynamic cast shadows
  8. Foreground slanted Deco rain streaks (illuminated during lightning) and drifting leaves/papers
  9. Outer deep-ink editorial matte + stepped antique brass & cream Art Deco corner frame
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: ArtDecoTrafficCone::INK_NIGHT, grain: false, seed: 2101)`, deterministic `::Random.new(2101)` for stars, rain, and leaves.
- **Frame budget**: `16.0s × 30 fps = 480` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Hero keyframe export at `--at 11` (`t = 0.6875`, peak lightning bolt + full city & road illumination) plus primary `t = 0.0` SVG and standalone HTML.
  - Verify `[360, 360]` editorial framing, clean grain-free vector finish, tall `1.5×` streetlamps, clear 5-cone perspective rhythm, and seamless loop closure.

## Export Targets
- [x] Standalone HTML (`bin/export 21-art-deco-traffic-cone`)
- [x] Static SVG keyframe (`bin/export 21-art-deco-traffic-cone --at 11`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `21-art-deco-traffic-cone` from locked Issue #62 concept thread (`1C` -> `1B` pure atmospheric night breeze, `2B` `[360, 360]` square editorial spot, `3B` Deco Night palette, 16-second loop with once-per-loop sweeping Deco coupe headlight beam and cone wake wobble).
- v2: Made streetlamps `1.5×` taller with wider light cones, removed the headlight sweep in favor of a once-per-loop double-flicker Art Deco lightning bolt that illuminates the entire sky, skyline rims, wet road, rain, and cones, and disabled paper grain (`grain: false`).
- v3: Corrected the road perspective so the dashed center traffic line, left/right curbs, wet-asphalt lightning sheen, and all five cones converge consistently along the same diagonal angle toward `[74, -12]`.
