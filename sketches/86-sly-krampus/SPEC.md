# 86 — Sly Krampus

- **Slug**: `86-sly-krampus`
- **Collections**: Character Loops, Printmaking
- **Created**: 2026-12-17
- **Status**: Active
- **Canvas / Paper**: `[270, 480]`

## Concept

A sly, dark, cartoonish Krampus bust portrait styled as a vintage Krampuslauf risograph print in 9:16 Reel framing. Set against an ultra-minimal midnight-ink plate bordered by aged newsprint, Krampus breathes softly in shadow with sweeping spiral horns, glowing half-lidded amber eyes, a lopsided fangy smirk, and a tarnished brass bell—building once per 6-second loop to a mischievous side-eye, curled cartoon tongue flick, and quick bell rattle.

## Visual Direction

- **Composition & Safe Zones**: 9:16 Reel (`[270, 480]`, coordinates `x: -135..135`, `y: -240..240`). A dark ink print plate (`246×456`) leaves a crisp 12 px vintage newsprint margin with a subtle inner hairline frame. All hero silhouette elements (spiral horn tips to collar bell) stay comfortably inside `x: -115..115`, `y: -200..185`.
- **Minimal Background**: Solid soot-ink print plate (`#171822`), a single subtle crimson-plum silhouette halo behind the head (`#6E1F24`), and 7 sparse drifting winter ash/snow specks.
- **Palette (Vintage Krampuslauf Spot Inks)**:
  - Soot-ink plate: `#171822`
  - Fur charcoal / shadow: `#2A2531` / `#1D1922` / `#100E14`
  - Krampuslauf crimson: `#C9382B` (tongue, rim-light, collar trim)
  - Tarnished brass & glowing amber eyes: `#F2B438` / `#D69128` / `#8C5916`
  - Aged bone horns & fangs: `#DFD1B5` / `#F3EAD6` / `#9E8D70`
- **Canvas Effect**: `Studio::Effects.risograph(misregistration: 0.48, grain: 0.14, ink_bleed: 0.28, stock: :newsprint, paper_aging: 0.34, boil: 3, seed: 8601)` for subtle vintage print tooth, slight CMY plate shift, and 10 fps stop-motion ink boil.

## Motion / Object-to-Art Design

- **Loop Duration**: `6.0` seconds (`180` frames at `30 fps`, well within the 900-frame Reel cap).
- **Ambient Motion**: Continuous breathing vertical sway (`2.6 px` sine), gentle head tilt (`±1.6°`), subtle collar/bell weight follow-through, and seamlessly wrapped sparse snow/ash drift.
- **Hero Beat (`t = 0.28..0.70`)**:
  - **Sly side-eye**: Slit pupils sweep right, hold in a knowing side-glance, glance left, and recenter (`Studio::Ease.window`), with heavy brows dipping into a cheeky arch.
  - **Curled tongue flick**: A crimson cartoon tongue (`Studio::Geometry.tapered_ribbon`) unfurls from the corner of the fangy grin, wags playfully, and retracts.
  - **Brass bell rattle + ear twitch**: The hanging brass bell swings with a damped rattle (`±11°`), flashing crisp brass jingle-arc marks while the right ear gives a sharp twitch.
- **Secondary Beat (`t = 0.80..0.88`)**: Quick sly blink before looping cleanly back to `t = 0.0`.

## Build Plan & Verification

1. **Layer Stack (back to front)**:
   - Vintage ink print plate (`#171822`) + subtle inner hairline border
   - Subtle crimson-plum halo + 7 seamlessly wrapping snow/ash specks
   - Hunched furry shoulders & mantle (`sample_closed_beziers`) with crimson rim-light
   - Sweeping spiral ram horns (`Studio::Geometry.tapered_ribbon` + curved ridge bands)
   - Pointed tufted ears (with animated right-ear twitch)
   - Sculpted cartoon head, cheek fur tufts, and pointed goatee
   - Snout ridge, dark nostrils, lopsided fangy smirk, and animated curled crimson tongue
   - Half-lidded glowing amber eyes, animated slit pupils, expressive furrowed brows, and blink eyelids
   - Iron/crimson collar + swinging tarnished brass bell + jingle motion arcs
2. **Hero Keyframe**: `2.9s` (`t ≈ 0.48`, peak sly side-eye, curled tongue flick, and brass bell rattle).
3. **Verification**: `bundle exec bin/export 86-sly-krampus --at 2.9 --force` followed by `bundle exec bin/export 86-sly-krampus --force`.

## Export Targets

- [x] Standalone animated HTML (`exports/86-sly-krampus/86-sly-krampus.html`)
- [x] Static SVG (`exports/86-sly-krampus/86-sly-krampus.svg`)
- [x] Hero keyframe SVG (`exports/86-sly-krampus/86-sly-krampus_at_2.90s.svg`)

## Notes & Iterations

- v1: Initial 9:16 vintage Krampuslauf risograph print loop — minimal dark-ink background with aged newsprint margin, spiral horns, glowing half-lidded amber eyes, sly side-eye, curled crimson tongue flick, and rattling brass bell.
- v2: Lowered risograph `grain` from `0.62` to `0.14` for cleaner, crisper spot-ink coverage while retaining subtle paper tooth and misregistration.
