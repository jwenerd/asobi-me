# 115 — Eight-Bit Saguaro Sunset

- **Slug**: `115-eight-bit-saguaro-sunset`
- **Collections**: Desert, Botanical
- **Created**: 2026-12-22
- **Status**: Active

## Concept
A calm, minimalist 8-bit Sonoran dusk vista rendered on a crisp `96 × 54` pixel grid as a companion to `111-eight-bit-palm-beach`: a solitary sculpted saguaro cactus with warm sunset rim-light stands on a terracotta desert floor while a huge low sun settles into a stepped mesa saddle under a banded plum-to-gold sky with drifting twilight clouds and twinkling evening stars.

## Visual Direction
- **Palette**: Sonoran NES Dusk (custom role-mapped retro hex palette)
  - Sky bands (top → horizon): twilight plum (`#2b1e48`), dusty mauve (`#5b2e5e`), sunset coral (`#b84a56`), burnt apricot (`#e47840`), horizon marigold gold (`#f8b848`) with sparse 1-row checkerboard dither transitions
  - Evening stars: crisp warm ivory (`#fff4d2`) and soft lavender twinkle (`#d6b8e8`)
  - Low sun core / pulsing outer rim / bright horizon halo: `#fff098` / `#fce050` / `#f89830`
  - Twilight clouds (lit underside / mauve body / deep dusk top): `#f8b878` / `#a45068` / `#5c2c52`
  - Distant hazy mesa ridge (far atmospheric layer): `#78344c`
  - Midground stepped mesas & canyon saddle: `#4c2234` (body) + `#944438` (warm sunset ridge rim highlight facing the sun)
  - Subtle heat-shimmer dashes along horizon valley: `#fce050` / `#f89830`
  - Desert floor (lit warm plateau / mid terracotta / foreground deep rust / pebbles): `#c86838` / `#9c4828` / `#6c2e20` / `#4c1e18`
  - Hero saguaro cactus (deep twilight shadow / classic desert olive-sage / sunset rim-light): `#1c2620` (shadow side) / `#2e4a30` (pleated core) / `#4a6e38` (lit face) / `#f89830` (thin 1-px warm amber sunset edge highlight facing the low sun!)
  - Grounded cast shadow on desert floor (stretching left-down away from sun): `#441c1a`
- **Background**: `#2b1e48` (twilight plum upper sky; full `96 × 54` grid fills canvas edge to edge)
- **Canvas / Paper**: `[480, 270]` (16:9 widescreen, exactly `96 × 54` square pixels at `5 × 5` units each; zero safe-zone clipping)
- **Texture / Effects**: `none (clean vector)` — crisp raw flat pixel blocks with no scanlines, blur, glow, or grain

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - A pure grid-buffer pixel renderer class (`PixelCanvas` in `sketch.rb`) storing a `96 × 54` array of hex color strings, compiling horizontal **run-length encoded (RLE)** spans into **one compound `Asobi::Path` per color** (exact integer world coordinates on `[-240..240, -135..135]`, skipping `#2b1e48` background pixels) — matching `111-eight-bit-palm-beach`'s ultra-compact SVG/HTML architecture.
  - Pure-function frame builder driven by `Asobi.animate(every: 8.0)` and quantized via `Studio::Ease.frame_index(t, 40)` (`5 fps` authentic NES sprite-sheet cadence; `40` discrete states held `6` video frames each at `30 fps`).
- **Layers / Systems**:
  1. **Sky & stars**: 5 horizontal dusk bands (`#2b1e48` → `#5b2e5e` → `#b84a56` → `#e47840` → `#f8b848`) with classic 1-row checkerboard dither transitions, plus `7–9` deterministic single-pixel evening stars nestled in the upper plum/mauve bands (`gy = 2..13`) twinkling on exact divisors of `40` steps (`4`, `5`, `8`, `10`).
  2. **Huge low sun**: Large stepped pixel sun (`~19 × 19` grid diameter, centered around `(gx = 66, gy = 30)` so its lower quarter nestles right behind the mesa saddle!). Subtle `2`-state pulsing outer halo ring (`#f89830`) breathing softly every `20` steps (`4.0s`) without altering silhouette legibility.
  3. **Drifting twilight clouds**: Two slim, windswept flat-bottomed desert dusk cloud wisps (`#5c2c52` top, `#a45068` mid, `#f8b878` sunlit underside!) gliding smoothly left-to-right at two different sky altitudes across a `120`-column wrapped span (`3` cols/step for foreground cloud, or paired slow drifts wrapping cleanly across `40` steps — e.g. `120 / 40 = 3` cols/step and `96`+wrap synced on exact integer divisors) passing calmly behind the saguaro and occasionally across the upper sky near the sun.
  4. **Distant mesas & midground saddle**: Layered stepped desert buttes and flat-topped mesas framing a natural saddle directly under the sun, with a crisp 1-pixel warm rim highlight (`#944438`) along sun-facing mesa edges.
  5. **Horizon heat-shimmer**: Subtle 1- to 3-pixel horizontal amber/gold shimmer dashes flickering gently along the sun-lit valley gap above the desert floor (`gy = 32..36`) on calm stepped periods.
  6. **Terracotta desert floor & shadow**: Gently terraced horizontal ground bands fading darker toward the foreground (`#c86838` → `#9c4828` → `#6c2e20`), sparse deterministic desert pebbles (`::Random.new(112)`), and a crisp long sunset cast shadow (`#441c1a`) stretching left-down from the saguaro base away from the low sun.
  7. **Hero saguaro cactus**: Classic proud asymmetric silhouette rooted on the left third (`base_x = 24`, `base_y = 46`, rising ~`27` rows tall up to `gy = 19` with two rounded upturned arms — a higher right arm reaching toward the sun and a lower slightly wider left arm!), subtle dark vertical pleat ribs (`#1c2620`), olive-sage core (`#2e4a30` / `#4a6e38`), and a crisp 1-pixel warm amber sunset **rim-light** (`#f89830`) kissing the sun-facing right edges of the trunk and arms!
