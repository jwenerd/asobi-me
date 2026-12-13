# 30 — Nested Kinetic Sway

- **Slug**: `30-nested-kinetic-sway`
- **Collections**: Geometric & Fields
- **Created**: 2026-12-11
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept

A meditative, Swiss-modernist kinetic study of nested geometric squares orbiting a fixed cobalt center pivot. A rigid black outer border anchors the composition like a gallery plate while four inner frames—outer charcoal, cobalt blue, inner charcoal, and vermilion red—glide in slow, phase-offset counter-sway, subtle breathing expansion, and continuous rotation, creating quiet optical tension and release without ever colliding.

## Visual Direction

- **Aspect Ratio & Framing**: `1:1` square on `[360, 360]` with a generous `34` px outer gallery margin around the outermost `292 × 292` frame.
- **Dimensionality & Line Style**: Flat 2D geometric line art with crisp, uniform stroke weights (`3.5` px on the outer plate border, `3.0` px on all inner squares), sharp `90°` corners, unfilled kinetic frames, and one solid circular center datum.
- **Background / Ground**: `"#F6F6F0"` (warm off-white gallery paper outside the outer frame, with a crisp `"#FFFFFF"` fill inside the outermost black border).
- **Palette**:
  - Paper ground: `"#F6F6F0"`
  - Inner plate fill: `"#FFFFFF"`
  - Outer frame ink: `"#111111"`
  - Anchor & counter-sway ink: `"#1C1C1C"`
  - Cobalt blue (outer kinetic square & center pivot dot): `"#204ED8"`
  - Vermilion red (innermost rotating square): `"#D03B24"`
- **Effects & Texture**: Clean vector edges with no blur, glow, or drop shadow (`grain: false`) to preserve stark, print-like graphic clarity.
- **Typography**: None.

## Motion / Object-to-Art Design

- **Focal Point & Hero Moment**: The stationary cobalt pivot dot at `[0, 0]` anchors the eye while the nested frames breathe around it. At `t = 0.0s`, all five squares align orthogonally like a calm Swiss gallery plate. Around `t = 3.5s` (`u ≈ 0.145`), the cobalt blue and middle black frames hit peak polyrhythmic counter-tilt (~`28.5°` relative spread); at `t = 6.0s` (`u = 0.25`), the blue frame peaks at `+14°` while the vermilion red square passes through a `45°` diamond orientation and the middle black frame crosses `0°`, before all frames glide back into orthogonal calm at `t = 12.0s`.
- **Loop Duration & Frame Budget**: `24.0s` at `30` fps (`720` frames; within the `<= 900` frame single-sketch limit).
- **Loop Seam Strategy**: All rotations are driven by integer-harmonic functions of normalized loop phase `u` (`0.0 <= u < 1.0`) inside a single `animate(every: 24.0)` block. The blue and black frames complete exact integer sinusoidal cycles (`1` and `2` cycles per loop), and the red square completes an exact `+180°` half-turn (2× `90°` square symmetry) plus `1` harmonic wave, guaranteeing identical geometry and angular velocity at `t = 0.0` and `t = 24.0`.
- **Timing & Easing**: Slow, unhurried sinusoidal motion so every rocking reversal decelerates smoothly to zero angular velocity at its turning points:
  - **Outer Frame (`292 × 292`)**: Fixed at `0°` as the rigid gallery plate border.
  - **Second Charcoal Square (`224 × 224` at rest, breathing to `229.6 × 229.6`)**: Slow counter-sway `±6.5°` opposing the cobalt square (`1` cycle/loop, `-6.5 * Math.sin(2 * Math.PI * u)`) paired with a subtle `+2.5%` radial breath (`1.0 + 0.025 * sin²(2πu)`) that opens outward at peak tilt while maintaining uniform `3.0` px stroke weight, keeping `>= 15.6` px clearance inside the outer border and `>= 7.5` px clearance around the blue square.
  - **Blue Square (`162 × 162`)**: Gentle pendulum rock `±14°` over `24.0s` (`1` cycle/loop, `14.0 * Math.sin(2 * Math.PI * u)`), opposing the second charcoal square.
  - **Middle Black Square (`106 × 106`)**: Polyrhythmic counter-sway `±18°` over `12.0s` (`2` cycles/loop, `-18.0 * Math.sin(4 * Math.PI * u)`), keeping `>= 6.1` px stroke-to-stroke clearance inside the blue square even at peak opposing angle.
  - **Innermost Red Square (`60 × 60`)**: Slow continuous clockwise drift of `+180°` over `24.0s` (`7.5°/s` average) softly modulated by a `±4°` harmonic sway (`180.0 * u + 4.0 * Math.sin(2 * Math.PI * u)`), keeping `>= 7.6` px stroke-to-stroke clearance inside the middle black square through all 360°.
  - **Center Blue Pivot (`r = 7.5`)**: Strictly stationary at `[0, 0]`.

