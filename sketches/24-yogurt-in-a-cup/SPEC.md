# 24 — Yogurt in a Cup

- **Slug**: `24-yogurt-in-a-cup`
- **Category**: `generative`
- **Created**: 2026-12-10
- **Status**: Active

## Concept
A playful, hand-drawn 4-beat looping animation on a warm pastel apricot canvas: a blank 3/4 top-down tapered yogurt cup pops onto the invisible floor with bouncy squash-and-stretch, its electric sky-blue foil lid wiggles and peels back on its own before fluttering away, toasted golden granola clusters and vibrant berries tumble into the creamy yogurt swirl with a tiny splash and ripple, and after a proud hero hold the cup winds up and zips off-frame leaving crisp comic speed lines before returning to a clean blank canvas.

## Visual Direction
- **Palette**: Warm Pastel Apricot & Bright Dairy Pop (solid flat fills, zero gradients, deep espresso charcoal linework)
  - Blank canvas: Warm Cream / Soft Apricot (`#FFF3E0`)
  - Cup body: Crisp Milk White (`#FFFFFF`) with subtle molded plastic contour-ridge lines (`#E6D9CB`)
  - Yogurt surface & splash droplets: Warm Off-White (`#FAF3E6`) so the yogurt separates cleanly from the `#FFFFFF` cup body, accented by crisp espresso swirl outlines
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
  - Deterministic vertex-boil helper (`boil_points`) quantized to every 3 frames (`boil_step = (t * 150.0 / 3.0).floor % 50`) using pure trigonometric hashing (zero `rand` calls).
- **Layers / Systems**:
  - **Contact Shadow**: Flat warm taupe ellipse anchored at the invisible floor (`y = 88`) that scales with the cup's bounce height, impact squish, and exit slide.
  - **3/4 Top-Down Tapered Yogurt Cup**: Blank Chobani-style tapered white plastic tub with flanged top rim ellipse, rounded base, and two subtle curved contour-ridge lines suggesting molded plastic ribs.
  - **Yogurt Surface & Swirl**: Slightly warmer off-white (`#FAF3E6`) inner ellipse with a hand-drawn espresso spiral swirl.
  - **Self-Peeling Foil Lid**: Electric sky-blue (`#29B6F6`) rim cover with a front-left pull-tab that wiggles twice, lifts sharply, curls back diagonally across the rim (revealing its pale `#E1F5FE` underside and uncovering the yogurt beneath), then detaches and flutters off the top-right edge like a leaf.
  - **Staggered Toppings & Impact**:
    1. 5 irregular toasted golden-amber granola clusters drop first with staggered soft landings.
    2. 2 sliced coral-red strawberries, 3 vivid indigo blueberries, and 1 hero bumpy coral-red raspberry tumble in right behind.
    3. When the hero raspberry lands, 3 playful off-white yogurt splash droplets pop up in parabolic arcs, a concentric ripple ring expands and fades in the yogurt, and the cup gives a subtle micro-squish.
  - **Exit Wind-Up & Speed Lines**: After the hero hold, the cup leans backward to wind up, tilts forward, and zips off the right side of the frame leaving 3 playful espresso speed lines in its wake.
- **Motion / Loop duration**: `5.0s` seamless loop (`150` frames at `30` fps, `<= 900` frame cap), phase-offset so `t = 0` opens on the finished Hero Hold (giving the static gallery SVG thumbnail the full topped cup) before seamlessly cycling through Exit -> Blank Breath -> Entrance -> Peel -> Topping Drop -> Hero Hold:
  - `0.00s – 0.15s` (internal cycle): Blank warm-cream canvas breath.
  - `0.15s – 1.05s` (**Beat 1 — Entrance & Anticipation**): Bouncy pop-in squash-and-stretch landing (`0.15s – 0.65s`), followed by two playful foil pull-tab wiggles (`0.65s – 1.05s`).
  - `1.05s – 2.10s` (**Beat 2 — The Invisible Peel**): Sharp pull-tab lift (`1.05s – 1.25s`), smooth rolling curl across the rim (`1.25s – 1.75s`), and leaf-like flutter exit off the top-right (`1.75s – 2.10s`).
  - `2.10s – 3.45s` (**Beat 3 — The Topping Drop**): Staggered granola drop (`2.10s – 2.70s`), staggered fruit tumble (`2.45s – 3.20s`), and yogurt splash + ripple on heaviest berry impact (`3.08s – 3.45s`).
  - `3.45s – 5.00s` (**Beat 4 — Hero Hold & Exit**): Proud hero hold (`3.45s – 4.30s`), backward anticipation tilt (`4.30s – 4.52s`), snappy zip exit right with speed lines (`4.52s – 4.85s`), and clean blank canvas (`4.85s – 5.00s`).
- **Interactivity / Audio**: None — pure passive seamless looping sketch (`generative`).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Warm Cream / Soft Apricot canvas (`#FFF3E0`) with subtle `grain: true` paper texture
  2. Ground contact shadow ellipse (`#EAD8C0`) on the invisible floor
  3. Trailing comic speed lines (`#261C1A`) during Beat 4 exit
  4. Tapered milk-white cup body (`#FFFFFF`), molded contour ridge accents (`#E6D9CB`), and flanged outer rim
  5. Warm off-white yogurt fill (`#FAF3E6`), hand-drawn espresso swirl, and expanding impact ripple ring
  6. Staggered falling & landed toppings (granola clusters, sliced strawberries, blueberries, hero raspberry) + yogurt splash droplets
  7. Electric sky-blue foil lid (`#29B6F6`) with pull-tab, curling pale-blue underside (`#E1F5FE`), and top-right flutter exit
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: "#FFF3E0", grain: true, seed: 2401)` with pure deterministic math (`Studio::Ease`, `Studio::Geometry`), `world_path` for anchored hand-drawn curves, and `Studio.compose` / `.sum(Asobi.nothing)`.
- **Frame budget**: `5.0s × 30 fps = 150` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Hero keyframe: `bin/export 24-yogurt-in-a-cup --at 3.85 --force` (finished cup during Beat 4 hero hold).
  - Mid-peel keyframe: `bin/export 24-yogurt-in-a-cup --at 1.50 --force` (curling foil revealing yogurt swirl).
  - Impact keyframe: `bin/export 24-yogurt-in-a-cup --at 3.22 --force` (raspberry splash droplets and yogurt ripple).
  - Loop seam: confirm `t = 0.0` and `t = 1.0` both render the clean blank `#FFF3E0` canvas.

## Export Targets
- [x] Standalone HTML (`bin/export 24-yogurt-in-a-cup`)
- [x] Static SVG hero keyframe (`bin/export 24-yogurt-in-a-cup --at 3.85`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `24-yogurt-in-a-cup` from concept thread #70 with a `[360, 360]` square canvas, warm cream backdrop with paper grain, deterministic 3-frame hand-drawn line boil, 3/4 top-down tapered blank yogurt cup, self-peeling electric sky-blue foil lid, staggered granola and berry drops with splash droplets and yogurt ripple, and a snappy anticipation-and-zip exit with comic speed lines.
