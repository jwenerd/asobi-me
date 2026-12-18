# 91 — Fried Chicken Leg

- **Slug**: `91-fried-chicken-leg`
- **Collections**: Editorial, Culinary
- **Created**: 2026-12-18
- **Status**: Active

## Concept
A crispy fried chicken drumstick suspended diagonally in open cream negative space, rendered in golden-age *New Yorker* and Al Hirschfeld ink-and-wash linework on warm magazine stock. Sculpted in deep and cool light slate washes with craggy India-ink batter ridges, a pleated crisp-white paper frill (*papillote*) cinched in a warm-brass band around the bone, and a jaunty tucked parsley sprig, the drumstick hovers with a gentle buoyant sway while sinuous aroma wisps curl upward from the hot crust and a single brass crunch-ridge glint sparks once per loop.

## Visual Direction
- **Palette**: Monochrome ink-and-wash with a single warm-brass accent (matching the `88-market-leek` & `89-upright-bass` editorial series):
  - India Ink (`#141619`): calligraphic contours, craggy batter ridge strokes & clefts, pleated frill creases, parsley stems & veins, `"FRITURE"` lettering, sweeping Hirschfeld flourish
  - Deep Slate Wash (`#636c75`): primary crispy drumstick crust base wash, deeper batter underside folds, drifting aroma wisps, parsley dark-side leaf base
  - Cool Light Slate Wash (`#9aa3ad`): upper-right batter facet highlights, pleated paper-frill underside shadow, parsley light plane
  - Crisp Highlight (`#f7f5f0`): pleated chef's paper frill (*papillote*), exposed bone shaft & knuckle highlight, crisp specular batter flakes
  - Warm Brass Accent (`#cfa649` / `#e6c87a`): scalloped frill collar band/tie, subtle golden crust-ridge highlights, once-per-loop 4-point star glint
- **Background**: `#f2ede4` (warm cream editorial stock, paired with `Studio::Effects.paper`)
- **Canvas / Paper**: `[270, 480]` (`:reel`, 9:16, 4× = `1080×1920`; floating diagonal poster composition centered well inside Reel safe zones (`y` approx `-95..+120`, `x` approx `-85..+85`) with no floor line and header masthead at `y = -183`)
- **Typography**: Upper header `"FRITURE"` rendered offline via `Studio::Typography` using local `Poiret One` (`assets/fonts/PoiretOne-Regular.ttf`, `:poiretoneregular`) centered at `[0, -183]` with a sweeping Hirschfeld calligraphic ink flourish below.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)`.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `DrumstickArt` helper module: `rotate_around(art, deg, pivot)`, `ribbon_path(spine, **)` (`Studio::Geometry.tapered_ribbon` + `world_path`), and `fill_and_ink(shape, fill:, stroke:, width:)` (layering opaque fills beneath crisp ink outlines since `Asobi#outlined` sets `fill="none"`).
  - `FritureTitle`: static Art Deco `"FRITURE"` `Studio::Typography.text` + sweeping Bezier `tapered_ribbon` Hirschfeld flourish.
  - `AromaWisp`: sinuous tapered steam/aroma ribbon curling upward from the hot crispy meat with smooth fade-in/fade-out (`phase: 0.0` and `phase: 0.5`).
  - `FriedDrumstickFigure`: articulated diagonal drumstick assembly composed of exposed bone shaft, pleated paper frill (*papillote*) + warm-brass collar band, tucked multi-lobed parsley sprig with phase-offset flutter, sculptural craggy fried meat body + layered slate highlight facets + calligraphic batter clefts, and once-per-loop 4-point warm-brass crust glint (`Studio::Geometry.star_spike`).
- **Layers / Systems**:
  - Background: warm cream paper stock (`#f2ede4`) + `Studio::Effects.paper` (no ground/floor line so the subject floats cleanly like `88-market-leek`).
  - Midground: static `"FRITURE"` masthead & flourish at top; two phase-offset rising `AromaWisp` steam curls drifting upward behind/above the hot crust.
  - Foreground / Hero: diagonally angled fried chicken leg (`+26°` clockwise tilt: plump crispy meat upper-right, frilled bone cuff lower-left) hovering with subtle buoyant sway, gently fluttering tucked parsley sprig, and a once-per-loop brass glint on an upper-right crispy ridge.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at 30 fps):
  - Gentle floating poise sway (`±1.5°` around drumstick center-of-mass pivot + subtle `±2.5px` vertical hover bob, 1 cycle per loop).
  - Subtle phase-offset springy flutter (`±3.2°`, 2 cycles per loop, phase-shifted from body sway) on the tucked parsley sprig around its stem insertion point.
  - Two continuous rising Hirschfeld aroma/steam curls (`phase: 0.0` and `phase: 0.5`, smooth fade-in `0.0..0.2`, smooth fade-out `0.72..1.0`, seamless `u = (t + phase) % 1.0`).
  - Once-per-loop warm-brass 4-point star glint sparking on a prominent crispy batter ridge (`Studio::Ease.window(sec, start_s: 3.8, in_s: 0.35, hold_s: 0.25, out_s: 0.45)`).
