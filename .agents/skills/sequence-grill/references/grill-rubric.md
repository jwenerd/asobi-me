# Sequence Grill Reference Rubric

Use this rubric during `sequence-grill` to propose stage formats, transition architectures, pacing strategies, and catch `Studio::Sequence` constraints before writing `SPEC.md`.

## Stage Presets & Custom Dimensions (`lib/studio/stage.rb`)

| Preset | Logical `paper` | `scale` | Output Pixels | Aspect | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `:reel` | `[270, 480]` | `4` | `1080×1920` | `9:16` | Instagram Reels / Stories / Shorts. Keep hero subjects clear of **top ~15%** (`y < -168`), **bottom ~22%** (`y > 134`), and **lower-right UI rail** (`x > 85` when `y > 0`). |
| `:widescreen` | `[480, 270]` | `4` | `1920×1080` | `16:9` | Standard HD landscape storytelling |
| `:square` | `[360, 360]` | `3` | `1080×1080` | `1:1` | Balanced feed cards & radial compositions |
| `:landscape` | `[400, 300]` | `3` | `1200×900` | `4:3` | Classic illustration / editorial framing |
| `:classic` | `[220, 220]` | `4` | `880×880` | `1:1` | Compact studio card |
| Custom (`preset: nil`) | `[W, H]` | `S` | `W*S × H*S` | Any | Pass `preset: nil, paper: [W, H], scale: S` (e.g. `[480, 180], scale: 4` -> `1920×720` panoramic 16:6 banner). |

## Curated Studio Palettes (`lib/studio/palettes.rb`)

- `Studio::Palettes::MIDNIGHT_NEON` — `#ffd166`, `#ff4d6d`, `#00f5d4`, `#9b5de5`, `#f15bb5`
- `Studio::Palettes::SUMI_GOLD` — `#f4e8c1`, `#e0b354`, `#c85a32`, `#8c3b2b`, `#2b2d42`
- `Studio::Palettes::SOLAR_DRIFT` — `#ffbe0b`, `#fb5607`, `#ff006e`, `#8338ec`, `#3a86ff`
- `Studio::Palettes::OCEAN_GLASS` — `#caf0f8`, `#90e0ef`, `#00b4d8`, `#0077b6`, `#03045e`
- `Studio::Palettes::BOTANICAL` — `#dad7cd`, `#a3b18a`, `#588157`, `#3a5a40`, `#344e41`
- `Studio::Palettes::CYBER_ROSE` — `#ff70a6`, `#ff9770`, `#ffd670`, `#e9ff70`, `#70d6ff`
- `Studio::Palettes.bg(...)`: `:night` (`#070812`), `:ink` (`#11131c`), `:paper` (`#faf6ee`), `:charcoal` (`#181a20`), `:void` (`#000000`)

## Choosing Built-In vs. Custom Transitions

| Transition | Tier Needed | Best For | Key Options |
| :--- | :--- | :--- | :--- |
| `:choreography` | Tier 2 (`render_enter`, `render_exit`) | Architectural / layered worlds entering & tucking smoothly | `overlap:`, `ease:`, `bg_ease:` |
| `:camera` | Tier 1 (`render`) | Panning up/down/left/right or zooming across contiguous space | `mode:` (`:pan`, `:zoom_in`, `:zoom_out`), `direction:`, `zoom:`, `focal:`, `ease:` |
| `:swarm_morph` | Tier 3 (`elements_at`) | Dissolving geometric forms into swirling seed-beads that re-form | `swirl:`, `stagger:`, `edge_fade:`, `ease:` |
| `:crossfade` | Tier 1 (`render`) | Soft atmospheric dissolve with OKLab background interpolation | `ease:` |
| `:cut` | Tier 1 (`render`) | Crisp rhythmic beat switch at `u = 0.5` | (none) |
| Custom `Transition` subclass | Custom world state | **Shared anchored hero** (e.g., same tree/character changing seasons/moods without double-drawing translucent ghosts) | Subclass `Studio::Sequence::Transition` in `transitions/*.rb` |

## Sequence Archetypes: Independent Scenes vs. Shared World

- **Independent-scene sequences** (e.g. `01-solar-greenhouse`): Each chapter is its own distinct composition bridged by built-in transitions (`:choreography`, `:camera`, `:swarm_morph`, `:crossfade`). Keep `rng(:subkey)` scoped per scene so each scene stays isolated, and no shared world file is required. Style-lock is optional and can be done per-scene if the user wants to sign off on each chapter's look before wiring transitions.
- **Shared-world sequences** (e.g. `02-four-seasons-tree`): One persistent anchored subject/world evolves across chapters via custom stateful bridges (`Studio::Sequence::Transition`). Seed shared procedural props from `stage.rng(:shared_key)` (NOT `Scene#rng`, which hashes `self.class.name`), unwrap cyclic phase forward in the closing bridge (`phase_b += total_cycles * TAU if phase_b < phase_a`), and require a Scene 1 Style-Lock sign-off before building Scenes 2–N.

