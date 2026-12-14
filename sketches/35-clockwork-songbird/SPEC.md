# 35 — Clockwork Songbird

- **Slug**: `35-clockwork-songbird`
- **Collections**: Characters, Geometric & Fields
- **Created**: 2026-12-14
- **Status**: Active

## Concept
An antique watchmaker's parchment plate featuring a brass-and-verdigris clockwork songbird perched inside a ticking circular escapement dial. As the warm archival palette breathes subtly between morning parchment and golden-hour patina, an orbiting brass spark traces two smooth loops around the dial while the songbird's head tracks it smoothly—culminating in a once-per-loop mechanical bell-hammer strike where the bird tilts back, opens its hinged brass beak, and rings out crisp concentric ink chime ripples.

## Visual Direction
- **Palette**: Warm Parchment Horology (`Hash` palette interpolated smoothly via `Studio::Color.lerp_palette` across morning and golden-hour states):
  - Morning state: archival cream `#f6f0e2` ground, warm ivory dial `#fbf7ed`, charcoal watchmaker ink `#23201e`, burnished brass `#c9963b`, dark bronze `#8a6121`, verdigris enamel `#4d8b7d`, deep patina `#335e54`, bell chime highlight `#e8b84b`
  - Golden-hour state: warm vellum `#ede2cc` ground, ivory dial `#f5ecda`, charcoal ink `#23201e`, antique brass `#b57f2c`, deep bronze `#754f18`, sea-patina `#3f786d`, deep patina `#294e47`, warm amber highlight `#df9e3a`
- **Background**: Animated archival cream (`#f6f0e2` → `#ede2cc` → `#f6f0e2`) via full-canvas backdrop plate on `#f6f0e2`
- **Canvas / Paper**: `[360, 360]` (`:square`, 3× = `1080×1080`; outer dial radius `138`, centered bird-and-perch assembly inside the dial ring with balanced `~42px` outer margins)
- **Texture / Effects**: `grain: true` archival print paper texture, crisp uniform `1.4–2.0px` charcoal ink outlines (`#23201e`), subtle brass rivet dots, and zero soft gradients or drop shadows

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: Uses `Studio.sketch(preset: :square, grain: true, ...)` and dogfoods **every new Tier 1 helper** in `lib/studio/`:
  - `Studio::Ease.lerp_angle`: shortest-arc head/eye gaze tracking across `±180°` / `0°↔360°` plus smooth hammer swing angle
  - `Studio::Ease.in_out_sine`: chest breathing, subtle wind-up key oscillation, and soft chime damping
  - `Studio::Ease.window`: once-per-loop chime beat (`start_s: 6.2`, `in_s: 0.25`, `hold_s: 1.4`, `out_s: 0.45`) driving hinged beak opening, wing lift, hammer strike, and ink chime arcs
  - `Studio::Ease.frame_index` & `Studio::Ease.stepped_state`: crisp `2 Hz` escapement gear ticks (`hold_frames: 15, states: 24`) and `10 fps` subtle chime ripple shimmer (`hold_frames: 3`)
  - `Studio::Color.lerp_palette`: perceptual OKLab morphing of the `Hash` palette across the 12s loop
  - `Studio::Geometry.deg_to_rad` & `polar_point`: 12 dial hour ticks, gear teeth, and radial chime sparks
  - `Studio::Geometry.rotate_point` & `rotate_points`: hinged upper/lower beak jaws, pivoted wing assembly, and ticking escapement wheel
  - `Studio::Geometry.arc_points` & `ellipse_points`: open dial chapter arcs, expanding chime ripples, closed dial ring, and enamel chest plate
  - `Studio::Geometry.cubic_point` & `cubic_tangent`: 2-loop closed cubic Bézier orbit for the brass spark with velocity-aligned trailing glint
  - `Studio::Geometry.tapered_capsule`: articulated brass perch arm, linkage lever, and bell-hammer shaft
  - `Studio::Geometry.tapered_ribbon(..., caps: :both)`: sweeping curved verdigris tail plume and crest feather with clean rounded caps
  - `Studio::Geometry.sample_path_commands`: watchmaker filigree wing overlay and ornate wind-up key bow
