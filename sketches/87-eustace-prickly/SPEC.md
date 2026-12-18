# 87 Eustace Prickly

- **Slug**: `87-eustace-prickly`
- **Collections**: Editorial, Botanical
- **Created**: 2026-12-18
- **Status**: Active

## Concept
A deadpan, faceless Sonoran saguaro dressed in Jazz Age high-society regalia—a tall silk top hat cocked on its crown, a starched wing collar and pleated ascot cinching its ribbed trunk, and a warm-brass monocle swinging gently on a silk ribbon from one upturned arm. Rendered in golden-age *New Yorker* and Al Hirschfeld ink-and-wash caricature linework on warm cream magazine stock, the cactus sways almost imperceptibly in a desert breeze while sinuous calligraphic smoke curls drift upward past the glass and trigger a single crisp brass lens glint each loop.

## Visual Direction
- **Palette**: Monochrome ink-and-wash with a single warm-brass accent:
  - India Ink (`#141619`): calligraphic outlines, top hat body, ascot stitch marks, lettering, smoke curls, desert ground flourish
  - Deep Slate Wash (`#636c75`): saguaro trunk & arms primary wash, top hat brim underside, coat lapel shadow
  - Cool Light Slate Wash (`#9aa3ad`): saguaro secondary rib planes, top hat crown sheen band, monocle glass tint
  - Crisp Highlight (`#f7f5f0`): starched wing collar, pleated ascot fill, subtle rib catchlights, glint core
  - Warm Brass Accent (`#cfa649`): monocle rim, bail ring, cord clasp
  - Warm Brass Highlight (`#e6c87a`): once-per-loop lens glint streak
- **Background**: `#f2ede4` (warm cream editorial stock, paired with `Studio::Effects.paper`)
- **Canvas / Paper**: [270, 480] (`:reel`, 4× = 1080×1920)
- **Typography**: Upper header `"CACTUS"` rendered offline via `Studio::Typography` using `Poiret One` (`assets/fonts/PoiretOne-Regular.ttf`, `:poiretoneregular`) centered at `[0, -158]` with a sweeping calligraphic ink loop below.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)` and `clipped_by` exclusively on the monocle lens glint.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `CalligraphicTitle`, `SaguaroBody`, `TopHat`, `CollarAndAscot`, `MonocleAssembly`, `SmokeRibbon` using `Studio::Geometry` (`tapered_ribbon`, `cubic_bezier`, `sample_beziers`, `rotate_point`, `polar_point`, `world_path`), `Studio::Typography.text`, and `Studio::Ease.window`.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at 30 fps):
  - Desert breeze sway (1 cycle / loop): `±1.8°` around trunk base `[6, 148]`, with `±1.2°` phase-lagged top hat poise.
  - Monocle pendulum swing (2 cycles / loop): `±7.0°` around the left-arm clasp `[-52, -46]`, with continuous curved silk cord tucking behind the collar.
  - Staggered Hirschfeld smoke curls drifting from `y = 86` up to `y = -118`.
  - Once-per-loop brass lens glint (`start_s: 3.4, in_s: 0.35, hold_s: 0.25, out_s: 0.45`).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Warm cream paper substrate (`Studio::Effects.paper`) & calligraphic `"CACTUS"` header + flourish
  2. Botanical saguaro trunk, arms, flute ribs, and ink-tick spines
  3. Cocked top hat, starched wing collar & pleated ascot, swinging brass monocle + silk cord
  4. Staggered calligraphic smoke ribbons & clipped brass lens glint
- **Architecture & determinism**: `SEED = 8701`
- **Frame budget**: `8.0 * 30 = 240` frames (`<= 900`)
- **Visual QA checkpoints**: framing/margins (`9:16` Reel safe zones), palette contrast, loop seam, and `--at 3.7` keyframe inspection

## Export Targets
- [x] Standalone HTML (`bin/export 87-eustace-prickly`)
- [x] Static SVG keyframe (`bin/export 87-eustace-prickly --at 3.7` and `--at 0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Initial scaffold created.
- v1: Built Eustace Prickly in Jazz Age ink-and-wash caricature with Poiret One typography, cream paper stock effect (`crumple: 0.15`), swaying saguaro, cocked top hat, wing collar & ascot, swinging brass monocle with clipped lens glint, and staggered Hirschfeld smoke curls.
- v2: Fixed `TopHat` pivot rotation around `HAT_PIVOT` (`[8, -76]`) so the hat sits squarely on the saguaro crown, moved `SmokeRibbon` behind the cactus, and lightened smoke weight (`SLATE_DEEP`, `0.42` opacity, thinner `0.45 -> 0.14` ribbon).
- v3: Replaced the `SLATE_DEEP` brim oval with a solid `INDIA_INK` curled brim + `SLATE_LIGHT` top-edge gloss arc, added a downward-curved hatband, and seated `HAT_PIVOT` higher at `[8, -78]` on the saguaro dome.
- v4: Shifted the cactus figure down `+8px` (`y_top ≈ -118`, `y_ground ≈ 158`) and centered the `"CACTUS"` title + flourish (`y ≈ -183` / `-167..-143`) halfway between the top of the hat and the top of the frame (`y = -240`).
