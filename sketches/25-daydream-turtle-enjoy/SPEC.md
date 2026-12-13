# 25 — Daydream Turtle: Enjoy Yourself

- **Slug**: `25-daydream-turtle-enjoy`
- **Collections**: Characters
- **Created**: 2026-12-10
- **Status**: Active

## Concept
A playful poster-style variation of `23-daydream-turtle` where the upside-down bright-green cartoon turtle lounges and rocks lazily on its rounded emerald shell in a sunlit meadow beneath a big, bubbly two-line headline — "don't get stuck, / enjoy yourself" — set in `DynaPuff` Bold across the top of the pastel daydream sky with a gentle per-letter buoyant wave.

## Visual Direction
- **Palette**: Bright Spring-Green & Pastel Daydream (carried over from `23-daydream-turtle`) + Crisp Sticker-Halo Typography
  - Sky backdrop: soft pastel sky blue (`#d8f1ff`) with a subtle sunlit horizon haze band (`#eaf8ff`) and fluffy pure-white clouds (`#ffffff`, soft cool underside `#e3f3fc`)
  - Headline typography (`DynaPuff-Bold` via `Studio::Typography`): deep forest-ink (`#184a2c`) fill with a crisp pure-white (`#ffffff`) sticker halo outline for clean legibility over drifting clouds
  - Meadow ground strip: bright fresh meadow green (`#7ce063`) with a lighter sunlit crest (`#9ef07a`), gentle darker grass tufts (`#4ec95b`), and soft olive-green contact shadow (`#3da64e` outer, `#2e8540` inner core)
  - Turtle skin (head, tail, plump flippers): vibrant bright lime green (`#6be046`), sunlit highlight (`#9cf26d`), soft shaded inner limbs (`#4bc236`)
  - Upside-down rounded shell (carapace): glossy bright spring emerald (`#2fd46b`), sunlit mint highlight (`#7bf09b`), shell scute accents (`#1fb558`), pale mint-cream shell rim (`#d8f7b0`)
  - Plastron (upturned belly): warm buttercream yellow (`#fff3b0`) with subtle segmented belly plates (`#e8cf74`)
  - Sleepy face & motion arcs: deep forest-ink (`#184a2c`) half-lidded eye & profile smile, rosy coral blush (`#ff9eb5`), and crisp deep forest-green (`#1b5e34`) curved motion arcs hugging the rocking shell
- **Typography**: `assets/fonts/DynaPuff-Bold.ttf` (fetched via `bin/fetch-font "DynaPuff" --weight 700`), shaped offline into deterministic vector `Asobi::Path` glyphs with `Studio::Typography.shape`.
- **Background**: `#d8f1ff` (custom pastel daydream sky)
- **Canvas / Paper**: `[360, 360]` (`:square`, 1:1 — top ~40% filled by the bold two-line stacked headline over drifting clouds; lower half anchors the rocking turtle on its sunlit meadow)
- **Texture / Effects**: Crisp minimal lineless flat-vector finish (`grain: false`) across turtle, clouds, meadow, and sticker-haloed headline lettering, paired with clean dark-green (`#1b5e34`) curved motion arcs around the shell.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `DaydreamTurtleEnjoy` module inside `sketches/25-daydream-turtle-enjoy/sketch.rb` built on `lib/studio` (`Studio.sketch(preset: :square, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`, `Studio::Typography`).
  - Pre-builds static sky, meadow, cloud, shell, belly, flipper, tail, and per-glyph sticker-letter assemblies once before the animation loop for fast 180-frame rendering.
