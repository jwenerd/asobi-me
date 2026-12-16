# 68 — Angry Rubber Duck (Wet-on-Wet)

- **Slug**: `68-angry-rubber-duck-watercolor`
- **Collections**: Canvas Effects, Characters
- **Created**: 2026-12-16
- **Status**: Active
- **Canvas / Paper**: `[360, 360]` (`:square`)

## Concept

A wet-on-wet watercolor variation of `67-angry-rubber-duck` painted on rough cream paper (`:wet_on_wet`). For nearly four seconds the yellow rubber duck floats serenely in a pale cerulean bath-water wash like a gentle storybook illustration (with a single deadpan blink), before abruptly snapping its beak open, furrowing its brow, trembling, and blasting jagged crimson and fiery-orange comic squawk lines that bleed wet pigment across the paper before snapping straight back to calm.

## Visual Direction

- **Surface / Canvas Effect**: `Studio::Effects` preset `:wet_on_wet` (`stock: :rough` `#F1E9D8`, `pooling: 0.72`, `bloom: 0.82`, `granulation: 0.62`, `tooth: 0.65`, `aging: 0.24`, `multiply` glazing) — heavy capillary bloom and drying tide-lines turn the calm float into a soft nursery watercolor and let the sudden angry outburst flare into the rough paper tooth.
- **Palette**:
  - Paper ground: Rough Watercolor Cream (`#F1E9D8`)
  - Duck body & head: Golden Yellow (`#FFC422`) with warm ochre underbelly glaze (`#F0AE12`)
  - Beak & wing: Warm Tangerine Orange (`#F78223`) and deep orange lower bill (`#DE6416`)
  - Mouth interior: Dark Crimson (`#5E1515`)
  - Eye & angry brow: Charcoal Black (`#1A1A1A`)
  - Comic noise lines & wet-bleed flare: Crimson (`#C93227`) & Fiery Orange (`#E85D1A`)
  - Bath-water puddle & ripples: Pale Cerulean Wash (`#8AB8D4`), Bath-Tile Blue (`#5B8CAE`), and Soft Sky Blue (`#85AFCB`)

## Motion / Object-to-Art Design

- **Loop Duration**: `5.6s` (`168` frames at `30 fps`, well within the 900-frame Reel cap).
- **Phase 1 — Deadpan Hold (`0.0s – 3.7s`)**: Innocent left-facing rubber duck gently bobbing (`±1.6px`) on a translucent cerulean watercolor puddle and rippling bath-blue strokes, with one quick deadpan blink (`1.75s – 1.98s`).
- **Phase 2 — Angry Outburst (`3.7s – 4.85s`)**: Driven by `Studio::Ease.window(sec, start_s: 3.7, in_s: 0.10, hold_s: 0.90, out_s: 0.15)`:
  - Beak snaps open (upper and lower bills pivot apart around the hinge, revealing dark crimson mouth interior).
  - Angled charcoal eyebrow drops over the eye and narrows the upper eye edge into a sharp scowl.
  - Duck leans slightly forward and rattles with a stepped 2-frame comic tremble (`Studio::Ease.stepped_state`).
  - Three radiating comic noise bolts and an exclamation fury spark crackle leftward from the open beak over a translucent crimson-orange wet-bleed aura that blooms into the rough paper.
- **Phase 3 — Snap Back (`4.85s – 5.6s`)**: Noise lines and wet-bleed aura vanish, brow lifts, beak snaps shut, and the duck settles cleanly back into its calm float for a seamless loop seam at `t = 0 / 1`.

## Export Targets

- [x] Standalone HTML (`exports/68-angry-rubber-duck-watercolor/68-angry-rubber-duck-watercolor.html`)
- [x] Static SVG poster (`exports/68-angry-rubber-duck-watercolor/68-angry-rubber-duck-watercolor.svg`)
- [x] Angry outburst hero keyframe (`--at 4.2`)

## Build Plan & Verification

- **Layer Stack (back to front)**:
  1. Translucent cerulean watercolor bath-water puddle wash + bath-blue ripple strokes beneath the duck.
  2. Duck body silhouette (sampled cubic Bézier contour with plump chest/belly and crisp upturned tail) + warm ochre belly shade + rounded head.
  3. Sweeping orange teardrop wing on the duck's flank.
  4. Articulated beak (dark crimson interior + pivoting upper and lower bills).
  5. Charcoal eye, blink squash, eyelid scowl mask, and angled angry brow.
  6. Translucent crimson-orange wet-bleed outburst flare + bold radiating comic noise lines & fury spark during the outburst.
- **Primitives**: `Studio.sketch`, `canvas_effect: :wet_on_wet`, `Studio::Ease.window`, `Studio::Ease.stepped_state`, `Studio::Geometry.cubic_bezier`, `Studio::Geometry.world_path`, `Studio::Geometry.rotate_point`, `Studio::Geometry.rotate_points`, `Studio.compose`.
- **Verification**: Run `bundle exec bin/export 68-angry-rubber-duck-watercolor --at 4.2 --force` followed by `bundle exec bin/export 68-angry-rubber-duck-watercolor --force`.

## Notes & Iterations

- v1: Initial wet-on-wet watercolor variation branching from `67-angry-rubber-duck`, pairing `canvas_effect: :wet_on_wet` with a pale cerulean bath-water wash puddle and a soft crimson-orange wet-bleed outburst aura while keeping the exact `5.6s` deadpan-to-squawk timing and silhouette.
