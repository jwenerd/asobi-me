# 107 — Marching Snowmen

- **Slug**: `107-marching-snowmen`
- **Collections**: `Illustration`, `Characters`, `Holiday`
- **Created**: 2026-12-20
- **Status**: Active

## Concept
A clean-vector animated homage to the Grateful Dead Marching Bears reimagined as five jaunty snowmen lined up on a vintage sage-teal backdrop (`#a0b4b2`). Rebuilt from scratch directly from the reference SVG attached to issue #157 — eliminating auto-trace fill overflows, blotches, and inconsistent stroke weights — all five color-paired snowmen dance in place in a staggered bouncy wave across a seamless 6-second loop while the center hero (Yellow hat / Cyan collar) tips its top hat in a cheerful "hello" once per cycle.

## Visual Direction
- **Palette** (sampled directly from the issue #157 reference SVG):
  - Backdrop: `#a0b4b2` (sage teal)
  - Snow cream: `#ebe7d8`
  - Snow crescent shadow: `#d2cebf`
  - Ink outlines / eyes / smile / coal buttons: `#141412`
  - Carrot nose: `#dd7b31`
  - Twig arms: `#5c3c26`
  - Colorways (left to right):
    1. **Blue** hat (`#2860aa`) · **Yellow** collar/band (`#f6ed51`)
    2. **Green** hat (`#4ca85d`) · **Blue** collar/band (`#2860aa`)
    3. **Yellow** hat (`#f6ed51`) · **Cyan** collar/band (`#50afe6`) — *hat-tip hero*
    4. **Orange** hat (`#dd7b31`) · **Green** collar/band (`#4ca85d`)
    5. **Pink** hat (`#e59cb9`) · **Blue** collar/band (`#2860aa`)
- **Canvas / Paper**: `[480, 270]` (`:widescreen`, 4× = 1920×1080)
- **Texture / Effects**: Crisp flat vector with uniform rounded `#141412` ink strokes and subtle drifting cream snow specks — no heavy texture or canvas filter, staying faithful to the clean vintage sticker look.

## Motion / Object-to-Art Design
- **Core primitives / helpers**:
  - `Studio.sketch(duration: 6, fps: 30, paper: [480, 270], bg: "#a0b4b2")`
  - Layered clean-vector snowman builder using `Studio::Geometry.ellipse_points`, `world_path`, `tapered_capsule`, `rotate_point`, and `Studio::Ease.window` / `:in_out_sine`
  - Uniform `#141412` ink strokes (`stroke_width: 1.8`, round caps/joins) and clean layer ordering (back arm → bottom snowball → shadow crescents → middle torso → coal buttons → head → face → jagged collar → front arm → tilted top hat)
- **Arrangements**: 5 snowmen evenly spaced along the horizon line, centered vertically with generous top headroom for the hat-tip lift.
- **Motion / Loop duration**: 6 seconds seamless loop (180 frames at 30 fps)
  - **Staggered wave dance**: each snowman bounces vertically with subtle squash-and-stretch, rhythmic body/head sway, and counter-swinging forked twig arms, offset in phase left-to-right across the lineup.
  - **Signature "Hello" Beat (center Yellow/Cyan snowman)**: smoothly pivots its right twig arm upward using `Studio::Ease.window`, lifts and tilts the yellow top hat up and slightly right off its head with a friendly nod and quick eye blink, holds the greeting beat, then settles the hat snugly back down onto the head and drops smoothly back into the wave groove.
  - **Ambient snow**: subtle drifting cream snow specks looping seamlessly vertically with gentle horizontal sway.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Sage-teal `#a0b4b2` backdrop + far drifting snow specks
  2. Soft faint elliptical ground shadows beneath each snowman
  3. 5 articulated snowmen (back twig arm → base snowball + crescent highlights → torso snowball + crescent + buttons → head + eyes/blink + carrot nose + dotted smile → jagged collar → front twig arm → tilted top hat with band)
  4. Sparse foreground snow specks
- **Architecture & determinism**: `::Random.new(157)` for snow speck positions, drift phases, and sizes; pure function of normalized loop phase `t` in `[0, 1)`.
- **Frame budget**: `6 * 30 = 180` frames (well within 900-frame limit).
- **Visual QA checkpoints**:
  - `t = 0.0s` (neutral groove baseline)
  - `t = 1.5s` (staggered wave bounce extremes)
  - `t = 3.0s` (hero hat-tip peak — arm meets hat brim cleanly, blink/nod visible)
  - `t = 4.5s` (hat settled back down, wave continues)

## Export Targets
- [x] Standalone HTML (`bin/export 107-marching-snowmen`)
- [x] Static SVG keyframe (`bin/export 107-marching-snowmen --at 0`)
- [x] Hero hat-tip keyframe (`bin/export 107-marching-snowmen --at 3`)

## Notes & Iterations
- Initial scaffold created from GitHub issue #157 locked direction and reference SVG (`604×230`).
- **v1**: Rebuilt all five Grateful Dead Marching Bear-style snowmen from scratch in clean `asobi` primitives matching the exact issue #157 SVG palette (`#a0b4b2`, `#ebe7d8`, `#d2cebf`, `#141412`, `#dd7b31`, `#5c3c26`, plus all 5 hat/collar pairings), eliminating all auto-trace fill overflows, blotches, and uneven strokes. Added 6-second staggered wave dance choreography, analytic two-bone IK hat-tip "hello" beat (with blink/nod) on the center Yellow/Cyan hero, and seamless drifting snow specks. Passed RuboCop and rasterized keyframe QA at `0.0s`, `1.5s`, `3.0s`, `4.5s`.
- **v2**: Raised heads (`head_cy: -82.5`) and lowered collar top edge slightly so dotted coal smiles have clean breathing room above the jagged collars; increased spacing (`86 → 90`) and slightly trimmed twig arm lengths to reduce neighbor overlap at sway extremes; adjusted `GROUND_Y` (`86 → 76`) for balanced 16:9 vertical framing. Re-verified RuboCop, rasterized `1.5s` / `3.0s` frames, and refreshed primary export.
- **v3**: Reordered layering to place `collar` behind `head_ball` and `face` (`torso → collar → head → face → hat`), tucked `head_cy` slightly (`-82.5 → -80.5`), and widened the collar top edge slightly so each snowman's round chin sits naturally on top of the jagged collar ruff with zero clipping. Re-verified RuboCop, rasterized `1.5s` / `3.0s` frames, and refreshed primary export.
