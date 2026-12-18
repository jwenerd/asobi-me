# 93 — Christmas Tree

- **Slug**: `93-christmas-tree`
- **Collections**: Editorial, Botanical
- **Created**: 2026-12-18
- **Status**: Active
- **Canvas / Paper**: `[270, 480]`

## Concept
A jaunty holiday evergreen rendered in golden-age *New Yorker* and Al Hirschfeld ink-and-wash editorial caricature on warm cream magazine stock. Framed beneath an Art Deco `Poiret One` `"TANNENBAUM"` masthead and sweeping calligraphic flourish, six airy tiers of varied-width translucent slate-wash brushstrokes, calligraphic pen sweeps, and fine dip-pen needle flicks let the warm cream paper breathe through the foliage above a sketched wooden cross-stand—floating cleanly with no floor line. Seven classic round glass bulbs in Venetian crimson and warm brass swing gently beneath the upturned boughs while a hand-inked brass star at the crown twinkles with a delicate multi-sparkle animation across a seamless 8-second loop.

## Visual Direction
- **Palette**: Monochrome ink-and-wash with Venetian crimson and warm-brass holiday accents:
  - India Ink (`#141619`): calligraphic bough contours, dip-pen needle ticks, delicate draped garland lines, trunk bark hatching, cross-stand outlines, bulb hooks & outlines, `"TANNENBAUM"` masthead & flourish
  - Deep Slate Wash (`#636c75`): primary evergreen bough tiers, trunk & stand shadow planes, soft unclipped wash bleed
  - Cool Light Slate Wash (`#9aa3ad`): alternating lighter evergreen bough tiers, directional right-side highlight washes, stand top faces
  - Crisp Highlight (`#f7f5f0`): glass bulb specular crescents, pinpoint catchlights, sparkle cores, subtle bough highlights
  - Venetian Crimson Accent (`#9e2a2b` / `#6e1b1c`): four classic round glass bulbs with lower crescent shading
  - Warm Brass Accent (`#cfa649` / `#e6c87a`): five-pointed topper star, three classic round glass bulbs, ornament crown caps, masthead diamond finial, and star sparkle rays
- **Background**: `#f2ede4` (warm cream editorial stock, paired with `Studio::Effects.paper`)
- **Canvas / Paper**: `[270, 480]` (`:reel`, 4× = `1080×1920`). `"TANNENBAUM"` masthead centered at `[0, -185]` with flourish spanning `y ≈ -166..-147`; star topper at `[3, -108]`; sketched cross-stand floating cleanly at `y ≈ 114..130` with no floor line and full Reel safe-zone clearance.
- **Typography**: Upper header `"TANNENBAUM"` rendered offline via `Studio::Typography.text` using `Poiret One` (`assets/fonts/PoiretOne-Regular.ttf`, `:poiretoneregular`, `size: 23.0`, `tracking: 2.6`) with a sweeping Hirschfeld `tapered_ribbon` flourish and warm-brass diamond finial.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)`.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `TreeArt` helper module (`rotate_around`, `ribbon_path`, `fill_and_ink`)
  - `TannenbaumTitle` (`Poiret One` `"TANNENBAUM"` masthead + calligraphic flourish + brass diamond finial)
  - `EvergreenBody` (unclipped slate-wash bleed, compact sketched wooden cross-stand & trunk, 5 jaunty overlapping ink-and-wash bough tiers, dip-pen needle ticks, and fine calligraphic garland arcs)
  - `ClassicOrnaments` (7 round glass bulbs in Venetian crimson and warm brass with brass caps, crescent shading, specular highlights, and individual phase-lagged pendulum swings around their wire hooks)
  - `TopperStar` (hand-inked 5-pointed warm-brass star with faceted highlight and a staggered 4-point star-spike sparkle animation)
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at 30 fps):
  - Gentle whole-tree editorial sway (`±1.15°` around stand base `[0, 124]`).
  - Subtle phase-lagged crown star nod (`±0.9°` around spire tip `[2, -94]`).
  - Individual phase-lagged pendulum swings on all 7 classic round bulbs (`±2.4°` to `±3.5°`).
  - Small star sparkle animation: two primary twinkle beats (`start_s: 1.4` and `start_s: 5.0`) paired with staggered micro-sparkles around the star crown and a subtle ornament catchlight glint (`start_s: 3.4`), all shaped with `Studio::Ease.window`.
- **Interactivity / Audio**: None (silent, pure editorial looping illustration).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Warm cream paper substrate (`#f2ede4` + `Studio::Effects.paper`).
  2. Static `TannenbaumTitle` masthead (`"TANNENBAUM"`, calligraphic flourish, warm-brass diamond finial).
  3. Subtle unclipped slate-wash bleed behind the evergreen silhouette.
  4. Compact sketched wooden cross-stand and short ink-hatched trunk (floating cleanly with no floor line).
  5. Five overlapping jaunty Hirschfeld evergreen bough tiers (bottom to top), each with directional slate-wash highlights, dip-pen needle ticks, and fine calligraphic garland arcs.
  6. Seven classic round glass ornaments (4 Venetian crimson, 3 warm brass) with phase-lagged pendulum swings and subtle specular glint.
  7. Hand-inked 5-pointed warm-brass topper star with subtle phase-lagged nod and staggered multi-point sparkle animation.
- **Deterministic seed & frame budget**: `SEED = 9301`, `8.0 * 30 = 240` frames (`<= 900` Reel cap).
- **Visual QA checkpoints**:
  - `bundle exec bin/export 93-christmas-tree --at 1.9 --force` (first star sparkle peak)
  - `bundle exec bin/export 93-christmas-tree --at 5.5 --force` (second star sparkle peak + opposite sway)
  - `bundle exec bin/export 93-christmas-tree --force` (run LAST for primary `.svg` + `.html`)

## Export Targets
- [x] Standalone HTML (`bin/export 93-christmas-tree`)
- [x] Static SVG keyframe at rest (`bin/export 93-christmas-tree`)
- [x] Hero keyframe SVG — star sparkle peak (`bin/export 93-christmas-tree --at 1.9`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `93-christmas-tree` in golden-age *New Yorker* / Al Hirschfeld ink-and-wash editorial style on `[270, 480]` cream paper stock with `Poiret One` `"TANNENBAUM"` masthead, jaunty 5-tier evergreen on a floating sketched cross-stand (no floor line), 7 Venetian crimson and warm-brass glass bulbs with phase-lagged swings, and a warm-brass topper star with a delicate sparkle animation across an 8-second seamless loop.
- v2: Replaced solid-filled evergreen tier polygons and solid trunk/stand fills with airy, layered brush and dip-pen strokes across 6 bough tiers—combining broad translucent slate-wash sweeps, medium-weight shaded calligraphy strokes, fine dip-pen needle flicks, and sweeping Hirschfeld contour ribbons so the warm cream paper breathes through the tree.
