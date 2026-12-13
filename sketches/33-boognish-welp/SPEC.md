# 33 — Boognish Welp

- **Slug**: `33-boognish-welp`
- **Collections**: Characters
- **Created**: 2026-12-12
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept

A deadpan, ultra-minimalist portrait of Boognish floating on warm cream paper, holding long stretches of motionless silence broken by two completely independent micro-gestures: an unhurried side-eye with a slow blink, and a subtle tilted "welp" head shrug. Stripped of props, texture, and visual noise, the entire piece leans on dry comic timing and tiny, deliberate shifts of the pupils, eyelids, and silhouette.

## Visual Direction

- **Aspect Ratio & Framing**: `1:1` square on `[360, 360]`. Boognish is scaled from the `600×540` source SVG (`boognish.svg`) by `0.45` to approximately `270×243`, centered at `[0, -4]` so the 7-spike crown and chin maintain ~45–60px of breathing room on every edge.
- **Dimensionality & Line Style**: Flat 2D lineless silhouette with crisp vector cutouts matching the hand-drawn ink irregularity of the source SVG. Zero gradients, drop shadows, or extra strokes.
- **Background / Ground**: `"#F4EFE6"` (warm cream).
- **Palette**:
  - Ground & interior cutouts: `"#F4EFE6"` (warm cream)
  - Primary ink silhouette, eye rings, eyelid bars, and pupils: `"#1E1612"` (deep espresso-black ink)
- **Effects & Texture**: None (`grain: false`, no `glowing`, `blurred`, `blended`, or `shadowed`).
- **Typography**: None.

## Motion / Object-to-Art Design

- **Focal Point & Hero Moment**: The centered Boognish face drives two independent, non-overlapping beats separated by deadpan stillness:
  1. **Ultra-Restrained Side-Eye (`2.0s–5.4s`)**: The head, crown, and barred mouth stay completely frozen. At `2.0s–2.25s`, both pupils snap smoothly to the right proportionally to each eye's sclera clearance (`+2.4px` left, `+3.6px` right; `+0.4px` y) and hold. At `3.1s–3.8s`, both eyes execute one slow, unhurried blink (`0.22s` close, `0.18s` held shut, `0.30s` open) while still looking right. After a brief deadpan hold (`3.8s–4.9s`), pupils glide back to center (`4.9s–5.4s`).
  2. **The Tilted "Welp" Shrug (`7.4s–10.4s`)**: Independent of the side-eye. A crisp quick blink (`7.4s–7.65s`) cues the gesture; from `7.65s–8.25s`, the entire Boognish lifts slightly (`up: 7px`) and cocks `7°` clockwise around `[0, 12]` with a dry `out_cubic` settle while the pupils drift slightly up-and-left (`-1.4px` / `-2.5px` x, `-1.2px` / `-2.0px` y). The pose holds deadpan (`8.25s–9.55s`), then settles cleanly back to `[0, 0]`, `0°`, and centered gaze (`9.55s–10.4s`) with an eased landing.
- **Loop Duration & Frame Budget**: `12s` at `30` fps (`360` frames; well within the `900`-frame limit).
- **Loop Seam Strategy**: Both beats begin and end at the exact neutral rest state (`offset = [0, 0]`, `angle = 0°`, `blink = 0.0`, `pupil_offset = [0, 0]`), bracketed by full-rest holds from `0.0s–2.0s` and `10.4s–12.0s`, guaranteeing a zero-snap seam at `t = 0.0` / `1.0`.
- **Timing & Easing**:
  - `0.0s–2.0s`: Neutral deadpan hold.
  - `2.0s–2.25s`: Pupils dart right (`Studio::Ease.out_cubic`).
  - `2.25s–3.1s`: Side-eye hold.
  - `3.1s–3.8s`: Slow blink (upper-lid-led deadpan close/open via sine ease with `0.18s` shut hold).
  - `3.8s–4.9s`: Post-blink side-eye hold.
  - `4.9s–5.4s`: Pupils return to center (`Studio::Ease.in_out_cubic`).
  - `5.4s–7.4s`: Neutral deadpan hold separating the two independent beats.
  - `7.4s–7.65s`: Quick preparatory blink (sine ease).
  - `7.65s–8.25s`: Head lift (`-7px` y) + `7°` clockwise tilt + subtle up-left glance (`Studio::Ease.out_cubic`).
  - `8.25s–9.55s`: "Welp" shrug hold.
  - `9.55s–10.4s`: Return to rest (`Studio::Ease.in_out_cubic`).
  - `10.4s–12.0s`: Final neutral deadpan hold into loop wrap.

## Interactivity & Audio

- **Interactivity**: None.
- **Audio & Sound**: None.

## Export Targets

- [x] Standalone HTML (`exports/33-boognish-welp/33-boognish-welp.html`)
- [x] Static SVG at rest (`exports/33-boognish-welp/33-boognish-welp.svg`)
- [x] Hero keyframe SVG — side-eye & blink (`bin/export 33-boognish-welp --at 3.4`)
- [x] Hero keyframe SVG — tilted "welp" shrug (`bin/export 33-boognish-welp --at 8.9`)
- [ ] Optional MP4 / GIF loop (`bin/render-loop 33-boognish-welp`)

## Build Plan & Verification

### Layer Stack (Back to Front)

1. **Background**: Solid `"#F4EFE6"` canvas via `Studio.sketch(preset: :square, on: "#F4EFE6", grain: false, ...)`.
2. **Base Silhouette Group**: Boognish outer silhouette (`#1E1612`) plus cream (`#F4EFE6`) interior cutouts for the 7-spike crown cavity, upper face cavity, chin crescent, and 10 barred teeth slots (sampled directly from `boognish.svg` quadratic/cubic Béziers into `Studio::Geometry.world_path`).
3. **Eye Assemblies (Left & Right)**:
   - Outer eye rings (`#1E1612`) with cream (`#F4EFE6`) sclera interiors.
   - Independent pupils (`circle`, `#1E1612`) scaled proportionally to each eye's sclera clearance and clipped inside each sclera via `.clipped_by(sclera)`.
   - Eyelid blink shutters: upper-lid-led `#F4EFE6` cream curtains with a crisp `#1E1612` horizontal eyelid bar meeting a minimal lower-lid tuck at 58% sclera height, clipped inside each sclera so the pupil is cleanly concealed at full blink and zero artifacts remain at rest.
4. **Root Transform**: Wrap layers 2–3 in a single composed group animated via `animate(every: 12)` so the "welp" shrug translates and rotates around `[0, 12]` cohesively while leaving the side-eye beat completely independent.

### Ruby Structure & Primitives

- **Requires & Helpers**: `# frozen_string_literal: true`, `require_relative "../../lib/studio"`, `Studio::Ease`, `Studio::Geometry`, `Studio.compose`.
- **Deterministic Seed**: `SEED = 1990` (purely analytic motion; no randomness).

### Verification & QA Checkpoints

- **Hero Keyframe(s)**:
  - `bundle exec bin/export 33-boognish-welp --at 3.4 --force` (side-eye + slow blink closed)
  - `bundle exec bin/export 33-boognish-welp --at 8.9 --force` (tilted "welp" shrug peak)
- **Primary Export**: `bundle exec bin/export 33-boognish-welp --force` (run LAST).

## Notes & Iterations

- v1: Built minimalist ink-on-cream Boognish portrait (`360x360`, 12s / 360 frames) from exact Bézier-sampled `boognish.svg` subpaths with proportional sclera-clipped side-eye pupils, upper-lid-led deadpan blink shutters, and an independent `out_cubic` 7° tilted "welp" shrug around `[0, 12]`.
