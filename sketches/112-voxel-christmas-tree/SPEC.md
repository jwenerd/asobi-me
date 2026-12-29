# 112 — Voxel Christmas Tree

- **Slug**: `112-voxel-christmas-tree`
- **Collections**: Holiday, Motion
- **Created**: 2026-12-28
- **Status**: Spec Ready
- **Canvas / Paper**: `[270, 480]`

## Concept
A chunky, nostalgic voxel Christmas tree resting on a crisp square snow plinth with a tiny cluster of wrapped gifts, rendered from an elevated 45-degree orthographic camera that turns steadily through a full 360° turntable rotation. Set against a deep cozy midnight sky framed for vertical Reels, faceted flat-shaded evergreen blocks catch clean top-down lighting while glowing crimson, cyan, and warm-gold ornament cubes run a subtle 4-step quantized light chase spiraling up toward a glowing cube star. Tiny drifting pixel-square snowflakes fall seamlessly through the tall frame across a silent 12-second loop.

## Visual Direction
- **Palette**: Custom cozy midnight voxel palette with crisp 3-face flat shading (`top` / `left` / `right` value ramps derived via `Studio::Color.tint` / `Studio::Color.shade` or explicit hex steps):
  - Midnight Sky (`#0c1020`): deep vertical canvas background with subtle centered indigo radial halo (`#16203a`) behind the diorama
  - Evergreen Tiers (`#3c8c5b` lit top, `#276342` mid, `#18422d` shadow): alternating slightly varied pine greens across bough rows for readable voxel stepping
  - Trunk Bark (`#7a4f2d` top, `#5c3920` mid, `#3f2514` shadow)
  - Snow Plinth (`#f2f7fc` top, `#cbd8e6` left, `#99aec7` right) atop a grounded dark slate underside (`#334155` / `#1e293b` / `#131b29`)
  - Gift Cubes: Venetian crimson (`#d94352`) with gold ribbon (`#ffd166`), teal (`#2ec4b6`) with cream ribbon (`#f4f1de`), and amber (`#f59e0b`) with crimson ribbon (`#b91c1c`)
  - Light & Ornament Cubes: warm gold (`#ffd166`), holiday crimson (`#ff4d6d`), frosty cyan (`#38bdf8`), and soft mint (`#6ee7b7`) — stepping between dim resting tones and bright glowing active states during the spiral chase
  - Topper Star: luminous warm gold (`#ffe27a` / `#ffb703`) with pale core highlight (`#fff8dc`)
  - Pixel Snowflakes: crisp tiny squares in `#e2ecf7` / `#94a3b8` at tiered opacities for depth
- **Background**: `#0c1020` (deep cozy midnight)
- **Canvas / Paper**: `[270, 480]` (9:16 Reel preset; scales 4× to `1080×1920`). Keep the rotating voxel island, star topper, and plinth strictly inside Reel safe zones (`y` roughly `-130` to `+115`, diagonal plinth width inside `x` roughly `-96` to `+96`, clear of top `y < -168`, bottom `y > 134`, and right-edge lower UI rail `x > 85`).
- **Texture / Effects**: Crisp flat-shaded vector polygons (no heavy outlines or muddy blurs on voxel faces). Subtle hairline same-color strokes (`0.35px`) eliminate anti-aliasing gaps between adjacent cubes. Selective native `glowing` bloom on the star topper and actively lit spiral-chase ornament cubes only. Subtle `grain: true` optional (keep voxel edges razor sharp).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `VoxelRenderer` (pure-Ruby orthographic 45°-pitch projection engine): stores integer `[x, y, z]` voxels with role/color metadata, rotates around vertical `Y` axis, projects with `pitch = 45°`, culls back-facing quads, sorts visible faces back-to-front by camera depth, and emits flat-shaded `Asobi::Art` polygons with `Studio::Geometry.world_path(..., closed: true)`.
  - `TreeModel` (deterministic voxel builder):
    - Slate underside slab (`y = -1`, `9×9`) + crisp snow plinth (`y = 0`, `9×9`) with a few corner snow drift cubes (`y = 1`).
    - Trunk (`1×1`, `y = 1..2`) centered at `(0, y, 0)`.
    - Chunky stepped evergreen tiers (`y = 3..12`, ~10 voxels tall) tapering from a rounded `7×7` base tier through `5×5`, `3×3`, to a `1×1` crown spire so total height is ~14–15 voxels including plinth and star.
    - 3–4 tiny wrapped-gift cubes resting at `y = 1` on the snow base around the trunk.
    - Chunky cross/crystal voxel star topper (`y = 13..15`) sitting cleanly atop the crown.
    - Ornament & fairy-light cubes assigned an ascending spiral order index (`0...N`) for the chasing light animation.
  - `PixelSnowField` (deterministic background & foreground tiny square snowflakes): wrapped vertically modulo canvas height with integer cycle counts so `t = 0` matches `t = 1`.
- **Layers / Systems**:
  - Background: `#0c1020` midnight fill + soft deep-indigo halo behind the tree + distant dim pixel snowflakes.
  - Midground/Hero: orthographic 45°-angle rotating voxel diorama (slate base -> snow plinth -> gifts -> trunk -> foliage tiers -> ornaments -> glowing star topper), painter-sorted every frame.
  - Foreground: subtle selective glow halos for active chase lights & star topper + sparse closer pixel snowflakes drifting in front.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps):
  - Steady 360° turntable rotation (`yaw = t * Studio::Ease::TAU`).
  - Subtle **4-step quantized pixel-light chase** spiraling upward around the tree ornaments (using `Studio::Ease.frame_index(t, 360)` / `stepped_state` so the stepped chase advances crisply in discrete pixel beats and wraps cleanly across `360` frames).
  - Gentle periodic glow pulse on the voxel star topper (e.g. 6 cycles per loop).
  - Continuous looping pixel snowfall (integer vertical fall cycles per 12.0s loop).