- **Layers / Systems**:
  1. Warm parchment ground (`lerp_palette`)
  2. Stepped escapement gear train & engraved chapter dial (`ellipse_points`, `arc_points`, `polar_point`, `stepped_state`)
  3. Perched clockwork songbird + articulated linkage + bell (`tapered_capsule`, `tapered_ribbon(..., caps: :both)`, `sample_path_commands`, `rotate_point`/`rotate_points`, `lerp_angle`, `in_out_sine`)
  4. Orbiting brass spark + velocity-aligned glint (`cubic_point`, `cubic_tangent`) + once-per-loop chime ripples (`window`, `arc_points`, `frame_index`)
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at `30` fps):
  - `0.0s–6.0s`: First spark orbit pass; bird head smoothly tracks spark (`lerp_angle`), gear ticks at `2 Hz` (`stepped_state`), palette warms subtly (`lerp_palette`)
  - `6.2s–8.3s` (**Hero Chime Beat** via `Ease.window`): Spark loops behind the dial bell, hammer strikes the brass chime, bird lifts wing and opens hinged beak (`rotate_points`) emitting ink chime arcs (`arc_points`)
  - `8.3s–12.0s`: Second spark pass settles cleanly back to initial orientation, ticking phase, and morning parchment palette at `t = 1.0`
- **Interactivity / Audio**: None — pure passive seamless looping sketch (cloud MP4 loop-renderer eligible)

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Animated parchment backdrop (`Asobi.rect(360, 360)` colored via `Color.lerp_palette`)
  2. Outer dial chapter ring (`ellipse_points`, `arc_points`), 12 radial hour markers (`polar_point`), and ticking escapement wheel (`stepped_state` + `rotate_points`)
  3. Orbiting brass spark (`cubic_point` + `cubic_tangent`) inside the recessed dial plane
  4. Raised brass bell (`ellipse_points`), articulated perch & hammer linkage (`tapered_capsule`), wind-up key (`sample_path_commands` + `in_out_sine`), and tail/crest plumes (`tapered_ribbon(..., caps: :both)`)
  5. Songbird torso, filigree wing (`sample_path_commands` + `rotate_points`), tracking head & hinged beak (`lerp_angle` + `rotate_point`)
  6. Foreground once-per-loop chime ripples (`window` + `arc_points` + `frame_index`)
- **Architecture & determinism**: Self-contained `ClockworkSongbird` module using `Studio.sketch(preset: :square, on: MORNING_PALETTE[:paper], grain: true, seed: 35)`, combining shapes with `Studio.compose` / `.sum(Asobi.nothing)`. Zero `rand` calls; every new Tier 1 helper in `Studio::Ease`, `Studio::Color`, and `Studio::Geometry` is directly exercised.
- **Frame budget**: `12.0 * 30 = 360` frames (`<= 900` cap).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 35-clockwork-songbird --at 7.0 --force` (peak chime strike & open beak), `--at 3.0 --force` (mid-orbit tracking), and `bin/export 35-clockwork-songbird --force` (resting `t = 0` SVG + full 360-frame HTML)
  - Framing & safe zones: confirm `[360, 360]` dial, crest, tail plume, and chime ripples sit cleanly inside `[-155, +155]`
  - Contrast & effects: verify charcoal `#23201e` ink crispness over both morning and golden-hour parchment palettes with `grain: true`
  - Loop seam: verify palette, spark position/tangent, head angle (`lerp_angle`), and `stepped_state` (`360 / 15 = 24` exact steps) wrap seamlessly at `t = 0 / 1`

## Export Targets
- [x] Standalone HTML (`bin/export 35-clockwork-songbird`)
- [x] Static SVG keyframe (`bin/export 35-clockwork-songbird --at 7.0`)
- [x] Resting gallery SVG (`bin/export 35-clockwork-songbird --at 0`)

## Notes & Iterations
- Spec created via `sketch-grill` to dogfood all Tier 1 `Studio::Ease`, `Studio::Color`, and `Studio::Geometry` primitives merged in PR #109.
- v1: Implemented `sketches/35-clockwork-songbird/sketch.rb` (`12.0s` / `360`-frame seamless loop) exercising every Tier 1 helper in `Studio::Ease`, `Studio::Color`, and `Studio::Geometry`; verified with `bin/rubocop` (0 offenses) and `bin/export` (`--at 7.0`, `--at 3.0`, and primary `.html`/`.svg`).
- v2: Replaced discontinuous `0.08 * Ease.lerp_angle(0.0, raw_spark_deg, ...)` head tilt (which jumped `~28°` as the orbiting spark crossed `±180°` on the left) with smooth continuous `Math.sin(Geom.deg_to_rad(gaze_deg))` pitch tracking, plus smoother eyelid/bell-shake thresholds.
- v3: Layered the orbiting spark behind the raised brass bell, perch, hammer, and songbird (while keeping chime ripples in front) and shifted the `t = 0` orbit phase to `0.875` (open upper-left dial) so the spark sits cleanly visible in the resting SVG and tucks behind hardware twice per loop.
