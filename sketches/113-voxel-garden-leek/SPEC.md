# 113 — Voxel Garden Leek

- **Slug**: `113-voxel-garden-leek`
- **Collections**: Characters, Kawaii, Botanical
- **Created**: 2026-12-28
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
A chunky, charming voxel reimagining of the kawaii leek from `19-kawaii-blinking-leek` and `20-kawaii-leek-hi-liz`, nestled inside a cozy 3D cedar raised-bed garden slice viewed from a locked 24-degree orthographic 3/4 angle with fine dark-ink outlines on warm stationery paper. Across a relaxed 10-second seamless loop, the leek breathes softly, sways its fanned green leaf tips, and blinks serenely through the first half before breaking into a happy `"D"` smile with warming rosy blush—sending up a playful burst of floating voxel hearts while its tiny companion sprout blooms open into a pastel pixel flower with delicate sparkles.

## Visual Direction
- **Palette**: Warm Botanical Kawaii Voxel palette keeping direct hex continuity with `19-kawaii-blinking-leek` and `20-kawaii-leek-hi-liz` (3-tone `top` / `lit` / `shade` ramps derived via `Studio::Color` / OKLab):
  - Background: warm stationery paper (`Studio::Palettes.bg(:paper)` = `#faf6ee`)
  - Ground drop shadow: soft warm taupe (`#dfd6c3` outer, `#cfc4ae` inner core) projected beneath the raised-bed slice
  - Ink outlines: deep ink (`#2b2d42`) fine storybook voxel edge outlines (`width: 0.75–1.0px`)
  - Cedar raised-bed timber: warm honey cedar (`#d49b6a` top, `#b87d4e` lit, `#8c5a34` shade) with darker corner posts (`#9c6840` / `#784d2c` / `#57361e`)
  - Soil, pebbles & moss: rich garden soil (`#6e503c` top, `#543c2d` lit, `#3b281e` shade), AO contact tint under bulb/sprout, warm gray pebbles (`#b9b2a4` / `#968f82`), and soft moss tufts (`#8ba878` / `#688557`)
  - Creamy leek bulb: warm cream (`#f7f4ea`), soft highlight (`#fffdf8`), warm shade (`#e8e0cc`)
  - Stalk & fanned leaves: pale celadon sheath (`#dce6c6`), sage (`#a3b18a`), fresh leek green (`#7fa074`), botanical leaf green (`#588157`), deep leaf shadow (`#3a5a40`)
  - Kawaii face & open mouth: deep ink (`#2b2d42`) eyes and smile, pure white (`#ffffff`) dual eye catchlights, pastel blush pink (`#ffb3c1`) cheeks, deep berry-ink mouth interior (`#3d2638`), rosy tongue (`#ff8fa3`)
  - Floating voxel hearts & companion bloom: coral-pink / rose hearts (`#ff8fa3`, `#ff6b8a`, `#ffb3c1`), pastel buttercup/lavender/peach flower petals (`#fff3b0`, `#ffd6e0`, `#ffcad4`), warm gold flower center & sparkles (`#ffe27a`, `#fff8dc`)
- **Background**: `#faf6ee` (`Studio::Palettes.bg(:paper)`)
- **Canvas / Paper**: `[360, 360]` (`:square`, 3× = `1080×1080`). Keep the entire raised-bed slice, fanned voxel leaves, blooming sprout, and floating heart burst comfortably framed with generous paper margins (`x` roughly `-130` to `+130`, `y` roughly `-135` to `+135`).
- **Texture / Effects**: Crisp flat-shaded storybook voxel finish (`grain: false`) with gentle material-tinted outlines (`stroke: :tinted`, `tint_amount: 0.26`, `tint_target: "#3b3230"`), crisp `#2b2d42` reserved strictly for the kawaii eyes and mouth, seamless `:self`-stroked mini heart voxels, soft warm-taupe ground contact shadow on the paper, and zero heavy blur or muddy glow filters.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `VoxelScene` (locked 3/4 orthographic voxel renderer): fixed **`pitch = 24°`**, **`yaw = 35°`** (no rotation!), exact axis-aligned back-to-front painter's-order traversal, neighbor occlusion culling, backface culling, OKLab directional shading (`Studio::Color.lerp`), and fine `#2b2d42` ink face outlines.
  - `GardenBedModel` (deterministic raised-bed diorama builder):
    - `7×7` or `8×8` timber raised-bed frame with slightly raised corner posts and a rich soil interior (`y = 0`).
    - Subtle soil-top height/color variation, 3–4 tiny rounded-square pebble voxels, 4–6 moss tufts hugging the corners, and cool-brown ambient-occlusion contact shadows around the leek base and companion sprout.
  - `VoxelLeek` (chunky 3D character built slightly forward-left of bed center so the companion sprout sits comfortably right-front):
    - Rounded `3×3` / stepped creamy-white bulb nestled cleanly into the soil with pale celadon sheath collar.
    - Three fanned upper voxel leaf clusters (left, center-tall, right) with gentle vertical/sway offset animation.
    - Crisp projected 2D-on-3D kawaii face anchored on the front-facing bulb surface: glossy `#2b2d42` oval eyes with dual `#ffffff` catchlights (squishing shut into curved blink arcs), pastel `#ffb3c1` blush cheeks that warm in opacity during the story beat, and a mouth morphing cleanly from a resting curved smile into a happy rounded `"D"` mouth (`#3d2638` cavity + `#ff8fa3` tongue).
  - `CompanionSprout` (tiny voxel seedling planted right-front in the soil bed):
    - Two-voxel green stem + tiny twin leaf buds during the 1st half.
    - Blooms smoothly open during the 2nd half into a chunky pastel pixel flower (4–5 petal voxels + warm gold center) with subtle `:out_back` pop easing.
  - `HeartBurst` & `SparkleSpecks`:
    - 3–4 chunky pixel-heart clusters popping from above the leek's blush/crown, floating upward with gentle sinusoidal sway, scaling down, and fading cleanly before `t = 1.0`.
    - 5–6 staggered tiny gold/cream square sparkles popping around the blooming sprout flower and heart cluster.
