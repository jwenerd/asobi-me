# 15 — Spring Flower Dance

- **Slug**: `15-spring-flower-dance`
- **Category**: `generative`
- **Created**: 2026-12-06
- **Status**: Active

## Concept
A pure flat 2D lineless spring meadow loop inspired by the spring chapter of `02-four-seasons-tree`: a steady, full-green 3-tier branching tree sways gently under a smiling kawaii sun and softly hopping cloud while 8 symmetric smiling flowers perform a seamless 12-second two-act choreography — alternating 4-vs-4 even-and-odd pop-ups for 6 seconds while two frogs on the lower grass each wind up for a staggered effort-hop, then rippling up all together for a joyful synchronized bounce dance joined by both leaping frogs and fluttering pastel butterflies.

## Visual Direction
- **Palette**:
  - Sky: `#a0e4ff`
  - Hill: `#78cf63`
  - Bark (trunk & 3-tier branches): `#82573c`
  - Spring almond leaves (steady, no seasonal change): `#7ad656`, `#62c250`, `#92e26a`
  - Sun & flower centers: `#ffd84d`
  - Cloud: `#ffffff`
  - Kawaii face ink (minimal thin strokes for smiles only): `#4a3728`; cheeks: `#ff9bb0`
  - Flower stems & stem leaves: `#3f9b4c` (stem), `#6ec965` (stem leaves)
  - 8 flower petals (4 left + 4 right, mirrored): `#ff7092`, `#ffd166`, `#b388ff`, `#ff9ebb`, `#ff9f43`, `#56cfe1`, `#ff758f`, `#c77dff`
  - 2 dancing frogs & shadows: `#4cc97b` / `#d2f8be` (left frog), `#38b89a` / `#ccf7df` (right frog), `#62b850` (flat ground shadows)
  - 2 pastel butterflies: `#ff9f68` / `#ffd166` (peach-gold), `#c792ff` / `#ff9ebb` (lavender-pink)
- **Background**: `#a0e4ff` (bright spring sky)
- **Canvas / Paper**: `[270, 480]` (9:16 Instagram Reel via `Studio.sketch(preset: :reel, ...)`, keeping sun at `[-74, -134]`, cloud along `y ∈ [-184, -126]`, centered tree rooted at `[0, 96]`, and all 7 flowers across `x ∈ [-92, +74]` comfortably inside the Reel safe middle band `y ∈ [-168, +134]`)
- **Texture / Effects**: Pure flat 2D lineless shapes — single flat fill per surface, `grain: false`, no outlines, shadows, blurs, or halos. Minimal thin strokes are reserved strictly for kawaii smiles (`#4a3728`) and flower stems (`#3f9b4c`).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `SpringFlowerDance` module inside `sketches/15-spring-flower-dance/sketch.rb` reusing `lib/studio` (`Studio.sketch(preset: :reel, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`).
  - Uses `Studio::Geometry.quad_bezier`, `sample_polyline`, `tapered_ribbon`, `world_path`, and `pill`, plus `Asobi.circle`, `Asobi.ellipse`, `Asobi.petal`, and `Asobi.cloud`.
  - Steady ~100 individual almond leaves (`Asobi.petal`) seeded deterministically from `stage.rng(:spring_canopy)` across 5 primary limbs, 17 secondary twigs, and 5 tertiary forklets, split into back and front leaf layers so the open branching skeleton stays readable.
- **Layers / Systems**:
  - Background sky (`#a0e4ff`), single drifting kawaii cloud (`Asobi.cloud(44)`), and rotating 8-ray kawaii sun.
  - Midground single convex spring hill (`ground_y(x) = 84.0 + 0.0011 * x^2`) and gently swaying 3-tier branching tree with full-green spring foliage (steady `leaf_scale = 1.0`, zero budding or color shifting).
  - Foreground 7 smiling flat flowers grounded at `[fl[:x], ground_y(fl[:x]) + 4.0]`, each with curved swaying stem, 2 stem leaves, 5 rotating petals, yellow center disk, and kawaii face.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps) split into two 6-second flower acts over continuous integer-cycle world motion:
  - **Continuous world motion**:
    - Tree & branch sway: `4` full sine cycles (`sway_phase = t * 4.0 * TAU`), leaf flutter at `2x` (`8` cycles).
    - Sun rays: rotates `90°` (`2/8` full turn, exact 8-fold rotational symmetry).
    - Cloud: `2` complete off-screen-to-off-screen passes (`pass_u = (t * 2.0) % 1.0`, `x: -172 → +172`) with `3` soft buoyant `|sin|` hops, subtle forward surge, puffy scale pulse, and gentle tilt per pass.
    - Butterflies: 2 tiny flat pastel butterflies weaving continuous figure-8 Lissajous loops (`2` cycles in `x`, `4` in `y`, `24` wing-flap cycles) across the lower meadow, expanding their vertical swoop during Act 2.
  - **Act 1 (`0.0s – 6.0s`, `t ∈ [0.0, 0.5)`) — Alternating 4-vs-4 Pop-Ups & Staggered Frog Effort-Hops**:
    - Even flowers (indices `0, 2, 4, 6` — 2 left, 2 right): pop up together with `:out_back` (`0.05s – 0.65s`), wave happily (`0.65s – 2.45s`), and tuck smoothly down (`2.45s – 3.10s`).
    - Odd flowers (indices `1, 3, 5, 7` — 2 left, 2 right): pop up together with `:out_back` right as even flowers tuck (`2.80s – 3.40s`), wave happily (`3.40s – 5.20s`), and tuck smoothly down (`5.20s – 5.85s`).
    - Two flat kawaii frogs on the lower grass (`[-38, 152]` and `[+38, 156]`) each perform one staggered effort-hop (left `1.00–2.40s`, right `3.80–5.20s`): deep squash wind-up with squeezed `> <` effort eyes, puffed cheeks, tiny tremble, and concentrated mouth → big `20px` leap with proud `^ ^` joyful eyes and big smile → soft landing settle.
  - **Act 2 (`6.0s – 12.0s`, `t ∈ [0.5, 1.0)`) — All-8 Ripple Up & Happy Bounce Dance**:
    - Left-to-right ripple pop-up (`6.00s – 7.39s`): all 8 symmetric flowers pop up sequentially across the hill with `:out_back` bounce.
    - Synchronized happy bounce dance (`7.39s – 10.95s`): all 8 flowers dance together with lively wide side-to-side sway, cheerful vertical stem hops (`|sin|` bounce), and extra-playful petal wiggle, while both frogs burst into joyful rhythmic leaps (`14.5px` height, squash-and-stretch, waving arms, shrinking ground shadows) and the butterflies swoop excitedly around them.
    - Clean collective settle (`10.95s – 11.95s`): all 8 flowers tuck smoothly back into the grass and both frogs settle back to cozy idle so `t = 1.0` matches `t = 0.0` seamlessly.
