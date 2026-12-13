# 20 — Kawaii Leek Says Hi Liz

- **Slug**: `20-kawaii-leek-hi-liz`
- **Collections**: Characters, Kawaii
- **Created**: 2026-12-07
- **Status**: Active

## Concept
A plump, charming kawaii leek sitting serenely on warm stationery paper across a seamless 8-second loop — breathing softly and blinking calmly through the first half before opening a happy rosy smile and popping out a crisp white speech bubble that greets `"hi liz"` in bouncy rounded lowercase lettering during the second half.

## Visual Direction
- **Palette**: Soft Flat-Pastel Kawaii Botanical (`Studio::Palettes::BOTANICAL` + warm kawaii & speech-bubble accents), keeping exact hex continuity with [19-kawaii-blinking-leek](../19-kawaii-blinking-leek/SPEC.md):
  - Background: warm stationery paper (`Studio::Palettes.bg(:paper)` = `#faf6ee`)
  - Ground contact shadow & bubble drop shadow: soft warm taupe (`#dfd6c3` outer / bubble shadow, `#cfc4ae` inner shadow core)
  - Creamy bulb & rootlets: warm cream (`#f7f4ea`), soft cream highlight (`#fffdf8`), warm bulb shade (`#e8e0cc`), wispy rootlets (`#cfc3aa`)
  - Stalk & fanned leaves: pale celadon transition (`#dce6c6`), sage (`#a3b18a`), fresh leek green (`#7fa074`), botanical leaf green (`#588157`), leaf highlight (`#92b082`), deep leaf shadow (`#3a5a40`)
  - Kawaii face & open mouth: deep ink (`#2b2d42`) eyes and outlines, pure white (`#ffffff`) eye catchlights, pastel blush pink (`#ffb3c1`) cheeks, deep berry-ink mouth interior (`#3d2638`), rosy tongue accent (`#ff8fa3`)
  - Speech bubble & typography: crisp white bubble fill (`#ffffff`), deep ink (`#2b2d42`) border and `"hi liz"` lowercase glyph fill
- **Background**: `#faf6ee` (`Studio::Palettes.bg(:paper)`)
- **Canvas / Paper**: `[360, 360]` (`:square`, 3× = `1080×1080`; leek anchored at `x = 0.0, y = 110.0`, speech bubble positioned in the open right paper margin around `[102.0, 36.0]` clear of the `x <= 37` stalk and `y <= -10` upper-right leaf)
- **Texture / Effects**: Crisp, soft flat-pastel vector finish (`grain: false`) with layered botanical shading, soft elliptical ground shadow, and a subtle offset paper shadow beneath the speech bubble.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `KawaiiLeekHiLiz` module in `sketches/20-kawaii-leek-hi-liz/sketch.rb` built on `lib/studio` (`Studio.sketch(preset: :square, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`, `Studio::Palettes`, plus the planned `Studio::Fonts` and `Studio::Typography` pure-Ruby TrueType vector glyph shaper using local `assets/fonts/Fredoka-SemiBold.ttf` registered as `font: :cute`).
- **Layers / Systems**:
  - **Contact Shadow, Wispy Rootlets, Fanned Leaf Blades & Plump Stalk/Bulb**: Identical sitting character geometry and placement (`BASE_Y = 110.0`, `x = 0.0`) from `19-kawaii-blinking-leek`.
  - **Articulated Kawaii Face & Happy `"D"` Mouth**: Glossy dark ink oval eyes (`#2b2d42`) with dual catchlights (`#ffffff`) that squish into curved closed-lid arcs during blinks, pastel blush cheeks (`#ffb3c1` warming slightly in opacity while speaking), and a mouth that morphs smoothly from the resting curved smile arc into a rounded kawaii `"D"` open mouth (`#3d2638` cavity, curved `#ff8fa3` rosy tongue, `#2b2d42` outline).
  - **Unified Pill Speech Bubble**: Auto-sized around `Studio::Typography.shape("hi liz", font: :cute, size: 19.5, tracking: 0.4)` and drawn as one single closed contour combining the rounded pill body (`center ≈ [102.0, 36.0]`) with a curved tail pointing down-left toward `[44.0, 63.0]` near the leek's mouth — rendered with an offset `#dfd6c3` drop shadow (`+1.5, +2.6`), `#ffffff` fill, and `#2b2d42` ink outline (`width: 2.1`) so there is no internal seam line at the tail base.
  - **Kinetic `"hi liz"` Vector Typography**: Lowercase `"hi liz"` shaped from `Fredoka-SemiBold.ttf` into per-glyph `Asobi::Path` outlines (`g.local_art` centered at `[0, 0]` with exact `(g.cx, g.cy)` centroids) so `"h"`, `"i"`, `"l"`, `"i"`, `"z"` pop in with staggered `:out_back` scale and a tiny upward hop.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at `30` fps):
  - **Idle Breath & Leaf Sway (continuous integer cycles)**: 3 calm breathing cycles (`2.67s` each; `±0.5%` body scale, `±0.25px` face bob, `±0.6%` shadow flex) and 2 slow sinusoidal leaf-sway cycles (`4.0s` each; `±2.1°` to `±2.8°` phase-offset across the three blades) so `t = 0` and `t = 1` match seamlessly.
  - **1st Half (`0.0s–4.0s`, `t ∈ [0.00, 0.50)`)**: Leek sits serenely with closed smile, speech bubble hidden, and a calm single blink at `t = 0.22` (`1.76s`).
  - **2nd Half (`4.0s–8.0s`, `t ∈ [0.50, 1.00)`)**:
    - Mouth opens across `t = 0.50..0.54` (`4.00s–4.32s`, `:out_back`), holds cheerfully open with a subtle micro-pulse through `t = 0.89` (`7.12s`), and closes smoothly across `t = 0.89..0.95` (`7.12s–7.60s`, `:in_out_cubic`).
    - Speech bubble springs open from the tail tip `[44.0, 63.0]` across `t = 0.505..0.565` (`4.04s–4.52s`, `:out_back`), floats gently (`±0.8px`), and tucks back away across `t = 0.90..0.955` (`7.20s–7.64s`, `:in_cubic`).
    - Lowercase `"hi liz"` glyphs pop in one-by-one across `t = 0.535..0.635` (`4.28s–5.08s`, `:out_back` scale + `+4px -> 0` hop), hold legibly for `~2.2s` alongside a happy double-blink at `t = 0.72` (`5.76s`) and `t = 0.775` (`6.20s`), and tuck out cleanly with the bubble before `t = 0.96` (`7.68s`).
