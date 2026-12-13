# 23 — Daydream Turtle

- **Slug**: `23-daydream-turtle`
- **Collections**: Characters
- **Created**: 2026-12-09
- **Status**: Active

## Concept
A cute, bright-green cartoon turtle lounges upside down on its rounded mint-emerald shell in a sunlit meadow, rocking lazily back and forth like a hammock under a pastel daydream sky of drifting clouds while sleepy half-lidded eyes gaze upward and crisp dark-green comic motion arcs trace every swing of the shell.

## Visual Direction
- **Palette**: Bright Spring-Green & Pastel Daydream (lineless flat-vector shapes + crisp dark-green motion arcs)
  - Sky backdrop: soft pastel sky blue (`#d8f1ff`) with a subtle sunlit horizon haze band (`#eaf8ff`) and fluffy pure-white clouds (`#ffffff`, soft cool underside `#e3f3fc`)
  - Meadow ground strip: bright fresh meadow green (`#7ce063`) with a lighter sunlit crest (`#9ef07a`), gentle darker grass tufts (`#4ec95b`), and soft olive-green contact shadow (`#3da64e` outer, `#2e8540` inner core)
  - Turtle skin (head, tail, plump flippers): vibrant bright lime green (`#6be046`), sunlit highlight (`#9cf26d`), soft shaded inner limbs (`#4bc236`)
  - Upside-down rounded shell (carapace): glossy bright spring emerald (`#2fd46b`), sunlit mint highlight (`#7bf09b`), shell scute hex/patch accents (`#1fb558`), pale mint-cream shell rim (`#d8f7b0`)
  - Plastron (upturned belly): warm buttercream yellow (`#fff3b0`) with subtle segmented belly plates (`#f3df8a`)
  - Sleepy face: deep forest-ink (`#184a2c`) half-lidded eyes & cozy content smile, white sclera (`#ffffff`) & eye catchlights (`#ffffff`), bright-green sleepy eyelids (`#5fd43d`), soft rosy coral blush (`#ff9eb5`)
  - Cartoon motion arcs: crisp deep forest green (`#1b5e34`) curved stroke arcs hugging both sides of the rocking shell
- **Background**: `#d8f1ff` (custom pastel daydream sky)
- **Canvas / Paper**: `[360, 360]` (`:square`, 1:1 — generous upper sky for drifting clouds, centered rocking turtle grounded on a lower meadow strip around `y = 82..180`)
- **Texture / Effects**: Crisp minimal lineless flat-vector finish (`grain: false`) for the turtle, clouds, and meadow, paired with thin, clean dark-green (`#1b5e34`) curved motion arcs strictly around the rocking shell.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `DaydreamTurtle` module inside `sketches/23-daydream-turtle/sketch.rb` built on `lib/studio` (`Studio.sketch(preset: :square, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`, `Studio::Color`).
  - Uses `Asobi.circle`, `Asobi.ellipse`, `Asobi.rect`, `Asobi.arc`, `Asobi.nothing`, and `Studio::Geometry.world_path` / `cubic_bezier` / `pill` for anchored curved shell domes, flipper pads, sleepy half-lidded eyes, and curved comic motion arcs.
- **Layers / Systems**:
  - **Pastel Daydream Sky & Drifting Clouds**: Soft sky fill with horizon glow band and 3–4 plump layered clouds drifting seamlessly left-to-right across the full `[360, 360]` width via periodic toroidal wrap (duplicating across seam edges so zero pop occurs at `t = 0` / `t = 1`).
  - **Sunlit Meadow Ground & Contact Shadow**: Gently curved bright-green hill/meadow strip across the lower third (`y ≈ 84..180`) with a few minimal flat grass tufts and a grounded elliptical shadow beneath the shell's rolling contact point that shifts subtly left/right (`±10px`) in sync with the turtle's rock angle.
  - **Upside-Down Rocking Turtle**: Pivoted around its rounded bottom shell contact point (`y ≈ 92`, rolling cleanly along the meadow without sinking or floating):
    - Curved upturned emerald carapace with geometric mint-green scute patches, glossy highlight crescent, and pale mint-cream rim.
    - Warm buttercream upturned plastron (belly) with gentle side-profile transverse belly-plate seams.
    - Four stubby bright-lime flippers (front pair raised playfully, rear pair kicking gently; darker far-side flippers peeking behind) and a tiny curled tail that bob with soft phase-lagged lazy wiggles (`±8°–12°`).
    - Pure 2D cartoon side-profile supine head (~65° nose-to-the-sky posture sculpted with `sample_beziers`) with the rounded snout peak pointing straight up at the clouds, one full round white-sclera sleepy eye set cleanly inside the profile gazing upward (plus one lazy blink beat per loop), a single rosy cheek, and an edge-anchored profile smile curving inward from the upturned snout lip.
  - **Shell Motion Arcs**: Twin concentric thin dark-green curved motion arcs (`#1b5e34`) hugging the left and right flanks of the rocking shell — dynamically modulated in opacity and subtle radial offset by the rock angular velocity/swing phase so trailing motion arcs intensify during each swing and soften near the pause apex.
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at `30` fps):
  - **Hammock Rock**: 2 unhurried sinusoidal rock cycles per loop (`3.0s` per full left-right-left swing, `±18°` tilt with realistic rolling horizontal translation `x = radius * sin(angle)` so the curved shell rolls naturally on the grass).
  - **Lazy Flipper Wiggles**: Phase-offset gentle oscillations (`2` and `4` cycles/loop) so the stubby legs feel relaxed and buoyant rather than frantic.
  - **Lazy Eye Blink**: One slow, drowsy half-lid droop/blink via `Studio::Ease.periodic_pulse` around `t = 0.62` (`3.72s`).
  - **Drifting Clouds**: Exact integer-wrap horizontal drift across `460px` wrap span (`1` full cycle over `6.0s`) for a completely invisible loop seam.