- **Motion / Loop duration**: `8.0s` seamless silent loop (`240` frames at `30 fps`, quantized to `40` discrete states at `5 fps`).
  - Stars: staggered 1-pixel twinkles toggling between invisible, soft lavender `#d6b8e8`, and bright ivory `#fff4d2` on exact divisors of `40`.
  - Sun glow: slow breathing 1-pixel outer rim pulse (`2` cycles per `8.0s` loop = `20` steps/cycle).
  - Twilight clouds: seamless horizontal wrap across the `120`-column virtual sky (zero pop between `step = 39` and `step = 0`).
  - Heat shimmer: calm sparse amber dashes shifting in the low valley saddle.
  - Saguaro & mesas: completely grounded and rock-steady (iconic monumental stillness against the moving dusk sky).
- **Interactivity / Audio**: None (pure silent ambient loop, clean for wallpaper, SVG/HTML, and MP4/GIF export).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. 5-band twilight sky (`#2b1e48` → `#5b2e5e` → `#b84a56` → `#e47840` → `#f8b848`) with sparse 1-row checkerboard dither transitions
  2. Twinkling evening stars in upper plum/mauve bands
  3. Huge low pixel sun (`#fff098` core / `#fce050` ring / `#f89830` pulsing outer rim)
  4. Slim drifting twilight cloud wisps (with sunlit `#f8b878` undersides)
  5. Distant hazy mesa silhouette (`#78344c`)
  6. Midground stepped canyon mesas & saddle (`#4c2234`) with sun-facing rim edges (`#944438`)
  7. Subtle horizon heat-shimmer dashes (`#fce050` / `#f89830`)
  8. Terracotta desert floor (`#c86838` → `#9c4828` → `#6c2e20`) + sparse pebbles (`#4c1e18`) + long saguaro sunset shadow (`#441c1a`)
  9. Hero saguaro cactus (`#1c2620` / `#2e4a30` / `#4a6e38`) with crisp right-edge sunset rim-light (`#f89830`)
- **Architecture & determinism**:
  - Use `require_relative "../../lib/studio"` and `Studio::Ease.frame_index` / `Studio::Ease::TAU` for exact loop-seam integer stepping.
  - Seed deterministic star positions, shimmer phases, and desert pebbles with `::Random.new(112)`.
  - Combine color-grouped compound `Asobi::Path` layers with `Studio.compose` (keep `115` self-contained; note `PixelCanvas` has now reached the **Rule of Two** across `111` & `115`, so propose extracting `Studio::PixelGrid` at hand-back for user approval without touching `lib/studio/` during build).
- **Frame budget**: `8.0s * 30 fps = 240 frames` (`<= 900` frame cap), quantized to `40` unique `5 fps` states.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 115-eight-bit-saguaro-sunset --at 0 --force`, `--at 2.0`, and `--at 4.0` rendered to PNGs via `qlmanage` to verify cloud wrap, star twinkles, sun rim pulse, and heat shimmer.
  - Silhouette & rim-light: verify the saguaro arms are clearly rounded, balanced, and unmistakably distinct from the mesa horizon, with crisp warm sunset rim lighting on the sun-facing side.
  - Framing & contrast: verify the huge low sun sits cleanly inside the mesa saddle without disappearing behind dark mesas or washing out the horizon dither.
  - Loop seam: confirm state `step = 39` wraps seamlessly into `step = 0` with zero jump.

## Export Targets
- [x] Standalone HTML (`bin/export 115-eight-bit-saguaro-sunset`)
- [x] Static SVG keyframe (`bin/export 115-eight-bit-saguaro-sunset --at 2.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as companion piece to `111-eight-bit-palm-beach`.
- v1: Initial build (`sketches/115-eight-bit-saguaro-sunset/sketch.rb`) using compound `Asobi::Path` color-grouped RLE rendering (`~30 KB` SVG / `7.19 MB` HTML, `1.71s` export). Polished clean stepped breathing sun halo (removed outer checker spikes), rounded saguaro arm elbows, organic sine-stepped desert floor strata, grounded cast shadow, and vertical sun-facing mesa rim highlights. Verified with `bin/rubocop` (0 offenses) and `bin/export` keyframe PNG inspection at `0.0s`, `1.0s`, and `2.0s`.
