# 143 — Mirage Bluehour Glade

- **Slug**: `143-mirage-bluehour-glade`
- **Collections**: Winter, Psychedelic, Surreal, Motion
- **Series**: Mirage Basin
- **Created**: 2026-12-30
- **Status**: Active

## Concept
As dusk settles over the mountain, Mirage Basin slows to a hush inside a quiet tree-skiing glade. Cool mint and pale chartreuse snow waves glow softly beneath a periwinkle-to-indigo sky while distant amber lift-tower beacons wink gently uphill. A solo skier threads smoothly between tall slender pines whose trunks sway lazily out of phase like underwater kelp.

## Visual Direction
- **Palette**: Luminous pastel-acid blue-hour ramp — deep twilight indigo sky `#232454` to soft periwinkle horizon `#5c6bc0`, pale mint snow crests `#98f0d8`, soft chartreuse-cream highlights `#e5ffba`, slate-periwinkle slopes `#5760a8`, deep violet shadows `#2d1f59`, dusty plum-indigo pine silhouettes `#1f1a42`, warm tangerine-amber lift beacons `#ff9f43` & `#ffd166`, and a crisp coral-cream skier silhouette.
- **Background**: Deep serene twilight sky occupying the upper ~24%, dotted sparingly with a few quiet drifting star-dots and a slender pale crescent sliver.
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed borderless; layered forest depth receding toward a glowing distant clearing at upper-center).
- **Texture / Effects**: Clean vector (`canvas_effect:` none, zero boil); subtle translucent amber halos around distant tower beacons and faint cool snow sheen bands.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: Shared `Series::MirageBasin` wavy terrain ribbon builder, swaying layered pine helper (built from curved tapered trunks + softly bending tiered needle silhouettes so they flex smoothly like kelp), tiny skier silhouette, and distant tower beacon nodes.
- **Layers / Systems**:
  - Indigo-to-periwinkle dusk sky with minimal pinprick stars and a quiet cream crescent moon.
  - Distant ridgeline with 2–3 tiny silhouetted lift towers capped by pulsing warm amber/tangerine beacon dots.
  - 5–6 glowing mint, chartreuse-cream, and slate-periwinkle snow wave bands rolling smoothly downward with calm deep-water periodicity.
  - Background pine silhouettes (soft periwinkle-violet) flexing gently out of phase.
  - Midground & foreground slender kelp-swaying pines framing a central clear skiing corridor.
  - Solo skier carving calmly along an S-shaped glade line through the clearing, leaving a fading pale-chartreuse ribbon trail that dissolves softly into the contour waves.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps). Calm integer-cycle oscillations (`1x`, `2x` per loop) for pines, beacon pulse, and skier traversal.
- **Interactivity / Audio**: None (silent ambient gallery loop compatible with live polyptych clock sync).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Twilight indigo-to-periwinkle sky, sparse static/twinkling stars, and tiny crescent moon.
  2. Distant snow ridge with warm amber lift-tower beacons and faint soft halos.
  3. Rolling mint/chartreuse/slate-periwinkle glade snow ribbons.
  4. Far-plane swaying pines (softly blended into the dusk atmosphere).
  5. Midground hero pines swaying out of phase like kelp, leaving a clear center corridor.
  6. Solo skier weaving smoothly down the corridor with a soft pale-chartreuse wake trail.
  7. Extreme-foreground edge pine trunks (partial dark silhouettes) framing depth without blocking the skier.
- **Architecture & determinism**: Requires `../../lib/studio` and `../../series/mirage-basin/shared` (`Series::MirageBasin`). Deterministic `::Random.new(143_004)`; combine `Asobi::Art` collections via `.reduce(:+)` / `.sum(Asobi.nothing)`.
- **Frame budget**: `12.0s * 30 = 360` frames.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 143-mirage-bluehour-glade --at 3.0 --force` and `--at 9.0 --force`
  - Framing & safe zones: Foreground framing pines keep the central weaving corridor open and readable; beacons sit comfortably below the top edge.
  - Contrast & effects: Pale mint/chartreuse waves and amber beacons glow harmoniously against deep indigo without clipping into harsh neon; opposite-leaning shadows are visible against the bright mint snow.
  - Loop seam: Verify `t = 0` and `t = 12.0` match seamlessly for kelp sway, counter-shadows, beacon pulses, waves, and skier position.

## Export Targets
- [x] Standalone HTML (`bin/export 143-mirage-bluehour-glade`)
- [x] Static SVG keyframe (`bin/export 143-mirage-bluehour-glade --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Final plate in `series/mirage-basin/`; closes the day arc in luminous blue hour while tying back visually to the dawn lift via distant tower beacons.
- Spec created via `series-grill`.
- v1 built & polished via `series-build` (hero skier centered at `t = 0`, balanced foreground pine heights, deeper counter-leaning violet shadows at `opacity: 0.36`).
- v1.1: removed cast tree shadows per user feedback, keeping clean glowing snow waves and kelp-swaying pines.
- v1.2: upgraded wake to cycling OKLab **Prismatic Slipstream** gradient ribbon (`Series::MirageBasin.gradient_ribbon`).
