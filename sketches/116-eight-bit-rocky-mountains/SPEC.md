# 116 — Eight-Bit Rocky Mountains

- **Slug**: `116-eight-bit-rocky-mountains`
- **Collections**: Winter
- **Created**: 2026-12-22
- **Status**: Active

## Concept
A bright, crisp 8-bit bluebird winter vista in the Colorado Rocky Mountains rendered on a `96 × 54` pixel grid as the third piece in the `111 / 115–116` triptych: jagged snow-capped twin peaks rise against a deep high-altitude cobalt sky with a sunlit mountain meadow, snow-dusted spruce pines framing the left foreground, drifting clouds, diamond-dust snow glints, and a delicate wind-blown spindrift plume streaming off the summit ridge (bright sunny day, no falling snow).

## Visual Direction
- **Palette**: Bluebird Colorado NES (custom role-mapped retro hex palette)
  - Sky bands (top → horizon): high-altitude cobalt (`#1d64d8`), crisp mountain cerulean (`#3c94f4`), airy horizon blue (`#88ccff`) with classic 1-row checkerboard dither transitions
  - Winter sun core / warm crisp rim: `#fffce8` / `#ffe478`
  - Cloud highlight / glacial shadow: `#fcfcfc` / `#c8e4f8`
  - Distant foothills / timberline slope: `#446894` (hazy slate-blue)
  - Rocky Mountain peaks:
    - Sunlit snow face: `#fcfcfc` (pure crisp white)
    - Shaded snow face (glacial periwinkle): `#b4ccf0`
    - Deep snow crevasse / ridge cast shadow: `#7c9cd0`
    - Exposed granite cliff (lit / shaded): `#5c687c` / `#343c4e`
  - Summit ridge spindrift plume (dry wind-blown banner streaming leeward off the high peak): `#fcfcfc` / `#dceeff`
  - Midground pine treeline (distant spruce silhouettes behind meadow): `#244844` / `#183434`
  - Foreground snow-dusted spruce pines (left third framing cluster):
    - Trunk bark: `#4c3424`
    - Deep spruce needles / mid pine: `#14382c` / `#245c44`
    - Bright snow caps on upturned boughs: `#fcfcfc` / `#c8dcf8`
  - Foreground sunlit snow meadow:
    - Sunlit bright snowfield: `#fcfcfc`
    - Rolling snowbank contour / soft shadow drift: `#dce8fa` / `#b4ccf0`
    - Diamond-dust sun sparkle glints: `#fffce8` / `#88d8ff` (tiny twinkling pixels strictly on the sunlit meadow — never falling snow)
    - Crisp cool blue-lavender cast shadows beneath pines: `#9cb8e4`
- **Background**: `#1d64d8` (high-altitude cobalt upper sky; full `96 × 54` grid fills canvas edge to edge)
- **Canvas / Paper**: `[480, 270]` (16:9 widescreen, exactly `96 × 54` square pixels at `5 × 5` units each; zero safe-zone clipping)
- **Texture / Effects**: `none (clean vector)` — crisp raw flat pixel blocks with no scanlines, blur, glow, or grain

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Pure grid-buffer pixel renderer (`PixelCanvas` in `sketch.rb`) storing a `96 × 54` array of hex color strings, compiling horizontal **run-length encoded (RLE)** spans into **one compound `Asobi::Path` per color** (exact integer world coordinates on `[-240..240, -135..135]`, skipping `#1d64d8` background pixels) — matching `111` & `115`.
  - Pure-function frame builder driven by `Asobi.animate(every: 8.0)` and quantized via `Studio::Ease.frame_index(t, 40)` (`5 fps` authentic NES sprite-sheet cadence; `40` discrete states held `6` video frames each at `30 fps`).
- **Layers / Systems**:
  1. **Bluebird sky**: 3 crisp horizontal bands (`#1d64d8` → `#3c94f4` → `#88ccff`) with 1-row checkerboard dither transitions.
  2. **Bright winter sun**: Crisp stepped pixel sun tucked in the upper right (`SUN_CX = 78, SUN_CY = 10`) lighting the eastern (right-facing) snow slopes of the peaks and casting crisp cool-blue shadows leftward!
  3. **Drifting puffy cloud**: One clean white NES cumulus cloud (`#fcfcfc` / `#c8e4f8`) drifting smoothly left-to-right across a `120`-column wrapped upper sky band (`3` cols/step).
  4. **Distant hazy ridge & jagged twin peaks**: Monumental Colorado Front Range / Fourteeners massif spanning the horizon — a tall dramatic right-center hero peak (`~gx = 56, gy = 13`) and secondary rugged left-center peak (`~gx = 35, gy = 20`) with crisp sunlit white eastern faces, glacial periwinkle western shadow planes, and dark slate granite cliff strata breaking through steep headwalls.
  5. **Summit spindrift plume**: A delicate, stepped wind-blown ribbon of snow powder (`#fcfcfc` / `#dceeff`) peeling rightward off the highest summit crest (`gx = 56..70, gy = 13..16`) in calm looping gusts — unmistakably high-altitude Colorado wind on a clear sunny day (zero falling snow!).
  6. **Distant timberline treeline**: A soft serrated row of dark slate-green pine tips hugging the far edge of the valley meadow (`gy = 36..39`).
  7. **Sunlit snow meadow & cast shadows**: Gently sweeping white-and-ice-blue rolling drifts (`gy = 38..53`), cool blue pine shadows stretching leftward away from the sun, and `10–12` sparse deterministic **diamond-dust sunlight sparkles** glittering softly across the sunlit snow.
  8. **Hero spruce pines (left third)**: A staggered trio of crisp tiered Colorado spruce trees rooted solidly on the left snowbank (`gx = 10..27`) with dark trunks, jagged evergreen boughs, and bright `#fcfcfc` snow pillows resting neatly on the upper branches (left-third composition echoing `111`'s palm and `115`'s saguaro!).
