---
name: studio-sequences
description: Author, preview, test, and render multi-scene looping animations using Studio::Sequence (Stage, Scene, Element, Ease/OKLab, Timeline, Transitions, chunked HTML preview, and cached Headless Chrome + ffmpeg MP4 export). Use when creating, editing, debugging, or reviewing anything under sequences/ or lib/studio/sequence/.
---

# Studio Sequences (`Studio::Sequence`)

`Studio::Sequence` extends `asobi` for multi-scene, multi-transition looping motion pieces with locked canvas/FPS invariants, exact integer-frame timing, live scene continuity across transitions, chunked HTML timeline previewing, and deterministic MP4 rendering.

## When to Use a Sequence vs. a Sketch

- **Use a Sketch (`sketches/<slug>/`)** for single-loop (`<= 900` frames) animations, static SVGs, or interactive/audio-reactive pieces (`when_clicked`, `:mic`, `play`).
- **Use a Sequence (`sequences/<slug>/`)** for multi-scene storyboards with structured transitions (`:choreography`, `:camera`, `:swarm_morph`, `:crossfade`, `:cut`), arbitrary total frame counts (`> 900` frames), shared locked stage dimensions/FPS/grain/seed, and deterministic 1080p MP4 export. Both sketches and sequences publish to the GitHub Pages gallery (`_site/`).

## Commands & Workflow

- **Scaffold**: `bin/new-sequence <slug> [--preset reel|widescreen|square]` (or `bundle exec rake "sequence:new[<slug>,<preset>]"`)
- **Preview HTML** (always pass `--no-open` in headless/CI checks): `bin/preview-sequence <slug> [--no-open] [--force]` (or `bin/export <slug>` to also emit `player.html` and `preview.svg` for `_site/`)
- **Build Gallery**: `bin/build-site` (or `bundle exec rake site`) publishes `_site/sequences/<slug>/` alongside sketches.
- **Render MP4** (requires Node `>= 22`, Google Chrome/Chromium or `CHROME_BIN`, and `ffmpeg`): `bin/render-sequence <slug> [--force] [--repeat N] [--out PATH]`
- **List sequences**: `bundle exec rake sequences`
- **Lint & Test**: `bin/rubocop` and `ruby test/sequence_test.rb`

## Locked `Stage` Presets & Helpers

Every `Studio::Sequence` locks one immutable `Studio::Sequence::Stage` (inheriting from the shared `Studio::Stage` base class in `lib/studio/stage.rb`, with default `preset: :reel`) and passes it to every scene and transition:

| Preset | Logical `paper` | `scale` | Final Output |
| :--- | :--- | :--- | :--- |
| `:reel` | `[270, 480]` | `4` | `1080×1920` (9:16) |
| `:widescreen` | `[480, 270]` | `4` | `1920×1080` (16:9) |
| `:square` | `[360, 360]` | `3` | `1080×1080` (1:1) |
| `:landscape` | `[400, 300]` | `3` | `1200×900` (4:3) |
| `:classic` | `[220, 220]` | `4` | `880×880` (1:1) |

Inside any `Scene` subclass:
- Dimensions & timing: `stage`, `options`, `width`, `height`, `half_w`, `half_h`, `fps`.
- `world_path(points, smooth: false, closed: false)` — builds an `Asobi` path preserving world-space `[x, y]` coordinates (raw `Asobi.path` re-centers at `[0, 0]`).
- `rng(subkey = nil)` — returns a deterministic `::Random` seeded from `SHA256("#{stage.seed}:#{self.class.name}:#{subkey}")`, isolated from other scenes.
- `grid(cols:, rows:, margin_x: 0.0, margin_y: 0.0)` and `stratified_grid(...)` — canvas-aware `Studio::Layout` shortcuts bound to stage dimensions and `rng`.
- Shared studio modules (`Studio.compose`, `Studio::Ease`, `Studio::Color`, `Studio::Geometry`, `Studio::Layout`, `Studio::Voxel`, `Studio::Palettes`, `Studio::Fonts`, `Studio::Typography`) are loaded automatically by `lib/studio.rb`. Use `Studio::Typography` (`shape`, `text`, `glyphs`, `sample_points`) with local `assets/fonts/` (fetched via `bin/fetch-font`) for deterministic title cards and per-glyph kinetic motion.
- **Surfaces & Effects (opt-in)**: `canvas_effect:` on `Studio::Sequence.define` is sequence-wide (automatically cached by `FrameRenderer` via `effect.cache_key`), while `Studio::Materials` / `Studio::Textures` (`stage.with_material` / `art.with_material`) can vary per scene inside `Scene#render(t)`. See `.agents/skills/_shared/surfaces-and-effects.md`.

