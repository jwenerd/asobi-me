# 88 Market Leek

- **Slug**: `88-market-leek`
- **Collections**: Editorial, Botanical
- **Created**: 2026-12-18
- **Status**: Active

## Concept
A freshly pulled market leek rendered in golden-age *New Yorker* and Al Hirschfeld ink-and-wash caricature linework on warm cream magazine stock. Standing upright on wispy tapered rootlets with fanned slate-wash leaf blades, vertical sheath ribbing, and butcher's twine tied around its waist, the leek sways gently in an invisible breeze while its brass-eyeletted market tag swings like a pendulum and catches a single crisp glint once per loop.

## Visual Direction
- **Palette**: Monochrome ink-and-wash with a single warm-brass accent:
  - India Ink (`#141619`): calligraphic outlines, rootlets, sheath ribs, twine, `"POIREAU"` lettering
  - Deep Slate Wash (`#636c75`): left & center leaf blades, collar sheath wash
  - Cool Light Slate Wash (`#9aa3ad`): right leaf blade, bulb shading plane, tag shadow
  - Crisp Highlight (`#f7f5f0`): plump bulb & stalk fill, leaf rib highlights, market tag card
  - Warm Brass Accent (`#cfa649` / `#e6c87a`): tag eyelet and once-per-loop glint
- **Background**: `#f2ede4` (warm cream editorial stock, paired with `Studio::Effects.paper`)
- **Canvas / Paper**: [270, 480] (`:reel`, 4× = 1080×1920)
- **Typography**: Upper header `"POIREAU"` rendered offline via `Studio::Typography` using `Poiret One` (`assets/fonts/PoiretOne-Regular.ttf`, `:poiretoneregular`) centered at `[0, -183]` with a sweeping calligraphic ink loop below.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)`.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `LeekTitle`, `MarketLeekFigure` using `Studio::Geometry` (`tapered_ribbon`, `cubic_bezier`, `sample_beziers`, `star_spike`, `world_path`), `Studio::Typography.text`, and `Studio::Ease.window`.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at 30 fps):
  - Gentle body sway (`±1.4°` around bulb base) + phase-offset leaf blade sway (`±2.1°` to `±2.8°`).
  - Market tag pendulum swing (2 cycles / loop, `±5.5°`).
  - Once-per-loop brass eyelet glint (`start_s: 3.6, in_s: 0.35, hold_s: 0.25, out_s: 0.45`).

## Export Targets
- [x] Standalone HTML (`bin/export 88-market-leek`)
- [x] Static SVG keyframe (`bin/export 88-market-leek --at 4.0` and primary `.svg`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Initial scaffold created.
- v1: Built `88-market-leek` in golden-age *New Yorker* ink-and-wash style on warm cream paper stock with `Poiret One` `"POIREAU"` header, plump ink-ribbed bulb, wispy rootlets, gently swaying fanned leaves, and swinging brass-eyeletted market tag.
- v2: Layered opaque fills beneath ink outlines (`LeekArt.fill_and_ink`) so the bulb, leaves, market tag, and brass eyelet are solid rather than transparent outlines, tucked leaf bases cleanly behind the opaque collar, and smoothed the `tapered_ribbon` leaf taper.
- v3: Removed the bottom floor ground stroke so the leek floats cleanly on the cream stock.
