# 92 — Boognish Editorial

- **Slug**: `92-boognish-editorial`
- **Collections**: Editorial, Characters
- **Created**: 2026-12-18
- **Status**: Active
- **Canvas / Paper**: `[270, 480]`

## Concept
A deadpan, unaccessorized portrait of Boognish reinterpreted in golden-age *New Yorker* and Al Hirschfeld ink-and-wash editorial caricature on warm cream magazine stock. Framed beneath an Art Deco `Poiret One` `"BOOGNISH"` masthead and sweeping calligraphic ink flourish, the iconic seven-spike silhouette is rendered in two-tone slate washes, crisp cream-white highlights, and bold India-ink linework—holding long stretches of motionless silence broken only by an unhurried side-eye with a slow blink, followed by a tilted "welp" head shrug punctuated by a single warm-brass glint spark.

## Visual Direction
- **Palette**: Monochrome ink-and-wash with a single restrained warm-brass accent (matching `87-eustace-prickly`, `88-market-leek`, and `89-upright-bass`):
  - India Ink (`#141619`): calligraphic outer contours, interior cutout outlines, eye rings, eyelid bars, pupils, crown/jaw contour ticks, `"BOOGNISH"` masthead, sweeping flourish, subtle ground dash
  - Deep Slate Wash (`#636c75`): primary Boognish silhouette fill and mouth frame wash
  - Cool Light Slate Wash (`#9aa3ad`): directional right-side editorial highlight wash plane (clipped to outer silhouette), subtle upper-rim sclera/cutout wash shading, soft chin shadow breath
  - Crisp Highlight (`#f7f5f0`): crown cavity, upper face cavity, chin crescent, 10 barred teeth slots, eye sclera, eyelid curtains, pinpoint eye catchlights, glint core
  - Warm Brass Accent (`#cfa649`): small decorative diamond finial on the masthead flourish and glint outer halo
  - Warm Brass Highlight (`#e6c87a`): once-per-loop shrug-peak glint spark streak/star
