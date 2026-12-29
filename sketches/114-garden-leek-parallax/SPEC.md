# 114 — Garden Leek Parallax

- **Slug**: `114-garden-leek-parallax`
- **Collections**: Characters, Kawaii, Botanical
- **Created**: 2026-12-28
- **Status**: Active
- **Canvas / Paper**: `[400, 300]`

## Concept
A smooth, gentle, lineless flat-pastel storybook vegetable garden seen straight-on at eye level across five parallax depth planes—morning sky and drifting clouds, rolling meadow hills, a warm cedar picket fence, a rich garden furrow holding the plump kawaii leek and its tiny companion sprout, and soft out-of-focus foreground grass and drifting petals. Across a meditative 12-second seamless loop driven by a gentle figure-8 camera sway, the leek breathes softly and blinks, glances right as the companion sprout wiggles excitedly, and bursts into a squash-and-stretch joyful bounce with happy `^ ^` eyes, a `"D"` smile, fluttering fanned leaves, and rising pastel hearts when the sprout blooms into a flower.

## Visual Direction
- **Palette**: Sunny morning picture-book botanical pastels keeping direct character hex continuity with `19-kawaii-blinking-leek` and `20-kawaii-leek-hi-liz`:
  - Sky & Sun: morning sky zenith (`#d4eaf7`), mid sky (`#e6f3f5`), warm cream horizon (`#f8f4e6`), butter sun (`#fff3bd` / `#fff9dc`), clouds (`#fffdf8` lit, `#e8f0f4` soft underside)
  - Distant Hills & Trees: far misty sage (`#c7d9ca`), nearer meadow (`#aec8a2`), distant rounded shrubs (`#96b58b` / `#83a378`), subtle sunbeam wash (`#fffbe6`)
  - Cedar Picket Fence & Midground Shrubs: lit cedar (`#d9ab82`), warm cedar rails (`#c49269`), recessed fence shadow (`#ad7d57`), lush garden shrubs (`#85a678` / `#6f9165`)
  - Garden Furrow & Soil: back soil mound (`#7c5b44`), main furrow (`#684b37`), front soil lip (`#573e2d`), warm pebbles (`#c2b9aa` / `#a69d8f`), clover tufts (`#85a676`)
  - Smooth Kawaii Leek: creamy bulb (`#f7f4ea`, left highlight `#fffdf8`, crescent shade `#e8e0cc`), pale celadon sheath (`#dce6c6`), sage stalk (`#a3b18a`), fresh leek green (`#7fa074`), botanical leaf green (`#588157`), leaf fold (`#3a5a40` / `#92b082`)
  - Kawaii Face & Story Beat: deep ink (`#2b2d42`) eyes/arcs/mouth rim, pure white (`#ffffff`) dual catchlights, pastel blush (`#ffb3c1`), berry mouth cavity (`#3d2638`), rosy tongue (`#ff8fa3`), soft hearts (`#ff8fa3`, `#ffb3c1`, `#ff6b8a`), companion blossom petals (`#ffd6e0`, `#ffcad4`, `#fff3b0`), warm gold center & sparkles (`#ffe27a`, `#fff8dc`)
  - Foreground Depth Silhouettes: deep botanical grass blades & clover framing corners (`#486b46`, `#385739`) with soft lens blur (`blurred(1.6)`) + drifting sunlit pollen/petals
- **Background**: `#d4eaf7` (soft morning sky zenith, covered seamlessly by layered horizon bands)
- **Canvas / Paper**: `[400, 300]` (`:landscape`, Classic 4:3, `3× = 1200×900`). Eye-level framing with `±65px` horizontal overscan on background/midground layers (`x ∈ [-270, +270]`) so the 5-plane figure-8 camera parallax never reveals canvas edges.
- **Texture / Effects**: Crisp smooth flat-pastel picture-book vector (`grain: false`), completely lineless organic curves (`smooth: true`, zero boxy edges), crisp `#2b2d42` reserved strictly for the kawaii eyes/smile, and gentle shallow-DOF blur (`blurred(1.6)`) on the foreground grass framing plane only.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `GardenLeekParallax` built on `Studio.sketch(preset: :landscape, ...)` using `Studio::Ease` (`TAU`, `window`, `periodic_pulse`, `out_back`, `in_out_sine`, `in_out_cubic`), `Studio::Geometry` (`world_path`, `cubic_bezier`, `tapered_ribbon`, `ellipse_points`), `Studio::Color`, `Asobi.heart` / `circle` / `ellipse`, and `Studio.compose`.
  - Modules: `CameraParallax`, `BackdropPlanes`, `HeroLeek`, `CompanionSprout`, `CelebrationFX`, and `ForegroundPlane`.
