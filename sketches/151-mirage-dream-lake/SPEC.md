# 151 — Mirage Dream Lake

- **Slug**: `151-mirage-dream-lake`
- **Collections**: Winter, Psychedelic, Surreal, Motion, Colorado
- **Created**: 2027-01-01
- **Status**: Active

## Concept
Blue hour inside Rocky Mountain National Park's glacial cirque: sharp silhouetted granite walls and Hallett Peak rise dramatically above the frozen basin of Dream Lake beneath a slender crescent moon. Across the seemingly solid lake surface, glowing mint and chartreuse snow-swirl ribbons orbit slowly like calm liquid eddies while frosted shoreline pines sway lazily out of phase like underwater kelp.

## Visual Direction
- **Palette**: Locked **Chapter 4 — Blue Hour** (`143`) ramp: sky `#1d1f4c` → `#323778` → `#5666ba` → `#7d8ce0`; granite cirque & Hallett Peak `#465099` / `#231d4f` with `#b8e4ff` rim highlights; frozen lake base `#4d59a6` → `#687ac9`; orbiting snow-swirl ribbons `#80d8cd`, `#a7f0d4`, `#d5ffbd`; kelp-swaying pines `#231d4f` / `#161233`; crescent moon & stars `#fff5cf` / `#e8ffca`.
- **Background**: Deep twilight indigo-to-periwinkle sky dotted sparingly with gently twinkling stars and a slender upper-left crescent sliver.
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed borderless; jagged cirque horizon near `y = -20`, expansive frozen lake foreground).
- **Texture / Effects**: Clean vector (`canvas_effect:` none, zero boil); subtle glowing mint/chartreuse concentric swirl ribbons across the ice.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Series::MirageBasin` (`sky_bands`, `terrain_ribbon`, `contour_band`, `swaying_pine`, `gradient_ribbon`) + angular granite peak silhouettes (`Studio::Geometry.world_path`) + `Studio::Geometry.crescent_moon`.
- **Layers / Systems**:
  - Indigo-to-periwinkle dusk sky, sparse twinkling stars, and pale crescent moon.
  - Sharp towering Hallett Peak and Flattop Mountain cirque walls with cool `#b8e4ff` rim lines.
  - Frozen Dream Lake surface carrying layered undulating mint/aqua/chartreuse swirl ribbons drifting slowly in calm elliptic orbits.
  - Tiny warm amber alpine star/beacon reflection pulsing subtly beneath the cirque saddle.
  - Dark plum-indigo shoreline snow lips and framing kelp-swaying pines.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps); calm integer-cycle swirls, beacon pulse, and pine sway.
- **Interactivity / Audio**: None (silent ambient gallery loop compatible with live polyptych clock sync).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Twilight sky bands, twinkling star-dots, and slender crescent moon.
  2. Towering granite cirque walls and Hallett Peak with cool moonlit rim highlights.
  3. Frozen Dream Lake base with glowing orbiting mint & chartreuse swirl ribbons.
  4. Subtle pulsing warm amber reflection dot beneath the far saddle.
  5. Foreground snow-rimmed shoreline and flanking kelp-swaying spruce pines.
- **Architecture & determinism**: Requires `../../series/mirage-basin/shared` (`Series::MirageBasin`). Deterministic `::Random.new(155_004)`. Combine `Asobi::Art` collections with `.reduce(Asobi.nothing, :+)`.
- **Frame budget**: `12.0s * 30 = 360` frames.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 151-mirage-dream-lake --at 0 --force` and `--at 6.0 --force`
  - Framing & safe zones: Jagged Hallett Peak silhouette reads unmistakably; foreground pines frame left/right edges while leaving the glowing lake swirls open.
  - Contrast & effects: Pale mint/chartreuse ice eddies glow harmoniously against deep indigo without clipping.
  - Loop seam: Verify `t = 0` and `t = 12.0` match seamlessly across ice swirls, star twinkle, and pine sway.

## Export Targets
- [x] Standalone HTML (`bin/export 151-mirage-dream-lake`)
- [ ] Static SVG keyframe (`bin/export 151-mirage-dream-lake --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Standalone companion to `series/mirage-basin/` (`140–143`), sharing its Blue Hour palette. Renumbered from `155`.
- v2 polish: moon-safe star placement, seamless foreground snow lip, and shoreline beacon with reflection streak.
