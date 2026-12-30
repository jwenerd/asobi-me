# Agent Instructions — Asobi Creative Studio

This repository is a Ruby creative coding studio powered by the `asobi` gem (`>= 0.5.3`).

## Exploring Ideas, Concepts & Technical Proposals (`ideas/`)
1. Browse `ideas/README.md` for active creative concepts (`ideas/concepts/`), candidate sketch & sequence seeds (`ideas/sketches/`, `ideas/sequences/`), and engineering/plugin proposals (`ideas/technical/`).
2. Use `.agents/skills/studio-ideas/SKILL.md` when brainstorming broad aesthetic/interactive worlds, spinning out future sketch or sequence seeds, or proposing studio capabilities before committing to a `SPEC.md`.
3. Use `.agents/skills/idea-cleanup/SKILL.md` after implementing a technical proposal (or shipping a seed) to promote lasting rules into `PROJECT_SPEC.md` / `AGENTS.md`, archive finished `ideas/` docs into `ideas/archive/`, and unblock waiting seeds.

## Before Writing or Editing Sketches
1. Read `.agents/skills/asobi/SKILL.md` for the full 78-word `asobi` API vocabulary and critical gotchas.
2. When ideating, planning, or writing a new spec from a rough or detailed idea, use `.agents/skills/sketch-grill/SKILL.md` to produce `sketches/<NN>-<slug>/SPEC.md`.
3. When building `sketch.rb` from `SPEC.md` or iterating (`v2`/`v3`) on an existing sketch, use `.agents/skills/sketch-build/SKILL.md` (lint, headless export, opt-in browser visual QA, and `SPEC.md` sync).
4. When adapting a real photograph into a realistic vector drawing or subtle ambient loop, use `.agents/skills/photo-to-sketch/SKILL.md` (with `bin/photo-ref` for gridded coordinate analysis, notan/edge studies, empirical palette sampling, and onion-skin SVG alignment).
5. Follow the studio structure and conventions documented in `PROJECT_SPEC.md`.

## Before Writing or Editing Sequences
1. Read `.agents/skills/studio-sequences/SKILL.md` for the `Studio::Sequence` contracts (`Stage`, 3-tier `Scene`, `Element`, `Ease`, `Timeline`, and built-in transitions).
2. When ideating, planning, or writing a new sequence spec from a rough or detailed idea, use `.agents/skills/sequence-grill/SKILL.md` to produce `sequences/<NN>-<slug>/SPEC.md`.
3. When building `sequence.rb` and its scenes/transitions from `SPEC.md` or iterating (`v2`/`v3`) on an existing sequence, use `.agents/skills/sequence-build/SKILL.md` (lint, headless export, opt-in browser visual QA, optional MP4 render, and `SPEC.md` sync).
4. Read `PROJECT_SPEC.md` (Section 5) and inspect `sequences/01-solar-greenhouse/` as the canonical pilot reference.

## Environment & Commands
- Ruby version is pinned to `3.4.1` in `.ruby-version` (managed by `chruby` at `~/.rubies/ruby-3.4.1`).
- In non-interactive shells where `~/.zshrc` is not loaded, activate Ruby before running commands:
  ```sh
  source /opt/homebrew/opt/chruby/share/chruby/chruby.sh && chruby 3.4.1
  ```
