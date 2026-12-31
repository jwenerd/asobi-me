# 145 — Obsidian Truchet Tide

- **Slug**: `145-obsidian-truchet-tide`
- **Collections**: Geometric & Fields, Voxel, Minimalist, Motion
- **Created**: 2026-12-30
- **Status**: Active

## Concept
An inverted-polarity companion to `144-spectrum-voxel-tide`: a full-bleed `16×16` slab of matte dark obsidian voxel cubes rises and falls in a smooth, coherent breathing tide while glowing Bauhaus/Truchet linework—quarter-arcs, diagonals, and subtle half-circle accents—lives on top of every square. Colored across the full polar spectrum wheel with a feathered white-pastel center, the motifs smoothly rotate and breathe in stroke thickness with elevation, weaving shifting luminous macro-paths across the dark sculpted blocks against a void-black ground.

## Visual Direction
- **Palette**:
  - **Cubes (matte obsidian)**: dark charcoal-ink top face subtly lifting with height (`#14161e` in troughs → `#232734` on crests), shaded front walls via `Studio::Color.shade` (`0.42` / `0.68` toward `#05060b`).
  - **Truchet ribbons (full spectrum wheel)**: mapped per cell using `Studio::Color.hsv_to_hex(hue, sat, val)` matching the reference wheel (red top `0°`, yellow right-top, green right-bottom, cyan bottom, blue left-bottom, magenta left-top, soft feathered white-pastel core via `:smoothstep`), with subtle bounded hue drift damped near the center so every color stays visible on every frame.
- **Background**: `Studio::Palettes.bg(:void)` (`#000000`) with `stroke: :none` and clean uniform inter-cube void gaps (`CELL_SIZE: 0.89`).
- **Canvas / Paper**: `[360, 360]` (1:1 square, full-bleed `16×16` edge-to-edge layout; `CAM_PITCH: 70.0`, `CAM_YAW: 0.0`, `CAM_SCALE: 20.8`, `CAM_ORIGIN: [0.0, 9.5]`, `CAM_LIGHT: [-0.25, 0.92, 0.28]`).
- **Texture / Effects**: Crisp subtle glow on the spectrum Truchet ribbons using a tight, translucent wider under-stroke (avoids heavy blur bleed across the dense `16×16` grid and renders cleanly at high fps in both Canvas 2D and SVG). No outer voxel outlines or whole-canvas effects.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio::Voxel.camera`, `Studio::Voxel.scene`, `Studio::Voxel::Scene#face_projector` (or direct top-face plane projection), `Studio::Color.hsv_to_hex`, `Studio::Color.shade`, `Studio::Ease::TAU`, `Studio::Ease.apply`, `Studio::Geometry.arc_points`, `Studio::Geometry.world_path`.
- **Layers / Systems**:
  - `16×16` (`256`) matte obsidian variable-height voxel columns (`MIN_H: 0.65`, `MAX_H: 2.40`) sorted cleanly back-to-front (`sort: :depth`).
  - Per-cell deterministic Bauhaus/Truchet tile catalog (`::Random.new(145_001)`):
    - ~75% classic double quarter-arcs (connecting adjacent edge midpoints to weave flowing macro-paths)
    - ~15% diagonal / double-diagonal slashes
    - ~10% Bauhaus half-circle / minimal corner-dot accents
  - **Motif coupling to breathing cluster wave** (smooth coherent `w1`/`w2`/`w3` harmonics with integer `1x`/`2x` temporal cycles — no uncorrelated per-cell phase jitter):
    - **Elevation**: `MIN_H..MAX_H` (`0.65..2.40`).
    - **Rotation**: smooth elevation-driven continuous angular drift around each tile's base `90°` orientation (scaled cleanly inside each top face square with clipped/inset bounds so curves never overhang off a voxel edge).
    - **Ribbon weight**: stroke width breathes thicker on crests (`~2.1px`–`2.5px`) and finer in troughs (`~0.85px`–`1.1px`), paired with a slightly wider low-opacity under-stroke (`~1.9x–2.3x` width, `0.22–0.32` opacity) for a tight, controlled neon glow.
    - **Color breath**: gentle brightness lift (`0.84` → `1.0`) and damped `±16°` local hue drift weighted by radial saturation.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps), pure ambient motion.
