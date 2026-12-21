# 108 — Marching Snowmen Strut

- **Slug**: `108-marching-snowmen-strut`
- **Collections**: Illustration, Characters, Holiday
- **Created**: 2026-12-20
- **Status**: Active

## Concept
A bold, hand-inked reimagining of `107-marching-snowmen` that captures the unmistakable swagger of the classic Grateful Dead Marching Bears strip. Five color-paired snowmen strut in place through a true 5-stage bear pose cycle — complete with contrapposto snowball hip-kicks, landing snow puffs, asymmetric whipping collars behind rounded chins, delayed-bounce top hats, and a subtle 10 fps felt-tip line boil — while the center Yellow/Cyan hero pops out of a tucked passing pose to tip its hat in a cheerful "hello" once per 6-second loop.

## Visual Direction
- **Palette** (preserved from the issue #157 reference SVG):
  - Backdrop: `#a0b4b2` (flat sage teal — clean vintage sticker contrast)
  - Snow cream: `#ebe7d8`
  - Snow crescent shadow: `#d2cebf`
  - Ink outline / eyes / coal smile / buttons: `#141412` (bold felt-tip weight)
  - Carrot nose: `#dd7b31`
  - Forked twig arms: `#5c3c26`
  - Ground contact shadow: `#8fa3a1`
  - Colorways (left to right):
    1. **Blue** hat (`#2860aa`) · **Yellow** collar/band (`#f6ed51`)
    2. **Green** hat (`#4ca85d`) · **Blue** collar/band (`#2860aa`)
    3. **Yellow** hat (`#f6ed51`) · **Cyan** collar/band (`#50afe6`) — *hat-tip hero*
    4. **Orange** hat (`#dd7b31`) · **Green** collar/band (`#4ca85d`)
    5. **Pink** hat (`#e59cb9`) · **Blue** collar/band (`#2860aa`)
- **Background**: `#a0b4b2` (flat sage teal, matching `107-marching-snowmen` for easy side-by-side comparison)
- **Canvas / Paper**: `[480, 270]` (16:9 widescreen; comfortable top headroom for the lifted hat and apex kicks)
- **Texture / Effects**: Bold felt-tip vector outlines (`~2.4–2.8` outer silhouettes vs. thinner inner face/crescent marks) with subtle quantized **10 fps hand-inked line boil** (`Studio::Ease.frame_index` / `stepped_state` cycling deterministic vertex jitter tables); no heavy canvas grain or filter overlay.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `Studio.sketch(preset: :widescreen, paper: [480, 270], on: "#a0b4b2", seed: 109)`
  - `Studio::Geometry.ellipse_points`, `world_path`, `rotate_point`, `polar_point` with deterministic per-boil-state vertex jitter
  - `Studio::Ease.stepped_state` / `frame_index` for seamless 10 fps line boil (180 frames ÷ 3 = 60 boil steps, wrapping cleanly at `t = 0`)
  - `Studio::Ease.window` and `lerp_angle` for smooth hero hat-tip transition, blink, and nod
  - Analytic two-bone IK arm helper for tracking the lifted hat brim
- **Layers / Systems**:
  - **Far ground**: flat `#a0b4b2` + sparse looping background snow specks
  - **Ground shadows & landing puffs**: elliptical contact shadows shrinking on hop peaks + two tiny outward-popping cream snow puffs on each snowman's downbeat contact
  - **5-Stage Strut Cycle** (periodic keyframe table interpolated smoothly across each snowman's offset phase):
    1. *Forward stride* — eager forward lean, bottom snowball kicked forward, big back-swinging arm
    2. *Wide-open recovery* — tall open chest, balanced wide arm swing
    3. *Tucked passing pose* — narrow silhouette, tall bounce reset, arms close near hips
    4. *Sweeping follow-through* — playful lean back, arms sweeping forward/across torso
    5. *High-energy kick apex* — bold contrapposto lean, bottom ball swung high, arms flung wide & up
  - **Contrapposto Snowman Stack** (back to front per figure):
    - Back forked twig arm → Bottom snowball (independent kick offset/tilt/squash + crescent highlights) → Middle torso snowball (counter-tilt + crescent + 2 neat coal buttons) → Asymmetric whipping jagged collar (skewed opposite head turn, **drawn behind the head**) → Head snowball (fake-3D shifting face: eyes with blink, carrot nose, slightly wider coal-dot smile) → Top hat (delayed vertical/tilt follow-through on all 5; IK hat-tip lift on Yellow/Cyan hero) → Front forked twig arm
  - **Foreground**: sparse drifting cream snow specks
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at 30 fps); smooth strut kinematics + `10 fps` stepped line boil; hero hat-tip greeting active roughly `1.4s–4.1s` (peaking at `t = 3.0s`).
- **Interactivity / Audio**: None (pure looping animation).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. `#a0b4b2` backdrop + looping far snow specks
  2. Contact ground shadows + downbeat landing snow puffs
  3. 5 independent contrapposto snowmen with line-boiled bold felt-tip ink, collar-behind-head layering, delayed hat bounce, and center IK hat-tip hero beat
  4. Looping foreground snow specks
- **Architecture & determinism**: `::Random.new(109)` for snow specks and pre-computed line-boil vertex jitter tables (deterministic modulo indexing across 180 frames); zero `rand`/`srand`; `.reduce(:+)` / `Studio.compose`. Leaves `sketches/107-marching-snowmen/` completely untouched.
- **Frame budget**: `6.0 * 30 = 180` frames (well within 900-frame limit).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 108-marching-snowmen-strut --at 0 --force`, `--at 1.5`, `--at 3.0` (hero hat-tip peak), `--at 4.5`
  - Framing & safe zones: confirm all 5 strut extremes and lifted yellow hat stay comfortably inside `[480, 270]` with zero edge clipping
  - Collar-behind-head seating: verify rounded chins sit cleanly on top of whipping collars across all lean angles
  - Line-boil & bold ink balance: confirm 10 fps jitter adds lively hand-inked character without breaking silhouette clarity or facial readability
  - Loop seam: verify strut phase, snow drift, landing puffs, and boil table index wrap seamlessly at `t = 0`

## Export Targets
- [x] Standalone HTML (`bin/export 108-marching-snowmen-strut`)
- [x] Static SVG keyframe (`bin/export 108-marching-snowmen-strut --at 0`)
- [x] Hero hat-tip keyframe (`bin/export 108-marching-snowmen-strut --at 3`)

## Notes & Iterations
- Spec created via `sketch-grill` as a brand new sibling sketch (leaving `sketches/107-marching-snowmen/` unaltered), combining the classic 5-stage Grateful Dead bear strut cycle, contrapposto boot-less snowball hip-kick + landing puffs, and bolder felt-tip hand-inked outlines with 10 fps line boil and asymmetric whipping collars.
- **v1**: Implemented `sketch.rb` with periodic 5-stage `STRUT_POSES` interpolation (Blue stride → Green recovery → Yellow tucked passing → Orange follow-through → Pink high-kick apex), independent contrapposto snowball/torso/head transforms, delayed hat bounce, IK hat-tip hero beat, landing snow puffs, and deterministic 10 fps line boil (`Studio::Ease.stepped_state`). Passed RuboCop and exported/rasterized 4 keyframes (`0.0s`, `1.5s`, `3.0s`, `4.5s`).
- **v2**: Visual QA caught outer collars rotating around canvas `[0, 0]` instead of each snowman's neck center — converted `render_whipping_collar` to local `[0, 0]` coords before `.rotate(...).move(...)` and boosted downbeat landing snow puffs (`r: 3.1 + u*2.6`, `opacity: env * 0.92`). Re-verified all 4 rasterized frames (`0.0s`, `1.5s`, `3.0s`, `4.5s`) and refreshed primary export.
- **v3**: Reduced line-boil amplitude by ~55–60% (`amp: 0.68 → 0.28`, ellipses `0.62 → 0.26`, collar `0.55 → 0.24`, hat `0.48–0.5 → 0.22`) and slowed boil cadence (`hold_frames: 3 → 5`, ~6 fps) for a gentler hand-inked feel; dialed back stroke weights (`OUTER_W: 2.65 → 2.05`, `INNER_W: 1.6 → 1.35`, twig ink `6.2 → 5.6`). Re-verified RuboCop, rasterized `0.0s` / `3.0s`, and refreshed primary export.
