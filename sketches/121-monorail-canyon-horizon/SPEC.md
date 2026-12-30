# 121 — Monorail Canyon Horizon

- **Slug**: `121-monorail-canyon-horizon`
- **Collections**: Desert, Space, Voxel, Print
- **Series**: Desert-Retro Googie 24-Hour Suite
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Part of the cohesive 4-print **Desert-Retro Googie** risograph gallery suite, this **baked noon peach** square print gazes down a low monumental desert canyon sculpted from stepped terracotta voxel mesas and spanned by a sweeping chrome-and-white Space-Age monorail beam. Across an ultra-slow, meditative 16-second loop with gentle `boil: 6` print shimmer, a sleek atomic monorail train glides leisurely along the elevated track beneath a flat bleached-gold desert sun and pale sunlit sky.

## Visual Direction
- **Palette**: Baked Noon Peach Desert Googie palette (OKLab shading toward warm sienna-espresso `#4a251c`):
  - Gallery mat stock: `:cream` (`#F5EFE4`) via `Studio::Effects.risograph` (extra-wide `50px` border around a `260×260` print window)
  - Corner stamped seal: bottom-right geometric arched-sun seal in baked peach-terracotta `#df7f55`
  - Print window sky bands: `#98cbd0` (bleached high-noon aqua zenith) → `#d4e0d8` (hazy desert horizon) → `#f2c6a6` (baked peach glow) → `#f7dfc4` (sun-bleached haze)
  - Stepped mesa canyon: layered sandstone terracotta `#df7b4d`, burnt sienna `#bc5736`, sunlit peach `#f0b082`, warm ochre cap `#e7be6d`
  - Elevated monorail guideway: crisp porcelain white `#f7f2e8`, muted chrome slate `#6c838a`, slim tapered concrete pylons `#d9ccb8`
  - Monorail train: streamlined white fuselage `#fcf8f0`, atomic coral racing stripe `#ee6348`, turquoise wraparound cockpit glass `#35b2ab`
  - Minimalist flat noon sun-disc: pale butter-gold `#f8df83` high above the mesa rim
- **Background**: `:cream` (`#F5EFE4`) outer gallery mat; baked noon sky clipped cleanly inside `260×260` print window.
- **Canvas / Paper**: `[360, 360]` (`:square`, uniform `50px` extra-wide gallery mat with thin `#513128` hairline frame and small bottom-right stamped seal).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 12101)` — ultra-soft tactile risograph tooth with ~5 fps hand-pulled zine shimmer (`80` boil steps across `480` frames).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `Studio::Voxel` (`camera`, `scene`, `box`, `slab`, `pillar`, `wedge`, `render(camera, sort: :aabb)`)
  - Low monumental mild-perspective camera (`pitch: 11.0°`, `yaw: 0.0°`, `scale: 18.5`, `perspective: 28.0`, `origin: [0.0, 58.0]`)
  - Stepped flanking mesa canyon arrays receding into hazy peach horizon depth (`Studio::Color.lerp` toward `#f2c6a6`)
  - Elevated monorail track spanning smoothly across the midground canyon + multi-car voxel train (3–4 linked `box`/`wedge` cars) crossing leisurely along `x`
- **Layers / Systems**:
  1. Uncoated cream gallery mat + hairline window border + bottom-right geometric seal.
  2. Clipped `260×260` baked noon aqua-to-peach sky + high pale butter-gold sun-disc + subtle drifting flat desert cloud ribbons.
  3. Distant receding mesa silhouettes and canyon floor strata fading into warm peach atmospheric haze.
  4. Midground flanking terracotta voxel mesas + tapered Googie concrete pylons + elevated white monorail beam.
  5. Hero animated streamlined monorail train gliding smoothly from left to right across the canyon span (entering/exiting cleanly beyond the clipped `260×260` window edge so loop wraps seamlessly!).
- **Motion / Loop duration**: `16.0s` seamless loop (`480` frames at 30 fps; divisible by `boil: 6`). One unhurried, meditative monorail crossing (`t ∈ [0.12, 0.88]` across frame, entering/clearing smoothly), barely perceptible flat cloud drift (`1` cycle), and soft subtle shimmer across the canyon sun halo.
- **Interactivity / Audio**: None (silent ambient gallery print).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Layered high-noon aqua-to-peach sky (`260×260` clipped window), pale sun-disc, and 2 ultra-calm drifting flat clouds.
  2. Distant canyon ridge silhouettes + receding voxel canyon floor with peach atmospheric distance fade.
  3. Flanking stepped terracotta voxel mesas (`sort: :aabb`) + slender white concrete monorail pylons + elevated guideway girder.
  4. Animated 4-car streamlined white/coral/turquoise monorail train riding cleanly atop the girder, clipped cleanly at window edges.
  5. Outer cream gallery mat, fine border, and bottom-right stamped peach seal.
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"`; use `::Random.new(12_101)` for subtle mesa block stepping and distant haze strata.
  - Use `Studio::Ease` (`TAU`, `lerp`, `in_out_sine`), `Studio::Color.lerp` for atmospheric peach depth fade, and `Studio::Geometry.world_path`.
  - Keep `scene.render` cleanly sorted with zero z-fighting between train cars, beam, and canyon walls.
- **Frame budget**: `16.0s * 30 fps = 480` frames (well within the `900`-frame `Asobi::Reel` cap; evenly divisible by `boil: 6`).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 121-monorail-canyon-horizon --at 8.0 --force` (monorail centered mid-canyon) and primary `--force` export (`t = 0`, peaceful empty bridge).
  - Framing & perspective: confirm strong canyon depth funnel, unobstructed train silhouette against peach sky/distant haze, and even `50px` cream mat.
  - Contrast & risograph shimmer: verify white porcelain train and coral stripe pop cleanly against bleached aqua/peach sky with subtle `grain: 0.16`.
  - Loop seam: verify train exits completely beyond the clipped edge before `t = 1.0` so `t = 0` matches `t = 16.0`.

## Export Targets
- [x] Standalone HTML (`bin/export 121-monorail-canyon-horizon`)
- [x] Static SVG keyframe (`bin/export 121-monorail-canyon-horizon --at 8.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as Print 2 of 4 in the **Desert-Retro Googie 24-Hour Suite** (`120` dusty sunset, `121` baked noon peach, `122` deep twilight indigo, `123` bright turquoise morning).
- v1: Initial build using `Studio::Voxel` mild-perspective terracotta mesa canyon, concrete pylons, elevated beam, and 4-car streamlined monorail crossing with `Studio::Effects.risograph(..., boil: 6)`.
- v2: Visual polish after inspecting 2× PNG keyframe — switched canyon/train stroke mode to `:self` (`stroke_width: 0.22`) to eliminate faint perspective edge whiskers on mesa rims.
