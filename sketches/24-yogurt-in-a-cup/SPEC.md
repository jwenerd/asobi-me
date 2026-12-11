# 24 — Yogurt in a Cup

- **Slug**: `24-yogurt-in-a-cup`
- **Category**: `generative`
- **Created**: 2026-12-10
- **Status**: Active

## Concept
A playful, hand-drawn 4-beat looping animation on a warm pastel apricot canvas: a blank 3/4 top-down tapered yogurt cup pops onto the invisible floor with bouncy squash-and-stretch, its electric sky-blue foil lid wiggles and peels back on its own before fluttering away, toasted golden granola clusters and vibrant berries tumble gently into the creamy yogurt swirl, and after an extended calm hero hold the cup winds up and zips off-frame leaving crisp comic speed lines before returning to a clean blank canvas.

## Visual Direction
- **Palette**: Warm Pastel Apricot & Bright Dairy Pop (solid flat fills, zero gradients, deep espresso charcoal linework)
  - Blank canvas: Warm Cream / Soft Apricot (`#FFF3E0`)
  - Cup body: Crisp Milk White (`#FFFFFF`) with subtle molded plastic contour-ridge lines (`#E6D9CB`)
  - Yogurt surface: Warm Off-White (`#FAF3E6`) so the yogurt separates cleanly from the `#FFFFFF` cup body, accented by crisp espresso swirl outlines
  - Foil lid: Electric Sky Blue (`#29B6F6`), pale silver-blue curled underside (`#E1F5FE`), flat sheen ticks (`#81D4FA`)
  - Strawberries & raspberry: Punchy Coral Red (`#FF3D57`), strawberry inner flesh (`#FFD6DC`), golden seeds (`#FFB300`), raspberry highlight dots (`#FF8A9A`)
  - Blueberries: Vivid Indigo (`#3D5AFE`) with soft periwinkle highlight dots (`#8C9EFF`)
  - Granola clusters: Toasted Golden Amber (`#FFB300`) with roasted crumb flecks (`#C67C00`)
  - Outlines / linework & speed lines: Deep Espresso Charcoal (`#261C1A`)
  - Ground contact shadow: Soft Warm Apricot-Taupe (`#EAD8C0`)
- **Background**: `#FFF3E0` (Warm Cream / Soft Apricot)
- **Canvas / Paper**: `[360, 360]` (`:square`, 1:1)
- **Texture / Effects**: Subtle `grain: true` paper texture paired with deterministic hand-drawn dry-marker line boil (re-jittered every 3 frames at 30 fps) across the cup silhouette, rim ridges, yogurt swirl, curling foil, and toppings so the blank-canvas piece stays organically alive even during pauses.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `YogurtInACup` module inside `sketches/24-yogurt-in-a-cup/sketch.rb` built on `lib/studio` (`Studio.sketch(preset: :square, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`).
  - Deterministic vertex-boil helper (`boil_points`) quantized to every 3 frames (`boil_step = (t * 180.0 / 3.0).floor % 60`) using pure trigonometric hashing (zero `rand` calls).