- **Interactivity / Audio**: None (pure ambient looping study).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Void black background (`#000000`).
  2. Back-to-front sorted `16×16` obsidian voxel boxes (for each row back-to-front: draw the cube's shaded front wall + obsidian top face, then immediately draw its projected glowing Truchet motif so taller foreground cubes naturally occlude cubes behind them without floating motif artifacts!).
     - *Important rendering rule*: interleaving each cube's motif right after its own top face ensures a motif on row `r - 1` can never paint over a raised cube on row `r`.
- **Architecture & determinism**:
  - Use `::Random.new(145_001)` solely for each cell's fixed base Truchet type and base quarter-turn orientation (`0`, `90`, `180`, `270`).
  - Reuse `Studio::Color.hsv_to_hex`, `Studio::Color.shade`, `Studio::Ease::TAU`, `Studio::Ease.apply`, `Studio::Geometry.arc_points`, and `Studio::Geometry.world_path`.
  - Keep `t` normalized in `[0, 1)` over `duration: 12.0` with integer temporal frequencies (`1x`, `2x`) for exact loop seam closure.
  - Project motif points directly onto each cube's top face (`y = height`, `x/z` scaled inside `±CELL_SIZE * 0.5`) so arcs foreshorten at exact `CAM_PITCH: 70.0` perspective and stay locked to the top surface as blocks rise and fall.
- **Frame budget**: `12.0 * 30 = 360` frames (well under the `900`-frame cap); ~`512` cube faces + ~`700–1000` crisp motif paths per frame.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 145-obsidian-truchet-tide --at 0 --force`, `--at 3.0 --force`, `--at 6.0 --force`, `--at 9.0 --force`.
  - Occlusion check: confirm foreground raised cubes cleanly cover background cubes *and* their Truchet motifs.
  - Containment: verify motif arcs/diagonals never spill awkwardly outside a cube's top face boundaries.
  - Spectrum & glow legibility: confirm all wheel hues + soft white core stay simultaneously legible and the glow feels crisp without muddying adjacent `16×16` cells.
  - Framing: confirm clean even margin inside `[360, 360]` with zero clipping.

## Export Targets
- [x] Standalone HTML (`bin/export 145-obsidian-truchet-tide`)
- [x] Static SVG keyframe (`bin/export 145-obsidian-truchet-tide --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`, building directly on the `v2` smoothness/geometry foundation of `144-spectrum-voxel-tide`.
- v1: Implemented `sketch.rb` with an inverted-polarity `16×16` matte obsidian voxel slab (`CUBE_LOW: #151720` → `CUBE_HIGH: #242936`, front walls shaded `0.58` toward `#05060b`, `stroke: :none`, `CELL_SIZE: 0.89`, `MIN_H: 0.65`, `MAX_H: 2.40`) and glowing full-spectrum Bauhaus/Truchet ribbons (`:arcs` ~75%, `:diag` ~15%, `:accent` ~10%) interleaved row-by-row right after each cube's top face for exact occlusion. All motif geometry fits within the inscribed circle (`r <= 1.0`) so continuous elevation-driven rotation (`±45°`) never clips outside a cube face. Passed `bin/rubocop` (0 offenses) and headless `bin/export` (`--at 0`, `3.0`, and primary).
- v2: Visual polish pass — reduced white core washout (pastel saturation floor `0.16`, gentler crest tint `elev * 0.09 * sat_weight`), lifted outer perimeter brightness (`val: 0.94..1.0`, `core_w: 1.05..2.15`), lifted obsidian values (`#1b1f2b` → `#2c3244`) with a subtle `0.55px` front-top specular rim (`#5e6a87`), tightened `MOTIF_R` (`0.41`), `glow_w` (`1.85×`), and `:accent` dot halo (`1.45×`) so glows stay crisp inside each cube face, and eased `CAM_SCALE` to `20.2` for balanced margins.
