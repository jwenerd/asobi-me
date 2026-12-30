# Asobi Creative Studio — Project Spec

This workspace is a spec-driven creative coding studio built on the [`asobi`](https://asobi.myura.me/) Ruby gem (**Object to Art. Art to Object.**). Standalone creative pieces live under `sketches/` with a `SPEC.md` and `sketch.rb`, while multi-scene storyboarded animations live under `sequences/` powered by `Studio::Sequence`.

---

## 1. Environment & Tooling

- **Ruby**: `3.4.1` pinned in `.ruby-version` (auto-activated via `chruby`).
- **Gemfile**: `asobi` (`~> 0.2.1`, zero native dependencies) + `rake`, plus `minitest`, `rubocop`, `rubocop-performance`, and `rubocop-rake` in `:development, :test`.
- **Media conversion**: `ffmpeg` (Homebrew) for converting browser-recorded `.webm` clips to `.mp4` or `.gif`, and stitching sequence segments into H.264 MP4s.
- **Headless Sequence Rasterizer & Typography Shaper**: Node.js (`>= 22` for built-in global `WebSocket` and ESM `opentype.js` `2.0`, tested on v26) + Google Chrome / Chromium (override via `CHROME_BIN`) + `ffmpeg`.
- **Testing & Linting**: `bin/rubocop` (custom `Studio/*` cops included) and `bundle exec rake test` (Minitest).
- **AI Agent Skills**: `.agents/skills/asobi/SKILL.md` (78-word `asobi` API), `.agents/skills/studio-ideas/SKILL.md` (concepts, sketch/sequence seeds & technical proposals in `ideas/`), `.agents/skills/idea-cleanup/SKILL.md` (post-implementation archiving & unblocking), `.agents/skills/sketch-grill/SKILL.md` & `.agents/skills/sketch-build/SKILL.md` (sketch spec grilling & build), and `.agents/skills/studio-sequences/SKILL.md`, `.agents/skills/sequence-grill/SKILL.md`, & `.agents/skills/sequence-build/SKILL.md` (`Studio::Sequence` contracts, spec grilling & build).

---

## 2. Directory Layout

```text
asobi-me/
├── .github/
│   └── workflows/
│       └── pages.yml          # GitHub Pages deploy on push to main (with export cache)
├── .ruby-version              # Pinned Ruby version (3.4.1)
├── .rubocop.yml               # Studio formatting rules & custom asobi cops
├── Gemfile / Gemfile.lock     # Bundled dependencies (asobi, rake, rubocop; macOS + x86_64-linux)
├── PROJECT_SPEC.md            # This studio specification
├── AGENTS.md                  # AI coding agent workspace instructions
├── README.md                  # Quick-start commands & cheat sheet
├── Rakefile                   # Task wrappers (new, live, export, site, media, sequence:*, test)
├── .agents/skills/
│   ├── asobi/                 # Official asobi SKILL.md (78-word API + gotchas)
│   ├── studio-ideas/          # Brainstorm & manage ideas/{concepts,sketches,sequences,technical}/
│   ├── idea-cleanup/          # Archive shipped ideas, promote contracts & unblock waiting seeds
│   ├── sketch-grill/          # Interactive sketch spec interview -> build-ready SPEC.md
│   ├── sketch-build/          # Spec-to-sketch build, export, visual QA & iteration
│   ├── studio-sequences/      # Studio::Sequence authoring, transitions & gotchas SKILL.md
│   ├── sequence-grill/        # Interactive sequence spec interview -> build-ready SPEC.md
│   └── sequence-build/        # Spec-to-sequence build, preview, MP4 render & iteration
├── ideas/
│   ├── README.md              # Central dashboard across concepts, seeds & technical proposals
│   ├── concepts/              # Living aesthetic worlds & interactive philosophies
│   ├── sketches/              # Candidate sketch seeds (with optional technical dependency links)
│   ├── sequences/             # Candidate sequence seeds (with optional technical dependency links)
│   ├── technical/             # Engineering proposals, studio plugins, tooling & gem watch-lists
│   └── archive/               # Completed technical proposals & graduated project seeds
├── bin/
│   ├── setup                  # Verify Ruby + install gems
│   ├── new-sketch             # Scaffold sketches/<slug>/ (SPEC.md + sketch.rb)
│   ├── live                   # Start live-reloading browser preview
│   ├── export                 # Headless SVG / standalone HTML exporter (per-sketch cached)
│   ├── build-site             # Static gallery site builder -> _site/
│   ├── convert-video          # ffmpeg WebM -> MP4 / GIF helper
│   ├── fetch-font             # Download static Google Fonts .ttf into assets/fonts/
│   ├── new-sequence           # Scaffold sequences/<slug>/ (SPEC.md + sequence.rb + scenes/)
│   ├── preview-sequence       # Build & open chunked HTML timeline player
│   ├── render-sequence        # Headless Chrome + ffmpeg cached MP4 video renderer
│   └── rubocop                # Studio Ruby linter wrapper
├── lib/
│   ├── studio.rb              # Shared loader for sketches, sequences & studio tools
│   ├── rubocop/               # Custom Studio/* cops for asobi conventions
│   └── studio/
│       ├── palettes.rb        # Reusable color palettes
│       ├── fonts.rb           # Local font registry (assets/fonts/) & Google Fonts .ttf fetcher
│       ├── typography.rb      # Studio::Typography vector glyph shaper & point sampler
│       ├── typography/        # opentype.js Node shaper (shaper.mjs)
│       ├── color.rb           # Studio::Color (hex/RGB, OKLab lerp, palette sampling & blending, ramps)
│       ├── ease.rb            # Studio::Ease (easing curves, lerp_angle, periodic_pulse, window, stepped_state)
│       ├── geometry.rb        # Studio::Geometry (world_path, capsules/ribbons, arcs, polar/rotate, Beziers, path commands)
│       ├── layout.rb          # Studio::Layout (positions, grid, stratified_grid, min_distance_sample)
│       ├── voxel.rb           # Studio::Voxel 3D orthographic/perspective voxel & solid engine
│       ├── voxel/             # Camera, FaceProjector, Scene (AABB sort, pixel_art, single-path strokes)
│       ├── stage.rb           # Shared immutable Studio::Stage base class & format presets
│       ├── sketch.rb          # Studio::Sketch::Stage & Studio.sketch DSL wrapper
│       ├── exporter.rb        # Headless Asobi::Sketch evaluator & SHA256-cached exporter
│       ├── site_builder.rb    # Static gallery + viewer page generator
│       ├── sequence.rb        # Studio::Sequence DSL & loader
│       └── sequence/          # Stage, Scene, Element, Ease alias, Timeline, Transitions, Renderers, CDP script
├── templates/
│   ├── SPEC.md.erb            # Per-project creative spec template
│   ├── sketch.rb.erb          # Starter templates (generative/object/interactive)
│   ├── site/                  # Gallery index, sketch viewer shell & CSS templates
│   └── sequence/              # Sequence SPEC, storyboard, scene & HTML timeline player templates
├── sketches/
│   └── <slug>/
│       ├── SPEC.md            # Creative brief, visual rules, gallery card metadata
│       ├── sketch.rb          # Self-contained asobi sketch ending with `show` or `Studio.sketch`
│       └── *.mp3 / *.wav      # Optional local audio for `play "track.mp3"`
├── sequences/
│   └── <slug>/
│       ├── SPEC.md            # Sequence concept, preset, duration & scene/transition breakdown
│       ├── sequence.rb        # Studio::Sequence.define storyboard DSL
│       ├── scenes/*.rb        # Scene subclasses (render, optional enter/exit & elements_at)
│       └── transitions/*.rb   # Optional custom Transition subclasses
├── test/
│   ├── sequence_test.rb       # Unit & integration tests for Studio::Sequence
│   └── sketch_stage_test.rb   # Unit & integration tests for Studio::Stage & Studio.sketch
├── assets/
│   ├── audio/                 # Shared audio library (copy or symlink into sketch folder)
│   ├── data/                  # Datasets (CSV/JSON/Ruby) for Object-to-Art visuals
│   └── fonts/                 # Vendored offline .ttf/.otf/.woff fonts & OFL notices
├── exports/
│   ├── <slug>/                # Cached .svg, .html, .export-meta.json outputs (gitignored)
│   └── sequences/<slug>/      # Cached preview.html, <slug>.mp4 & .cache/*.{json,mkv} (gitignored)
└── _site/                     # Generated static GitHub Pages gallery (gitignored)
```

---

## 3. Creative Project Lifecycle

0. **Explore & Seed (`studio-ideas`, optional)** — Riff on broad creative worlds (`ideas/concepts/`), spin out future sketch or sequence seeds (`ideas/sketches/`, `ideas/sequences/`), and capture enabling studio capabilities (`ideas/technical/`). When a technical proposal ships, run `idea-cleanup` to promote lasting rules here, move the finished proposal into `ideas/archive/`, and flip waiting seeds to `Ready to Grill`.
1. **Spec (`sketch-grill` / `sequence-grill` or manual)** — Invoke `sketch-grill` (or `sequence-grill`) to turn a fresh spark or an `ideas/` seed into a build-ready `sketches/<NN>-<slug>/SPEC.md` (or `sequences/<NN>-<slug>/SPEC.md`), or scaffold manually via `bin/new-sketch <slug> [--type generative|object|interactive] [--preset reel|widescreen|square|landscape|classic]` (`bundle exec rake "new[<slug>,<type>,<preset>]"`). Fill out `SPEC.md` with the concept, mood/palette, motion/reactivity rules, build plan, and target outputs.
2. **Build & Live Code (`sketch-build` + `bin/live`)** — Hand off `SPEC.md` to the `sketch-build` skill (which writes/iterates `sketch.rb`, passes `bin/rubocop` and `bin/export`, runs browser visual QA, and syncs `SPEC.md`), or run `bin/live <slug>` to save edits to `sketches/<slug>/sketch.rb` with instant browser reload without resetting motion phase or restarting audio.
3. **Extract Reusable Primitives (Rule of Two)** — Reuse existing helpers in `lib/studio/` (`Studio.compose`, `Studio::Ease`, `Studio::Color`, `Studio::Geometry`, `Studio::Layout`, `Studio::Voxel`, `Studio::Palettes`, and `Stage` shortcuts) before adding local helpers. When a general math, color, curve, or layout primitive appears in a second sketch/sequence (with no sketch-specific constants or subject-specific artwork), propose promoting it into `lib/studio/` at hand-back for user approval.
4. **Export (Cached)** — Run `bin/export <slug>` (or `bin/export` for all sketches) to produce:
   - `.svg` for static art (and keyframe `.svg` snapshots of motions via `--at <seconds>`),
   - standalone `.html` for looping/interactive/audio-carrying motions.
   - Unchanged sketches are skipped automatically via per-sketch `SHA256` digests in `exports/<slug>/.export-meta.json` (use `--force` to re-render or `--prune` to remove exports for deleted sketches).
5. **Build & Publish Gallery** — Run `bin/build-site` (or `bundle exec rake site`) to assemble the newest-first static gallery in `_site/` (published gallery animations mount `AsobiPlayer` with `{ controls: false, keys: false }` to hide the studio `record` / `code` overlay controls while leaving local `bin/live` and `exports/` unchanged). Pushing to `main` runs `.github/workflows/pages.yml`, which restores cached `exports/`, renders only changed sketches, builds `_site/`, and deploys to GitHub Pages automatically.
6. **Record & Convert Video** — Press **`R`** in the live browser preview to record video (`.webm`), then run `bin/convert-video recording.webm --mp4 --gif` to produce shareable clips under `exports/`.

---

## 4. Sketch Conventions

- Keep every `sketches/<slug>/sketch.rb` directly runnable by `bundle exec asobi sketches/<slug>/sketch.rb`.
- Always end a sketch with either `show <picture_or_motion>, on: ..., paper: ..., grain: ...` or `Studio.sketch(preset: ..., on: ..., grain: ..., seed: ...) do |stage| ... end` (which wraps `Asobi::Sketch.show` using `Studio::Sketch::Stage`, a subclass of the shared `Studio::Stage`).
  - This allows both live preview (`bin/live`) and headless export (`bin/export`) to work automatically with zero boilerplate.
- **Shared library usage**:
  ```ruby
  require_relative "../../lib/studio"
  ```
- **Stage & Preset DSL (optional / used by new templates)**:
  ```ruby
  Studio.sketch(preset: :square, on: Studio::Palettes.bg(:night), grain: true, seed: 42) do |stage|
    rng = stage.rng(:stars)
    # Use stage.width, stage.height, stage.half_w, stage.half_h, stage.world_path(...)
  end
  ```
- **Pure-Ruby domain models (Object to Art)**:
  - Define `def to_art` on your Ruby classes.
  - `include Asobi::Art` to enable chaining `asobi` words (`.colored`, `.spin`, `.move`, `.glowing`) directly on instances.
  - Use `require "asobi/pure"` in standalone Ruby scripts/libraries where core extensions on `Numeric`/`String`/`Array`/`Hash` should be avoided.
- **Audio & VJ sketches**:
  - `play "song.mp3"` resolves files relative to the sketch's own folder (`sketches/<slug>/`). Store track files inside `sketches/<slug>/` (or symlink from `assets/audio/`).
  - Embedded audio in exported `.html` supports files up to 20 MB.
  - Use `controls: false` in `show` for clean projection/VJ views (`f` = fullscreen, `m` = mute, `r` = record).
- **Determinism**:
  - Pass explicit `seed:` arguments to `.scattered(over: ..., seed: 42)` so exports and re-renders are reproducible.
- **Gallery Metadata (`SPEC.md`)**:
  - `Studio::SiteBuilder` reads `# Title`, optional `Collections`, `Created`, `Status`, `Canvas / Paper` (`[w, h]`), and the first paragraph under `## Concept` from each piece's `SPEC.md` to build the newest-first gallery cards, collection filters, and viewer framing. Keep those fields accurate when creating or updating a piece.

---

## 5. Multi-Scene Sequence System (`Studio::Sequence`)

`Studio::Sequence` extends `asobi` for multi-scene, multi-transition storyboarded pieces (`sequences/<slug>/`) without `asobi`'s 900-frame single-Reel cap, while preserving pure immutable SVG composition.

### Sketches vs. Sequences

| Dimension | Sketch (`sketches/<slug>/`) | Sequence (`sequences/<slug>/`) |
| :--- | :--- | :--- |
| **Structure** | Single `sketch.rb` ending with `show` | `sequence.rb` DSL + `scenes/*.rb` (+ optional `transitions/*.rb`) |
| **Max frames / playback** | Up to 900 frames in one `Asobi::Reel` | Arbitrary total duration via chunked segments (`SceneSegment` + `BridgeSegment`) |
| **Interactivity / audio** | Native (`when_clicked`, `:mic`, `play`) | Non-interactive deterministic motion & video |
| **Preview & export** | `bin/live`, `bin/export` (`.svg`/`.html`), `_site/` | `bin/preview-sequence` / `bin/export` (`preview.html`, `player.html`, `preview.svg`), `_site/`, `bin/render-sequence` (MP4) |

### Pipeline Architecture

```mermaid
flowchart LR
  SRC["sequences/&lt;slug&gt;/<br/>sequence.rb + scenes/*.rb"] --> LOAD["Studio::Sequence.load<br/>(auto-load + define)"]
  LOAD --> COMPILE["Timeline.compile<br/>(SceneSegment &amp; BridgeSegment)"]
  COMPILE --> RENDER["FrameRenderer.render_segment<br/>(Asobi::Memo + SVG.fragment)"]
  RENDER --> PREVIEW["PreviewBuilder<br/>.cache/*.json -&gt; preview.html"]
  RENDER --> VIDEO["VideoRenderer<br/>chrome_rasterizer.mjs (CDP)<br/>-&gt; .cache/*.mkv"]
  VIDEO --> FFMPEG["ffmpeg concat<br/>-&gt; &lt;slug&gt;.mp4"]
```

### Sequence Lifecycle

1. **Scaffold** — `bin/new-sequence <slug> [--preset reel|widescreen|square]` (or `bundle exec rake "sequence:new[<slug>,<preset>]"`).
2. **Author** — Implement `Scene` subclasses in `sequences/<slug>/scenes/*.rb` and wire scenes/transitions in `sequences/<slug>/sequence.rb` (see `sequences/01-solar-greenhouse/` as the pilot reference).
3. **Preview & Export** — `bin/preview-sequence <slug> [--no-open] [--force]` (or `bin/export <slug>`) builds the self-contained chunked HTML timeline player (`exports/sequences/<slug>/preview.html`), the compact gallery embed player (`player.html`), and a pure-Ruby SVG hero still (`preview.svg`, customizable via `poster:` in `sequence.rb`).
4. **Publish Gallery** — `bin/build-site` (and `.github/workflows/pages.yml`) publishes sequences alongside sketches in `_site/sequences/<slug>/` with an embedded timeline player and source accordions.
5. **Render Video** — `bin/render-sequence <slug> [--force] [--repeat N] [--out PATH]` rasterizes each uncached segment in one persistent Headless Chrome page via `chrome_rasterizer.mjs` into lossless `.cache/*.mkv` segments and stitches them with `ffmpeg` into `exports/sequences/<slug>/<slug>.mp4`.
6. **Lint & Test** — Run `bin/rubocop` and `bundle exec rake test`.

### Locked `Stage` Presets

A `Sequence` creates one frozen `Studio::Sequence::Stage` (inheriting from the shared `Studio::Stage` base class in `lib/studio/stage.rb`) shared across all scenes and transitions:

| Preset | Logical `paper` | `scale` | Output Pixels | Aspect |
| :--- | :--- | :--- | :--- | :--- |
| `:reel` | `[270, 480]` | `4` | `1080×1920` | 9:16 |
| `:widescreen` | `[480, 270]` | `4` | `1920×1080` | 16:9 |
| `:square` | `[360, 360]` | `3` | `1080×1080` | 1:1 |
| `:landscape` | `[400, 300]` | `3` | `1200×900` | 4:3 |
| `:classic` | `[220, 220]` | `4` | `880×880` | 1:1 |

Custom `paper: [w, h]`, `scale:`, `fps:` (default `30`), `grain:` (default `false`), and `seed:` (default `42`) can be passed to `Studio::Sequence.define`. Scenes get `width`, `height`, `half_w`, `half_h`, `fps`, `world_path(points, smooth:, closed:)` (to keep world-space anchor coordinates instead of `Asobi.path`'s auto-centering), and `rng(subkey = nil)` (SHA256-isolated `::Random`).

### 3-Tier Progressive Opt-In `Scene` Contract & Timing

- **Tier 1 (Required)**: `#background` returning a 6-digit hex string (`"#rrggbb"`) and `#render(t)` returning `Asobi::Art` for `t ∈ [0, 1)`. Never call `show` inside a scene.
- **Tier 2 (Optional — for `:choreography`)**: `#render_enter(t, u)` and `#render_exit(t, u)` (`u ∈ (0, 1)`), with default opacity-fade fallbacks.
- **Tier 3 (Optional — for `:swarm_morph`)**: `#elements_at(t)` returning `Array<Studio::Sequence::Element>` (`:circle`, `:square`, `:rect`, `:pill`, `:arch`, `:diamond`, `:petal`, `:star`).
- **Integer-Frame & Live Continuity**: `Timeline.compile` quantizes durations to integer frames (`[(duration * fps).round, 1].max`), renders each scene once per loop (`loop_frames`) and repeats it `loops` times in preview/concat, and appends a `1.5s` `:choreography` closing bridge when `loop: true` and `> 1` scenes omit a trailing transition. Across any `b`-frame bridge, `u = (idx + 1) / (b + 1)` stays strictly inside `(0, 1)` while `t_from` advances via live post-roll and `t_to` leads via live pre-roll so boundary frames never duplicate or stutter.

### Built-In Transitions

| Kind | Options (Defaults) | Scene Hooks Used | Notes |
| :--- | :--- | :--- | :--- |
| `:choreography` | `overlap: 0.35`, `ease: :in_out_cubic`, `bg_ease: ease` | `render_exit`, `render_enter` | Overlapping exit/enter windows around `u = 0.5` |
| `:camera` | `mode: :pan`, `direction: :up`, `zoom: 3.0`, `focal: [0.0, 0.0]`, `ease: :in_out_cubic` | `render` | Pan (`:up/:down/:left/:right`) with 160px gradient seam band, or `:zoom_in`/`:zoom_out` |
| `:swarm_morph` | `ease: :in_out_cubic`, `swirl: 0.35`, `stagger: 0.30`, `edge_fade: 0.18` | `elements_at`, `render` | Curved swirl arcs via `:circle` beads + OKLab color; falls back to `:crossfade` if empty |
| `:crossfade` | `ease: :in_out_cubic` | `render` | Smooth opacity dissolve + OKLab background blend |
| `:cut` | — | `render` | Hard cut at `u = 0.5` |

Custom transitions subclass `Studio::Sequence::Transition` in `sequences/<slug>/transitions/*.rb` and implement `#render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)` returning `{ picture:, background: }`.

### Caching & Known Caveats

- **Per-segment SHA256 caching**: `PreviewBuilder` caches `.cache/<seg_id>_<digest>.json` and `VideoRenderer` caches `.cache/<seg_id>_<digest>.mkv` using `FrameRenderer.segment_digest` (which hashes `Gemfile.lock`, `package-lock.json`, `lib/studio.rb`, rendering-only `lib/studio/**/*.rb`, `lib/studio/typography/*.mjs`, `assets/fonts/**`, `assets/textures/**`, and `sequences/<slug>/**/*.rb`). `PreviewBuilder` separately hashes `templates/sequence/preview.html.erb` and `preview_builder.rb`; `chrome_rasterizer.mjs` is not in the digest, so pass `--force` to `bin/render-sequence` after editing it.

---

## 6. `asobi` Runtime Model, Native Reactivity & Gotchas

### How `asobi` Works (Reel + Reactive Parts)
Unlike p5.js or Processing, **`asobi` does not execute Ruby in the browser during playback**:
1. **Ruby compiles a `Reel`**: Evaluating `sketch.rb` produces a JSON `Reel` of pre-rendered SVG frame fragments (up to `900` frames at `30` fps) plus optional nested reactive `parts` referenced via `<!--asobi:p1-->` markers (`1` loop for event triggers, or `61` frames spanning `0.0..1.0` for continuous `by(...)` value inputs; nested markers compose up to `MAX_DEPTH = 32`).
2. **Browser plays the `Reel`**: Zero-dependency `AsobiPlayer` (`player.js`) swaps SVG fragments, runs Web Audio FFT analysis (`:mic` and `:music`) and 16-voice pluck/drum synthesis (`sounding`), records `.mp4`/`.webm` (`R`), and hot-swaps updated Reels over SSE (`/events`) in `bin/live` without resetting clock phase or restarting audio.

### Native Interactivity & Audio Summary
- **Pointer & Keyboard**: `when_clicked`, `while_hovered`, `when_pressed("a" | :space | nil)`, and `0.0..1.0` value scrubbing via `by(:mouse_x)` / `by(:mouse_y)`.
- **Audio Input (`:mic`) & Track Playback (`play` / `:music`)**: Beat onset trigger `on_beat(:mic | :music)` (20–250 Hz) and auto-leveled `0.0..1.0` analyzers `by(:mic | :music, :low | :mid | :high | :pitch)` (`play "track.mp3"` embeds up to 20 MB in standalone `.html`).
- **Web Audio Synth (`sounding`)**: `:pop`, `:kick`, `:snare`, `:hat`, `:clap`, `:bell`, or notes `:c1..:b7` (`:c4`, `:cs4`, `"Bb3"`).

### Key Rules & Gotchas

- Origin `[0, 0]` is at the center; positive `y` points **down** (`move(up: 20)` subtracts `y`).
- Motion durations (`every:`) must be **non-negative** (`>= 0`). Use `clockwise: false` for reverse rotation/orbit.
- Do not chain `array.to_art.in_fan` (since `array.to_art` arranges items in a row first); build centered items with `.repeat(n).in_fan` or lay them out with `.in_ring(r)`.
- `sounding(...)` must follow an event reaction (`when_clicked`, `while_hovered`, `when_pressed`, `on_beat`) — never `by(...)` or an unreactive motion.

---

## 7. Thematic Series (`series/`) & Live Polyptychs

A **Series** groups 3–6 (soft cap ~8) standalone sketches sharing a cohesive theme, visual grammar, and progression axis without changing how individual sketches live in `sketches/<NN>-<slug>/`.

- **Manifest (`series/<slug>/SERIES.md`)**: Authoritative ordered `## Members` list, shared spine, optional `Collections` (otherwise derived as union of members), and narrative.
- **Optional Shared Kit (`series/<slug>/shared.rb`)**: Series-specific props/framing helpers namespaced under `module Series::<CamelSlug>` (tracked automatically by `Studio::Exporter.source_files_for` and CI's `pages.yml` cache key).
- **Skills**: `series-grill` (spine-first interview writing `SERIES.md` + all member `SPEC.md`s) and `series-build` (anchor-first build + unified Chrome CDP contact sheet via `bin/series-sheet <slug>`).
- **Static Gallery**: `Studio::SiteBuilder` generates `_site/series/index.html` and aspect-aware Live Polyptych pages at `_site/series/<slug>/index.html` with synchronized Pause-All / Resume-All / Sync-Restart via `AsobiPlayer.follow`, automatic SVG fallback on `prefers-reduced-motion: reduce`, a `series` tab on `index.html`, and Series badge + Prev/Next links on member sketch pages.

---

## 8. Reference Links

- Official site: https://asobi.myura.me/
- Step-by-step Guide: https://asobi.myura.me/guide
- Full 78-Word Reference: https://asobi.myura.me/reference
- Browser Playground (ruby.wasm): https://asobi.myura.me/playground
- GitHub Repository: https://github.com/Hayato1031/asobi
