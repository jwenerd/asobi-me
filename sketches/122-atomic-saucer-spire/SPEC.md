# 122 — Atomic Saucer Spire

- **Slug**: `122-atomic-saucer-spire`
- **Collections**: Desert, Space, Voxel, Print, Motion
- **Series**: Desert-Retro Googie 24-Hour Suite
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Part of the cohesive 4-print **Desert-Retro Googie** risograph gallery suite, this **deep twilight indigo + warm neon** square print centers a soaring cantilevered Space-Age saucer tower above a dark stepped desert mesa pad. Across an ultra-slow, meditative 16-second loop with subtle `boil: 6` print shimmer, the tower orbits gently through a full 360° turntable while a miniature ring-shuttle drifts serenely around the observation deck beneath warm glowing turquoise, coral, and butter-gold beacons.

## Visual Direction
- **Palette**: Deep Twilight Indigo & Warm Neon Googie palette (OKLab shading toward void indigo `#0d1024`):
  - Gallery mat stock: `:cream` (`#F5EFE4`) via `Studio::Effects.risograph` (extra-wide `50px` border around a `260×260` print window)
  - Corner stamped seal: bottom-right geometric ringed-atom seal in twilight gold `#f0c44b`
  - Print window twilight sky: `#141935` (deep indigo zenith) → `#1f244c` (midnight violet-blue) → `#382854` (dusk plum band) → `#633753` (low desert horizon glow)
  - Desert mesa pedestal: dark sienna-plum `#4d2d3d`, muted terracotta rim `#7d4349`, charcoal underside `#1b152a`
  - Atomic tower architecture: warm moonlight porcelain `#e8e3d9` / `#b6b3c2`, chrome-slate ribs `#4e5c78`, flared `prism` observation saucer with glowing turquoise window band `#47d7cf`
  - Warm neon & beacon accents: coral-orange ring rim `#f46f4e`, butter-gold spire beacon & tiny orbit shuttle `#f8d45c`, subtle pixel star specks in `#f6edd7`
- **Background**: `:cream` (`#F5EFE4`) outer gallery mat; deep twilight indigo print window clipped to `260×260`.
- **Canvas / Paper**: `[360, 360]` (`:square`, uniform `50px` extra-wide gallery mat with thin `#1f2440` hairline frame and small bottom-right stamped seal).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 12201)` — ultra-soft tactile risograph tooth with ~5 fps hand-pulled zine shimmer (`80` boil steps across `480` frames).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `Studio::Voxel` (`camera`, `scene`, `prism`, `pillar`, `slab`, `box`, `wedge`, `render(camera, sort: :aabb)`)
  - Slow hypnotic orthographic turntable (`yaw = 30.0 + 360.0 * t`, gentle breathing `pitch = 19.0 + 3.0 * Math.sin(TAU * t)`, `scale: 15.6`, `origin: [0.0, 74.0]`)
  - Tiered desert mesa base (`prism` / `slab`), 3 angled Googie support fins (`wedge`), slender central elevator core (`pillar`), multi-tier cantilevered saucer deck (`prism` discs with turquoise glass band), tapered upper mast, and crown beacon cube
  - Tiny voxel shuttle orbiting cleanly around the outer saucer deck (`radius`, phase offset synced to loop)
- **Layers / Systems**:
  1. Uncoated cream gallery mat + hairline border + bottom-right stamped ringed-atom seal.
  2. Clipped `260×260` twilight indigo sky gradient + sparse twinkling cream/gold pixel stars + subtle plum halo ring behind the saucer deck.
  3. Rotating 3D `Studio::Voxel` desert mesa pad, Googie finned legs, central spire, cantilevered saucer deck, mast, and crown beacon.
  4. Orbiting miniature shuttle cube + restrained warm glowing beacon pulse at the spire tip & glowing turquoise window strip.
- **Motion / Loop duration**: `16.0s` seamless loop (`480` frames at 30 fps; divisible by `boil: 6`). One serene 360° tower orbit, `1` gentle pitch breath, `2` leisurely ring-shuttle laps around the observation saucer, and slow pulsing crown beacon (`4` cycles) plus subtle star twinkle.
- **Interactivity / Audio**: None (silent ambient gallery print).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Twilight indigo gradient sky (`260×260` clipped window) + deterministic twinkling stars + soft radial halo.
  2. Rotating `Studio::Voxel` tower (`sort: :aabb`): dark mesa pedestal, 3 cantilevered support buttresses, central shaft, flared porcelain saucer deck with turquoise window band, upper observation pod, antenna mast, crown beacon, and orbiting shuttle.
  3. Restrained warm beacon glow at spire crown + turquoise deck glint.
  4. Outer cream gallery mat, fine border, and bottom-right stamped gold ringed-atom seal.
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"`; use `::Random.new(12_201)` for background pixel stars.
  - Use `Studio::Ease` (`TAU`, `periodic_pulse`), `Studio::Geometry.polar_point`, and `Studio::Voxel::Scene` (`sort: :aabb`).
  - Keep vertical height (mesa bottom to crown beacon glow) balanced inside the `260×260` window across all yaw angles.
- **Frame budget**: `16.0s * 30 fps = 480` frames (well within the `900`-frame `Asobi::Reel` cap; evenly divisible by `boil: 6`).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 122-atomic-saucer-spire --at 4.0 --force` (90° orbit check) and `--at 0` primary export.
  - Framing & rotation: verify zero clipping at top spire tip or bottom mesa edge across turntable angles and clean `50px` cream mat.
  - Contrast & risograph shimmer: verify deep indigo stays velvet-rich at `grain: 0.16` while turquoise window band, coral trim, and butter-gold beacon glow warmly.
  - Loop seam: verify `yaw`, `pitch`, shuttle orbit angle, beacon pulse, and star twinkle wrap cleanly at `t = 16.0`.

## Export Targets
- [x] Standalone HTML (`bin/export 122-atomic-saucer-spire`)
- [x] Static SVG keyframe (`bin/export 122-atomic-saucer-spire --at 4.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as Print 3 of 4 in the **Desert-Retro Googie 24-Hour Suite** (`120` dusty sunset, `121` baked noon peach, `122` deep twilight indigo, `123` bright turquoise morning).
- v1: Initial build using `Studio::Voxel` 360° turntable saucer spire, mesa pedestal, glowing turquoise glass band, pulsing beacon, and circling miniature shuttle with `Studio::Effects.risograph(..., boil: 6)`.
- v2: Visual polish after inspecting 2× PNG keyframe — extended upper chrome buttress ribs cleanly up to the saucer underside (`height: 2.63`) and aligned radial offsets (`1.30` → `1.16`), plus widened shuttle orbit (`radius: 4.35`).
