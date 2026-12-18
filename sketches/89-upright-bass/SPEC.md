# 89 Upright Bass

- **Slug**: `89-upright-bass`
- **Collections**: Editorial, Music
- **Created**: 2026-12-18
- **Status**: Active

## Concept
A towering double bass resting on its steel endpin in golden-age *New Yorker* and Al Hirschfeld ink-and-wash linework on warm cream magazine stock. Sculpted in deep and light slate washes with crisp India-ink purfling, carved spiral scroll, f-holes, and four warm-brass tuning pegs, the instrument sways almost imperceptibly while its low E-string vibrates from a quiet pizzicato pluck, a wisp of rosin smoke drifts past the f-hole, and a single brass pegbox glint sparks once per loop.

## Visual Direction
- **Palette**: Monochrome ink-and-wash with a single warm-brass accent:
  - India Ink (`#141619`): calligraphic contours, fingerboard, tailpiece, f-holes, pegbox, `"CONTRA"` lettering, ground stroke
  - Deep Slate Wash (`#636c75`): bass body primary wash, scroll, rosin wisp
  - Cool Light Slate Wash (`#9aa3ad`): right-side bout highlight plane
  - Crisp Highlight (`#f7f5f0`): bridge, inner scroll, purfling highlight, resting strings
  - Warm Brass Accent (`#cfa649` / `#e6c87a`): tuning pegs, endpin collar, plucked string shimmer, pegbox glint
- **Background**: `#f2ede4` (warm cream editorial stock, paired with `Studio::Effects.paper`)
- **Canvas / Paper**: [270, 480] (`:reel`, 4× = 1080×1920)
- **Typography**: Upper header `"CONTRA"` rendered offline via `Studio::Typography` using `Poiret One` (`assets/fonts/PoiretOne-Regular.ttf`, `:poiretoneregular`) centered at `[0, -183]` with a sweeping calligraphic ink loop below.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)`.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `BassTitle`, `RosinWisp`, `UprightBassFigure` using `Studio::Geometry` (`tapered_ribbon`, `cubic_bezier`, `sample_beziers`, `star_spike`, `world_path`), `Studio::Typography.text`, and `Studio::Ease.window`.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at 30 fps):
  - Subtle instrument poise sway (`±0.85°` around endpin base).
  - Damped low-string pizzicato vibration (`start_s: 2.0, in_s: 0.12, hold_s: 0.18, out_s: 1.6`).
  - Continuous drifting rosin/smoke curl past the right f-hole and once-per-loop brass pegbox glint (`start_s: 4.1`).

## Export Targets
- [x] Standalone HTML (`bin/export 89-upright-bass`)
- [x] Static SVG keyframe (`bin/export 89-upright-bass --at 2.3` and primary `.svg`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Initial scaffold created.
- v1: Built `89-upright-bass` in golden-age *New Yorker* ink-and-wash style on warm cream paper stock with `Poiret One` `"CONTRA"` header, sculptural double-bass bouts, f-holes, carved scroll with brass tuning pegs, damped pizzicato string vibration, and drifting rosin wisp.
- v2: Layered opaque fills beneath ink outlines (`BassArt.fill_and_ink`) so the double-bass body, pegbox, scroll, bridge, endpin collar, and warm-brass tuning pegs render with solid fills and crisp ink borders.