- **Interactivity / Audio**: None — pure passive seamless looping sketch (`generative`).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Pastel sky backdrop (`#d8f1ff`) + subtle lower horizon glow band (`#eaf8ff`)
  2. Seamless horizontally-wrapping fluffy white clouds (back-to-front depth tiers)
  3. Bright-green sunlit meadow strip (`y ≈ 84..180`) + minimal flat grass tuft accents
  4. Rolling contact shadow centered under the shell's meadow contact point
  5. Crisp dark-green (`#1b5e34`) twin curved motion arcs hugging the shell's left and right flanks
  6. Articulated upside-down turtle (pivoted cleanly at the shell's rolling contact point):
     - Back flippers & tiny tail
     - Upside-down bright emerald shell, scute patches, glossy highlight, and pale mint rim
     - Buttercream upturned plastron (belly) with soft plate seams
     - Front flippers with lazy phase-lagged wiggle
     - Cloud-watching side-profile supine head (~65° nose-to-the-sky) with single upward-gazing sleepy eye (with lazy blink), single rosy cheek, and edge-anchored profile smile
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: "#d8f1ff", grain: false, seed: 2201)` with pure deterministic math (`Studio::Ease`, `Studio::Geometry`), explicit `world_path` for anchored curves, and `Studio.compose` / `.sum(Asobi.nothing)`.
- **Frame budget**: `6.0s × 30 fps = 180` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 23-daydream-turtle --at 0.75 --force` (peak rock lean + strong motion arcs) and `--at 0 --force` (upright-centered pass with peak swing velocity).
  - Framing & safe zones: confirm generous sky above the clouds, turtle comfortably centered horizontally with shell resting cleanly on the meadow strip without bottom clipping.
  - Contrast & effects: verify bright greens pop crisply against the pastel sky and meadow, lineless shapes remain clearly separated via value contrast, and dark-green motion arcs read unmistakably around the shell without cluttering the face.
  - Loop seam: verify `t = 0` and `t = 1` match identically across rock angle, flipper phase, blink envelope, and wrapped cloud positions.

## Export Targets
- [x] Standalone HTML (`bin/export 23-daydream-turtle`)
- [x] Static SVG keyframe (`bin/export 23-daydream-turtle --at 0.75`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`.
- v1: Built `23-daydream-turtle` with lineless flat-vector pastel daydream sky, seamlessly wrapping cloud lanes, sunlit meadow strip, rolling upside-down bright-green turtle pivoted cleanly on its shell arc center, sleepy cloud-watching half-lidded eyes with lazy blink, rock-synced translucent snooze bubble, and crisp dark-green twin motion arcs.
- v2: Removed the snooze bubble and flipped the head into true supine anatomy (crown continuing the lower shell curve, throat/chin joining the upturned plastron) with white-sclera sleepy eyes perched on top gazing upward at the drifting clouds.
- v3: Smoothed the supine head silhouette by removing the extra snout bump and aligned a small symmetric kawaii smile with dual rosy cheeks onto the 3/4 face axis beneath the two upward-gazing eyes.
- v4: Switched the turtle to a pure 2D cartoon side profile — sculpted a ~65° nose-to-the-sky supine head (`sample_beziers`) with one clean inside-profile upward-gazing sleepy eye, an edge-anchored profile smile curving toward a single rosy cheek, and side-profile transverse plastron plate seams.
