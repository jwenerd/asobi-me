# 31 — Aloe Mouse Ponder

- **Slug**: `31-aloe-mouse-ponder`
- **Collections**: Botanical, Characters
- **Created**: 2026-12-11
- **Status**: Active

## Concept
A quiet, minimalist 2D line-drawing vignette on a solid warm paper canvas: a potted aloe vera sits completely still left-of-center while a small mouse enters from the right in cautious start-stop scurries, settles to tilt its head upward and ponder the plant with a slow tail-tip curl and double tap, then turns around and walks calmly back off-frame.

## Visual Direction
- **Palette**: Warm Paper + Charcoal Ink + Muted Sage Accent (minimalist 2D line drawing, zero shadows, zero floor line, zero background props)
  - Background: solid warm paper (`#faf6ee`)
  - Linework: crisp charcoal ink (`#242423`) — standard weight (`1.9`) on the mouse silhouette and a finer weight (`1.15`) on the static aloe vera plant and pot
  - Accent fills: muted sage aloe blades (`#a3b18a` front / `#829c77` back) and solid light terracotta clay pot (`#d89778`); the mouse remains pure linework (using `#faf6ee` interior occlusion so overlapping lines stay clean)
- **Background**: `#faf6ee` (single solid warm paper color, no floor line or environmental props)
- **Canvas / Paper**: `[360, 360]` (`:square`, 1:1 — generous negative space above the aloe so the small mouse clearly gazes upward)
- **Texture / Effects**: Crisp minimalist line drawing (`grain: false`, `clip: true` so the mouse enters and exits cleanly off the right edge).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `AloeMousePonder` module inside `sketches/31-aloe-mouse-ponder/sketch.rb` built on `lib/studio` (`Studio.sketch`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`).
  - Uses `Studio::Geometry.world_path`, `Studio::Geometry.cubic_bezier`, `Studio::Geometry.sample_beziers`, and `Asobi.circle` for clean anchored silhouettes, lightly serrated aloe blades, and an articulated minimalist mouse.
- **Layers / Systems**:
  - **Static Potted Aloe Vera** (left-of-center at `x = -56`, invisible resting plane `y = 82`): 6 curved, lightly serrated aloe blades in two muted-sage depth tiers emerging from a simple, clean-lined tapered ceramic pot with a narrow rim band. Completely static throughout the entire loop.
  - **Articulated Minimalist Mouse**: Pure line-drawing profile with rounded ears, tiny ink eye and nose, delicate whiskers, trotting paws, and an expressive single-line tail. Supports smooth sitting posture (`sit` in `0..1`), upward head-tilt (`head_tilt`), slow contemplative blink, tail-tip curl + double tap, and a clean horizontal turn (`dir_x` from `-1.0` to `+1.0`).
- **Motion / Loop duration**: `16.0s` seamless loop (`480` frames at `30` fps):
  - `0.0s – 1.5s` (`45f`): Quiet opening hold — potted aloe alone.
  - `1.5s – 5.0s` (`105f`): Cautious approach from the right in 3 start-stop scurries with brief ear-perk / nose-twitch pauses.
  - `5.0s – 9.5s` (`135f`): Pondering beat — mouse settles back onto its haunches, tilts its head up toward the aloe blades, blinks slowly once, and curls its tail tip for two gentle thoughtful taps.
  - `9.5s – 10.7s` (`36f`): Head lowers back to level; understated turn from left-facing to right-facing with a subtle pivot step.
  - `10.7s – 13.5s` (`84f`): Steady, unhurried walk back off-frame to the right.
  - `13.5s – 16.0s` (`75f`): Quiet closing hold — potted aloe alone before looping seamlessly.
- **Interactivity / Audio**: None — pure passive seamless looping sketch (`generative`).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Solid warm paper backdrop (`#faf6ee`, via `Studio.sketch(on:)`)
  2. Static potted aloe vera (back muted-sage blades -> front muted-sage blades -> pure-line pot body and rim)
  3. Articulated minimalist line-drawing mouse (tail -> far legs -> body -> near legs -> far ear -> head & snout -> eye, nose, whiskers -> near ear)
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: "#faf6ee", grain: false, clip: true, seed: 3101)` with pure deterministic math (`Studio::Ease`, `Studio::Geometry`), `world_path` anchoring, and `Studio.compose`.
- **Frame budget**: `16.0s × 30 fps = 480` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 31-aloe-mouse-ponder --at 7.0 --force` (mouse seated looking up at the aloe mid-tail-curl) and `--at 10.2 --force` (mid-turn check).
  - Loop seam: verify `t = 0.0` and `t = 1.0` both show only the static potted aloe with the mouse cleanly clipped off-frame right.

## Export Targets
- [x] Standalone HTML (`bin/export 31-aloe-mouse-ponder`)
- [x] Static SVG keyframe (`bin/export 31-aloe-mouse-ponder --at 7.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `31-aloe-mouse-ponder` as a 16.0s (480-frame) 1:1 minimalist line-drawing sketch on solid warm paper (`#faf6ee`) with charcoal ink (`#242423`), a static muted-sage potted aloe vera, and an articulated mouse that enters from the right in 3 cautious start-stop scurries, sits back to tilt its head up and ponder with a slow tail-tip curl and double tap, turns smoothly around, and walks back off-frame between a 1.5s opening hold and 2.5s closing hold.
- v2: Reduced stroke weight on the static aloe vera blades and pot (`1.9` -> `1.15`) while keeping the mouse line weight unchanged, and filled the pot with a solid light terracotta clay (`#d89778`).
