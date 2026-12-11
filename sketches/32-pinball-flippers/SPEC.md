# 32 — Pinball Flippers

- **Slug**: `32-pinball-flippers`
- **Category**: `object`
- **Created**: 2026-12-11
- **Status**: Active
- **Canvas / Paper**: `[300, 400]`

## Concept

A minimalist flat-color kinetic study isolating the lower flippers of a pinball machine against an uncluttered solid canvas. Positioned cleanly in the bottom quarter of a vertical 3:4 frame, a pair of crisp arcade flippers wait in stillness as a silver pinball drops repeatedly from above the top edge—answered by a land-and-roll cross-shot, a mid-swing return, a soft left-to-right juggle into a center rocket, and a late tip-save cross-shot in a seamless 15-second loop.

## Visual Direction

- **Aspect Ratio & Framing**: `3:4` portrait on `[300, 400]` (`x` in `-150..150`, `y` in `-200..200`, positive `y` pointing down). Both flippers sit exclusively within the bottom quarter of the frame (`y = 100..200`), with pivots anchored at `[-88, 128]` (left) and `[+88, 128]` (right). No walls, slingshots, rails, lights, contact sparks, or background props appear anywhere on canvas.
- **Dimensionality & Line Style**: Flat 2D lineless solid-color fills with crisp geometric silhouettes and zero gradients or drop shadows. Metallic silver on the pinball is conveyed purely through stacked flat-color shapes (base disc, exact interior crescent shadow polygon, and small solid specular highlight).
- **Background / Ground**: `"#181C24"` (matte deep arcade slate).
- **Palette**:
  - Background Canvas: `#181C24` (solid matte slate)
  - Flipper Rubber Band (outer silhouette): `#E63946` (classic arcade crimson)
  - Flipper Bat Core (inner body): `#F4F1EA` (warm ivory)
  - Flipper Pivot Post: `#2B3240` (dark gunmetal center cap)
  - Pinball Base Silver: `#CFD6E0` (cool brushed silver)
  - Pinball Shadow Crescent: `#94A0B2` (flat steel shade)
  - Pinball Specular Highlight: `#F8FAFC` (crisp off-white glint)
- **Effects & Texture**: None (`grain: false`, no `glowing`, `blurred`, or `shadowed` filters) to preserve pure, clean solid-color vector edges. A subtle 2-frame velocity-aligned stretch (`1.16×` / `0.90×` with fixed global lighting) sells high-speed solenoid transfer on power launches without adding extra props.
- **Typography**: None.

## Motion / Object-to-Art Design

- **Focal Point & Hero Moment**: The bottom-quarter flipper pair is the sole fixed anchor, with the signature once-per-loop hero beat occurring during Volley 3 (`6.95s–9.41s`): the left flipper softly taps a falling ball across the center gap in a high-contrast parabolic lob, and the rising right flipper meets it mid-swing at `t = 8.95s` to fire a high-velocity center-left rocket out of frame in `0.46s`.
- **Loop Duration & Frame Budget**: `15s` at `30` fps (`450` frames; well within the `<= 900` frame limit).
- **Loop Seam Strategy**: Driven by a single `Asobi.animate(every: 15.0)` cycle where `sec = t * 15.0`. Both at `sec = 0.0s` and `sec = 15.0s`, the pinball is completely off-screen above the top edge (`y = -220`) and both flippers rest motionless at their neutral downward angle (`+26°`), guaranteeing a mathematically invisible loop seam with zero snap.
- **Timing & Easing**: Four choreographed volleys using parabolic gravity trajectories (`720–760 px/s²` for drops/power launches, `620 px/s²` for the soft juggle) and mid-swing `Studio::Ease.smoothstep` flipper upstrokes (`0.12s`) that begin `~45–65ms` *before* ball release so peak angular velocity lands right at contact with zero clipping, followed by a `2°` mechanical apex stop bounce (`0.05s`) and smooth `0.24s` return:
  1. **Volley 1 — Land, Roll & Left Cross-Shot (`0.25s–1.885s`)**: Ball drops (`0.25s–1.10s`) onto the resting left flipper near the pivot (`d = 15`), rolls down the sloped rubber (`1.10s–1.36s`, `d = 15..44`), rides the initial `0.045s` snap impulse, and launches up-right (`[+112, -220]`) in `0.48s`.
  2. **Volley 2 — Right Mid-Swing Cross-Shot (`3.70s–5.08s`)**: Ball drops (`3.70s–4.60s`) onto the rising right flipper (`d = 42`, swing starting at `4.555s`), launching sharply up-left (`[-106, -220]`) in `0.48s`.
  3. **Volley 3 — Soft Juggle & Center Rocket (`6.95s–9.41s`, Hero Beat)**: Ball drops (`6.95s–7.855s`) onto the rising left flipper (`d = 50`), which executes a soft mid-swing half-tap (`+26°` to `-4°`) lobbing the ball in a slow `1.095s` arc across the center gap onto the rising right flipper (`d = 44`, `8.95s`). Right flipper blasts it almost straight up-left (`[-24, -220]`) in `0.46s`.
  4. **Volley 4 — Right Late Tip-Save Cross-Shot (`11.65s–13.045s`)**: Ball drops (`11.65s–12.545s`) deep toward the center drain before the rising right flipper catches it near the tip (`d = 62`) and fires a physically aligned wide cross-shot off the upper-left edge (`[-118, -220]`) in `0.50s`. Clean settle `13.045s–15.00s`.

