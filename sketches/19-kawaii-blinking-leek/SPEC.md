# 19 — Kawaii Blinking Leek

- **Slug**: `19-kawaii-blinking-leek`
- **Collections**: Characters, Kawaii
- **Created**: 2026-12-07
- **Status**: Active

## Concept
A plump, charming kawaii leek sitting serenely on warm stationery paper, breathing with a whisper-soft idle squish and gentle leaf-tip sway while punctuating the stillness with crisp single and double blinks across a seamless 6-second loop.

## Visual Direction
- **Palette**: Soft Flat-Pastel Kawaii Botanical (`Studio::Palettes::BOTANICAL` + warm kawaii accents)
  - Background: warm stationery paper (`Studio::Palettes.bg(:paper)` = `#faf6ee`)
  - Ground contact shadow: soft warm taupe (`#dfd6c3` outer, `#cfc4ae` inner core)
  - Creamy bulb & rootlets: warm cream (`#f7f4ea`), soft cream highlight (`#fffdf8`), warm bulb shade (`#e8e0cc`), wispy rootlets (`#cfc3aa`)
  - Stalk & fanned leaves: pale celadon transition (`#dce6c6`), sage (`#a3b18a`), fresh leek green (`#7fa074`), botanical leaf green (`#588157`), deep leaf shadow (`#3a5a40`)
  - Kawaii face: deep ink (`#2b2d42`) eyes and smile, pure white (`#ffffff`) eye catchlights, pastel blush pink (`#ffb3c1`) cheeks
- **Background**: `#faf6ee` (`:paper`)
- **Canvas / Paper**: `[360, 360]` (`:square`, 3× = 1080×1080)
- **Texture / Effects**: Crisp, soft flat-pastel vector finish (`grain: false`) with subtle layered botanical shading, soft elliptical ground shadow, and generous centered sticker/portrait breathing room.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `KawaiiBlinkingLeek` module inside `sketches/19-kawaii-blinking-leek/sketch.rb` built on `lib/studio` (`Studio.sketch(preset: :square, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`, `Studio::Palettes`).
  - Uses `Studio::Geometry.world_path`, `cubic_bezier`, and `tapered_ribbon`, plus `Asobi.circle`, `Asobi.ellipse`, and `Asobi.nothing`.
- **Layers / Systems**:
  - **Contact Shadow**: Dual concentric warm-taupe ellipses anchored beneath the bulb base (`y = 114`), subtly widening in sync with the leek's gentle breathing squish.
  - **Wispy Rootlets**: 6 delicate curved root tendrils fanning from the bottom of the creamy bulb onto the shadow.
  - **Fanned Leaf Blades**: Three back leaf blades (left, center-tall, right) built from cubic Bézier spines and tapered ribbons with inner fold accents, pivoting softly around the upper collar with phase-offset sway.
  - **Plump Stalk & Creamy Bulb**: Rounded chubby leek silhouette transitioning smoothly from creamy-white bulb at the base through pale celadon into fresh botanical green at the collar, finished with subtle front collar leaf folds and a soft left highlight.
  - **Kawaii Face**: Low-set glossy dark ink oval eyes with dual white catchlights, rosy blush cheek ovals, and a tiny curved smile. During blinks, the eyes smoothly squish shut into crisp curved closed-lid arcs.
- **Motion / Loop duration**: `6.0s` seamless loop (`180` frames at `30` fps):
  - **Idle Breath**: 2 calm breathing cycles per loop (`3.0s` each) producing a whisper-subtle anchored breath pulse (`±0.5%` scale), faint vertical lift (`±0.25px` face / `±0.3px` leaves), and minimal shadow flex (`±0.6%`).
  - **Leaf Sway**: Slow 1-cycle sinusoidal breeze (`±2.1°` to `±2.8°`) with gentle phase offsets across the three upper leaves.
  - **Blink Schedule**: Seam-safe `Ease.periodic_pulse` beats — one calm single blink at `t = 0.28` (`1.68s`) and a cute double-blink at `t = 0.72` (`4.32s`) and `t = 0.785` (`4.71s`).
- **Interactivity / Audio**: None — pure passive seamless looping sketch.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Warm `:paper` background (`#faf6ee`, `grain: false`)
  2. Soft dual-layer elliptical contact shadow (`render_shadow`)
  3. Articulated leek body anchored at base (`y = 110`):
     - Wispy base rootlets (`build_rootlets`)
     - Back fanned leaf blades with gentle sway (`render_back_leaves`)
     - Plump stalk, pale celadon sheath, creamy bulb, and collar folds (`build_body`)
     - Kawaii face with rosy cheeks, tiny smile, and blinking glossy eyes (`render_face`)
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: Studio::Palettes.bg(:paper), grain: false, seed: 1901)` with pure deterministic math (`Studio::Ease`, `Studio::Geometry`) and `Studio.compose` / `.sum(Asobi.nothing)`.
- **Frame budget**: `6.0s × 30 fps = 180` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Primary resting keyframe at `t = 0.0` (wide-eyed serene resting pose) and blink keyframe at `--at 1.68` (`t = 0.28`, closed-eye blink pose).
  - Confirm clean silhouette, grounded bulb/shadow contact during breathing, crisp eye catchlights and closed-lid arc, and exact seamless loop seam at `t = 0` / `t = 1`.

## Export Targets
- [x] Standalone HTML (`bin/export 19-kawaii-blinking-leek`)
- [x] Static SVG keyframe (`bin/export 19-kawaii-blinking-leek --at 1.68`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `19-kawaii-blinking-leek` from locked thread spec (1A `[360, 360]` Square, 2A soft flat-pastel kawaii on `:paper`, 3A pure passive `generative` idle loop) with plump creamy-white bulb, wispy rootlets, gently swaying botanical leaves, subtle anchored idle breathing, and crisp single + double blink beats across a seamless 6-second loop.
- v2: Dialed back the idle breathing effect to be much more subtle (`±0.5%` body scale, `±0.25px` vertical bob, and `±0.6%` shadow flex) while preserving the leaf sway and single + double blink rhythm.