## Looping vs. Narrative Single-Pass Scenes

- **Ambient loop scene (`loops: 2+`, or seamless repeat)**: `render(t)` for `t ∈ [0, 1)` must wrap cleanly from `t -> 1.0` back to `t = 0.0` (periodic trig `Math.sin(TAU * t)` or `Ease.periodic_pulse`).
- **Narrative progression scene (`loops: 1` with custom bridge)**: When a scene transforms from State A to State B (e.g., green leaves -> fall colors, or bare branches -> leafed canopy), `t = 0.0` and `t = 1.0` are intentionally different. Expose `start_state` / `end_state` on the scene and use a custom `Transition` bridge (`from_scene.end_state -> to_scene.start_state`) so `Timeline.frame_spec`'s live pre-roll/post-roll never jumps at chapter edges.
- **Note on `Timeline.frame_spec`**: Inside a `b`-frame bridge, `u = (idx + 1) / (b + 1)` stays strictly in `(0, 1)`. Built-in transitions also receive `t_from` (post-roll) and `t_to` (pre-roll), whereas custom stateful bridges can interpolate directly between `from_scene.end_state` and `to_scene.start_state` with continuous motion phase.

## `Studio::Sequence` Feasibility & Gotcha Checklist

- **No reactivity or audio**: `Studio::Sequence` renders deterministic video/HTML timelines — no `when_clicked`, `by(:mouse_x)`, `:mic`, `play`, or `sounding`.
- **6-digit `#rrggbb` backgrounds**: `Studio::Color.lerp` requires `#rrggbb` strings (`#fff` or named `:paper` symbols fail in OKLab blending).
- **Integer-frame quantization**: Every scene and bridge duration rounds to `[(duration * fps).round, 1].max` frames. Pick clean multiples of `1.0 / fps` (e.g. `0.5s` = 15f, `0.6s` = 18f, `2.5s` = 75f at 30 fps).
- **`.colored(fill).stroke(...)` vs `.outlined(...)`**: In `asobi`, `.outlined(color, width:)` produces stroke-only (`fill="none"`). Filled outlined illustrations must chain `.colored(fill).stroke(outline, width:)`.
- **Path anchoring**: `Asobi.path` re-centers bounding boxes at `[0, 0]`; always use `world_path(points, smooth:, closed:)` for anchored ground, trunks, branches, and paths.
- **Global class loading**: `Studio::Sequence.load` uses `Kernel.load` on `scenes/**/*.rb` and `transitions/**/*.rb`. Always wrap scene/transition classes in a sequence-specific module (e.g. `module FourSeasonsTree`), and place shared helpers outside `scenes/` (e.g. `sequences/<NN>-<slug>/<world>.rb`).

## Translating Vague Adjectives

- **"Simple / cute / flat"** -> Clarify **pure flat 2D lineless** (`.colored(fill)` only, zero highlights/shading/halos, `grain: false`) vs. **flat line-and-fill** (`.colored(fill).stroke(ink, width:)`) vs. **shaded/layered**; also confirm whether hero subjects are geometric blobs/circles or organic skeletons (e.g., 3-tier branching + small individual `Asobi.petal` leaves).
- **"Cinematic / immersive"** -> Full-bleed OKLab sky shifts, 3-plane parallax/depth, `:camera` pan or focal zoom, and `grain: 0.025`.
- **"Cute / storybook / cozy"** -> Rounded shapes (flat lineless or thin warm-brown `.stroke("#4a3728", width:)`), pastel skies, rosy cheeks + tiny curved smiles, and `:out_back` character pop-ups.
- **"Punchy / snappy"** -> Tight `2.5s–3.5s` chapters (`loops: 1`), `0.5s–0.7s` bridges, and clear one-beat-per-scene choreography.
- **"Seamless / fluid"** -> Continuous sway/orbit phase across bridges and OKLab color ramps instead of raw RGB fades.
- **Optional Surface / Medium** -> Default to clean vector; if a tactile/print/retro medium fits, lock at most one sequence-wide `canvas_effect:` (`Studio::Effects`) and note any per-scene `Studio::Materials` / `Studio::Textures` shifts (see `.agents/skills/_shared/surfaces-and-effects.md`).
