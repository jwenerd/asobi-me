# 16 — Candy Cane Barber Pole

- **Slug**: `16-candy-cane-barber-pole`
- **Category**: `generative`
- **Created**: 2026-12-06
- **Status**: Active

## Concept
A glossy confectionery Droste optical-illusion scale loop set on clean warm cream paper: opening macro-tight on scrolling red-and-white diagonal barber-pole stripes, zooming out to reveal a stationary curved candy cane, pulling back into a dense edge-to-edge forest of spinning candy canes, zooming out once more to reveal the entire forest forms one giant meta-candy-cane mosaic, and diving endlessly back into the center cane's shaft to loop.

## Visual Direction
- **Palette**: Pure Classic Red & White Glossy Confectionery — primary peppermint crimson (`#c81d25`), deep edge crimson (`#9e1119`), bright candy gloss highlight (`#ffffff`), warm sugar-white base (`#fffdf9`), subtle warm shading ink (`#3b171b` at low opacity), warm cocoa-taupe soft cast shadow (`#cfc2b0`), and delicate cane rim (`#dfd3c2`). Zero extra holiday confetti.
- **Background**: `Studio::Palettes.bg(:paper)` (`#faf6ee`, clean warm cream off-white)
- **Canvas / Paper**: `[270, 480]` (9:16 Instagram Reel / Story via `preset: :reel`; scales 4x to `1080x1920`; Beat 2 hero cane framed inside `y ∈ [-136, +114]` and Beat 4 giant meta-cane framed inside Reel safe bounds)
- **Texture / Effects**: Clean grainless (`grain: false`) glossy lacquer finish; 3-tier LOD (`clipped_by` smooth silhouette + cylindrical shading + specular gloss ribbon in Beats 1–2; lightweight self-bounded helical stripes + open-path gloss/shade strokes in Beat 3; compact quad mosaic in Beat 4) paired with batched single-filter warm drop shadows (`blurred`, `opacity`).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch(preset: :reel, on: Studio::Palettes.bg(:paper), grain: false, seed: 42)` with `CandyCaneBarberPole` geometry/art helpers parameterized by spine arc length `s` (straight vertical stem + semicircular J-hook + short tip drop) and a 3-tier LOD renderer (`zoom >= 0.82` High-LOD, `0.24 <= zoom < 0.82` Medium-LOD, `zoom < 0.24` Compact-LOD).
- **Layers / Systems**:
  - Background: clean warm cream paper (`#faf6ee`, `grain: false`).
  - Midground / Mosaic (revealed smoothly during Pull-Back #2): `89` deterministic mini candy canes (`stage.rng(:mosaic)`) packed via a signed-distance J-hook field (`meta_spine_distance`) around the center hero cane (`90` total canes), forming an edge-to-edge forest in Beat 3 and a Pure Packed Mosaic Giant Meta-Candy-Cane in Beat 4.
  - Foreground (Hero): centered upright curved candy cane at `[0, 0]` whose straight shaft anchors Beat 1's macro crop and Beat 4's seamless dive-in target.
- **Motion / Loop duration**: `12.0s` snappy 4-beat Droste loop (`360` frames at `30` fps, well under the 900-frame Reel cap). Exact integer stripe cycles (`STRIPE_CYCLES = 10` per 12s loop) running in strict unison across every cane. Logarithmic (`Math.exp(lerp(Math.log(z1), Math.log(z2), ease))`) camera zoom + `1/z`-compensated pan curve using `Studio::Ease.apply(:in_out_cubic, u)`:
  - `0.00–0.14` (`1.68s`): Beat 1 — Macro Barber Pole (`zoom = 8.6`, camera centered on hero shaft `[-38.0, 8.0]`; full-bleed diagonal stripes rotating smoothly).
  - `0.14–0.23` (`1.08s`): Pull-Back #1 (`zoom: 8.6 → 1.0`, panning to solo hero `[0.0, -11.0]`).
  - `0.23–0.36` (`1.56s`): Beat 2 — Solo Hero Candy Cane (`zoom = 1.0`, stationary J-hook cane on clean cream paper).
  - `0.36–0.46` (`1.20s`): Pull-Back #2 (`zoom: 1.0 → 0.52`, panning to `[0.0, 0.0]` while mosaic canes reveal via radial ripple).
  - `0.46–0.60` (`1.68s`): Beat 3 — Dense Candy Cane Forest (`zoom = 0.52`, edge-to-edge field of spinning canes in strict unison).
  - `0.60–0.71` (`1.32s`): Pull-Back #3 (`zoom: 0.52 → 0.088`, panning to `[575.0, -240.0]`).
  - `0.71–0.87` (`1.92s`): Beat 4 — Giant Meta-Candy-Cane (`zoom = 0.088`, all `90` spinning mini canes form one giant candy cane mosaic).
  - `0.87–1.00` (`1.56s`): Infinite Dive-In Return (`zoom: 0.088 → 8.6`, mosaic canes fade cleanly at `t ∈ [0.93, 0.97]` while flying off-screen, diving back into the hero shaft so `t = 1.0` matches `t = 0.0` seamlessly).
- **Interactivity / Audio**: None (pure hypnotic looping Reel animation).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Clean warm cream paper ground (`#faf6ee`, `grain: false`).
  2. Batched single-filter blurred warm drop shadows (`SHADOW_TAUPE` at `opacity: 0.36`, culled in macro beat `zoom >= 5.5`).
  3. Mosaic canes (culled when off-screen or `t <= 0.36` / `t >= 0.97`, smoothly revealed via `mosaic_alpha_for`).
  4. Hero center candy cane (same active LOD, always anchored at `[0, 0]`).
- **Architecture & determinism**: `require_relative "../../lib/studio"`, `Studio.sketch(preset: :reel, on: Studio::Palettes.bg(:paper), grain: false, seed: 42)`, `stage.rng(:mosaic)` for deterministic staggered brick-grid packing inside `meta_spine_distance`, `Studio.compose` / `.reduce(:+)` for combining art, `Studio::Geometry.world_path` for anchored silhouettes and stripes.
- **Frame budget**: `12.0s * 30 fps = 360 frames <= 900` frame `Asobi::Reel` cap.
- **Visual QA checkpoints**:
  - Keyframe inspection across all 4 beats: `bin/export 16-candy-cane-barber-pole --at 0.8 --force` (Beat 1 macro), `--at 3.5` (Beat 2 solo hero), `--at 6.4` (Beat 3 dense forest), `--at 9.5` (Beat 4 giant meta-candy-cane).
  - Framing & safe zones: verify Beat 2 solo hero and Beat 4 giant meta-cane sit cleanly inside `[270, 480]` with balanced cream margins, and Beat 1 macro fills the frame with zero background gaps.
  - Contrast & effects: verify zero `<feTurbulence>` grain filter and crisp separation of sugar-white stripes against `#faf6ee` via batched soft shadows, shading, and gloss highlights.
  - Loop seam: verify `t = 0.0` and `t = 1.0` match identically (both camera transform and `STRIPE_CYCLES = 10` phase).

## Export Targets
- [x] Standalone HTML (`bin/export 16-candy-cane-barber-pole`)
- [x] Static SVG keyframes (`--at 0.8`, `--at 3.5`, `--at 6.4`, `--at 9.5`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`.
- v1: Built `CandyCaneBarberPole` in `sketch.rb` with helical cylindrical stripe foreshortening (`u = sin(theta)`), glossy specular ribbon + edge shading clipped to the cane silhouette, batched single-filter warm drop shadows, `8.6x` full-bleed macro shaft zoom, `1.0x` solo hero cane, and `0.36x` 13-cane forest with `1/z`-compensated logarithmic zoom/pan; verified via `bin/rubocop` (0 offenses) and headless `bin/export` (`--at 1.0`, `--at 4.1`, `--at 7.3`, plus primary HTML/SVG).
- v2: Removed film grain (`grain: false`), upgraded to a 12.0s 4-beat Droste scale loop (`360` frames, `STRIPE_CYCLES = 10`) packing `89` deterministic mosaic canes around the hero cane (`90` total) inside a Giant Meta-Candy-Cane SDF (`Beat 3` dense edge-to-edge forest at `0.52x` via radial reveal -> `Beat 4` Giant Meta-Candy-Cane at `0.088x`), and introduced a 3-tier LOD (zero `<mask>` overhead in Beats 3–4) keeping standalone HTML at `45,302.5 KB`; verified via `bin/rubocop` (0 offenses) and headless `bin/export` (`--at 0.8`, `--at 3.5`, `--at 6.4`, `--at 9.5`, plus primary HTML/SVG).