## 3-Tier Progressive Opt-In `Scene` Contract

Subclass `Studio::Sequence::Scene` inside `sequences/<slug>/scenes/*.rb`:

1. **Tier 1 (Required)**:
   - `def background` — returns a 6-digit hex color string (e.g. `"#fdf6ec"`) for OKLab background blending.
   - `def render(t)` — returns an `Asobi::Art` picture for normalized loop time `t ∈ [0.0, 1.0)` (strictly `< 1.0`, so periodic functions like `Math.sin(2.0 * Math::PI * t)` loop seamlessly without duplicating the seam frame).
2. **Tier 2 (Optional — for `:choreography` transitions)**:
   - `def render_enter(t, u)` and `def render_exit(t, u)` — animate layer-by-layer entry/exit over transition progress `u ∈ (0, 1)` while the scene's own `t` continues advancing live. Default fallback smoothly fades opacity.
3. **Tier 3 (Optional — for `:swarm_morph` transitions)**:
   - `def elements_at(t)` — returns an `Array<Studio::Sequence::Element>` built with `Element.build(x:, y:, radius:, width:, height:, color:, opacity:, shape:, rotation:)`.
   - Supported `ELEMENT_SHAPES`: `:circle`, `:square`, `:rect`, `:pill`, `:arch`, `:diamond`, `:petal`, `:star`.

## Storyboard DSL & Timeline Timing

In `sequences/<slug>/sequence.rb`:

```ruby
require_relative "../../lib/studio"

Studio::Sequence.define(
  slug:   "my-sequence",
  title:  "My Sequence",
  preset: :reel,       # or :widescreen, :square, or explicit paper:/scale:
  fps:    30,
  grain:  0.03,
  seed:   42,
  loop:   true,
  # canvas_effect: :paper, # optional sequence-wide Studio::Effects (cached via effect.cache_key)
  poster: { scene: :opening, t: 0.25 } # optional gallery thumbnail frame
) do
  scene :opening, OpeningScene, duration: 4.0, loops: 1
  transition :swarm_morph, duration: 1.5, swirl: 0.4
  scene :closing, ClosingScene, duration: 4.0, loops: 1
  transition :choreography, duration: 1.5
end
```

- `Timeline.compile` quantizes each duration to exact integer frames (`[(duration * fps).round, 1].max`), renders each scene loop once and repeats it `loops` times in preview/concat, and appends a default `1.5s` `:choreography` closing bridge when `loop: true` and >1 scenes omit a trailing transition.
- **Live Bridge Continuity**: Across a `b`-frame bridge, `u = (idx + 1) / (b + 1)` stays strictly in `(0, 1)`, `t_from` advances via live post-roll from the outgoing scene's end, and `t_to` leads via live pre-roll landing 1 frame before `t = 0.0` of the incoming scene.

## Built-In Transitions & Options

| Symbol / Class | Options (Defaults) | Behavior |
| :--- | :--- | :--- |
| `:choreography` | `overlap: 0.35`, `ease: :in_out_cubic`, `bg_ease: ease` | Calls `from_scene.render_exit` and `to_scene.render_enter` in overlapping windows around `u = 0.5`. |
| `:camera` | `mode: :pan`, `direction: :up`, `zoom: 3.0`, `focal: [0.0, 0.0]`, `ease: :in_out_cubic` | Pan (`:up/:down/:left/:right`) with 160px gradient seam band, or `:zoom_in` / `:zoom_out` around `focal`. |
| `:swarm_morph` | `ease: :in_out_cubic`, `swirl: 0.35`, `stagger: 0.30`, `edge_fade: 0.18` | Morphs `elements_at` descriptors across curved swirl arcs via `:circle` seed-beads; falls back to `:crossfade` if empty. |
| `:crossfade` | `ease: :in_out_cubic` | Smooth optical opacity dissolve + OKLab background blend. |
| `:cut` | (none) | Instant hard cut at `u = 0.5`. |