- **Layers / Systems (5 Parallax Depth Planes)**:
  - Driven by smooth figure-8 camera sway (`cam_x = Math.sin(t * TAU)`, `cam_y = Math.sin(t * 2.0 * TAU)`):
    - **Plane 0** (Sky, Sun, Drifting Clouds): `(-4.0, -1.5)`
    - **Plane 1** (Rolling Meadow Hills, Distant Trees, Sunbeams): `(-9.5, -2.8)`
    - **Plane 2** (Cedar Picket Fence, Back Shrubs, Wildflowers): `(-15.5, -4.2)`
    - **Plane 3** (Hero Garden Furrow, Smooth Kawaii Leek, Companion Sprout, Hearts & Sparkles): `(-22.0, -5.8)`
    - **Plane 4** (Soft-Blurred Foreground Grass/Clover Silhouettes & Drifting Petals/Pollen): `(-36.0, -9.0)`
- **Motion / Loop duration**: `12.0s` silent seamless loop (`360` frames at 30 fps) with 3-beat choreography:
  - **Beat 1 (`0.0s–4.2s`)**: Calm breathing squish, gentle leaf sway, single blink (`1.6s`) & double blink (`3.1s` / `3.5s`).
  - **Beat 2 (`4.2s–6.0s`)**: Eyes glance right (`+4.2px`) toward the companion sprout as the little bud wiggles playfully (`±9°`).
  - **Beat 3 (`6.0s–11.2s`)**: Sprout blooms open (`:out_back`) into a 5-petal pastel flower; leek performs a squash-and-stretch joyful bounce (`5.85s–6.95s`) with faster celebratory leaf flutter, joyful `^ ^` squint eyes (`6.1s–8.8s`, transitioning smoothly back to wide glossy eyes with a happy blink near `9.6s`), happy `"D"` open mouth with clipped rosy tongue, warmed blush, and 4 rising smooth pastel hearts + golden sparkles, all settling cleanly back to calm idle before `11.5s`.
- **Interactivity / Audio**: None (silent ambient parallax loop).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Plane 0: Morning sky zenith-to-cream horizon gradient bands, butter sun with soft halo, and drifting fluffy clouds (`±65px` overscan).
  2. Plane 1: Far misty sage & nearer meadow rolling hills, soft rounded distant shrubs, and subtle angled morning sunbeam wash.
  3. Plane 2: Warm cedar picket fence with rounded tops, recessed rails, lush midground shrubs, and tiny pastel wildflowers.
  4. Plane 3: Layered cocoa garden furrow (back mound behind leek/sprout, main furrow bed, front soil lip overlapping bulb root base), warm pebbles & clover tufts, smooth kawaii leek (tapered-ribbon fanned leaves, curved creamy bulb/celadon sheath/sage stalk, glossy/glance/blink/`^ ^` eyes, blush, morphing smile-to-`"D"` mouth), wiggling/blooming 5-petal companion sprout, 4 smooth rising hearts, and golden sparkles.
  5. Plane 4: Soft-blurred (`blurred(1.6)`) deep botanical grass/clover framing silhouettes at bottom corners plus lazily drifting sunlit pollen and pastel petals.
