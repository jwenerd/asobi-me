# 111 — Eight-Bit Palm Beach

- **Slug**: `111-eight-bit-palm-beach`
- **Collections**: Ocean, Botanical
- **Created**: 2026-12-22
- **Status**: Active

## Concept
A calm, minimalist 8-bit tropical vista rendered on a crisp `96 × 54` pixel grid: a solitary curved palm tree sways gently on a sunlit sandy bank while layered turquoise-to-cobalt ocean waves roll steadily toward shore, framed under a banded cyan sky, pixel sun, and a single lazily drifting cloud.

## Visual Direction
- **Palette**: Sunny Tropical NES (custom role-mapped retro hex palette)
  - Sky upper / mid / horizon bands: `#3cbcfc` / `#70d8ff` / `#b8f0ff` (optional 1-row checkerboard dither at band transitions)
  - Sun core / warm rim: `#fce85c` / `#f8b800`
  - Cloud highlight / shadow: `#fcfcfc` / `#b8e4f8`
  - Ocean deep / mid / shallow: `#0048b8` / `#0078e8` / `#24b4dc`
  - Wave foam / lacy wash / sun glints: `#fcfcfc` / `#b8f0ff` / `#fce85c`
  - Beach sand sunlit / mid / wet shore / speckle: `#f8e090` / `#e8c068` / `#c89448` / `#b47c38`
  - Palm trunk lit / mid / shadow notch: `#c48844` / `#9c6030` / `#6c4020`
  - Coconuts highlight / shade: `#8c5028` / `#5c3018`
  - Palm fronds sunlit / emerald / deep shade: `#74d448` / `#2ca83c` / `#186c28`
  - Grounded palm shadow on sand: `#c4984c`
- **Background**: `#3cbcfc` (upper sky base; full `96 × 54` grid fills canvas edge to edge)
- **Canvas / Paper**: `[480, 270]` (16:9 widescreen, exactly `96 × 54` square pixels at `5 × 5` units each; zero safe-zone clipping)
- **Texture / Effects**: `none (clean vector)` — crisp raw flat pixel blocks with no scanlines, blur, glow, or grain

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - A pure grid-buffer pixel renderer class (`PixelCanvas` in `sketch.rb`) storing a `96 × 54` array of hex color strings, with helpers for integer pixel placement (`px`) and horizontal spans (`hline`), compiling horizontal **run-length encoded (RLE)** spans into **one compound `Asobi::Path` per color** (exact integer world coordinates on `[-240..240, -135..135]`, skipping `SKY_TOP` background pixels).
  - Pure-function frame builder driven by `Asobi.animate(every: 8.0)` and quantized via `Studio::Ease.frame_index(t, 40)` (`5 fps` authentic NES sprite-sheet cadence; `40` discrete states, each held `6` video frames at `30 fps`).
- **Layers / Systems**:
  1. **Sky backdrop**: 3 horizontal cyan bands (`#3cbcfc` → `#70d8ff` → `#b8f0ff`) with classic 1-pixel checkerboard dither seams and a stepped pixel sun in the upper right.
  2. **Drifting cloud**: One chunky puffy pixel cloud (`#fcfcfc` with `#b8e4f8` flat underside) drifting steadily left-to-right across a `120`-column virtual wrap band (`3` grid columns per stepped frame) so it clears both canvas edges cleanly with zero seam jump.
  3. **Ocean & rolling surf**: Deep cobalt horizon band transitioning to mid cerulean and shallow coastal turquoise, subtle stepped sun-glint dashes shimmering below the sun, and 2 staggered incoming whitecap wave bands that march smoothly shoreward, swell at the curved break line, and recede with a trailing lacy `#b8f0ff` wash over wet sand.
  4. **Sandy bank & grounded shadow**: Curved gently sloping beach rising on the left/bottom with `#f8e090` crest, `#e8c068` mid sand, `#c89448` wet-tide zone revealed as waves recede, sparse deterministic sand speckles (`::Random.new(111)`), and a subtle grounded palm shadow (`#c4984c`).
  5. **Hero palm tree**: Rooted on the left third (~column `24`), segmented curved trunk rising with alternating bark-ring notches, 2–3 tiny coconuts tucked at the crown, and 6–7 layered arched fronds rendered back-to-front (rear dark-shade fronds behind trunk top, foreground bright-emerald fronds in front) swaying in a gentle stepped breeze with slight phase lag from crown apex to frond tips.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at `30 fps`, quantized to `40` discrete states at `5 fps`).
  - Breeze & palm sway: `2` gentle sway cycles per `8.0s` (or `1` slow primary + `2×` secondary harmonic, both integer multiples of `TAU * step / 40`) keeping the base anchored while the upper trunk flexes `0..2` pixels and frond tips sweep `±2..3` pixels.
  - Ocean waves: `2` full incoming swell-and-wash cycles (`20` steps = `4.0s` per cycle), phased so at least one crisp whitecap or receding foam line is visible at all times.
  - Cloud drift: `1` complete seamless horizontal pass across `120` columns over `40` steps (`3` cols/step; verify during visual QA whether `12.0s` / `60` steps feels calmer if `3` cols/step feels brisk).
  - Sun shimmer: alternating 1- to 3-pixel horizontal glints toggling in `2`- to `4`-step NES sparkle patterns.