- **Motion / Loop duration**: `8.0s` seamless silent loop (`240` frames at `30 fps`, quantized to `40` discrete states at `5 fps`).
  - Cloud drift: seamless `120`-column horizontal wrap (`3` cols/step).
  - Summit spindrift plume: gentle `2`-cycle (`20`-step) waving powder banner streaming off the main peak crest.
  - Diamond-dust snow glints: staggered single-pixel sparkles twinkling gently on the sunny snowfield on exact divisors of `40` (`4`, `5`, `8`, `10`).
  - Peaks & pines: solid, monumental alpine stillness (tiny crisp optional `0..1` px breeze nod? No — keep crisp solid winter majesty matching `115`'s stillness, letting sky cloud, summit spindrift, and snow sparkles carry the calm life!).
- **Interactivity / Audio**: None (pure silent ambient loop, clean for wallpaper, SVG/HTML, and MP4/GIF export).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. 3-band high-altitude bluebird sky (`#1d64d8` / `#3c94f4` / `#88ccff`) with 1-row checkerboard dither transitions
  2. Bright winter pixel sun (`#ffe478` / `#fffce8`)
  3. Drifting puffy cumulus cloud (`#fcfcfc` / `#c8e4f8`)
  4. Distant slate-blue foothill shoulder (`#446894`)
  5. Twin jagged Rocky Mountain peaks (lit `#fcfcfc` east faces, shaded `#b4ccf0` / `#7c9cd0` west faces, exposed `#5c687c` / `#343c4e` granite cliffs)
  6. Wind-blown summit spindrift banner peeling off the hero crest (`#fcfcfc` / `#dceeff`)
  7. Distant timberline spruce silhouette (`#244844` / `#183434`)
  8. Foreground sunlit snow meadow (`#fcfcfc` / `#dce8fa` / `#b4ccf0`), pine cast shadows (`#9cb8e4`), and twinkling diamond-dust sun sparkles
  9. Left-third tiered snow-dusted spruce trio (`#4c3424` trunks, `#14382c` / `#245c44` needles, `#fcfcfc` / `#c8dcf8` snow caps)
- **Architecture & determinism**:
  - Use `require_relative "../../lib/studio"` and `Studio::Ease.frame_index` / `Studio::Ease::TAU` for exact loop-seam stepping.
  - Seed deterministic timberline jitter and diamond-dust snow glints with `::Random.new(113)`.
  - Combine color-grouped compound `Asobi::Path` layers with `Studio.compose` (again noting `Studio::PixelGrid` as a shared primitive candidate once user approves extracting from `111`/`115`/`116`).
- **Frame budget**: `8.0s * 30 fps = 240 frames` (`<= 900` frame cap), quantized to `40` unique `5 fps` states.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 116-eight-bit-rocky-mountains --at 0 --force`, `--at 1.0`, and `--at 2.0` rendered via `qlmanage` to verify cloud travel, spindrift waving plume, and snow sparkle twinkles.
  - Clarity check: confirm **zero falling snow** pixels in the open sky; keep spindrift tightly tethered off the peak ridge so it reads unmistakably as sunny alpine wind.
  - Contrast & form: verify sunlit snow peaks pop clearly against the deep blue sky, east/west snow lighting reads accurately relative to the right-side sun, and granite rock faces give crisp Rocky Mountain crag character.
  - Loop seam: confirm `step = 39` transitions seamlessly into `step = 0`.

## Export Targets
- [x] Standalone HTML (`bin/export 116-eight-bit-rocky-mountains`)
- [x] Static SVG keyframe (`bin/export 116-eight-bit-rocky-mountains --at 2.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as the third piece in the `111 / 115–116` 8-bit landscape triptych.
- v1: Initial build (`sketches/116-eight-bit-rocky-mountains/sketch.rb`) using compound `Asobi::Path` color-grouped RLE rendering (`~32 KB` SVG / `7.6 MB` HTML, `2.1–2.3s` export). Replaced vertical modulo rock slits with organic diagonal granite cliff ledges and couloirs. Verified with `bin/rubocop` (0 offenses) and `bin/export` keyframe PNG inspection at `0.0s`, `1.0s`, and `2.0s`.
