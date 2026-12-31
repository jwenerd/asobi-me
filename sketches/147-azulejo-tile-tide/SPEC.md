# 147 — Azulejo Tile Tide

- **Slug**: `147-azulejo-tile-tide`
- **Collections**: Geometric & Fields, Voxel, Minimalist, Motion
- **Created**: 2026-12-30
- **Status**: Active

## Concept
A Portuguese Azulejo ceramic-tile companion to `144-spectrum-voxel-tide`, `145-obsidian-truchet-tide`, and `146-greenhouse-specimen-tide`: a full-bleed `16×16` Lisbon wall formed from `8×8` repeating `2×2` modular rosette panels. Glazed white ceramic cubes with cool blue-gray beveled edges rise and fall in a smooth sunlit courtyard wave against pale limestone mortar, while interlocking cobalt-blue quatrefoils, diamond arabesques, scalloped corner arcs, and cobalt bead dots stay perfectly locked in alignment and deepen from dusty delft blue to rich royal cobalt on the crests.

## Visual Direction
- **Palette (White & Cobalt Portuguese Azulejo)**:
  - Mortar / background: pale cool limestone grout (`#dce3ec`).
  - Glazed ceramic tops: `#f2f5f9` in troughs → `#ffffff` crisp sunlit glaze on crests, framed by a delicate hairline `#cfd8e6` edge.
  - Ceramic front walls: cool delft-slate shade (`Studio::Color.shade` toward `#4b648f` / `#6f88ad`) giving crisp 3D depth without harsh dark lines.
  - Azulejo blues: royal cobalt (`#173f8f`), classic cobalt (`#2b62b8`), and dusty delft sky (`#6f97cf`) morphing smoothly with elevation.
- **Background**: `#dce3ec` (clean crisp glazed vector finish — no heavy canvas filter).
- **Canvas / Paper**: `[360, 360]` (1:1 square, tight full-bleed `16×16` mosaic wall; `CAM_PITCH: 70.0`, `CAM_YAW: 0.0`, `CAM_SCALE: 20.6`, `CAM_ORIGIN: [0.0, 9.5]`, `CELL_SIZE: 0.91`, `MIN_H: 0.55`, `MAX_H: 2.35`).
- **Texture / Effects**: None (clean crisp glazed ceramic vector linework with subtle diagonal crest glaze sheen).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio::Voxel.camera`, `Studio::Color.lerp`, `Studio::Color.shade`, `Studio::Ease::TAU`, `Studio::Ease.apply`, `Studio::Geometry.arc_points`, `Studio::Geometry.world_path`.
- **Layers / Systems**:
  - `16×16` (`256`) glazed white ceramic tiles arranged into `8×8` repeating `2×2` modular rosette panels (`sx = col.even? ? +1 : -1`, `sy = row.even? ? +1 : -1`).
  - Each tile's quadrant artwork mirrors cleanly to its 3 neighbors in the `2×2` panel:
    1. **Inner rosette quatrefoil**: double scalloped cobalt/delft quarter-arcs anchored at the panel's shared inner corner `(sx, sy)`.
    2. **Outer diamond-star fan**: secondary interlocking quarter-arc anchored at the opposite outer corner `(-sx, -sy)` (joining adjacent `2×2` panels seamlessly).
    3. **Diagonal cobalt diamond leaf**: crisp pointed petal bridging inner and outer arcs along each tile's diagonal.
    4. **Bead dots & hairline ticks**: delicate cobalt and delft dots nestled around the curves for authentic hand-painted Azulejo lace.
  - **Sunlit courtyard wave** (smooth coherent diagonal harmonics with integer `1x`/`2x` temporal cycles — zero random phase jitter):
    - Every tile stays locked in alignment (no rotation breaking the `2×2` lace).
    - Drives cube elevation (`MIN_H..MAX_H`), white glaze brightness, cobalt brushwork depth (dusty delft in troughs → royal cobalt on crests), and subtle breathing stroke weight.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at 30 fps), pure ambient motion.
- **Interactivity / Audio**: None (pure ambient looping study).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Pale limestone mortar background (`#dce3ec`).
  2. Back-to-front row-by-row `16×16` glazed ceramic cubes: front bevel wall, white top face + hairline edge, optional subtle diagonal crest glaze highlight, and projected modular Azulejo quadrant artwork interleaved together for exact occlusion.
- **Architecture & determinism**:
  - Pure deterministic math — zero RNG needed (exact repeating `2×2` modular tile symmetry).
  - Keep every tile's motif strictly inside `±CELL_SIZE * 0.49` on its top face (`y = height`).
  - Use integer temporal frequencies (`1x`, `2x` over `TAU * t`) for exact seamless loop closure.
- **Frame budget**: `12.0 * 30 = 360` frames (well under the `900`-frame cap); lightweight crisp vector geometry.
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 147-azulejo-tile-tide --at 0 --force`, `--at 3.0 --force`, `--at 6.0 --force`.
  - Pattern alignment: confirm every `2×2` block locks seamlessly into grand cobalt quatrefoil rosettes and secondary outer diamond stars across the entire `16×16` wall.
  - Framing & contrast: confirm clean balanced margins inside `[360, 360]`, unmistakable blue-and-white contrast in both troughs and crests, and crisp 3D depth on front walls.
  - Occlusion: verify raised foreground tiles cleanly cover tiles and brushwork behind them.

## Export Targets
- [x] Standalone HTML (`bin/export 147-azulejo-tile-tide`)
- [x] Static SVG keyframe (`bin/export 147-azulejo-tile-tide --at 3.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` as the Portuguese white-and-blue Azulejo ceramic tile entry alongside `144-spectrum-voxel-tide`, `145-obsidian-truchet-tide`, and `146-greenhouse-specimen-tide`.
- v1: Implemented `sketch.rb` with a full-bleed `16×16` glazed white ceramic wall (`8×8` repeating `2×2` modular Azulejo rosette panels, mirrored via `(sx, sy)`) on `#dce3ec` limestone mortar (`CAM_PITCH: 70.0`, `CAM_YAW: 0.0`, `CAM_SCALE: 20.6`, `CELL_SIZE: 0.91`, `MIN_H: 0.55`, `MAX_H: 2.35`). Combines inner scalloped quatrefoil petals, outer interlocking diamond-star fans, diagonal cobalt diamond leaves, and bead dots morphing from dusty delft (`#6f97cf`) to royal cobalt (`#173f8f`) across a `12.0s` (`360`-frame) sunlit courtyard wave. Passed `bin/rubocop` (0 offenses) and headless `bin/export` (`--at 0`, `3.0`, and primary).