- **Interactivity / Audio**: None — pure passive seamless looping sketch (cloud MP4 loop-renderer eligible).

## Build Plan & Verification
- **Technical Foundation**: Uses `Studio::Fonts` (`lib/studio/fonts.rb` + `assets/fonts/Fredoka-SemiBold.ttf`) and `Studio::Typography` (`lib/studio/typography.rb` + `lib/studio/typography/shaper.mjs` backed by `opentype.js`).
- **Layer stack (back to front)**:
  1. Warm `:paper` background (`#faf6ee`, `grain: false`)
  2. Dual-layer elliptical contact shadow (`render_shadow`)
  3. Articulated sitting leek anchored at `y = 110.0` (`rootlets`, `render_back_leaves`, `body`, `render_face` with blinking eyes, warming blush, and morphing `"D"` mouth)
  4. Foreground speech bubble (`render_speech_bubble` shadow + unified pill-and-tail contour) and staggered per-glyph `"hi liz"` vector paths
- **Architecture & determinism**: `Studio.sketch(preset: :square, on: Studio::Palettes.bg(:paper), grain: false, seed: 2001)` using pure deterministic math (`Studio::Ease`, `Studio::Geometry`, `Studio::Typography`) and `Studio.compose` / `.sum(Asobi.nothing)`.
- **Frame budget**: `8.0s × 30 fps = 240` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Resting keyframe at `t = 0.0` (`0.00s`, serene closed-mouth sitting pose matching `19-kawaii-blinking-leek`)
  - Hero greeting keyframe via `bin/export 20-kawaii-leek-hi-liz --at 5.60 --force` (`t = 0.70`, open happy `"D"` mouth, open eyes with catchlights, crisp white speech bubble and `"hi liz"` at full rest)
  - Blink keyframe checks at `--at 1.76` (1st-half single blink) and `--at 5.76` (2nd-half happy blink)
  - Framing & clearance: verify bubble clears stalk (`x > 37`), upper-right leaf (`y > -10`), and right stage margin (`x < 162`), with seamless loop wrap across `t = 0.96 -> 1.00 -> 0.00`.

## Export Targets
- [x] Standalone HTML (`bin/export 20-kawaii-leek-hi-liz`)
- [x] Static SVG keyframe (`bin/export 20-kawaii-leek-hi-liz --at 5.60`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec branched from [19-kawaii-blinking-leek](../19-kawaii-blinking-leek/SPEC.md) via `sketch-grill`; waiting on the `Studio::Fonts` + `Studio::Typography` pure-Ruby TrueType vector shaper build before implementing `sketch.rb`.
- v1: Shipped `Studio::Fonts` + `Studio::Typography` (`opentype.js` 2.0 via `lib/studio/typography/shaper.mjs` + `assets/fonts/Fredoka-SemiBold.ttf`) and built `sketches/20-kawaii-leek-hi-liz/sketch.rb` with an 8.0s (240-frame) seamless loop: serene 1st half (0–4s) matching sketch 19, followed by a happy "D" open mouth with clipped rosy tongue, a unified pill-and-tail speech bubble springing from the tail tip, and staggered per-glyph lowercase `"hi liz"` bounce-in.