- **Background**: `#f2ede4` (warm cream editorial stock, paired with `Studio::Effects.paper`)
- **Canvas / Paper**: `[270, 480]` (`:reel` 9:16 portrait; 4× = `1080×1920`). `"BOOGNISH"` masthead sits centered at `[0, -183]` with its calligraphic flourish spanning `y ≈ -167..-143`. Boognish is scaled from the exact `600×540` vector subpaths of `33-boognish-welp` by `0.36` (`~216×194` px) and centered at `[0, 12]`, keeping ~27px horizontal breathing room inside `x ∈ [-135, 135]` and keeping crown spikes (`y ≈ -85`) and chin (`y ≈ 109`) cleanly inside Reel safe zones (`y < 134`).
- **Typography**: Upper header `"BOOGNISH"` rendered offline via `Studio::Typography.text` using `Poiret One` (`assets/fonts/PoiretOne-Regular.ttf`, `:poiretoneregular`, already bundled in `assets/fonts/`), `size: 28.0`, `tracking: 3.4`, centered at `[0, -183]`, paired with a sweeping Hirschfeld `tapered_ribbon` ink flourish below and a tiny warm-brass diamond finial.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)`; `clipped_by` used on the directional slate-light silhouette wash plane, each eye's sclera assembly (pupil, subtle upper wash, and blink shutters), and the shrug-peak brass glint sweep. No props, monocle, collar, or drifting smoke curls.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `BoognishEditorial` namespace (distinct from `BoognishWelp`) containing the exact `600×540` Bézier-sampled subpaths from `33-boognish-welp` (`OUTER_SILHOUETTE_CMDS`, `CROWN_CUTOUT_CMDS`, `UPPER_FACE_CUTOUT_CMDS`, `CHIN_CUTOUT_CMDS`, `TEETH_SLOTS`, `LEFT_EYE_*`, `RIGHT_EYE_*`) sampled via `Studio::Geometry.quad_bezier`, `Studio::Geometry.cubic_bezier`, and `Studio::Geometry.world_path`.
  - `EditorialMasthead` (`def to_art`): `Poiret One` `"BOOGNISH"` header + `Studio::Geometry.sample_beziers` / `tapered_ribbon` sweeping ink flourish + warm-brass `Studio::Geometry.diamond` finial.
  - `EditorialBoognish` (`def to_art`): layered ink-and-wash silhouette (`SLATE_DEEP` base, `SLATE_LIGHT` directional right-side wash clipped to outer silhouette, `INDIA_INK` bold outer contour + restrained Hirschfeld ink-ticks along crown/jaw), `CRISP_WHITE` ink-outlined interior cutouts and 10 barred teeth slots with delicate `SLATE_LIGHT` rim shading, sclera-clipped eye assemblies with upper-lid-led deadpan blink shutters, and a `BrassGlint` 4-point star spark on the larger right eye's upper-right rim.
- **Layers / Systems**:
  - Static editorial page chrome: warm cream paper substrate (`Studio::Effects.paper`), `"BOOGNISH"` masthead & flourish, and an understated calligraphic ink ground dash + subtle floating shadow breath (`y ≈ 130`) that softens slightly as the head lifts.
  - Animated hero figure: ink-and-wash Boognish portrait + sclera-clipped eye rigs + shrug-peak warm-brass glint transforming cohesively around the shrug pivot `[0, 26]`.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps; well within the `900`-frame Reel cap), preserving the exact two-beat deadpan choreography of `33-boognish-welp` plus the once-per-loop brass glint:
  - `0.0s–2.0s`: Neutral deadpan stillness.
  - `2.0s–5.4s` (**Beat 1 — Ultra-Restrained Side-Eye & Slow Blink**): Pupils dart smoothly right (`2.0s–2.25s`, `out_cubic`; scaled proportionally to `0.36`: `+1.9px` left, `+2.9px` right, `+0.32px` y), hold (`2.25s–3.1s`), execute one unhurried upper-lid-led blink (`3.1s–3.8s`: `0.22s` close, `0.18s` shut hold, `0.30s` open via `in_out_sine`), hold post-blink (`3.8s–4.9s`), and glide back to center (`4.9s–5.4s`, `in_out_cubic`).
  - `5.4s–7.4s`: Neutral deadpan stillness separating the two independent beats.
  - `7.4s–10.4s` (**Beat 2 — Tilted "Welp" Shrug & Warm-Brass Glint**): Quick preparatory blink (`7.4s–7.65s`: `0.11s` close, `0.03s` shut, `0.11s` open via `in_out_sine`); head lifts (`up: 6.0px`) and cocks `7°` clockwise around `[0, 26]` (`7.65s–8.25s`, `out_cubic`) while pupils drift subtly up-left (`-1.1px` / `-2.0px` x, `-1.0px` / `-1.6px` y); holds deadpan (`8.25s–9.55s`) while a single warm-brass glint sparks crisply at the larger right eye's upper-right edge (`Studio::Ease.window(sec, start_s: 8.55, in_s: 0.28, hold_s: 0.22, out_s: 0.42)`, peaking at `8.9s`); then eases cleanly back to rest (`9.55s–10.4s`, `in_out_cubic`).
  - `10.4s–12.0s`: Final neutral deadpan stillness into loop wrap (`offset = [0, 0]`, `angle = 0°`, `blink = 0.0`, `glint = 0.0`).
- **Interactivity / Audio**: None (silent, pure editorial looping portrait).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Warm cream editorial paper substrate (`#f2ede4` + `Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)`).
  2. Static `EditorialMasthead`: `Poiret One` `"BOOGNISH"` lettering (`y = -183`), sweeping Hirschfeld `tapered_ribbon` flourish, and small warm-brass diamond finial.
  3. Subtle calligraphic ground dash & faint slate-wash floating shadow breath beneath Boognish (`y ≈ 130`), gently softening during the shrug lift.
  4. `EditorialBoognish` base silhouette: `SLATE_DEEP` outer fill, `SLATE_LIGHT` right-side editorial wash plane (clipped to outer silhouette), bold `INDIA_INK` contour stroke, and sparse Hirschfeld ink-ticks along the crown spikes and jaw.
  5. Interior cutouts & teeth: `CRISP_WHITE` fills with `INDIA_INK` outlines and subtle `SLATE_LIGHT` rim shading for the crown cavity, upper face cavity, chin crescent, and 10 barred teeth slots.
  6. Sclera-clipped left & right eye assemblies (`INDIA_INK` outer rings, `CRISP_WHITE` sclera with faint upper `SLATE_LIGHT` wash, `INDIA_INK` pupils with crisp pinpoint catchlights, and upper-lid-led `CRISP_WHITE` + `INDIA_INK` blink shutters) plus the shrug-peak `BrassGlint` 4-point star spark on the larger right eye's upper-right rim—all composed and pivoted cleanly around `[0, 26]` during the shrug beat.