**Custom transitions**: Subclass `Studio::Sequence::Transition` in `sequences/<slug>/transitions/*.rb` and implement `render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)` returning `{ picture: Asobi::Art, background: "#rrggbb" }`.

## `Ease`, `Color` & `Geometry` Utilities (`Studio::Ease` / `Studio::Color` / `Studio::Geometry`)

`Studio::Sequence::Ease` is an alias of the shared `Studio::Ease` module:
- **Numeric & Angles**: `clamp(v, min = 0.0, max = 1.0)`, `lerp(a, b, u)`, `lerp_angle(deg_a, deg_b, u)` (shortest-arc wrap across `±180°` / `0°↔360°`), `remap(v, in_min, in_max, out_min = 0.0, out_max = 1.0, clamp_result: true)`.
- **Curves (`apply(name, u)`)**: `:linear`, `:smoothstep`, `:smootherstep`, `:in_out_sine`, `:in_cubic`, `:out_cubic`, `:in_out_cubic`, `:in_out_quint`, `:out_back`, `:in_back`.
- **Looping, Windows & Cadence**: `wrapped_delta(t, center)` (shortest signed circular distance on `[0, 1)`), `periodic_pulse(t, center, rise, fall)` (seam-safe raised cosine pulse), `attack_decay(progress, peak_at:, decay_power:)`, `window(sec, start_s:, in_s:, hold_s:, out_s:, ease_in:, ease_out:)` (rise-hold-fall beats), and `frame_index(t, total_frames)` / `stepped_state(t, total_frames:, hold_frames:, states:)` (quantized boil/noise steps).
- **Perceptual Color (`Studio::Color`)**: `lerp(hex_a, hex_b, u, space: :oklab)` (also aliased on `Ease.lerp_color`), `sample(colors, t)`, `lerp_palette(palette_a, palette_b, u, space:)` (OKLab blending for Hash/Array scene palettes), `tint`, `shade`, and `ramp`.
- **Geometry (`Studio::Geometry`)**: `world_path`, `pill`, `arch`, `diamond`, `star_spike`, `tapered_capsule` (rounded tapered limbs/joints), `deg_to_rad`, `polar_point`, `rotate_point` / `rotate_points`, `arc_points` / `ellipse_points`, `quad_bezier`, `cubic_bezier`, `cubic_point` / `cubic_tangent` (trajectory position & velocity heading), `sample_beziers`, `sample_path_commands`, `sample_polyline`, and `tapered_ribbon(..., caps: :none | :start | :end | :both)`.
- **3D / Voxels (`Studio::Voxel`)**: `camera(pitch:, yaw:, scale:, origin:, perspective:, light:)`, `tones(hex)` (`Studio::Color.ramp`-compatible), and `scene` (`set`/`voxel`, `box`, `slab`, `pillar`, `wedge`, `prism`, `quad`, `box_decal`, `face_projector`, `billboard`, `ground_shadow`, `pixel_art`, `with_offset`, `merge`) with exact AABB topological sorting and single-path strokes.

## Critical Rules & Known Gotchas (Memory)

- **Never call `show`** inside a `Scene` (private `#show` raises `RuntimeError`).
- **Always use `world_path`** for anchored paths/stems (`Asobi.path` re-centers bounding boxes at `[0, 0]`).
- **Combine arrays of art with `.reduce(:+)` or `.sum(Asobi.nothing)`** (never bare `.sum`, which seeds with `0`).
- **Use `rng(:subkey)`** instead of `Kernel#rand` or `Random.new` for deterministic renders.
- **Global class loading**: `Studio::Sequence.load` uses `Kernel.load` on `scenes/**/*.rb` and `transitions/**/*.rb` into the global namespace — keep scene/transition class names distinct or namespaced across sequences.
- **Cache invalidation caveat**: `FrameRenderer.source_files_for` hashes `Gemfile.lock`, `package-lock.json`, `lib/studio.rb`, `lib/studio/**/*.rb`, `lib/studio/typography/*.mjs`, `assets/fonts/**`, and `sequences/<slug>/**/*.rb`, but NOT `chrome_rasterizer.mjs` or `templates/sequence/preview.html.erb` — pass `--force` after editing those.
- **Reference pilot**: Study [sequences/01-solar-greenhouse/](../../../sequences/01-solar-greenhouse/sequence.rb) for canonical examples of all tiers and transitions.
