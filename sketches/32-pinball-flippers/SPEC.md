# 32 — Pinball Flippers

- **Slug**: `32-pinball-flippers`
- **Category**: `object`
- **Created**: 2026-12-11
- **Status**: Active
- **Canvas / Paper**: `[300, 400]`

## Concept

A minimalist flat-color kinetic study isolating the lower flippers of a pinball machine against an uncluttered solid canvas. Positioned cleanly in the bottom quarter of a vertical 3:4 frame, a pair of crisp arcade flippers wait in stillness as a silver pinball drops repeatedly from above the top edge—answered by alternating cross-shots, a mid-loop left-to-right juggle across the center gap, and a late tip-save that sends the ball rocketing back out of frame in a seamless 15-second loop.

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
- **Effects & Texture**: None (`grain: false`, no `glowing`, `blurred`, or `shadowed` filters) to preserve pure, clean solid-color vector edges.
- **Typography**: None.

## Motion / Object-to-Art Design

- **Focal Point & Hero Moment**: The bottom-quarter flipper pair is the sole fixed anchor, with the signature once-per-loop hero beat occurring during Volley 3 (`7.0s–11.5s`): the left flipper taps a falling ball across the center gap in a low parabolic juggle, and the right flipper catches it cleanly at `t = 9.35s` to fire a high-velocity vertical return out of frame.
- **Loop Duration & Frame Budget**: `15s` at `30` fps (`450` frames; well within the `<= 900` frame limit).
- **Loop Seam Strategy**: Driven by a single `Asobi.animate(every: 15.0)` cycle where `sec = t * 15.0`. Both at `sec = 0.0s` and `sec = 15.0s`, the pinball is completely off-screen above the top edge (`y = -220`) and both flippers rest motionless at their neutral downward angle (`26°`), guaranteeing a mathematically invisible loop seam with zero snap.
- **Timing & Easing**: Four choreographed volleys using parabolic gravity trajectories (`y(u) = y0 + vy*u + 0.5*g*u^2`) with exact tangent ball-to-flipper contact coordinates, and snappy spring-return flipper arcs (`Studio::Ease.out_back(u, overshoot: 1.05)` over `0.08s` for a crisp `~2°` solenoid apex overshoot, `0.05s` apex hold, and `Studio::Ease.in_out_cubic` over `0.24s` return to rest):
  1. **Volley 1 — Left Cross-Shot (`0.00s–3.50s`)**: Ball drops from `[-62, -220]` (`0.20s–1.45s`) onto the left flipper tangent contact (`d = 44`). Left flipper snaps from `+26°` to `-28°` at `1.45s`, launching the ball diagonally up-right off-screen at `[+96, -220]` by `2.65s`. Rest pause `2.65s–3.50s`.
  2. **Volley 2 — Right Steep Return (`3.50s–7.00s`)**: Ball drops from `[+58, -220]` (`3.65s–4.95s`) onto the right flipper tangent contact (`d = 39`). Right flipper snaps (`+26°` to `-28°`) at `4.95s`, launching the ball sharply up-left off-screen at `[-104, -220]` by `6.15s`. Rest pause `6.15s–7.00s`.
  3. **Volley 3 — Left-to-Right Juggle & Power Launch (`7.00s–11.50s`, Hero Beat)**: Ball drops from `[-34, -220]` (`7.15s–8.45s`) onto the left flipper tangent contact (`d = 52`). Left flipper executes a controlled half-tap (`+26°` to `-6°`) at `8.45s`, lobbing the ball in a tight low arc across the center gap (apex near `[+3, 58]` at `8.90s`) onto the right flipper tangent contact (`d = 45`) at `9.35s`. Right flipper fires a full snap (`+26°` to `-28°`) at `9.35s`, rocketing the ball up-center-left off-screen at `[-18, -220]` by `10.55s`. Rest pause `10.55s–11.50s`.
  4. **Volley 4 — Right Late Tip-Save (`11.50s–15.00s`)**: Ball drops from `[+26, -220]` (`11.65s–12.95s`) deep toward the drain before the right flipper catches it near the tip (`d = 63`). Right flipper snaps at `12.95s`, sending a wide angled shot off the upper-right edge at `[+126, -220]` by `14.15s`. Clean off-screen settle `14.15s–15.00s`.

## Interactivity & Audio

- **Interactivity**: None.
- **Audio & Sound**: None.

## Export Targets

- [x] Standalone HTML (`exports/32-pinball-flippers/32-pinball-flippers.html`)
- [x] Static SVG at rest (`exports/32-pinball-flippers/32-pinball-flippers.svg`)
- [x] Hero keyframe SVG (`bin/export 32-pinball-flippers --at 9.35`)
- [ ] Optional MP4 / GIF loop (`bin/render-loop 32-pinball-flippers`)

## Build Plan & Verification

### Layer Stack (Back to Front)

1. **Background**: Solid `#181C24` ground provided directly by `show ..., on: "#181C24", paper: [300, 400], grain: false`.
2. **Midground**: None (intentionally empty negative space so ball arcs read cleanly across the upper three-quarters of the frame).
3. **Hero Subject**:
   - **Left & Right Flippers** anchored at `[-88, 128]` and `[+88, 128]`: each flipper built locally with its pivot at `[0, 0]` (`length = 72`, pivot outer radius `12`, tip outer radius `6`) from a crimson `#E63946` tapered capsule (pivot `circle` + tip `circle` + exact external tangent `world_path`), an inset ivory `#F4F1EA` bat core (`pivot r = 8`, `tip r = 3.5`), and a dark gunmetal `#2B3240` pivot pin (`circle(3.5)`), rotated by its live angle and moved to its anchor coordinate.
   - **Silver Pinball** (`radius = 10`): built as a grouped `Asobi::Art` (`circle(10).colored("#CFD6E0")` + exact interior shadow crescent polygon in `#94A0B2` + flat circular specular highlight `circle(2.7).colored("#F8FAFC").move(left: 3.1, up: 3.1)`), positioned along each volley's analytical parabolic path and omitted (`Asobi.nothing`) when `y < -215`.
4. **Foreground / Framing**: None.

### Ruby Structure & Primitives

- **Requires & Helpers**: `# frozen_string_literal: true`, `require_relative "../../lib/studio"`, using `Studio.compose`, `Studio::Ease`, and `Studio::Geometry.world_path`.
- **`asobi` Vocabulary**: `circle`, `nothing`, `colored`, `move`, `rotate`, `animate`, `+`.
- **Deterministic Seed**: All volley trajectories and flipper motions are strictly deterministic analytical functions of `t`.
- **Ending `show` Call**: `show animation, on: "#181C24", paper: [300, 400], grain: false`.

## Notes & Iterations

- v1: Initial build of `32-pinball-flippers` with exact tangent ball-to-flipper contacts, parabolic gravity trajectories across all four volleys (including the mid-loop juggle hero beat), `Studio::Ease.out_back` solenoid upstroke (`~2°` apex overshoot), and pure flat-color vector geometry.
