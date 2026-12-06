# Shared `lib/studio/` Primitives & Approved Pure-Ruby Gems

- **Status**: Proposed (Living Catalog)
- **Scope**: Core Library (`lib/studio/`, `Gemfile`)
- **Unlocks**: Cleaner geometry, noise fields, physics, and 2.5D projection across sketches and sequences

## Goal & Motivation

Track approved pure-Ruby gems (kept unbundled until a sketch or sequence genuinely needs them) alongside candidate `lib/studio/` modules watching for extraction under the studio's **Rule of Two + Generality Test** (`AGENTS.md`).

---

## 1. Approved Pure-Ruby Gems (Unbundled Until Needed)

Keep `Gemfile` minimal and portable across macOS and Linux CI — **never add native-extension gems** (`polygon_clipper`, `rgeo`, `rubyvor`). Propose adding one of these pure-Ruby, zero-native-dependency gems when a brief calls for it:

| Gem | Trigger / When to Propose | Creative Coding Use Cases |
| :--- | :--- | :--- |
| **`geom2d`** | Cutouts, boolean overlaps, exact intersections, or CAD-like vector masks that `clipped_by` or overlapping solid fills cannot express cleanly. | - **Laser-cut / stained-glass boolean shapes** (subtracting interlocking cutouts, unioning overlapping ribbons into one clean outline).<br>- **Raycasting & line-of-sight geometry** (exact segment intersections inside architectural grids or volumetric light beams).<br>- **True circular-arc-to-Bézier conversion** for geometric lettering and mechanical gears. |
| **`perlin_noise`** | Organic, spatially coherent motion or fields where layered sine waves look too periodic or mechanical. | - **Seamless looping 3D/4D noise fields** (sample a circle in 3D/4D noise space `n[x, y, cos(TAU*t), sin(TAU*t)]` so flow fields loop seamlessly).<br>- **Flow-field streamlines, wind/water ripples, topographic contours, and clouds**.<br>- **Organic brush wobble / hand-drawn jitter** along strokes without frame-to-frame popping. |
| **`vector2d`** | Multi-agent simulations or physics-driven motion where `[x, y]` array math becomes noisy or error-prone. | - **Boids / flocking / murmurations** (cohesion, alignment, separation steering vectors).<br>- **Particle emitters, gravity wells, orbital slingshots, and spring-damper chains**.<br>- **Force-directed layouts** for node-link Object-to-Art diagrams. |

---

## 2. Candidate `lib/studio/` Primitives to Watch (Rule of Two)

Promote a local helper into `lib/studio/` (with tests in `test/`) once it proves general across multiple pieces with zero sketch-specific constants:

- **`Studio::Camera25D` (1-point perspective + depth sorting)**:
  - *Seen in*: `08-lofi-space-roadway`, `11-lofi-space-roadway-reel`, and `13-starfield-mugs` (`z` depth wrapping, `VP + world / z` projection, far/near fade, and painter's-order `-z` sort).
  - *Trigger*: Promote when the next perspective-tunnel or receding-horizon landscape sketch/scene (such as [Wind-Swept Terraced Meadow](../sketches/wind-swept-meadow.md)) needs the same projection loop.
- **`Studio::Layout.toroidal_wrap` (seamless edge-wrapping ghost copies)**:
  - *Seen in*: `07-chromatic-orb-overlaps` (`x ± wrap_w`, `y ± wrap_h` copies when straddling canvas bounds).
  - *Trigger*: Promote when a 2nd toroidal drift sketch or scene needs seamless edge wrapping.
- **3D Surface Projection (`pitch` / `yaw` / `roll`)**:
  - *Seen in*: `12-monstera-breeze` for botanical leaf curvature and foreshortening.
  - *Trigger*: Promote when a 2nd 3D-tilted foliage, petal, or origami piece (such as [Breathing Conservatory](../sketches/breathing-conservatory.md)) reuses Euler rotation + 2D projection.