## Interactivity & Audio

- **Interactivity**: None (ambient, non-interactive loop).
- **Audio & Sound**: None (silent).

## Export Targets

- [x] Standalone HTML (`exports/30-nested-kinetic-sway/30-nested-kinetic-sway.html`)
- [x] Static SVG at rest (`exports/30-nested-kinetic-sway/30-nested-kinetic-sway.svg`)
- [x] Hero keyframe SVGs (`bin/export 30-nested-kinetic-sway --at 3.5`, `--at 6.0`, and `--at 12.0`)
- [ ] Optional MP4 / GIF loop (`bin/render-loop 30-nested-kinetic-sway`)

## Build Plan & Verification

### Layer Stack (Back to Front)

1. **Background**: Warm gallery paper ground (`"#F6F6F0"`) via `show ..., on: "#F6F6F0"`.
2. **Static Architectural Frame**:
   - Outer plate: `292 × 292` square centered at `[0, 0]`, filled `"#FFFFFF"`, stroked `"#111111"` at `3.5` px (`0°`).
3. **Hero Kinetic Stack** (all centered at `[0, 0]`, unfilled, `3.0` px stroke):
   - Second charcoal kinetic square (`224 × 224` breathing to `229.6 × 229.6`, `"#1C1C1C"`), counter-rocking `±6.5°` (`1` cycle / `24.0s`).
   - Blue kinetic square (`162 × 162`, `"#204ED8"`), rocking `±14°` (`1` cycle / `24.0s`).
   - Middle black kinetic square (`106 × 106`, `"#1C1C1C"`), counter-rocking `±18°` (`2` cycles / `24.0s`).
   - Innermost red kinetic square (`60 × 60`, `"#D03B24"`), slow continuous `+180°` rotation with `±4°` harmonic drift over `24.0s`.
4. **Foreground Pivot**: Solid cobalt blue `circle(7.5)` (`"#204ED8"`) fixed at `[0, 0]`.

### Ruby Structure & Primitives

- **Requires & Helpers**: `# frozen_string_literal: true`, `require_relative "../../lib/studio"` (`Studio.compose`, `Studio::Ease::TAU`).
- **`asobi` Vocabulary**: `Asobi.square`, `Asobi.circle`, `Asobi.nothing`, `colored`, `outlined`, `rotate`, `animate(every: 24.0)`.
- **Deterministic Seed**: `SEED = 20_261_211` (motion is purely deterministic trigonometry; reserved for any future seeded phase variation).
- **Ending `show` Call**: `show NestedKineticSway.build_scene, on: NestedKineticSway::PAPER_GROUND, paper: [360, 360], grain: false`.

### Verification & QA Checkpoints

- **Hero Keyframe(s)**: `bin/export 30-nested-kinetic-sway --at 3.5 --force`, `--at 6.0 --force`, and `--at 12.0 --force` (run BEFORE primary export).
- **Primary Export**: `bin/export 30-nested-kinetic-sway --force` (run LAST so `.export-meta.json` and primary artifacts stay current).
- **Visual QA Checks**:
  - Crisp `1:1` framing with balanced `34` px warm off-white gallery margin around the white outer plate.
  - Zero stroke collision or overlap between any adjacent nested squares at peak counter-rotation (`--at 3.5`) and diamond alignment (`--at 6.0`).
  - Exact palette fidelity (`#F6F6F0`, `#FFFFFF`, `#111111`, `#1C1C1C`, `#204ED8`, `#D03B24`) and uniform stroke weights (`3.5` px outer, `3.0` px inner).
  - Smooth sinusoidal reversals and an invisible loop seam at `t = 0.0` / `24.0`.

## Notes & Iterations

- v1: Initial build of `30-nested-kinetic-sway` with 2-cycle polyrhythmic counter-sway on the middle black frame, sharp `90°` corners, orthogonal resting plate at `t = 0.0`, and verified HTML/SVG + hero keyframe exports (`3.5s`, `6.0s`, `12.0s`).
- v2: Animated the second charcoal square (`224 × 224`) with a slow `±6.5°` counter-sway opposing the cobalt frame plus a subtle `+2.5%` breathing expansion at peak tilt (`sin²(2πu)`), keeping uniform `3.0` px stroke weight and generous collision-free clearances.