- In Antigravity cloud environments, `.agents/environment.json` runs `bash bin/setup-cloud` automatically on boot to install Ruby from `.ruby-version` into `~/.rubies/ruby-<ver>`, install locked gems (`bundle install`) and root npm packages (`npm ci`), and install `ffmpeg` for video rendering.
- Scaffold a new sketch: `bin/new-sketch <slug> [--type generative|object|interactive] [--preset reel|widescreen|square|landscape|classic] [--collections "Name1, Name2"]`
- Live preview: `bin/live <slug>` (uses `bundle exec asobi`)
- Headless export (SVG / HTML for sketches, player / poster SVG for sequences): `bin/export <slug>` (or `bin/export` for all; supports `--force` and `--prune`)
- Build static GitHub Pages gallery (`_site/`): `bin/build-site` (or `bundle exec rake site`)
- Build series composite contact sheet PNG: `bin/series-sheet <series-slug> [--at SECONDS] [--cols N] [--out PATH]`
- Lint / format Ruby files: `bin/rubocop` (or `bundle exec rake lint` / `bundle exec rake format`)
- Convert browser recordings: `bin/convert-video <input.webm> --mp4 --gif`
- Scaffold a new sequence: `bin/new-sequence <slug> [--preset reel|widescreen|square] [--collections "Name1, Name2"]`
- Build sequence HTML preview (headless-safe): `bin/preview-sequence <slug> --no-open` (supports `--force`)
- Render sequence MP4 video: `bin/render-sequence <slug>` (supports `--force`, `--repeat N`, `--out PATH`; requires Node `>= 22`, Google Chrome/Chromium or `CHROME_BIN`, and `ffmpeg`)
- Fetch a Google Font (`.ttf`) into `assets/fonts/`: `bin/fetch-font "<Family>" [--weight 400..900] [--italic] [--list]`
- Analyze photo / compare SVG alignment: `bin/photo-ref analyze <photo> --out <dir> [--paper W,H] [--scale S] [--samples <json>]` | `bin/photo-ref compare <photo> <svg> --out <dir> [--tag NAME]`
- List sequences: `bundle exec rake sequences`
- Run studio test suites: `bundle exec rake test` (or `ruby test/sequence_test.rb && ruby test/sketch_stage_test.rb`)

## Studio Rules
- Every sketch in `sketches/<slug>/sketch.rb` must end with `show ...` or a `Studio.sketch(...) { |stage| ... }` block so both `bin/live` and `bin/export` work seamlessly.
- Never run `bundle exec asobi` without `--no-open` or `ASOBI_LIVE=0` in headless/CI checks (it starts a blocking server). Use `bin/export <slug>` to verify sketches render without errors.
- At the end of an interactive sketch build or iteration (after `bin/rubocop`, `bin/export`, and `SPEC.md` sync pass), launch `bin/live <slug>` as a background daemon (`IsDaemon: true`) so the browser preview opens for human review.
- Keep `sketches/<slug>/SPEC.md` updated when changing a sketch's creative concept, collections, parameters, canvas dimensions, or export targets — its header fields (`# Title`, optional `Collections`, `Created`, `Status`, `Canvas / Paper`, `## Concept`) automatically populate the published GitHub Pages gallery cards.
- Keep `exports/` and `_site/` gitignored; GitHub Actions (`.github/workflows/pages.yml`) builds and deploys `_site/` on pushes to `main`.

## Series Rules (`series/`)
- Use `.agents/skills/series-grill/SKILL.md` to plan cohesive 3–6 sketch themes (`series/<slug>/SERIES.md` + member `sketches/<NN>-<slug>/SPEC.md` files) and `.agents/skills/series-build/SKILL.md` to build anchor-first and QA with `bin/series-sheet <slug>`.
- `series/<slug>/SERIES.md` `## Members` is the authoritative ordered list for `Studio::SiteBuilder` (missing/unexported members fail loudly on full builds; skipped under `--only`). Keep `- **Series**: <Series Title>` synced on each member's `SPEC.md`.
- Optional `series/<slug>/shared.rb` kits must namespace helpers under `module Series::<CamelSlug>`. `Studio::Exporter.source_files_for` tracks `require_relative` paths into `series/` and `.github/workflows/pages.yml` hashes `series/**/*.rb`.
- Dedicated Live Polyptych pages emit to `_site/series/<slug>/index.html` (plus `_site/series/index.html`) and sync Pause-All / Resume-All / Sync-Restart across iframes via the `postMessage` → `AsobiPlayer.follow` clock bridge injected in `Studio::SiteBuilder.write_gallery_html`. Auto-fallback to static SVGs triggers only on `prefers-reduced-motion: reduce`.