- **Layers / Systems**:
  - **Pastel Daydream Sky & Drifting Clouds**: Soft sky fill with horizon glow band and seamlessly wrapping fluffy white clouds drifting behind the headline and above the meadow.
  - **Buoyant Two-Line Headline**: `"don't get stuck,"` (`38.0pt`, `y = -132`) and `"enjoy yourself"` (`40.5pt`, `y = -82`) shaped with `Studio::Typography` in `DynaPuff-Bold`. Each non-whitespace glyph is pre-assembled as `crisp white sticker halo + deep forest-green fill` around its local centroid `(cx, cy)` and animated with a slow, traveling sine bob (`±2.4px`) and subtle tilt (`±2.1°`) completing 2 seamless cycles over the `6.0s` loop in harmony with the turtle's rock.
  - **Sunlit Meadow Ground & Contact Shadow**: Gently curved bright-green hill strip anchored slightly lower (`GROUND_Y = 110.0`) to give generous visual breathing room beneath the headline, with a rolling elliptical contact shadow synced to the turtle's swing.
  - **Upside-Down Rocking Turtle & Shell Motion Arcs**: Carries over the v4 pure 2D side-profile supine turtle from `23-daydream-turtle` (pivoted cleanly on its shell arc center, ±17.5° hammock rock, lazy phase-lagged flipper wiggles, single drowsy blink at `t = 0.62`, and velocity-modulated twin dark-green motion arcs).
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at `30` fps):
  - **Headline Buoyant Wave**: 2 seamless wave cycles per loop (`3.0s` period), phase-offset per letter across both lines.
  - **Hammock Rock**: 2 unhurried sinusoidal rock cycles per loop (`±17.5°` tilt with rolling horizontal translation).
  - **Lazy Flipper Wiggles & Blink**: Phase-offset gentle oscillations (`2` and `4` cycles/loop) plus one drowsy half-lid blink via `Studio::Ease.periodic_pulse` around `t = 0.62`.
  - **Drifting Clouds**: Exact integer-wrap horizontal drift across `460px` wrap span (`1` full cycle over `6.0s`).
- **Interactivity / Audio**: None — pure passive seamless looping sketch (`generative`).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Pastel sky backdrop (`#d8f1ff`) + subtle lower horizon glow band (`#eaf8ff`)
  2. Seamless horizontally-wrapping fluffy white clouds (drifting behind the headline)
  3. Two-line `DynaPuff-Bold` headline (`"don't get stuck,"` / `"enjoy yourself"`) with per-glyph white sticker halo, deep forest-green fill, and gentle buoyant wave
  4. Bright-green sunlit meadow strip (`GROUND_Y = 110.0`) + minimal flat grass tuft accents
  5. Rolling contact shadow centered under the shell's meadow contact point
  6. Crisp dark-green (`#1b5e34`) twin curved motion arcs hugging the shell's left and right flanks
  7. Articulated upside-down turtle (back flippers & tail, emerald shell & scutes, buttercream plastron, front flippers, and cloud-watching supine side-profile head)
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: "#d8f1ff", grain: false, seed: 2501)` with pure deterministic math (`Studio::Ease`, `Studio::Geometry`, `Studio::Typography`) and `Studio.compose` / `.sum(Asobi.nothing)`.
- **Frame budget**: `6.0s × 30 fps = 180` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 25-daydream-turtle-enjoy --at 0.75 --force` (peak rock lean + strong motion arcs + buoyant headline wave) and primary `bin/export 25-daydream-turtle-enjoy --force`.
  - Framing & safe zones: confirm both lines of `"don't get stuck,"` / `"enjoy yourself"` fill the top portion of the `[360, 360]` frame with clean side margins (`~20px`) and generous separation from the rocking turtle below.
  - Contrast & legibility: verify the deep forest-green fill + crisp white sticker halo stay unmistakably readable even as white clouds drift directly behind the letters.
  - Loop seam: verify `t = 0` and `t = 1` match identically across headline wave phase, rock angle, flipper phase, blink envelope, and wrapped cloud positions.

## Export Targets
- [x] Standalone HTML (`bin/export 25-daydream-turtle-enjoy`)
- [x] Static SVG keyframe (`bin/export 25-daydream-turtle-enjoy --at 0.75`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Created `25-daydream-turtle-enjoy` branching from `23-daydream-turtle`, fetched `assets/fonts/DynaPuff-Bold.ttf`, added a bold two-line `Studio::Typography` headline (`"don't get stuck,"` / `"enjoy yourself"`) across the top of the `[360, 360]` frame with crisp white sticker halo and a gentle `6.0s`-synced per-letter buoyant wave.
