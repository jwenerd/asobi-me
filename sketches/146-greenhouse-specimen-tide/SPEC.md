# 146 — Greenhouse Specimen Tide

- **Slug**: `146-greenhouse-specimen-tide`
- **Collections**: Botanical, Geometric & Fields, Voxel, Minimalist, Motion
- **Created**: 2026-12-30
- **Status**: Active

## Concept
A sunlit paper-craft companion to `144-spectrum-voxel-tide` and `145-obsidian-truchet-tide`: a framed `12×12` tray of warm linen-cream voxel cubes rises and falls in a calm diagonal sun-wave across an airy off-white conservatory ground. Inside each square sits a delicate botanical specimen—nested frames, four-petal rosettes, pressed twin leaves, and seed buds—rendered in monochrome deep forest-green, muted celadon, and pale cream that gently bloom open on sunlit crests and fold back into quiet buds in the troughs.

## Visual Direction
- **Palette (Botanical greenhouse monochrome)**:
  - Ground: airy off-white conservatory paper (`#f4f2eb`).
  - Cube tops: warm linen-cream (`#ebe8df` in troughs → `#faf8f2` on crests), lightly rimmed with hairline celadon edge detail (`#c7cebe`).
  - Cube front walls: soft sage-stone shade (`Studio::Color.shade` toward `#9aa68e`, `0.34`–`0.44`) with a delicate soft cast strip beneath the front edge (`#d7dcd0`) so the tray floats gently above the paper.
  - Botanical ink & pressed silhouettes: deep forest-green (`#2f4f3f`), moss (`#588157`), muted celadon (`#a3b18a`), and pale cream highlights (`#faf8f2`).
- **Background**: `#f4f2eb` (clean vector paper tones — no heavy canvas filter).
- **Canvas / Paper**: `[360, 360]` (1:1 square, framed `12×12` slab with balanced generous paper margins around all 4 sides; `CAM_PITCH: 66.0`, `CAM_YAW: 0.0`, `CAM_SCALE: 24.5`, `CAM_ORIGIN: [0.0, 10.0]`, `CELL_SIZE: 0.88`, `MIN_H: 0.55`, `MAX_H: 2.35`).
- **Texture / Effects**: None (clean crisp paper-craft vector geometry).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio::Voxel.camera`, `Studio::Color.lerp`, `Studio::Color.shade`, `Studio::Ease::TAU`, `Studio::Ease.apply`, `Studio::Geometry.arc_points`, `Studio::Geometry.rotate_points`, `Studio::Geometry.world_path`.
- **Layers / Systems**:
  - Soft subtle ambient tray shadow beneath the `12×12` footprint.
  - `12×12` (`144`) linen-cream variable-height voxel blocks sorted back-to-front row-by-row (`stroke: :none`, crisp soft front walls and delicate top-edge hairline rim).
  - Deterministic botanical specimen catalog (`::Random.new(146_001)`) assigning 4 distinct paper-craft motifs across the tray:
    1. `:quad_petal` (~35%) — 4-petal rosette that unfolds outward from a compact diamond bud into rounded forest/celadon petals with a cream pistil dot.
    2. `:fern_square` (~25%) — nested concentric square frame with diagonal cross-ticks and corner leaf buds that swell and open on crests.
    3. `:seed_star` (~20%) — 4-point pressed seed diamond rotating gently with elevation inside a delicate hairline celadon border.
    4. `:twin_leaf` (~20%) — paired symmetrical pressed leaves arching outward from a central stem, unfurling along the sun-wave.
  - **Motion coupling** (smooth coherent diagonal sun-wave using periodic integer temporal harmonics `1x`/`2x`, zero random phase jitter):
    - Elevation (`MIN_H..MAX_H`), nested inner-frame scale, petal bloom/uncurl factor (`0.0` closed → `1.0` open), subtle specimen rotation, and soft botanical ink shift (`#a3b18a` quiet troughs → `#2f4f3f` rich sunlit crests).
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps), pure ambient motion.
- **Interactivity / Audio**: None (pure ambient looping study).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Airy conservatory off-white paper ground (`#f4f2eb`).
  2. Soft subtle contact shadow under the `12×12` specimen tray.
  3. Back-to-front row-by-row `12×12` linen voxel cubes; each cube's front wall, top face, hairline bevel rim, and projected botanical specimen are emitted together so foreground raised blocks cleanly occlude cubes and specimens behind them.
- **Architecture & determinism**:
  - Use `::Random.new(146_001)` solely for each cell's fixed specimen type and base orientation (`0°`, `90°`, `180°`, `270°`).
  - Keep every motif strictly inside `±CELL_SIZE * 0.40` on the cube's top face (`y = height`) so nothing ever clips past a block edge even at peak bloom.
  - Pure integer temporal harmonics (`1x`, `2x` over `TAU * t`) ensure exact seamless loop closure.
- **Frame budget**: `12.0 * 30 = 360` frames (well under the `900`-frame cap); `144` cubes makes per-frame rendering fast and SVG exports crisp and lightweight.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 146-greenhouse-specimen-tide --at 0 --force`, `--at 3.0 --force`, `--at 6.0 --force`, `--at 9.0 --force`.
  - Framing & margins: verify even generous paper margins around all 4 sides of the `12×12` tray in `[360, 360]`.
  - Contrast & monochrome harmony: verify forest-green, moss, celadon, and cream specimens stay crisp and legible against linen cubes in both troughs and crests.
  - Occlusion & bloom containment: verify petals/buds stay inside their square frames and foreground raised cubes cleanly occlude blocks behind them.

## Export Targets
- [x] Standalone HTML (`bin/export 146-greenhouse-specimen-tide`)
- [x] Static SVG keyframe (`bin/export 146-greenhouse-specimen-tide --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as the sunlit botanical paper-craft counterpart to `144-spectrum-voxel-tide` and `145-obsidian-truchet-tide`.
- v1: Implemented `sketch.rb` with a framed `12×12` linen-cream voxel tray (`#ebe8df`→`#faf8f2`, sage-stone front walls toward `#9aa68e`, hairline `#c7cebe` bevel rim, soft `#d5dbce` tray shadow) on `#f4f2eb` conservatory paper (`CAM_PITCH: 66.0`, `CAM_YAW: 0.0`, `CAM_SCALE: 24.5`, `CELL_SIZE: 0.88`, `MIN_H: 0.55`, `MAX_H: 2.35`). Populated with 4 deterministic monochrome botanical motifs (`:quad_petal`, `:fern_square`, `:seed_star`, `:twin_leaf`) interleaved row-by-row for exact occlusion and animated by a `12.0s` (`360`-frame) diagonal sun-wave. Passed `bin/rubocop` (0 offenses after autocorrect) and headless `bin/export` (`--at 0`, `3.0`, and primary).
- v2: Visual polish pass — added subtle `0.55px` `#c4cbb9` top-face edge outlines and deepened sage-stone front walls (`#7e8b72`) for crisp row-1 and trough separation; redesigned `:twin_leaf` into two distinct V-angled pointed leaves on a lower petiole stem; inset `:fern_square` with slimmer corner buds; lifted trough scale/ink floors (`SAGE_LOW: #869878`) and pistil dots for even visual weight across all 4 specimens; centered `tray_shadow` symmetrically around the slab with slightly taller sculptural wave amplitude (`MAX_H: 2.70`, `CAM_SCALE: 23.8`).
