# 12 — Monstera Breeze

- **Slug**: `12-monstera-breeze`
- **Category**: `generative`
- **Created**: 2026-12-05
- **Status**: Active

## Concept
A minimalist vertical botanical study of a traditional deep-cut monstera leaf viewed at a natural 3/4 houseplant angle with subtle 3D curvature and two-tone midrib depth against a warm off-white ground. After resting briefly in stillness for half a second, a soft breeze nudges the stem and leaf gently to the left with calm 3D rocking, twisting, and nodding ripples over 10 seconds before settling peacefully back to rest.

## Visual Direction
- **Palette**:
  - Closer / sunlit left plane: Natural olive-moss green (`#547a32`)
  - Foreshortened right plane across midrib fold: Deeper muted olive green (`#456828`)
  - Petiole stem: Calm olive-moss (`#4c702d`)
  - Central midrib: Thin muted lighter green (`#71994b`) tapering cleanly from a narrow root inside the basal sinus toward the apex
- **Background**: Warm soft off-white (`#f7f4ee` — gentler and warmer than pure white; no floor, no cast shadow, no decorative background elements)
- **Canvas / Paper**: `[270, 480]` (exact `9:16` vertical Reel/Story portrait — scales 4× cleanly to `1080 × 1920`; leaf blade rests comfortably inside the 9:16 safe zone with ~19%/18% side margins and ~35% top margin, while the stem rises cleanly past the bottom edge `y = 240`)
- **Texture / Effects**: Minimal flat-vector 3D perspective study with two-tone midrib fold shading, zero grain (`grain: false`), no drop shadow, and no glow

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: Parametric Bezier blade contour (`sample_beziers`, `world_path` bounding-box offset helper), `fenestration_slit_pts` curved ribbon cutouts, `inner_hole_pts` oval cutouts, `tapered_ribbon` midrib and stem polygons, 3D surface curvature (`surface_z`: longitudinal arch + gentle tip drape + dihedral V-cupping), 3D Euler + perspective projection (`project_3d_point` with `CAM_Z = 480.0`), and `nothing.animate(every: 10.5)`.
- **Silhouette & 3D anatomy (traditional deep-cut *Monstera deliciosa*)**: Broad rounded heart-oval leaf blade projected from a natural 3/4 houseplant orientation (`REST_PITCH_DEG = 24.0`, `REST_YAW_DEG = 24.0`, `REST_ROLL_DEG = -5.0`), featuring **5 staggered deep curved fenestration splits per side**, **4 small angled oval inner holes** alongside the midrib, a single continuous tapered midrib polygon (`#71994b`) tucked cleanly into the basal sinus, and a slender curved stem exiting the bottom edge.
- **Motion / Loop duration**: `10.5s` seamless loop (`315` frames at 30 fps, well within the 900-frame `Asobi::Reel` cap):
  - `0.0s – 0.5s` (`t ∈ [0.000, 0.048)`): Brief complete stillness (`STILL_END = 0.5 / 10.5`).
  - `0.5s – 10.5s` (`t ∈ [0.048, 1.000)`): Quintic `smootherstep` breeze onset flexing the stem leftward (`STEM_BEND_PX = 8.0`) while rocking the blade gently in 3D (`BREEZE_ROLL = 3.2°`, `BREEZE_YAW = 5.2°`, `BREEZE_PITCH = 1.6°`) with length-weighted torsional flex and secondary blade lag over 3 calm cycles, settling cleanly back to rest at `t = 1.0`.
- **Interactivity / Audio**: None — pure silent ambient loop.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Solid warm off-white background (`#f7f4ee`, `grain: false`, no floor/shadow).
  2. Slender flexing stem (`tapered_ribbon` in `#4c702d`) anchored below the bottom frame edge (`y = +254`), deflecting smoothly to the left along a cubic cantilever curve driven by `breeze_envelope(t)`.
  3. 3D-projected heart-oval left/base blade (`#547a32`) + aligned 3D-projected right-half fold shade (`#456828`), carved by 10 staggered curved `fenestration_slit_pts` cutouts and 4 `inner_hole_pts` ovals (`#f7f4ee`).
  4. Single continuous 3D-projected tapered central midrib polygon (`#71994b`) tucked cleanly inside the basal sinus (`y = -1.5`).
- **Architecture & determinism**: Pure deterministic trig/polynomial envelopes and perspective projection, `require_relative "../../lib/studio"`, `world_path` helper (offsetting by `xs.minmax.sum / 2.0`, `ys.minmax.sum / 2.0`) because `Asobi.path` auto-centers at `[0, 0]`, combined with `+` / `.reduce(:+)`, ending with `show monstera, on: BACKGROUND, paper: PAPER, grain: false`.
- **Frame budget**: `10.5s × 30 fps = 315 frames <= 900` frames (`Asobi::Reel` limit).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 12-monstera-breeze --at 0 --force` (3/4 resting pose) and `bin/export 12-monstera-breeze --at 4.9 --force` (gentle leftward 3D breeze lean & twist).
  - 3D perspective & shading: Convincing 3/4 houseplant depth, foreshortened right half, clean midrib fold alignment, zero gaps or overhang.
  - Framing & safe zones: `[270, 480]` Reel safe bounds (~19%/18% horizontal margins at rest, ~13.9% left margin at peak lean, stem exits bottom edge cleanly with zero gap).
  - Minimalism & surface check: Warm off-white ground (`#f7f4ee`), clean two-tone flat vector fold + lighter midrib, no grain, no shadow, no floor.
  - Loop seam & calm feel: `0.0s–0.5s` still, `0.5s–10.5s` subtle 3D rocking/twisting, seamless return to rest.

## Export Targets
- [x] Standalone HTML (`bin/export 12-monstera-breeze`)
- [x] Static SVG keyframes (`bin/export 12-monstera-breeze --at 0` and `--at 4.9`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` from user-supplied monstera reference silhouette.
- v1: Built traditional deep-cut monstera silhouette (5 staggered cuts per side, inner oval holes, single tapered midrib) with 0.5s stillness + 10.0s calm leftward rocking loop (10.5s total); verified via RuboCop, headless export, and browser visual QA.
- v2: Added 3D botanical surface curvature (`surface_z` arch + tip drape + dihedral V-cupping), 3/4 houseplant perspective projection (`REST_PITCH_DEG = 24.0`, `REST_YAW_DEG = 24.0`, `REST_ROLL_DEG = -5.0`), two-tone midrib fold shading (`#547a32` / `#456828`), tapered midrib root, and subtle 3D yaw/pitch/roll breeze rocking; verified via RuboCop, headless export, and browser visual QA.