## Sequence Rules
- Never run `bin/preview-sequence` without `--no-open` in headless/CI checks (it launches the system browser via `open` / `xdg-open`).
- Every `sequences/<slug>/sequence.rb` must evaluate to a `Studio::Sequence` via `Studio::Sequence.define(...)`.
- Scenes subclass `Studio::Sequence::Scene`, receive a locked `stage`, return `Asobi::Art` from `#render(t)` (`t` in `[0, 1)`), return a 6-digit hex string from `#background`, and must **never** call `show`.
- Use `world_path(points, smooth:, closed:)` for anchored stems/paths (`Asobi.path` centers at `[0, 0]`), `rng(:subkey)` for deterministic randomness, and `.reduce(:+)` / `.sum(Asobi.nothing)` instead of bare `.sum` when combining `Asobi::Art` values.
- Keep scene/transition class names distinct or namespaced across sequences (`Studio::Sequence.load` uses `Kernel.load` into the global namespace).
- Keep `sequences/<slug>/SPEC.md` updated with scene durations, transitions, optional `Collections`, and stage preset — its `# Title`, optional `Collections`, `Created`, `Status`, and `## Concept` fields populate published GitHub Pages gallery cards.

## Shared Primitives Catalog (`lib/studio/`)
Check these shared modules before writing local math, color, curve, or grid helpers (`require_relative "../../lib/studio"`):
- `Studio.compose(*items)` — empty-safe composition (`Asobi.nothing` on empty, flat `Asobi::Many` for pictures, `+` chain for motions).
- `Studio::Palettes` — curated palettes (`MIDNIGHT_NEON`, `SUMI_GOLD`, `SOLAR_DRIFT`, `OCEAN_GLASS`, `BOTANICAL`, `CYBER_ROSE`) and `Palettes.bg(:night | :ink | :paper | :charcoal | :void)`.
- `Studio::Fonts` — local font registry (`assets/fonts/`, built-in `:cute` / `:fredoka` = Fredoka SemiBold; auto-resolves any `.ttf`/`.otf`/`.woff` in `assets/fonts/` by stem or family; `Fonts.available`, `Fonts.resolve`, `Fonts.font_face_css`, and `Fonts.fetch_google_font`).
- `Studio::Textures` — local seamless CC0 texture registry (`assets/textures/`, 26 bundled `512×512` JPEGs plus auto-discovered `.jpg`/`.png`/`.webp` or direct file paths; `Textures.available`, `Textures.resolve`, `Textures.data_uri`, and `Textures.asset_id`).
- `Studio::Materials` (alias `Studio::Fills`) — per-shape (`stage.circle(..., fill: mat)` / `art.with_material(mat)`) and compound-group (`stage.with_material(mat) { |g| ... }`) surface fills (`clay`, `snow`, `terrazzo`, `halftone`, `felt`, and `texture` / `image`) with `:object` / `:world` coordinate spaces, `edge_roughness:`, `boil_fps:`, `lighting:`, `stroke_mode: :separate | :unified`, and `desaturate:` tinting.
- `Studio::Effects` — opt-in whole-canvas physical mediums across 7 families (`paper`, `crt`, `canvas`, `risograph`, `lenticular`, `cross_stitch`, `watercolor`), wired via `canvas_effect: :preset` or `Studio::Effects.<family>(**opts)` on `Studio.sketch` / `stage` (or sequence-wide on `Studio::Sequence.define(..., canvas_effect: ...)`). See `.agents/skills/_shared/surfaces-and-effects.md` for exact presets, tuning knobs, texture keys, and creative-restraint rules.
- `Studio::Typography` — `opentype.js`-backed vector glyph shaper (`lib/studio/typography/shaper.mjs` + SHA-256 disk cache): `shape(text, font:, size:, tracking:, align:, valign:)`, `text(...)` (combined `Asobi::Path`), `glyphs(...)` (per-glyph `[0, 0]`-centered `local_art` + `(cx, cy)` centroids for independent letter animation), and `sample_points(text, step:)` for dot-field typography. Prefer `Studio::Typography` + local `assets/fonts/*.ttf` over external font URLs or bare `Asobi.text` for styled or kinetic text.
- `Studio::Ease` (aliased as `Studio::Sequence::Ease`) — `TAU`, `clamp`, `lerp`, `lerp_angle(deg_a, deg_b, u)` (*use instead of `lerp` for angles so rotations take the shortest path across `±180°` / `0°↔360°`*), `remap`, `apply(curve, u)`, curves (`:linear`, `:smoothstep`, `:smootherstep`, `:in_out_sine`, `:in_cubic`, `:out_cubic`, `:in_out_cubic`, `:in_out_quint`, `:out_back`, `:in_back`), `wrapped_delta`, `periodic_pulse(t, center, rise, fall)`, `attack_decay(progress, peak_at:, decay_power:)`, `window(sec, start_s:, in_s:, hold_s:, out_s:, ease_in:, ease_out:)` (*use instead of multi-branch `if/elsif` timing code for blinks, pop-ins, or held beats*), and `frame_index(t, total_frames)` / `stepped_state(t, total_frames:, hold_frames:, states:)` (*use for quantized harsh-noise or 10 fps line-boil cadences without loop-seam drift*).
- `Studio::Color` — `hex_to_rgb`, `rgb_to_hex`, `lerp(a, b, u, space: :oklab | :rgb)`, `sample(colors, t, space:)`, `lerp_palette(palette_a, palette_b, u, space:)` (*use when morphing a Hash or Array of scene colors across transitions or time-of-day shifts*), `tint(hex, amount)`, `shade(hex, amount, target:)`, and `ramp(hex, shade_target:)`.
- `Studio::Geometry` — `world_path(points, smooth:, closed:)`, `pill(w, h)`, `arch(w, h)`, `diamond(r)`, `star_spike(length, thickness)`, `crescent_moon(size)`, `cloud(size)`, `tapered_capsule(pt0, pt1, radius_start, radius_end)` (*use for rounded limbs, flippers, or articulated joints with tangent-matched flanks*), `deg_to_rad(deg)`, `polar_point(radius, deg, origin:)`, `rotate_point(point, deg, pivot:)` / `rotate_points(points, deg, pivot:)` (*use instead of local `Math::PI / 180.0` trig helpers*), `rotate_around(art, deg, pivot)` (*use instead of manual move-rotate-move*), `fk_two_bone(shoulder, upper_len, upper_deg, fore_len, fore_deg)` / `ik_two_bone(shoulder, target, upper_len, fore_len, bend_sign:)` (*use for two-bone articulated limbs*), `jitter_points(points, rng:, amp:)` / `boil_points(points, state:, id:, amp:)` (*pair `boil_points` with `Ease.stepped_state` for seam-safe line boil*), `arc_points(rx, ry, center:, start_deg:, end_deg:, steps:)` / `ellipse_points(rx, ry, center:, steps:)` (*use `ellipse_points` for closed shapes so there is no duplicate seam vertex*), `quad_bezier`, `cubic_bezier`, `cubic_point(pt0, pt1, pt2, pt3, u)` / `cubic_tangent(pt0, pt1, pt2, pt3, u)` (*use for moving sprites along Bézier trajectories and tangent-aligned rotation*), `sample_beziers`, `sample_path_commands(commands, steps:)`, `sample_polyline`, and `tapered_ribbon(spine, start_hw:, end_hw:, root_hw:, root_span:, caps: :none | :start | :end | :both)` (*use `caps: :end` / `:both` instead of tacking separate circles onto translucent ribbons*).
- `Studio::Layout` — `positions(count, span)`, `grid(cols:, rows:, width:, height:, margin_x:, margin_y:)`, `stratified_grid(...)`, and `min_distance_sample(points, count:, min_dist:, rng:)`.
- `Studio::PixelGrid` — integer pixel-grid buffer compiling horizontal RLE runs into one compound `Asobi::Path` per color (`PixelGrid.new(width, height, pixel_size:, background:, origin:)`, `#px`, `#hline`, `#vline`, `#fill_rect`, `#blit(rows, x:, y:, palette:)`, `#to_art(skip:)`). Use for 8-bit/pixel-art vistas, sprites, and dithered textures instead of emitting individual `rect` nodes.
- `Studio::Voxel` — pure-Ruby 3D orthographic/perspective voxel & variable-size solid engine (`camera(pitch:, yaw:, scale:, origin:, perspective:, light:)`, `tones(hex)` + `Studio::Color.ramp` interop, `scene(stroke: :self | :tinted | :none | "#hex", stroke_width:, occlusion_color:, tint_amount:, tint_target:)`) supporting unit integer grids (`set`/`voxel` with 6-neighbor occlusion culling + `O(N)` 3-axis traversal), variable-size solids (`box`, `slab`, `pillar`, `wedge`, `prism` with exact pairwise AABB topological sorting), 3D flat surfaces (`quad`, `box_decal`, `ground_shadow`, `billboard`, `face_projector` with skewed 3D `polygon`), `pixel_art` ASCII extrusion, `with_offset`, and `merge`.
- `Stage` / `Scene` shortcuts — `world_path(...)`, `rng(key)`, `grid(...)`, and `stratified_grid(...)` (auto-binding stage `width`, `height`, and deterministic `rng`).