## Interactivity & Audio

- **Interactivity**: None.
- **Audio & Sound**: None.

## Export Targets

- [x] Standalone HTML (`exports/32-pinball-flippers/32-pinball-flippers.html`)
- [x] Static SVG at rest (`exports/32-pinball-flippers/32-pinball-flippers.svg`)
- [x] Hero keyframe SVG (`bin/export 32-pinball-flippers --at 8.95`)
- [ ] Optional MP4 / GIF loop (`bin/render-loop 32-pinball-flippers`)

## Build Plan & Verification

### Layer Stack (Back to Front)

1. **Background**: Solid `#181C24` ground provided directly by `show ..., on: "#181C24", paper: [300, 400], grain: false`.
2. **Midground**: None (intentionally empty negative space so ball arcs read cleanly across the upper three-quarters of the frame).
3. **Hero Subject**:
   - **Left & Right Flippers** anchored at `[-88, 128]` and `[+88, 128]`: each flipper built locally with its pivot at `[0, 0]` (`length = 72`, pivot outer radius `12`, tip outer radius `6`) from a crimson `#E63946` tapered capsule, an inset ivory `#F4F1EA` bat core (`pivot r = 8`, `tip r = 3.5`), and a dark gunmetal `#2B3240` pivot pin (`circle(3.5)`), rotated by its live angle and moved to its anchor coordinate.
   - **Silver Pinball** (`radius = 10`): built as a grouped `Asobi::Art` (`circle(10).colored("#CFD6E0")` + exact interior shadow crescent polygon in `#94A0B2` + flat circular specular highlight `circle(2.7).colored("#F8FAFC").move(left: 3.1, up: 3.1)`), positioned along each volley's analytical roll or parabolic path with optional 2-frame velocity-aligned stretch on power launches, and omitted (`Asobi.nothing`) when `y < -215`.
4. **Foreground / Framing**: None.

### Ruby Structure & Primitives

- **Requires & Helpers**: `# frozen_string_literal: true`, `require_relative "../../lib/studio"`, using `Studio.compose`, `Studio::Ease`, and `Studio::Geometry.world_path`.
- **`asobi` Vocabulary**: `circle`, `nothing`, `colored`, `move`, `rotate`, `scale`, `animate`, `+`.
- **Deterministic Seed**: All volley trajectories and flipper motions are strictly deterministic analytical functions of `t`.
- **Ending `show` Call**: `show animation, on: "#181C24", paper: [300, 400], grain: false`.

## Notes & Iterations

- v1: Initial build of `32-pinball-flippers` with resting tangent contacts, four choreographed volleys, and pure flat-color vector geometry.
- v2: Refined impact physics and feel — added mid-swing flipper anticipation (`smoothstep` upstroke starting `~45–65ms` before impact + `2°` apex stop bounce, verified `>= 0.06px` clearance with zero clipping across all 450 frames), doubled arcade launch velocity (`0.46s–0.50s` frame clearance) to contrast against the slower Volley 3 juggle lob, aligned Volley 4's late tip-save into a physically honest upper-left cross-shot, added a Volley 1 land-and-roll beat down the resting rubber, and added a subtle 2-frame velocity-aligned stretch on power launches.