- **Interactivity / Audio**: None (pure silent ambient loop, clean for wallpaper, SVG/HTML, and MP4/GIF export).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Banded sky (`#3cbcfc` / `#70d8ff` / `#b8f0ff`) with 1-row checkerboard dither transitions
  2. Stepped pixel sun (`#f8b800` rim / `#fce85c` core)
  3. Single drifting puffy cloud (`#fcfcfc` / `#b8e4f8`)
  4. Ocean base bands (`#0048b8` / `#0078e8` / `#24b4dc`) + animated horizontal sun glints
  5. Incoming rolling wave crests (`#fcfcfc`) and receding shoreline foam wash (`#b8f0ff`) + wet sand strip (`#c89448`)
  6. Curved dry sandy beach bank (`#e8c068` / `#f8e090`) + sparse pebble speckles + palm cast shadow (`#c4984c`)
  7. Hero palm tree: rear fronds (`#186c28`) → curved segmented trunk (`#6c4020` / `#9c6030` / `#c48844`) → coconuts (`#5c3018` / `#8c5028`) → foreground fronds (`#2ca83c` / `#74d448`)
- **Architecture & determinism**:
  - Use `require_relative "../../lib/studio"` and `Studio::Ease.frame_index` / `Studio::Ease::TAU` for exact loop-seam integer stepping.
  - Seed deterministic sand speckles and sun-glint phases with `::Random.new(111)`.
  - Combine RLE `Asobi.rect` spans with `Studio.compose` / `.reduce(:+)` / `.sum(Asobi.nothing)`.
  - Pixel coordinate mapping: grid `(gx, gy)` with `0 <= gx < 96`, `0 <= gy < 54` maps to rect center `(gx * 5 - 240 + run * 2.5, gy * 5 - 135 + 2.5)` with `size = [run * 5, 5]` (use exact float `0.5`-free centers on even runs, and ensure no subpixel bleed between adjacent rows/columns).
  - Verify `sketches/111-eight-bit-palm-beach/sketch.rb` ends with `show ...` (no `canvas_effect:`, crisp raw vector output).
- **Frame budget**: `8.0s * 30 fps = 240 frames` (`<= 900` frame cap), quantized to `40` unique `5 fps` states.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 111-eight-bit-palm-beach --at 0 --force`, `--at 2.0`, and `--at 4.0` to inspect peak wave roll, receding shoreline foam, palm sway left/right extremes, and cloud travel.
  - Crispness & seams: confirm zero hairline gaps between adjacent pixel blocks, clean crisp silhouette on fronds/trunk, and readable contrast between light sand, foam, and shallow turquoise water.
  - Framing & balance: verify the left-third palm silhouette balances cleanly against the right-side sun and open ocean horizon without crowding the top or right edges.
  - Loop seam: confirm state `step = 39` transitions seamlessly into `step = 0` for waves, palm sway, sun glints, and cloud wrap.

## Export Targets
- [x] Standalone HTML (`bin/export 111-eight-bit-palm-beach`)
- [x] Static SVG keyframe (`bin/export 111-eight-bit-palm-beach --at 2.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`.
- v1: Initial build (`sketches/111-eight-bit-palm-beach/sketch.rb`). Optimized `PixelCanvas#to_art` from per-span `Asobi.rect` nodes (~118 KB/frame, ~36.9 MB HTML) to color-grouped compound `Asobi::Path` layers (~23–28 KB/frame, ~6.26 MB HTML, `1.48s` export). Tuned wave crests (removed far-wave comb spikes, smooth lacy near-shore wash), clean ocean depth bands without busy dither seams, clamped trunk width transition to eliminate detached bark pixel, and fanned upper palm fronds for a crisp silhouette. Verified with `bin/rubocop` (0 offenses) and `bin/export` keyframe PNG inspection at `0.0s`, `1.0s`, and `2.0s`.