## Growing Shared Primitives (Rule of Two & Propose-at-Hand-Back)
1. **Reuse first**: always use existing `lib/studio/` primitives instead of copy-pasting helpers across sketches or scenes.
2. **Recognize promotion candidates ("Rule of Two" + Generality Test)**: flag a helper for extraction when it appears in a **2nd sketch or sequence**, OR when it is a general animation/geometry building block (easing, color, curves, layouts, perspective, noise, wrapping) with **no hard-coded sketch constants** — never subject-specific artwork (e.g., mugs, leaves, or bespoke scene props).
3. **Propose at hand-back**: finish the current sketch or sequence cleanly first, then propose the candidate primitive (module, signature, and rationale) in your final summary so the user can approve before modifying `lib/studio/`.

## Approved Pure-Ruby Gems (Add Only When Needed)
Keep `Gemfile` minimal and portable across macOS and Linux CI — **do not add native-extension gems** (`polygon_clipper`, `rgeo`, `rubyvor`). Propose adding one of these pure-Ruby, zero-native-dep gems only when a piece clearly calls for it (see `ideas/technical/shared-primitives-and-gems.md` for concrete triggers and use cases):
- `geom2d` — polygon boolean ops (union/difference/intersection), line-segment intersections, and arc-to-Bézier math.
- `perlin_noise` — N-dimensional Perlin noise (2D/3D/4D for seamless looping flow fields, terrain, clouds, or organic textures).
- `vector2d` — immutable 2D vector arithmetic for particle physics, steering, boids, and spring simulations.

## Known Issues / Memory (Do Not Trip Over)
- `Studio::Sequence::FrameRenderer.source_files_for` hashes `Gemfile.lock`, `package-lock.json`, `lib/studio.rb`, rendering-only `lib/studio/**/*.rb` modules, `lib/studio/typography/*.mjs`, `assets/fonts/**`, `assets/textures/**`, and `sequences/<slug>/**/*.rb` (excluding `site_builder.rb`, `exporter.rb`, `loop_renderer.rb`, `video_renderer.rb`, `preview_builder.rb`, `sketch.rb`, and `chrome_rasterizer.mjs`). `PreviewBuilder` separately hashes `templates/sequence/preview.html.erb` and `preview_builder.rb`; pass `--force` to `bin/render-sequence` when editing `chrome_rasterizer.mjs`.
