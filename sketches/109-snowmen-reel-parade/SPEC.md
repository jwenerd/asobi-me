# 109 — Snowmen Reel Parade

- **Slug**: `109-snowmen-reel-parade`
- **Collections**: Illustration, Characters, Holiday
- **Created**: 2026-12-20
- **Status**: Active

## Concept
A vertical `9:16` Instagram Reel conveyor-belt parade featuring the five Grateful Dead Marching Bears-inspired snowmen from `107-marching-snowmen` and `108-marching-snowmen-strut`. Scaled up ~2× to command the narrow portrait frame with generous Reel safe-zone margins, each snowman struts in from the left using `108`'s v3 refined hand-inked style, holds center stage to deliver its own signature hero moment (double wave, double hip-kick shimmy, IK hat-tip "hello", deep forward bow, and high-kick bear apex), and marches seamlessly off the right edge as the next colorway enters over a softly shifting OKLab sage-teal backdrop.

## Visual Direction
- **Palette** (preserved from the issue #157 reference SVG, plus subtle OKLab backdrop tints per solo):
  - Snow cream: `#ebe7d8`
  - Snow crescent shadow: `#d2cebf`
  - Ink outlines / eyes / widened coal smile / buttons: `#141412` (`OUTER_W: 2.05`, `INNER_W: 1.35` in local coordinates, scaling crisply at `~2.0×`)
  - Carrot nose: `#dd7b31`
  - Forked twig arms: `#5c3c26` (`ink_w: 5.6`, `fill_w: 2.7`)
  - Ground contact shadow: darker sage-tinted tone blended softly with the shifting backdrop
  - Colorways & gentle per-solo backdrop tint (all softly anchored near `#a0b4b2`):
    1. **Blue** hat (`#2860aa`) · **Yellow** collar/band (`#f6ed51`) — backdrop `#9bb2b5` (cool sage-blue)
    2. **Green** hat (`#4ca85d`) · **Blue** collar/band (`#2860aa`) — backdrop `#9bb3ab` (sage-mint)
    3. **Yellow** hat (`#f6ed51`) · **Cyan** collar/band (`#50afe6`) — backdrop `#a0b4b2` (home sage-teal)
    4. **Orange** hat (`#dd7b31`) · **Green** collar/band (`#4ca85d`) — backdrop `#a8b2a5` (warm sage-olive)
    5. **Pink** hat (`#e59cb9`) · **Blue** collar/band (`#2860aa`) — backdrop `#a6aeb5` (dusty sage-lavender)
- **Background**: Full-bleed OKLab-interpolated backdrop (`Studio::Color.lerp` / `sample`) cycling seamlessly through the 5 muted sage tones across the 16-second loop — zero hard cuts.
- **Canvas / Paper**: `[270, 480]` (`9:16` Instagram Reel portrait; 4× = `1080×1920`). Ground line anchored around `y = +82` (~67% down from the top edge) so the bottom ~25% stays clear for Reel captions/audio bars and the lifted hat-tip sits comfortably inside the upper-middle safe zone.
- **Texture / Effects**: `108`'s v3 refined hand-inked style — subtle vertex line boil (`amp: 0.28` outer, `0.26` snowballs, `0.24` collar, `0.22` hat) stepped at ~6 fps (`hold_frames: 5`, deterministic across `480` frames), asymmetric whipping collars layered **behind** rounded chins, and outward-popping landing snow puffs.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `Studio.sketch(preset: :reel, paper: [270, 480], on: "#a0b4b2", seed: 110)`
  - `Studio::Color.sample` / `lerp` (`space: :oklab`) for full-bleed seamless backdrop crossfades
  - Periodic 5-stage `STRUT_POSES` table + `boil_points` + analytic two-bone IK helper adapted from `108-marching-snowmen-strut`
  - `Studio::Ease.window` / `lerp_angle` for smooth conveyor deceleration/acceleration and each snowman's signature hero moment envelope
- **Layers / Systems**:
  - **Dynamic full-bleed backdrop**: seamless OKLab sage-hue rect filling `[270, 480]` behind the entire world
  - **Far & foreground snow specks**: sparse drifting cream snow particles spanning `[-145, 145] × [-255, 255]`, mathematically periodic over `16.0s`
  - **Conveyor belt stage**: each snowman occupies a `3.2s` spotlight slot (`5 × 3.2s = 16.0s` total) with slight overlap at entry/exit (`x = -230 → 0 → +230`) so the screen is never empty
  - **5 Signature Hero Moments** (active inside each snowman's center spotlight hold):
    1. **Blue/Yellow**: cheerful **double twig-arm wave** + lively bounce
    2. **Green/Blue**: jazzy **side-to-side hip-kick shimmy** (bottom snowball swings left-right independently under the torso)
    3. **Yellow/Cyan**: classic **IK hat-tip "hello"** with blink & gentle head nod
    4. **Orange/Green**: playful **deep forward bow** (hat lags slightly forward then snaps back upright)
    5. **Pink/Blue**: iconic **Grateful Dead bear high-kick apex** (biggest contrapposto arch + arms flung sky-high)
- **Motion / Loop duration**: `16.0s` seamless loop (`480` frames at 30 fps; `3.2s` per snowman slot).
  - Per-slot choreography (local slot `u` in `[0, 1)`):
    - `0.00–0.27` (~0.86s): strut smoothly in from left edge (`x = -230 → 0`)
    - `0.27–0.73` (~1.47s): slow to near-center groove + execute signature hero moment
    - `0.73–1.00` (~0.86s): pick up stride and strut cleanly off right edge (`x = 0 → +230`)
- **Interactivity / Audio**: None (pure looping vertical animation).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Full-bleed OKLab-interpolated sage backdrop rect
  2. Sparse looping background snow specks
  3. Ground contact shadows + downbeat landing snow puffs
  4. Active conveyor snowman(men) rendered at `~2.0×` scale (back arm → bottom snowball → torso → whipping collar → head & shifting face → delayed-bounce hat → front arm)
  5. Sparse looping foreground snow specks
- **Architecture & determinism**: `::Random.new(110)` for snow particles; `hold_frames: 5` stepped boil (`480 / 5 = 96` ticks, `96 % 4 == 0` for exact seamless loop wrap); zero `rand`/`srand`; leaves `107-marching-snowmen/` and `108-marching-snowmen-strut/` completely untouched.
- **Frame budget**: `16.0 * 30 = 480` frames (well under 900-frame limit).
- **Visual QA checkpoints**:
  - Keyframe inspection at each of the 5 center hero peaks:
    - `--at 1.6` (Blue/Yellow double wave)
    - `--at 4.8` (Green/Blue hip-kick shimmy)
    - `--at 8.0` (Yellow/Cyan IK hat-tip "hello")
    - `--at 11.2` (Orange/Green deep forward bow)
    - `--at 14.4` (Pink/Blue high-kick apex)
  - Transition overlap check (`--at 0.0` / `--at 3.2`): confirm incoming & outgoing snowmen hand off cleanly without awkward collision or dead empty frames
  - Reel safe zones: confirm base snowballs/puffs clear the bottom ~25% caption region and lifted yellow hat stays well below top edge
  - Collar-behind-head seating & line-boil balance across all 5 scaled-up solos

## Export Targets
- [x] Standalone HTML (`bin/export 109-snowmen-reel-parade`)
- [x] Static SVG keyframe (`bin/export 109-snowmen-reel-parade --at 8.0`)
- [ ] Optional MP4/GIF recording (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as a brand new `9:16` Reel conveyor parade sketch (leaving `107-marching-snowmen/` and `108-marching-snowmen-strut/` unaltered), reusing `108`'s v3 refined hand-inked style, subtle ~6 fps line boil, collar-behind-head layering, and landing snow puffs with 5 unique center-stage hero moments and seamless OKLab backdrop shifts.
- **v1**: Implemented `sketch.rb` with `16.0s` (480 frames @ 30 fps) seamless conveyor parade on `[270, 480]`, `1.92×` solo scale, OKLab-interpolated sage backdrops, 5-stage bear strut, subtle ~6 fps boil (`hold_frames: 5`, `amp: 0.28`), and 5 signature hero beats (`:double_wave`, `:hip_kick`, `:hat_tip`, `:bow`, `:high_kick`). Passed RuboCop and rasterized all 5 hero peaks + `3.20s` handoff frame.
- **v2**: Visual QA caught adjacent `1.92×` snowmen overlapping across center during the `3.20s` handoff — tightened `SLOT_HALF_SPAN` (`0.145 → 0.118`) and bumped `OFFSCREEN_X` (`235 → 248`) so the outgoing snowman clears cleanly to the right as the incoming snowman peeks in from the left. Re-verified `3.20s` rasterization and refreshed primary export.
