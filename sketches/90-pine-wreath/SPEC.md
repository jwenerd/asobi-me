# 90 Pine Wreath

- **Slug**: `90-pine-wreath`
- **Collections**: Editorial, Botanical
- **Created**: 2026-12-18
- **Status**: Active

## Concept
A suspended winter pine wreath rendered in golden-age *New Yorker* and Al Hirschfeld ink-and-wash linework on warm cream magazine stock. Built from 18 overlapping slate-wash pine boughs, rhythmic calligraphic needle ticks, and four tucked pinecones, the wreath hangs from a single tack by a Venetian crimson velvet ribbon and tailored bow—swaying gently as if hung on a quiet winter door while the ribbon tails lag behind and catch a crisp catchlight glint once per loop.

## Visual Direction
- **Palette**: Monochrome ink-and-wash with a single Venetian crimson accent:
  - India Ink (`#141619`): bough outlines, pine needle ticks, tack, bow outlines, `"NOEL"` lettering
  - Deep Slate Wash (`#636c75`): alternating pine boughs, pinecones, base ring
  - Cool Light Slate Wash (`#9aa3ad`): alternating pine bough highlights
  - Crisp Highlight (`#f7f5f0`): pinecone scale catchlights, once-per-loop bow glint
  - Venetian Crimson Accent (`#9e2a2b` / `#6e1b1c`): hanging ribbon, tailored bow loops, knot, and trailing tails
- **Background**: `#f2ede4` (warm cream editorial stock, paired with `Studio::Effects.paper`)
- **Canvas / Paper**: [270, 480] (`:reel`, 4× = 1080×1920)
- **Typography**: Upper header `"NOEL"` rendered offline via `Studio::Typography` using `Poiret One` (`assets/fonts/PoiretOne-Regular.ttf`, `:poiretoneregular`) centered at `[0, -183]` with a sweeping calligraphic ink loop below.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)`.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `WreathTitle`, `WreathBody`, `CrimsonBow` using `Studio::Geometry` (`tapered_ribbon`, `cubic_bezier`, `sample_beziers`, `polar_point`, `star_spike`, `world_path`), `Studio::Typography.text`, and `Studio::Ease.window`.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at 30 fps):
  - Gentle door-hung pendulum sway (`±1.15°` around top tack `[0, -112]`).
  - Phase-lagged crimson ribbon tail flutter (`±1.8°`).
  - Once-per-loop bow catchlight glint (`start_s: 3.8, in_s: 0.35, hold_s: 0.25, out_s: 0.45`).

## Export Targets
- [x] Standalone HTML (`bin/export 90-pine-wreath`)
- [x] Static SVG keyframe (`bin/export 90-pine-wreath --at 4.2` and primary `.svg`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Initial scaffold created.
- v1: Built `90-pine-wreath` in golden-age *New Yorker* ink-and-wash style on warm cream paper stock with `Poiret One` `"NOEL"` header, 18 deterministic pine-bough clusters, 4 pinecones, and a Venetian crimson velvet bow with phase-lagged tails.
- v2: Layered opaque fills beneath ink outlines (`WreathArt.fill_and_ink`), rebuilt the foliage into two staggered rings of pointed feathery pine sprigs (`18` outer + `14` inner) over a solid backing ring, added 4 crimson holly-berry clusters, and gave the Venetian crimson bow loops, knot, and ribbon tails full solid color with dark-crimson fold shading.