- **Architecture & determinism**: `# frozen_string_literal: true`, `require_relative "../../lib/studio"`, `SEED = 9201` (purely analytic motion), `Studio.compose`, `Studio::Ease.window`, `Studio::Geometry` (`world_path`, `quad_bezier`, `cubic_bezier`, `sample_beziers`, `tapered_ribbon`, `diamond`), and `Studio::Typography.text`.
- **Frame budget**: `12.0 * 30 = 360` frames (`<= 900` Reel cap).
- **Visual QA checkpoints**:
  - Keyframe inspection:
    - `bundle exec bin/export 92-boognish-editorial --at 3.4 --force` (side-eye + slow blink closed)
    - `bundle exec bin/export 92-boognish-editorial --at 8.9 --force` (tilted "welp" shrug peak + warm-brass glint spark)
    - `bundle exec bin/export 92-boognish-editorial --force` (run LAST for primary `t = 0` rest `.svg` + `.html`)
  - Framing & safe zones: confirm `"BOOGNISH"` masthead fits comfortably inside `270px` width with balanced side margins, Boognish spikes clear the flourish cleanly, and chin + ground dash stay inside 9:16 Reel safe zones.
  - Contrast & effects: verify two-tone slate wash reads distinctly against `#f2ede4` paper stock without muddying the iconic Boognish cutouts or teeth bars, and verify the brass glint reads as a crisp jewel accent rather than loud glare.
  - Loop seam: verify `t = 0.0` and `t → 1.0` both sit in exact neutral deadpan stillness (`0.0s–2.0s` and `10.4s–12.0s`).

## Export Targets
- [x] Standalone HTML (`bin/export 92-boognish-editorial`)
- [x] Static SVG keyframe at rest (`bin/export 92-boognish-editorial`)
- [x] Hero keyframe SVG — side-eye & blink (`bin/export 92-boognish-editorial --at 3.4`)
- [x] Hero keyframe SVG — tilted "welp" shrug + brass glint (`bin/export 92-boognish-editorial --at 8.9`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`, blending `33-boognish-welp`'s deadpan silhouette & choreography with `87-eustace-prickly`'s golden-age *New Yorker* / Hirschfeld ink-and-wash editorial language.
- v1: Built `92-boognish-editorial` in golden-age *New Yorker* / Hirschfeld ink-and-wash style on `[270, 480]` cream paper stock with `Poiret One` `"BOOGNISH"` masthead, sweeping ink flourish with brass diamond finial, two-tone slate-washed Boognish silhouette, sclera-clipped side-eye/blink rigs, and 12s deadpan shrug loop with warm-brass glint spark.
- v2: Added New Yorker editorial sketch flourishes: loose unclipped slate-wash ink bleed puddles behind the silhouette (`build_wash_bleed`), dip-pen parallel/cross-hatching along the lower-left jaw, crown valleys, and teeth recesses plus 7 sketchy spike overshoot lines and a loose jaw hairline (`build_dip_pen_hatching`, `build_sketch_overshoots`), and curved Hirschfeld motion ticks popping in during the `7°` "welp" shrug beat (`render_shrug_marks`).
