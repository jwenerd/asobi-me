# Mirage Basin

- **Slug**: `mirage-basin`
- **Collections**: Winter, Psychedelic, Surreal, Motion
- **Created**: 2026-12-30
- **Status**: Active

## Concept
A four-plate portrait of a seemingly ordinary ski resort where the mountain quietly slips out of rigid physics. Across a seamless day arc from dawn to blue hour, classic outdoor scenes—a fixed-grip chairlift, a groomed corduroy cruiser, an open powder bowl, and a quiet tree glade—unfold over smooth, pastel-acid snow ribbons that breathe like liquid silk, paired with just-off details that give the terrain an uncanny, hypnotic warmth.

## Shared Spine
- **Progression axis**: Uncanny alpine day arc (Dawn → Midday → Alpenglow → Blue Hour)
- **Canvas / Aspect**: `[360, 360]` uniform square, full-bleed borderless (2×2 live polyptych)
- **Loop & Boil**: `12.0s` (`360` frames at 30 fps), silky smooth periodic motion with zero boil
- **Medium / Effects**: Clean vector (`canvas_effect:` none); smooth layered snow-ribbon contours, crisp silhouettes, and subtle translucent shadow bands in pastel-acid tones (mint, buttercream, tangerine, periwinkle, violet)
- **Camera / Framing**: Locked front-3/4 vista framing per plate with clean full-bleed horizon bands and strong foreground-to-background ridge layering
- **Shared Kit**: `series/mirage-basin/shared.rb` (`module Series::MirageBasin`) — planned helpers for sinusoidal wavy terrain ribbons, ridge/contour fills, swaying alpine pines, tiny skier/chair silhouettes, and periodic phase/palette helpers

## Members
1. `140-mirage-dawn-chairlift` — Dawn: peach sky & buttercream crests; fixed-grip chairlift climbing over rippling snow ridges with a subtly slack cable, one backward-facing chair, and slightly drifted shadows
2. `141-mirage-midday-corduroy` — Midday: periwinkle sky & bright mint/cream swells; groomed cruiser run with breathing corduroy furrows, tangerine slalom gates, and a lone carving skier leaving mirage-curved wakes
3. `142-mirage-alpenglow-bowl` — Alpenglow: tangerine/coral horizon & violet-plum troughs; wide powder bowl with twin skiers linking S-turns under a softly wobbling low sun and undulating ribbon tracks
4. `143-mirage-bluehour-glade` — Blue Hour: indigo-periwinkle dusk & cool mint waves; quiet pine glade with amber tower beacons, a solo skier weaving smoothly, and kelp-swaying trunks

## Notes & Iterations
- Manifest and member specs created via `series-grill`.
- Deliberately contrasts with `series/alpine-lift-press/` (voxel risograph) by using clean, borderless curved vector contour ribbons and uncanny liquid motion.
- v1 built via `series-build`: `series/mirage-basin/shared.rb` + plates `140..143` linted, exported, and verified on `exports/series/mirage-basin/contact-sheet.png`.
- v1.1: fixed gate shadow layering in `141` and removed cast tree shadows in `143`.
- v1.2: added cycling OKLab **Prismatic Slipstream** wakes (`Series::MirageBasin.gradient_ribbon`) across `141..143` and completed 6-frame polish pass across all 4 plates (exact tower sheave pins & aligned chair shadow angles in `140`; mathematically cleared slalom gates, calmer horizon & anchored flank pines in `141`; smoother 42-strip sky, stronger powder spray, fading wake origin & higher foreground lip in `142`; smoother 38-strip sky, staggered dual glade passes eliminating the empty `t = 6s` beat, higher fading wake entrance & clean pine silhouette separation in `143`).
