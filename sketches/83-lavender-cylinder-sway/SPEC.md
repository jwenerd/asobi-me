# 83 — Lavender Cylinder Sway

- **Slug**: `83-lavender-cylinder-sway`
- **Created**: 2026-12-16
- **Status**: Active

## Concept
A calm minimalist optical relief on a dark ink square: a centered 3×3 grid of nine identical pale-lavender circles floats over three stepped, slightly tapered under-discs in deeper shades of lavender and dusk violet. Moving strictly in unison along a gentle figure-8 Lissajous sway, the stacked layers shift beneath their anchored top caps to evoke nine softly swaying 3D cylinders.

## Visual Direction
- **Palette**:
  - Top cap (anchored, depth `0`): `#ece6f8` (pale lavender)
  - Layer 1 (`1×` shift): `#c5b4e8` (soft wisteria)
  - Layer 2 (`2×` shift): `#957ec9` (muted lavender)
  - Layer 3 (`3×` shift): `#5f4b8b` (dusk violet)
- **Background**: `Studio::Palettes.bg(:ink)` (`#11131c`)
- **Canvas / Paper**: `[360, 360]` (1:1 square; 3×3 grid with `84px` margins placing centers at `-96, 0, +96` and leaving `~38px` outer clearance at peak sway)
- **Texture / Effects**: none (crisp matte vector layers; no glow, blur, or grain)

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio.sketch`, `stage.grid(cols: 3, rows: 3, margin_x: 84, margin_y: 84)`, `Asobi.circle`, `Studio.compose`, and `Asobi.nothing.animate(every: 8.0)`.
- **Layers / Systems**: Four concentric matte disc layers per grid cell drawn back-to-front (depths `3 → 2 → 1 → 0`), tapering in radius (`88% → 92% → 96% → 100%` of `27.0px`).
- **Motion / Loop duration**: `8.0s` seamless pure-function loop (`240` frames at 30 fps). All 9 stacks share one unison Lissajous step vector (`dx = 6.5 * sin(θ)`, `dy = 5.2 * sin(2θ)`, `θ = 2πu + π/3`), displacing depth `k` by `(k * dx, k * dy)` while depth `0` remains anchored. The `π/3` phase offset ensures the default `t = 0s` static export showcases the stepped 3D cylinder relief while passing smoothly through centered alignment twice per loop.
- **Interactivity / Audio**: none (pure hypnotic loop)

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Solid ink ground (`#11131c`)
  2. Depth 3 dusk-violet under-discs (`#5f4b8b`, `r = 23.76`, `3×` sway shift)
  3. Depth 2 muted-lavender under-discs (`#957ec9`, `r = 24.84`, `2×` sway shift)
  4. Depth 1 soft-wisteria under-discs (`#c5b4e8`, `r = 25.92`, `1×` sway shift)
  5. Depth 0 anchored pale-lavender top caps (`#ece6f8`, `r = 27.0`, fixed 3×3 grid)
- **Architecture & determinism**: Pure deterministic trigonometry (`Studio::Ease::TAU`) and `Studio::Layout.grid` via `stage.grid`; zero randomness; `.reduce(:+)` / `Studio.compose` for combining `Asobi::Art`.
- **Frame budget**: `8.0 * 30 = 240` frames (`<= 900` frame cap).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 83-lavender-cylinder-sway --at 4.0 --force` and primary `bin/export 83-lavender-cylinder-sway --force`
  - Framing & safe zones: `3×3` grid centered with `~38px` outer margin and `> 25px` inter-cylinder clearance at peak sway
  - Contrast & effects: crisp matte lavender tonal steps legible against `#11131c` ink ground
  - Loop seam: `sin(θ)` and `sin(2θ)` wrap identically across `u = 0` and `u = 1`

## Export Targets
- [x] Standalone HTML (`bin/export 83-lavender-cylinder-sway`)
- [x] Static SVG keyframe (`bin/export 83-lavender-cylinder-sway --at 4.0`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Initial build — 3×3 crisp matte lavender cylinder grid with 3 tapered under-layers moving in unison along an 8.0s figure-8 Lissajous sway on a `[360, 360]` deep ink canvas.