- **Layers / Systems**:
  - **Contact Shadow**: Flat warm taupe ellipse anchored at the invisible floor (`y = 90`) that scales with the cup's bounce height and exit slide.
  - **3/4 Top-Down Tapered Yogurt Cup**: Blank Chobani-style tapered white plastic tub with flanged top rim ellipse, rounded base, and two subtle curved contour-ridge lines suggesting molded plastic ribs.
  - **Yogurt Surface & Swirl**: Slightly warmer off-white (`#FAF3E6`) inner ellipse with a hand-drawn espresso spiral swirl.
  - **Self-Peeling Foil Lid**: Electric sky-blue (`#29B6F6`) rim cover with a front-left pull-tab that wiggles twice, lifts sharply, curls back diagonally across the rim (revealing its pale `#E1F5FE` underside and uncovering the yogurt beneath), then detaches and flutters off the top-right edge like a leaf.
  - **Staggered Toppings**:
    1. 5 irregular toasted golden-amber granola clusters drop first with staggered soft landings.
    2. 2 sliced coral-red strawberries, 3 vivid indigo blueberries, and 1 hero bumpy coral-red raspberry tumble in right behind, each settling with a gentle individual bounce on the still yogurt cup.
  - **Exit Wind-Up & Speed Lines**: After the extended calm hero hold, the cup leans backward to wind up, tilts forward, and zips off the right side of the frame leaving 3 playful espresso speed lines in its wake.
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at `30` fps, `<= 900` frame cap), phase-offset (`0.72` -> `4.32s`) so `t = 0` opens on the finished Hero Hold (giving the static gallery SVG thumbnail the full topped cup) before seamlessly cycling through Exit -> Blank Breath -> Entrance -> Peel -> Topping Drop -> Hero Hold:
  - `0.00s – 0.15s` (internal cycle): Blank warm-cream canvas breath.
  - `0.15s – 1.05s` (**Beat 1 — Entrance & Anticipation**): Bouncy pop-in squash-and-stretch landing (`0.15s – 0.65s`), followed by two playful foil pull-tab wiggles (`0.65s – 1.05s`).
  - `1.05s – 2.12s` (**Beat 2 — The Invisible Peel**): Sharp pull-tab lift (`1.05s – 1.25s`), smooth rolling curl across the rim (`1.25s – 1.76s`), and leaf-like flutter exit off the top-right (`1.76s – 2.12s`).
  - `2.10s – 3.36s` (**Beat 3 — The Topping Drop**): Staggered granola drop (`2.10s – 2.72s`) and staggered fruit tumble (`2.48s – 3.08s`, settling cleanly by `3.36s`) with no splash, ripple, or cup squish.
  - `3.36s – 6.00s` (**Beat 4 — Extended Calm Hero Hold & Exit**): Extended calm hero hold (`3.36s – 5.30s`), backward anticipation tilt (`5.30s – 5.52s`), snappy zip exit right with speed lines (`5.52s – 5.86s`), and clean blank canvas (`5.86s – 6.00s`).
- **Interactivity / Audio**: None — pure passive seamless looping sketch (`generative`).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Warm Cream / Soft Apricot canvas (`#FFF3E0`) with subtle `grain: true` paper texture
  2. Ground contact shadow ellipse (`#EAD8C0`) on the invisible floor
  3. Trailing comic speed lines (`#261C1A`) during Beat 4 exit
  4. Tapered milk-white cup body (`#FFFFFF`), molded contour ridge accents (`#E6D9CB`), and flanged outer rim
  5. Warm off-white yogurt fill (`#FAF3E6`) and hand-drawn espresso swirl
  6. Staggered falling & landed toppings (granola clusters, sliced strawberries, blueberries, hero raspberry)
  7. Electric sky-blue foil lid (`#29B6F6`) with pull-tab, curling pale-blue underside (`#E1F5FE`), and top-right flutter exit
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: "#FFF3E0", grain: true, seed: 2401)` with pure deterministic math (`Studio::Ease`, `Studio::Geometry`), `world_path` for anchored hand-drawn curves, and `Studio.compose` / `.sum(Asobi.nothing)`.
- **Frame budget**: `6.0s × 30 fps = 180` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Hero keyframe: `bin/export 24-yogurt-in-a-cup --at 0.0 --force` (finished cup during Beat 4 extended hero hold, via `HERO_PHASE_OFFSET = 0.72`).
  - Mid-peel keyframe: `bin/export 24-yogurt-in-a-cup --at 3.18 --force` (curling foil revealing yogurt swirl).
  - Settled toppings keyframe: `bin/export 24-yogurt-in-a-cup --at 4.88 --force` (raspberry settled cleanly on yogurt with no splash or ripple).
  - Loop seam: confirm `t = 0.0` and `t = 1.0` match seamlessly in the hero hold and the blank `#FFF3E0` breath appears cleanly between exit and entrance.

## Export Targets
- [x] Standalone HTML (`bin/export 24-yogurt-in-a-cup`)
- [x] Static SVG hero keyframe (`bin/export 24-yogurt-in-a-cup`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `24-yogurt-in-a-cup` from concept thread #70 with a `[360, 360]` square canvas, warm cream backdrop with paper grain, deterministic 3-frame hand-drawn line boil, 3/4 top-down tapered blank yogurt cup, self-peeling electric sky-blue foil lid, staggered granola and berry drops with splash droplets and yogurt ripple, and a snappy anticipation-and-zip exit with comic speed lines.
- v2: Removed the topping-impact splash droplets, concentric yogurt ripple ring, and cup micro-squish while preserving each topping's soft individual settle-bounce, and extended the calm hero hold until `5.30s` (growing the seamless loop from `5.0s` / `150` frames to `6.0s` / `180` frames with `HERO_PHASE_OFFSET = 0.72`).