- **Interactivity / Audio**: None (silent ambient loop ready for Reel / HTML / MP4 export).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Midnight backdrop (`#0c1020`) + soft centered radial ambient glow (`#16203a`) behind the diorama.
  2. Distant layer of tiny square pixel snowflakes (deterministic seed, slower fall rate).
  3. Depth-sorted rotating 3D voxel tree diorama (slate underside, snow plinth, snow drifts, wrapped gifts, bark trunk, stepped evergreen tiers, ornament cubes, lit chase cubes, star topper) viewed from 45° above.
  4. Selective glow layer for actively lit chase ornaments and the crown star topper.
  5. Sparse foreground pixel snowflakes drifting cleanly over the midnight void.
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"` and use `Studio::Ease` (`TAU`, `frame_index`, `stepped_state`), `Studio::Color` (`tint`, `shade`), and `Studio::Geometry` (`world_path`, `deg_to_rad`).
  - Use `::Random.new(SEED)` for deterministic snowflake coordinates/sizes and subtle evergreen color variation per voxel.
  - Combine `Asobi::Art` arrays with `.reduce(:+)` / `.sum(Asobi.nothing)` or `Studio.compose`.
  - Keep camera pitch fixed at `45.0°` (`cos(45°) = sin(45°) = √2 / 2`) with orthographic projection and proper face-normal culling (only render the 3 camera-facing sides of each visible voxel). Also optionally skip fully occluded interior faces (voxel neighbor check) so SVG size stays compact and fast across 360 frames!
  - Apply subtle directional shading across rotated face normals (keeping top faces brightest, left/right faces distinctly stepped in value so voxel geometry stays crisp at every yaw angle).
  - Use `show motion, on: "#0c1020", width: 270, height: 480` (or `Studio.sketch(width: 270, height: 480, bg: "#0c1020", ...)`).
- **Frame budget**: `12.0s * 30 fps = 360` frames (well within the `900`-frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe exports: `bin/export 112-voxel-christmas-tree --at 0 --force`, `--at 1.5` (45° corner diagonal check — widest silhouette), `--at 3.0` (90° side check), and `--at 6.0` (180° back check).
  - Framing & Reel safe zones: verify diagonal corner width fits cleanly inside `x ∈ [-96, 96]` and vertical height (plinth bottom to star glow) fits inside `y ∈ [-130, 115]`, clear of bottom/top/right UI overlays.
  - Occlusion & sorting: verify zero z-fighting or inside-out face sorting across all 4 quadrants (gifts, trunk, lower tiers, star topper).
  - Contrast & seams: verify 3-tone shading clearly separates top/left/right voxel faces, no visible white subpixel cracks between adjacent blocks, and glowing chase lights pop crisply against `#0c1020`.
  - Loop seam: verify `t = 0` matches `t = 12.0` (yaw, quantized light-chase step, star pulse, and snowfall positions wrap cleanly).

## Export Targets
- [x] Standalone HTML (`bin/export 112-voxel-christmas-tree`)
- [x] Static SVG keyframe (`bin/export 112-voxel-christmas-tree --at 1.5`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`.
- v1: Initial build implemented in `sketches/112-voxel-christmas-tree/sketch.rb` using pure-Ruby 45° orthographic voxel engine (`SCALE = 13.0`, `CENTER_Y = 46.0`), exact axis-aligned back-to-front traversal with neighbor occlusion culling, OKLab directional shading via `Studio::Color.lerp`, 36-light ascending spiral with 4-step quantized chase (`Studio::Ease.stepped_state`), 3D cross-star topper with pulsing glow, and deterministic two-layer looping pixel snowfall. Exported `112-voxel-christmas-tree.html` (1094.0 KB, 360 frames / 12.0s) plus SVG keyframes at `0s` (`74.8 KB`), `1.50s` (`96.4 KB`), `3.00s` (`73.3 KB`), and `6.00s` (`74.8 KB`). Note: environment ships Ruby 3.2.3 (`Gemfile` pins `~> 3.4.0`), so `ruby -c` and `bin/export` were run directly against user-installed `asobi-0.5.2`, `kramdown`, and `rouge`; run `bin/rubocop sketches/112-voxel-christmas-tree/sketch.rb` locally under Ruby 3.4.1 if desired.
- v2: Lowered camera pitch from `45.0°` to `25.0°` (`CENTER_Y = 66.0`, `SCALE = 13.0`) so the tree reads taller and less top-down while keeping the plinth and star glow balanced inside `[270, 480]` Reel safe zones. Anchored active chase-light glows once per visible light voxel (`vy + 0.15`) so lights pop evenly from the lower viewing angle. Re-exported HTML and keyframe SVGs.
- v3: Applied high-impact visual polish — vertical shaded ribbon bands + tiny top bow cap on wrapped gifts, cool ambient-occlusion contact shadows on snow plinth tiles beneath the tree skirt and gifts, 16 distant twinkling pixel stars in the upper 9:16 midnight negative space (`PixelStarField`), and 6 staggered seam-safe pixel sparkle specks around the star topper (`Studio::Ease.periodic_pulse`). Re-exported HTML and keyframe SVGs.