- **Layers / Systems**:
  - Background: `#faf6ee` warm stationery paper.
  - Ground Shadow: soft warm-taupe diamond/elliptical base shadow grounded beneath the raised-bed slice.
  - Midground/Hero: locked 24°/35° voxel diorama (timber frame -> soil + AO -> pebbles & moss -> companion sprout stem/bloom -> chunky voxel leek bulb, collar, fanned leaves, and articulated kawaii face).
  - Foreground: floating voxel heart burst + staggered pixel sparkle specks rising cleanly in front of/above the leaves.
- **Motion / Loop duration**: `10.0s` seamless loop (`300` frames at 30 fps):
  - **Continuous idle breath & leaf sway**: 3 calm breathing cycles (`3.33s` each; subtle `±0.6–0.9px` vertical bob on the upper stalk/leaves) and 2 slow leaf-tip sway cycles (`5.0s` each) so `t = 0` and `t = 1` match seamlessly.
  - **1st Half (`0.0s–5.0s`, `t ∈ [0.00, 0.50)`)**: Serene garden resting pose — closed curved smile, compact sprout bud, calm single blink around `t = 0.18` (`1.8s`) and cute double-blink around `t = 0.36` / `0.405` (`3.6s` / `4.05s`).
  - **2nd Half (`5.0s–10.0s`, `t ∈ [0.50, 1.00)`)**: Joyful story beat — mouth opens into happy `"D"` smile (`t = 0.50..0.55`, `:out_back`) with warming blush cheeks; companion sprout pops open into a pastel pixel flower (`t = 0.52..0.60`, `:out_back`), holds through `t = 0.87`, and tucks back smoothly before `t = 0.96`; 3–4 floating voxel hearts rise and fade out cleanly across `t = 0.53..0.93` alongside staggered gold/cream sparkles and a happy blink near `t = 0.74` (`7.4s`).
- **Interactivity / Audio**: None (silent ambient story-beat loop).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Warm `:paper` background (`#faf6ee`, `grain: false`).
  2. Soft warm-taupe ground contact shadow (`#dfd6c3` outer, `#cfc4ae` inner core) projected beneath the cedar bed.
  3. Locked 24°/35° voxel raised-bed slice (cedar planks, corner posts, soil voxels with AO tinting, moss tufts, pebbles).
  4. Companion voxel sprout (stem + closed bud morphing/swapping into blooming pastel pixel flower).
  5. Chunky voxel kawaii leek (creamy bulb, celadon sheath, botanical fanned leaf voxels, articulated front face with blinking eyes, warming blush, and morphing `"D"` mouth).
  6. Floating voxel heart burst & staggered pixel sparkle specks rising above the bed.
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"` using `Studio::Palettes.bg(:paper)`, `Studio::Ease` (`TAU`, `periodic_pulse`, `window`, `out_back`, `in_out_cubic`), `Studio::Color` (`lerp`, `tint`, `shade`), and `Studio::Geometry` (`world_path`, `deg_to_rad`).
  - Reuse the exact orthographic axis-order traversal and neighbor occlusion culling pattern proven in `112-voxel-christmas-tree` (note: this is the **2nd voxel sketch**, making `Studio::Voxel` a prime Rule-of-Two candidate to consider extracting into `lib/studio/` after shipping!).
  - Use `::Random.new(SEED)` for deterministic soil/moss/pebble variation and `.reduce(:+)` / `.sum(Asobi.nothing)` when combining `Asobi::Art`.
  - Keep camera locked (`PITCH_DEG = 24.0`, `YAW_DEG = 35.0`) — no turntable rotation. Precompute the static bed geometry layer once outside the `animate` block if helpful for crisp fast exports.