- **Architecture & determinism**: `::Random.new(SEED)` for deterministic clouds, wildflower scatter, soil pebbles, and drifting pollen/petals; `Studio.compose` / `.reduce(:+)` for all `Asobi::Art` composition; base-anchored squash-and-stretch transforms around `(leek_x, ground_y)`.
- **Frame budget**: `12.0s × 30 fps = 360` frames (well within the `900`-frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe exports: `bin/export 114-garden-leek-parallax --at 5.00 --force` (glance right + sprout wiggle), `--at 6.60 --force` (peak joyful bounce + `^ ^` eyes + blooming flower + rising hearts), `--at 8.50 --force` (open flower + `"D"` smile), and primary `--force` (`t = 0.0s`).
  - Smoothness & overscan: verify zero boxy edges, smooth Bézier curves, and zero uncovered canvas edges across peak `±1.0` figure-8 parallax excursions (`x ∈ [-270, +270]`).
  - Face & story-beat readability: crisp `#2b2d42` eyes/smile on the creamy bulb, clean clipped tongue in `"D"` mouth, smooth transition through wide/glance/blink/`^ ^` states.
  - Loop seam: verify periodic camera sway, drifting clouds/pollen, breathing, leaf sway, flower tuck, and heart fade wrap cleanly between `t = 12.0s` and `t = 0.0s`.

## Export Targets
- [x] Standalone HTML (`bin/export 114-garden-leek-parallax`)
- [x] Static SVG keyframe (`bin/export 114-garden-leek-parallax --at 6.60`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `/sketch-grill` & `/plan`.
- v1: Implemented `sketches/114-garden-leek-parallax/sketch.rb` — smooth lineless flat-pastel 4:3 (`[400, 300]`) storybook garden with 5 figure-8 camera parallax depth planes (`CameraParallax`, `BackdropPlanes`, `GardenFurrow`, `HeroLeek`, `CompanionSprout`, `CelebrationFX`, `ForegroundPlane`) and `±80px` horizontal overscan (`x ∈ [-280, +280]`). Features base-anchored squash-and-stretch breathing & joyful Beat 3 bounce (`hop_y = 12.5px`, wispy rootlets peeking above soil), rightward glance (`4.2–6.0s`), blinks, happy `^ ^` eyes, `"D"` mouth with clipped rosy tongue, wiggling/blooming 5-petal companion sprout, 4 smooth rising `Asobi.heart` shapes, golden `star_spike` sparkles, shallow-DOF blurred foreground grass corners (`blurred(1.6)`), and drifting pollen/petals over a `12.0s` (`360`-frame) seamless loop. Polished rounded cedar picket caps (`Geom.arc_points` + `smooth: false`), softened collar wraps, and separated top sparkle from rising heart. Exported `114-garden-leek-parallax.html` (`694.7 KB`) plus SVGs at `0s` (`69.8 KB`), `5.00s` (`70.3 KB`), `6.60s` (`72.7 KB`), and `8.50s` (`72.9 KB`), and visually inspected rasterized PNGs including extreme parallax frames (`3.00s`, `9.00s`) with zero edge gaps. Note: environment ships Ruby `3.2.3`; run `bin/rubocop` under Ruby `3.4.1` locally or in CI.
- v2: Applied 5-item polish pass and fixed visual QA catches: (1) graceful outward-arching botanical leaf spines with curve-normal-sampled inner folds (eliminating tip overhang) and smooth `Asobi::Path.build` sheath/collar/celadon/bulb layers clipped cleanly to `stalk_shape`; (2) unmistakable Beat 2 curious glance (`+2.8°` body tilt, wider `gaze_x = 5.4`, shifted eye catchlights, and perked-right asymmetric smile); (3) silky sky melt via 4 `Studio::Color.lerp` blurred (`3.8`) horizon bands, blurred outer sun aura (`2.8`) & sunbeams (`2.2`), organic varied distant treeline (multi-lobed copses + soft poplars), and faint warm valley haze veil (`opacity: 0.16`, `blurred(5.0)`) behind the cedar fence; (4) 4 far-furrow seedling tufts, soft curved dirt nests around leek/sprout bases, and relocated rising hearts in open sky pockets with glossy white upper-left specular dots; (5) living 2-cycle breeze sway (`±2.2°–2.8°`) on root-anchored blurred foreground grass blades (`ForegroundPlane.render_grass_corners`). Re-exported `114-garden-leek-parallax.html` (`760.9 KB`) plus SVGs at `0s` (`86.7 KB`), `5.00s` (`87.7 KB`), `6.60s` (`90.1 KB`), and `8.50s` (`90.6 KB`); visually verified rasterized PNGs including extreme left parallax (`3.00s`, temp SVG removed) with zero edge gaps or silhouette bumps. Note: run `bin/rubocop` under Ruby `3.4.1` locally or in CI.
