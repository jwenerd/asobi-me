# 123 — Hydroponic Dome Colony

- **Slug**: `123-hydroponic-dome-colony`
- **Collections**: Desert, Space, Voxel, Print
- **Series**: Desert-Retro Googie 24-Hour Suite
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Part of the cohesive 4-print **Desert-Retro Googie** risograph gallery suite, this **bright turquoise morning** square print presents a sunken mid-century desert terrace housing stepped translucent geodesic domes, crisp white concrete walkways, and geometric pastel-sage hydroponic crop rows nestled into warm sandstone earth. Across an ultra-slow, meditative 16-second loop with subtle `boil: 6` print shimmer, soft morning light breathes across the glass domes while gentle aqua irrigation pulses ripple quietly through the terraced beds.

## Visual Direction
- **Palette**: Bright Turquoise Morning Googie palette (OKLab shading toward cool teal-slate `#264952`):
  - Gallery mat stock: `:cream` (`#F5EFE4`) via `Studio::Effects.risograph` (extra-wide `50px` border around a `260×260` print window)
  - Corner stamped seal: bottom-right geometric dome/horizon seal in bright turquoise `#2dbab5`
  - Print window morning sky: `#2ea8a8` (crisp turquoise zenith) → `#6fd1cb` (bright aqua mid-sky) → `#bce9e1` (airy seafoam mist) → `#f7efe0` (morning cream horizon)
  - Sunken desert earth & sandstone rim: warm sand `#e8cca8`, soft clay `#d48f68`, sunlit cream concrete walkways `#f7f2e8`
  - Hydroponic crop terraces: avocado sage `#7b9c4e`, fresh mint-sprout `#9cc27c`, muted coral planter accents `#e87a5b`, gleaming aqua irrigation channels `#45c7c2`
  - Stepped voxel geodesic domes: crisp translucent turquoise glass (`opacity: 0.42–0.60`, `#7de8e2` / `#38b8b5`) framed by delicate porcelain white structural rings (`#f8f5ec`)
  - Tiny morning accent: slender white weather-vane / solar dish tower `#f2ece0` with butter-gold dish tip `#f4ca4d`
- **Background**: `:cream` (`#F5EFE4`) outer gallery mat; bright turquoise morning sky clipped cleanly inside `260×260` print window.
- **Canvas / Paper**: `[360, 360]` (`:square`, uniform `50px` extra-wide gallery mat with thin `#235356` hairline frame and small bottom-right stamped turquoise seal).
- **Texture / Effects**: `Studio::Effects.risograph(misregistration: 0.24, grain: 0.16, ink_bleed: 0.14, stock: :cream, paper_aging: 0.20, boil: 6, seed: 12301)` — ultra-soft tactile risograph tooth with ~5 fps hand-pulled zine shimmer (`80` boil steps across `480` frames).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `Studio::Voxel` (`camera`, `scene`, `slab`, `box`, `prism`, `pillar`, `wedge`, `render(camera, sort: :aabb)`)
  - Locked 3/4 isometric sunken diorama slice (`pitch: 27.0°`, `yaw: 36.0°`, `scale: 17.0`, `origin: [0.0, 52.0]`)
  - Stepped sunken sandstone basin containing recessed crop-row beds, central cream walkway cross, aqua irrigation channels, one large primary tiered glass `prism` dome + two smaller companion domes, and a slender Googie solar dish tower
- **Layers / Systems**:
  1. Uncoated cream gallery mat + hairline window border + bottom-right stamped turquoise seal.
  2. Clipped `260×260` bright turquoise-to-cream morning sky + soft pale morning sun glow high upper-left.
  3. Grounded `Studio::Voxel` sunken colony slice: outer clay/sandstone rim, inner recessed crop terraces (sage/mint rows), white concrete walkway bridges, and shimmering aqua water channel tiles.
  4. Hero translucent stepped `prism` geodesic domes (drawn over the crops so foliage peeks cleanly through the glass!) + tiny morning solar antenna tower + delicate mist/vent puffs rising very slowly.
- **Motion / Loop duration**: `16.0s` seamless loop (`480` frames at 30 fps; divisible by `boil: 6`). Ultra-slow rhythmic irrigation wave rippling gently down the aqua channel tiles (`2` calm passes), barely breathing morning light opacity shimmer across the translucent glass domes (`2` cycles), subtle slow dish tilt (`1` cycle), and soft fading vent-steam puffs above the main dome crown.
- **Interactivity / Audio**: None (silent ambient gallery print).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Bright turquoise morning gradient sky (`260×260` clipped window) + pale cream upper-left morning sun glow.
  2. Sunken `Studio::Voxel` colony slab (`sort: :aabb`): outer sandstone retaining wall, recessed earth floor, terraced sage/mint crop rows, white walkways, and animated aqua irrigation channel tiles.
  3. Translucent stepped `prism` glass domes (primary + 2 smaller domes) with subtle white top rings + delicate Googie solar dish tower.
  4. Very subtle, restrained rising steam wisps above the primary dome vent + outer cream gallery mat, fine border, and bottom-right stamped turquoise dome seal.
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"`; use `::Random.new(12_301)` for subtle crop height/color variation.
  - Use `Studio::Ease` (`TAU`, `periodic_pulse`, `lerp`), `Studio::Color.lerp`, and `Studio::Voxel::Scene` (`sort: :aabb`, honoring translucent dome `opacity:`).
- **Frame budget**: `16.0s * 30 fps = 480` frames (well within the `900`-frame `Asobi::Reel` cap; evenly divisible by `boil: 6`).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 123-hydroponic-dome-colony --at 4.0 --force` (mid irrigation ripple & vent puff) and primary `--force` export (`t = 0`).
  - Framing & mat balance: confirm `50px` cream mat matches `120–122` exactly, colony sits balanced inside `260×260`, and dome tops clear the upper border comfortably.
  - Contrast & transparency: verify green crop beds read cleanly through the translucent turquoise `prism` domes and crisp morning colors feel airy rather than washed out under `risograph` multiply.
  - Loop seam: verify irrigation ripple, dome shimmer, dish tilt, and vent wisps wrap cleanly at `t = 16.0`.

## Export Targets
- [x] Standalone HTML (`bin/export 123-hydroponic-dome-colony`)
- [x] Static SVG keyframe (`bin/export 123-hydroponic-dome-colony --at 4.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as Print 4 of 4 in the **Desert-Retro Googie 24-Hour Suite** (`120` dusty sunset, `121` baked noon peach, `122` deep twilight indigo, `123` bright turquoise morning).
- v1: Initial build using layered `Studio::Voxel` sunken crop terraces + translucent stepped `prism` geodesic domes, rippling aqua channels, solar tower, and rising mist puffs with `Studio::Effects.risograph(..., boil: 6)`.
- v2: Visual polish after inspecting 2× PNG keyframe — zoomed camera (`scale: 18.8`, `origin: [0.0, 62.0]`) and crisped translucent dome structural outlines (`stroke_width: 0.60`).
