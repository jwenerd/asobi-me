# 149 — Mirage Sand Dunes

- **Slug**: `149-mirage-sand-dunes`
- **Collections**: Winter, Psychedelic, Surreal, Motion, Colorado
- **Created**: 2027-01-01
- **Status**: Active

## Concept
Great Sand Dunes National Park after an early frost: sweeping scalloped S-curve dune crests rimmed with thin buttercream snow, backed by the jagged Sangre de Cristo mountains under a crisp late-afternoon sky. Nestled impossibly low inside the valley trough, a flat pastel lenticular cloud drifts lazily while casting its violet shadow *upward* across the sunlit dune face.

## Visual Direction
- **Palette**: Late-afternoon bridge between **Chapter 2 — Midday** (`141`) and **Chapter 3 — Alpenglow** (`142`): sky `#9ec0ff` → `#cabcf4` → `#ffd6c4` → `#ffb898`; shaded dune faces `#b8d2ff`, `#9ae8ce`, `#785ec0`; sunlit frosted dune crests `#fff4d4`, `#ffb1a1`, `#ff9575`; Sangre de Cristo peaks `#4e2e75` / `#633a85`; cloud shadow `#493f8a`.
- **Background**: Soft lilac-to-apricot late-afternoon sky bands across the upper ~32% framing crisp jagged alpine peaks behind the sweeping dunes.
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed borderless; diagonal sweeping S-curve dune ridges fill the lower 68%).
- **Texture / Effects**: Clean vector (`canvas_effect:` none, zero boil); crisp two-tone sunlit/shaded dune split curves and a translucent upward-drifting cloud shadow ribbon.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Series::MirageBasin` (`sky_bands`, `terrain_ribbon`, `contour_band`, `cloud_wisp`, `wobbly_sun`) + S-curve sharp-crested dune ridge builder (`Studio::Geometry.world_path`).
- **Layers / Systems**:
  - Late-afternoon lilac-to-apricot sky + tiny pale high sun halo.
  - Jagged Sangre de Cristo range silhouette with thin buttercream snow rim lines.
  - 5 overlapping frosted dune bodies split into sunlit warm peach-cream and cool aqua-violet shadow faces, gently rippling like liquid silk.
  - Low-hovering flat lenticular cloud nestled between midground dunes + translucent violet shadow band climbing subtly *up* the sunlit foreground ridge face.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps); smooth integer-cycle harmonic drift.
- **Interactivity / Audio**: None (silent ambient gallery loop compatible with live polyptych clock sync).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Late-afternoon sky bands and high subtle sun halo.
  2. Distant Sangre de Cristo mountain silhouette with snow rim highlights.
  3. Overlapping midground dune ridges (two-tone shaded/sunlit split faces).
  4. Low hovering lenticular cloud tucked inside the midground trough.
  5. Foreground S-curve frosted dune crest + drifting upward violet cloud shadow.
- **Architecture & determinism**: Requires `../../series/mirage-basin/shared` (`Series::MirageBasin`). Deterministic `::Random.new(150_003)`. Combine `Asobi::Art` collections with `.reduce(Asobi.nothing, :+)`.
- **Frame budget**: `12.0s * 30 = 360` frames.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 149-mirage-sand-dunes --at 0 --force` and `--at 6.0 --force`
  - Framing & safe zones: Dune curves bleed cleanly past left, right, and bottom edges with zero gaps during ripple peaks.
  - Contrast & effects: Crisp crest split lines keep dunes sculptural and immediately readable as sand dunes dusted with snow.
  - Loop seam: Verify `t = 0` and `t = 12.0` align cleanly on dune ripple phase, cloud hover, and upward shadow drift.

## Export Targets
- [x] Standalone HTML (`bin/export 149-mirage-sand-dunes`)
- [ ] Static SVG keyframe (`bin/export 149-mirage-sand-dunes --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Standalone companion to `series/mirage-basin/` (`140–143`), bridging Midday and Alpenglow palettes. Renumbered from `150`.
- v2 polish: silkier small sun curve, Sangre de Cristo facet ribs, and soft linked violet upward cloud shadow above the purple lip.