- **Interactivity / Audio**: None — pure passive generative loop for seamless HTML playback and Reel/MP4 export.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Spring sky background (`on: "#a0e4ff"`, `grain: false`)
  2. Single drifting kawaii cloud (`render_cloud`)
  3. Smiling 8-ray kawaii sun (`render_sun`)
  4. Single convex spring hill (`render_hill`)
  5. Back canopy leaf layer (`back_leaves`)
  6. Tapered trunk + 3-tier swaying branch skeleton (`render_trunk`, `render_branch_tiers`)
  7. Front canopy leaf layer (`front_leaves`)
  8. Foreground 7 flat smiling flowers (`render_flowers`)
  9. Lower-meadow 2 cutesy dancing frogs (`render_frogs`)
  10. Foreground 2 fluttering pastel butterflies (`render_butterflies`)
- **Architecture & determinism**:
  - `Studio.sketch(preset: :reel, on: "#a0e4ff", grain: false) do |stage| ... end` using `Asobi.animate(duration: 12.0, fps: 30) { |t| ... }` (or `animate(duration: 12.0, fps: 30)`).
  - Deterministic leaf seeding via `stage.rng(:spring_canopy)` (no unseeded `rand`).
  - Combine `Asobi::Art` collections exclusively with `Studio.compose(*layers)` and `.sum(Asobi.nothing)`.
- **Frame budget**: `12.0s × 30 fps = 360` frames (well within the `<= 900` frame asobi Reel cap).
- **Visual QA checkpoints**:
  - Keyframe inspection:
    - `bin/export 15-spring-flower-dance --at 9.0 --force` (hero SVG during Act 2 all-7 happy bounce dance)
    - Verify Act 1 even-only beat (`t ≈ 1.5s`), Act 1 odd-only beat (`t ≈ 4.5s`), Act 2 ripple (`t ≈ 6.6s`), and seam frames (`t = 0.0s` vs `t ≈ 11.97s`)
  - Framing & safe zones: confirm sun, cloud, full tree canopy, and all 7 flowers stay cleanly inside `[270, 480]` and Instagram Reel safe bounds (`y ∈ [-168, +134]`).
  - Contrast & effects: confirm pure flat lineless aesthetic matches `02-four-seasons-tree` Spring with crisp legibility of all 7 pastel/bright flower colors against the `#78cf63` hill.
  - Loop seam: confirm tree sway (`4` cycles), sun ray rotation (`90°` = `2/8` turn), cloud passes (`2` full off-screen passes), and flower scales (`0.0` at `t = 0` and `t = 1`) wrap with zero jump.

## Export Targets
- [x] Standalone HTML (`bin/export 15-spring-flower-dance`)
- [x] Static SVG keyframe (`bin/export 15-spring-flower-dance --at 9.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as a standalone looping remix of `sequences/02-four-seasons-tree/scenes/spring.rb`.
- v1: Implemented pure flat 2D lineless 12s (`360`-frame) Reel loop with steady full-green 3-tier branching tree, smiling sun, drifting cloud, Act 1 even/odd alternating flower pop-ups (`0–6s`), and Act 2 all-7 ripple-up & happy bounce dance (`6–12s`). Passed `bin/rubocop` and headless `bin/export` (HTML, `t = 0` SVG, and `--at 9.0` hero SVG).
- v2: Upgraded cloud motion to 3 soft billowing `|sin|` hops with gentle surge/puff/tilt per pass; added 2 pure flat kawaii dancing frogs on the lower green grass (cozy breathing in Act 1, synchronized leaping + waving arms in Act 2) and 2 fluttering pastel butterflies weaving continuous figure-8 loops. Re-verified with `bin/rubocop` and `bin/export`.
- v3: Balanced flowers to 8 fully mirrored spots (4 left + 4 right, 4-vs-4 even/odd alternation, added `#c77dff` orchid-violet 8th petal color); added staggered Act 1 single effort-hops for both frogs (`1.00–2.40s` left, `3.80–5.20s` right) with deep squash wind-up, tiny tremble, squeezed `> <` effort eyes, puffed cheeks, concentrated mouth, and proud `^ ^` joyful leaps. Re-verified with `bin/rubocop` and `bin/export`.
