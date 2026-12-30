# 120 — Googie Starlight Sign

- **Slug**: `120-googie-starlight-sign`
- **Collections**: Desert, Space, Voxel, Print
- **Series**: Desert-Retro Googie 24-Hour Suite
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Part of a cohesive 4-print **Desert-Retro Googie** risograph gallery suite spanning a 24-hour desert arc, this **dusty sunset coral** square print showcases a cantilevered 1962 Space-Age motel sign towering over a speckled terrazzo hover-pad, stepped desert planter, and tiny chrome finned cruiser silhouette. Across an ultra-slow, meditative 16-second loop with subtle hand-pulled `boil: 6` print shimmer, the starburst topper breathes warmly while recessed sign bulbs drift through a soft sequential chase against a calm coral-to-mauve desert dusk.

## Visual Direction
- **Palette**: Dusty Sunset Coral Googie palette (OKLab shading toward deep espresso-plum `#251624`):
  - Gallery mat stock: `:cream` (`#F5EFE4`) via `Studio::Effects.risograph` (extra-wide `50px` border around a `260×260` print window)
  - Corner stamped seal: bottom-right geometric 4-point atomic starburst in dusty coral `#df644d`
  - Print window sky gradient bands: `#3c2440` (dusk mauve zenith) → `#7a3c50` (rose clay) → `#c45d50` (sunset coral) → `#e69168` (warm apricot horizon)
  - Terrazzo pad & plinth: warm sand concrete `#efe5d3` / `#d5c5ab` / `#9d8c78` with tiny coral/teal/espresso flecks (`box_decal` / top `quad`s)
  - Cantilevered Googie boomerang sign: turquoise enamel `#2aa8a3` / `#1e7e7d`, cream boomerang fin `#f7f1e3`, atomic coral arrow bar `#ee6348`
  - Warm glowing neon accents: butter-mustard bulbs & starburst crown `#f6cf55`, soft coral halo `#f28d6a`
  - Desert accents: muted sage-olive voxel prickly-pear cluster `#687e52` & low terracotta retaining wall `#c46244`
- **Background**: `:cream` (`#F5EFE4`) outer gallery mat; dusty sunset sky clipped cleanly inside `260×260` print window.
- **Canvas / Paper**: `[360, 360]` (`:square`, uniform `50px` extra-wide gallery mat with thin `#3a2634` hairline frame and small bottom-right stamped sunburst/starburst seal).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 12001)` — ultra-soft tactile risograph tooth with ~5 fps hand-pulled zine shimmer (`80` boil steps across `480` frames).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `Studio::Voxel` (`camera`, `scene`, `slab`, `pillar`, `wedge`, `box`, `prism`, `box_decal`, `ground_shadow`, `render(camera, sort: :aabb)`)
  - Locked 3/4 orthographic diorama (`pitch: 24.0°`, `yaw: 34.0°`, `scale: 16.5`, `origin: [0.0, 62.0]`)
  - Layered sunset sky backdrop + centered soft dusk sun-disc low behind the sign
  - Stamped bottom-right geometric starburst seal in the cream gallery mat
- **Layers / Systems**:
  1. Uncoated cream gallery mat (via `risograph` substrate) + print-window hairline border + corner seal.
  2. Clipped `260×260` layered sunset sky + subtle low setting sun halo.
  3. Grounded `Studio::Voxel` terrazzo pad (`slab`), terracotta planter wall, sage cactus blocks, tapered steel sign pylons (`pillar`), cantilevered boomerang blade (`wedge` + `box`), coral arrow (`wedge`), and starburst topper.
  4. Sequential warm neon bulb dots (`box_decal` / glowing cubes) along the boomerang edge + subtle breathing crown starburst pulse.
- **Motion / Loop duration**: `16.0s` seamless loop (`480` frames at 30 fps; exact multiple of `boil: 6` = `80` steps). Meditative slow neon bulb wave (`2` soft cycles), gentle starburst glow breathe (`4` cycles), and subtle drifting twilight dust band / horizon shimmer (`1` cycle).
- **Interactivity / Audio**: None (silent ambient gallery print).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Layered dusty sunset sky (`260×260` clipped window) + low soft apricot sun halo.
  2. Locked 3/4 `Studio::Voxel` diorama (`sort: :aabb`): terrazzo slab, recessed planter + terracotta curb, sage cacti, angled coral/turquoise Googie pylons, boomerang signboard, arrow fin, crown starburst.
  3. Warm glowing neon bulb overlays & subtle starburst pulse halo (kept restrained so screenprint ink stays rich).
  4. Outer cream mat margin, fine hairline window border, and bottom-right stamped coral starburst seal.
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"`; use `::Random.new(12_001)` for terrazzo flecks and subtle cactus variation.
  - Use `Studio::Ease` (`TAU`, `periodic_pulse`, `window`), `Studio::Color` (`lerp`, `tint`, `shade`), and `Studio::Geometry.world_path`.
  - Use `.reduce(:+)` / `.sum(Asobi.nothing)` or `Studio.compose(...)`.
- **Frame budget**: `16.0s * 30 fps = 480` frames (well within the `900`-frame `Asobi::Reel` cap; evenly divisible by `boil: 6`).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 120-googie-starlight-sign --at 4.0 --force` (peak neon chase) and primary `--force` export (`t = 0`).
  - Framing & mat balance: confirm `50px` cream mat is symmetrical, diorama silhouette stays cleanly inside the `260×260` window, and corner seal sits balanced bottom-right.
  - Contrast & risograph shimmer: confirm warm neon mustard/coral bulbs read crisply against sunset sky and `grain: 0.16` preserves smooth dark plum shadows.
  - Loop seam: verify periodic neon chase and sun halo wrap cleanly between `t = 0` and `t = 16.0`.

## Export Targets
- [x] Standalone HTML (`bin/export 120-googie-starlight-sign`)
- [x] Static SVG keyframe (`bin/export 120-googie-starlight-sign --at 4.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as Print 1 of 4 in the **Desert-Retro Googie 24-Hour Suite** (`120` dusty sunset, `121` baked noon peach, `122` deep twilight indigo, `123` bright turquoise morning).
- v1: Initial build using `Studio::Voxel` terrazzo pad, planter, cacti, finned cruiser, Googie marquee sign, and `Studio::Effects.risograph(..., boil: 6)`.
- v2: Visual polish after inspecting 2× PNG keyframe — zoomed camera (`scale: 18.6`, `origin: [2.0, 74.0]`), lifted coral arrow clear above the cactus planter, and enlarged neon marquee bulbs (`span_u: 0.105, span_v: 0.30`).