- **Interactivity / Audio**: None (pure seamless editorial poster loop).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Warm cream editorial stock (`#f2ede4`) with `Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)`.
  2. Static upper masthead (`FritureTitle`: `"FRITURE"` in `Poiret One` at `[0, -183]` + sweeping Hirschfeld flourish).
  3. Rising `AromaWisp` curls (`phase: 0.0` and `phase: 0.5`) emerging from the upper meat curve and drifting smoothly upward beneath the flourish.
  4. Hero `FriedDrumstickFigure` (floated slightly below canvas center with gentle hover bob & sway):
     - Exposed bone shaft & collar base (opaque `CRISP_WHITE` fill + `SLATE_LIGHT` underside plane + `INDIA_INK` contour)
     - Tucked curly parsley sprig emerging at the meat-to-bone neck (independently pivoted for subtle phase-offset flutter, layered `SLATE_DEEP` / `SLATE_LIGHT` lobes with `INDIA_INK` stems & veins)
     - Sculptural fried meat body (organic craggy scalloped silhouette in `SLATE_DEEP`, layered `SLATE_LIGHT` upper-right highlight planes, `CRISP_WHITE` / `BRASS` crispy flake flecks, sweeping Hirschfeld `tapered_ribbon` batter contour ridges & crevices in `INDIA_INK`)
     - Pleated paper frill (*papillote*) cuff around the bone end (opaque `CRISP_WHITE` flared pleated silhouette with jagged crown teeth, subtle `SLATE_LIGHT` underside fold shading, crisp `INDIA_INK` pleat lines, and cinched `BRASS` collar band)
     - Once-per-loop 4-point `BRASS_HI` star glint (`star_spike` + rotated copy) sparking on an upper crispy crust crest
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"` with `SEED = 9101`, `LOOP_SECONDS = 8.0`, `TAU = Studio::Ease::TAU`.
  - Reuse `Studio::Typography.text` (`:poiretoneregular` — `assets/fonts/PoiretOne-Regular.ttf` is already in the repo), `Studio::Geometry` (`world_path`, `tapered_ribbon`, `cubic_bezier`, `sample_beziers`, `star_spike`), `Studio::Ease.window` / `remap` / `apply`, and `Studio.compose` / `.sum(Asobi.nothing)`.
  - Use `DrumstickArt.fill_and_ink` consistently so every overlapping body part (meat, bone, frill pleats, brass collar, parsley leaves) has an opaque fill under its India-ink outline with zero transparent-overlap bleed.
  - Keep all random micro-flake/speck placements deterministic via `::Random.new(SEED)`.
- **Frame budget**: `8.0s * 30 fps = 240 frames` (well under the 900-frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 91-fried-chicken-leg --at 4.2 --force` (peak brass glint + mid-sway + active aroma curls) and `--at 0` (loop seam rest pose).
  - Framing & safe zones: Verify `"FRITURE"` header + flourish sit cleanly at top without colliding with rising aroma wisps; verify diagonal drumstick, paper frill, and parsley stay comfortably centered with generous cream margins and no floor line.
  - Contrast & effects: Verify craggy batter silhouette reads unmistakably as a crispy fried chicken leg (not an abstract blob), paper frill reads crisp white against cream stock via clear India-ink pleating, and warm-brass accents pop cleanly without overpowering the monochrome editorial ink-and-wash tone.
  - Loop seam: Verify `t = 0` and `t = 1` match identically across sway, hover bob, parsley flutter, both `AromaWisp` phases, and glint window.

## Export Targets
- [x] Standalone HTML (`bin/export 91-fried-chicken-leg`)
- [x] Static SVG keyframe (`bin/export 91-fried-chicken-leg --at 4.2`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`.
- v1: Built `91-fried-chicken-leg` in golden-age *New Yorker* & Al Hirschfeld ink-and-wash style on warm cream paper stock with `Poiret One` `"FRITURE"` header, floating diagonal craggy fried drumstick, exposed bone shaft, pleated crisp-white paper frill (*papillote*) with warm-brass collar band, phase-offset fluttering parsley sprig, two rising Hirschfeld aroma wisps, and once-per-loop warm-brass crust glint.