- **Frame budget**: `10.0s * 30 fps = 300` frames (well within the `900`-frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Resting keyframe: `bin/export 113-voxel-garden-leek --force` (`t = 0.0s`, serene idle smile, closed sprout bud, clean paper margins).
  - Blink check: `bin/export 113-voxel-garden-leek --at 1.80 --force` (`t = 0.18`, crisp closed-lid blink arc).
  - Hero story-beat keyframe: `bin/export 113-voxel-garden-leek --at 6.80 --force` (`t = 0.68`, happy `"D"` mouth, warmed blush, blooming pastel pixel flower on companion sprout, floating voxel hearts rising cleanly).
  - Framing & ink clarity: verify `#2b2d42` voxel outlines stay crisp without muddy crowding, kawaii face sits flat and legible on the front bulb facet, and generous `#faf6ee` stationery margin frames the entire slice.
  - Loop seam: verify `t = 0` matches `t = 10.0` (breath, leaf sway, flower tuck, mouth close, and heart fade all settle cleanly before `t = 0.96`).

## Export Targets
- [x] Standalone HTML (`bin/export 113-voxel-garden-leek`)
- [x] Static SVG keyframe (`bin/export 113-voxel-garden-leek --at 6.80`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `/grill-me` (not built yet per user request).
- v1: Extracted shared `Studio::Voxel` utility (`lib/studio/voxel.rb`, `camera.rb`, `face_projector.rb`, `scene.rb`) with unit grid culling, variable-size solids (`box`, `slab`, `pillar`, `wedge`, `prism`), exact pairwise AABB topological sorting, single-path `.colored(...).stroke(...)` rendering, `FaceProjector`, `billboard`, `ground_shadow`, `pixel_art` extrusion, `with_offset`, `merge`, and `Studio::Color.ramp` interop. Implemented `sketches/113-voxel-garden-leek/sketch.rb` directly on `Studio::Voxel`: locked `24°`/`35°` orthographic raised cedar bed (`GardenBedBuilder`) merged per frame with animated chunky voxel kawaii leek (skewed 3D `FaceProjector` eyes/blush/morphing `"D"` mouth, clipped tongue, wedge leaf tips), blooming companion voxel sprout, extruded `pixel_art` floating hearts, and staggered sparkles across `10.0s` (`300` frames). Exported `113-voxel-garden-leek.html` (`754.1 KB`) plus SVGs at `0s` (`40.2 KB`), `1.80s` (`39.0 KB`), and `6.80s` (`76.2 KB`). Note: environment ships Ruby `3.2.3` (`Gemfile` pins `~> 3.4.0`), so `ruby -c`, `test/voxel_test.rb`, `test/primitives_test.rb`, and `bin/export` were verified directly; run `bin/rubocop` locally under Ruby `3.4.1`.
- v2: Added `stroke: :tinted` (`tint_amount:`, `tint_target:`) to `Studio::Voxel::Scene` and updated `113-voxel-garden-leek` to use gentle material-tinted outlines (`tint_amount: 0.26`, `tint_target: "#3b3230"`, `0.35–0.60px`), reserving crisp `#2b2d42` strictly for the kawaii eyes/mouth and switching pixel hearts to `:self` strokes. Eliminated every 3D AABB overlap across the entire `10.0s` loop (fixing the stray lower base slab popping over the leek belly during exhale by flexing `base_h = 0.44 + 0.05 * breath_u` and stacking all upper tiers flush; separating soil tiles from corner posts via `inner_span = 5.30`; seating leek, sprout, moss, and pebbles at `y = 1.07`; clearing sprout leaf wedges and blooming flower petals from center/stem). Verified `0` 3D overlaps across 20 loop timestamps, re-exported HTML + SVGs, and visually inspected rasterized PNGs at `0s`, `2.50s`, and `6.80s`.
- v3: Applied final visual polish pass — zoomed `CAMERA` to `scale: 21.5, origin: [0.0, 72.0]` (tighter hero framing with adjusted heart heights), thickened cedar planks (`BED_PLANK_THK = 0.66`, `BED_PLANK_LEN = 5.31`) to close the inner rim paper sliver, added recessed wooden corner-post pegs (`box_decal`), perched a tiny red-capped voxel toadstool with white pixel spots on the front-left moss patch, added a projected collar V-crease on the pale celadon sheath, added a subtle cheerful hop at `sec = 4.95..5.67` launching the story beat, and added 4 faint warm ambient sun-motes (`AmbientSunMotes`) drifting in the upper stationery space. Verified `0` 3D overlaps across loop frames including peak hop (`t = 0.52`), re-exported HTML/SVGs, and visually inspected PNGs at `0s`, `5.20s`, and `6.80s`.
