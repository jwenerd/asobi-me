# 67 — Angry Rubber Duck

- **Slug**: `67-angry-rubber-duck`
- **Collections**: Canvas Effects, Characters
- **Created**: 2026-12-15
- **Status**: Active
- **Canvas / Paper**: `[360, 360]` (`:square`)

## Concept

A side-profile yellow rubber duck embroidered in fine, high-resolution cross-stitch on soft sage Aida cloth. For nearly four seconds the duck floats in deadpan, innocent stillness (with a single quiet blink), before abruptly snapping its beak open, furrowing its brow, trembling, and blasting jagged comic noise lines leftward in a brief angry squawk before snapping straight back to calm.

## Visual Direction

- **Surface / Canvas Effect**: Custom ultra-fine needlepoint `Studio::Effects.cross_stitch(fabric: :sage, pitch: 2.6, relief: 0.62, weave: 0.46, aging: 0.14)` — high-density `2.6px` stitches (`~138 × 138` grid on `360 × 360`) on soft sage Aida cloth (`#D6DFCE`) so bright yellow and warm orange floss pop crisply with fine detail.
- **Palette**:
  - Cloth ground: Soft Sage Aida (`#D6DFCE`)
  - Duck body & head: Golden Yellow (`#FFC422`) with subtle warm ochre belly shade (`#F0AE12`)
  - Beak & wing: Warm Tangerine Orange (`#F78223`) and deep orange lower bill (`#DE6416`)
  - Mouth interior: Dark Crimson (`#5E1515`)
  - Eye & angry brow: Charcoal Black (`#1A1A1A`)
  - Comic noise lines: Crimson (`#C93227`) & Fiery Orange (`#E85D1A`)
  - Water ripples: Bath-Tile Blue (`#5B8CAE`) & Soft Sky Blue (`#85AFCB`)

## Motion / Object-to-Art Design

- **Loop Duration**: `5.6s` (`168` frames at `30 fps`, well within the 900-frame Reel cap).
- **Phase 1 — Deadpan Hold (`0.0s – 3.7s`)**: Innocent left-facing rubber duck gently bobbing (`±1.2px`) on stitched water ripples, with one quick deadpan blink (`1.75s – 1.98s`).
- **Phase 2 — Angry Outburst (`3.7s – 4.85s`)**: Driven by `Studio::Ease.window(sec, start_s: 3.7, in_s: 0.10, hold_s: 0.90, out_s: 0.15)`:
  - Beak snaps open (upper and lower bills pivot apart around the hinge, revealing dark crimson mouth interior).
  - Angled dark eyebrow drops over the eye and narrows the upper eye edge into a sharp scowl.
  - Duck leans slightly forward and rattles with a stepped 2-frame comic tremble (`Studio::Ease.stepped_state`).
  - Three radiating stitched comic noise lines (zigzag crimson bolts and orange squawk spikes) plus a small forehead anger burst crackle outward from the open beak.
- **Phase 3 — Snap Back (`4.85s – 5.6s`)**: Noise lines vanish, brow lifts, beak snaps shut, and the duck settles cleanly back into its calm float for a seamless loop seam at `t = 0 / 1`.

## Export Targets

- [x] Standalone HTML (`exports/67-angry-rubber-duck/67-angry-rubber-duck.html`)
- [x] Static SVG poster (`exports/67-angry-rubber-duck/67-angry-rubber-duck.svg`)
- [x] Angry outburst hero keyframe (`--at 4.2`)

## Build Plan & Verification

- **Layer Stack (back to front)**:
  1. Subtle stitched bath-blue water ripple bars below the duck.
  2. Duck body silhouette (sampled cubic Bézier contour with plump chest/belly and crisp upturned tail) + rounded head.
  3. Sweeping orange teardrop wing on the duck's flank.
  4. Articulated beak (dark crimson interior + pivoting upper and lower bills).
  5. Charcoal eye, blink eyelid, and angry angled brow.
  6. Radiating stitched comic noise lines & squawk accents during the outburst.
- **Primitives**: `Studio.sketch`, `Studio::Effects.cross_stitch`, `Studio::Ease.window`, `Studio::Ease.stepped_state`, `Studio::Geometry.cubic_bezier`, `Studio::Geometry.world_path`, `Studio::Geometry.rotate_points`, `Studio.compose`.
- **Verification**: Run `bundle exec bin/export 67-angry-rubber-duck --at 4.2 --force` followed by `bundle exec bin/export 67-angry-rubber-duck --force`.

## Notes & Iterations

- v1: Initial build matching the left-facing yellow rubber duck reference on fine `pitch: 4.8` sage Aida cross-stitch cloth with a 3.7s calm hold (including a subtle blink) and 1.15s angry squawk outburst with open beak, furrowed brow, micro-shake, and stitched comic noise lines.
- v2: Lowered `Studio::Effects::CrossStitch` minimum `pitch` to `1.8` with proportional small-pitch Aida weave, cell sampling, and drop-shadow scaling; upgraded `67-angry-rubber-duck` to `pitch: 2.6` (`~138 × 138` stitches, ~3.4× stitch density) and tightened brow/noise/water stroke widths for sharper detail.
