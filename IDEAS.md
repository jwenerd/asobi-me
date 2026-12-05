# Studio Ideas & Capability Notes

Notes on `asobi` (`0.2.1`) capabilities, architectural boundaries, and planned studio tooling ideas — centered around building a local interactive playground for live parameter tweaking, audio testing, and MIDI control.

---

## 1. How `asobi` Works (Architectural Mental Model)

Unlike p5.js or Processing (which execute user code live every frame), **`asobi` does not run Ruby in the browser during playback**:

1. **Ruby builds a Reel**: Ruby evaluates `sketch.rb` into a JSON `Reel` containing pre-rendered SVG frames (up to `900` frames, default `30` fps) plus optional nested reactive `parts` (each pre-rendered as its own frame strip — one loop for event triggers, or `61` frames spanning `0.0..1.0` for continuous `by(...)` inputs).
2. **Browser plays the Reel**: A zero-dependency JS player (`AsobiPlayer`) renders the SVG frames, runs Web Audio analysis/synthesis, handles mouse/keyboard triggers, and accepts live Reel updates over Server-Sent Events (`/events`) without resetting the animation clock or restarting audio.

**Implications for tooling:**
- **Strengths**: Pure immutable values, crisp vector `.svg`, self-contained `.html` exports (with embedded audio up to 20 MB), phase-preserving live reload, zero runtime backend for GitHub Pages.
- **Constraints**: Live real-time scrubbing of *arbitrary Ruby geometry parameters* requires either (a) pre-baking a parameter axis into a `61`-frame reactive part, or (b) a local Ruby server that re-evaluates the sketch and streams updated Reels on demand.

---

## 2. Native `asobi` Capabilities Reference

### Core Art & Motion (78-word vocabulary)
- **Object ↔ Art**: Convert `Numeric`, `String`, `Array`, `Range`, `Hash`, or custom Ruby classes (`def to_art` + `include Asobi::Art`) into immutable vector values.
- **Shapes (22)**: `circle`, `ellipse`, `rect`, `square`, `triangle`, `polygon`, `star`, `line`, `text`, `path` (straight or `smooth: true`), `arc`, `wave`, `ring`, `heart`, `petal`, `moon`, `drop`, `cloud`, `space`, `nothing`, `hsl`, `gray`.
- **Composition & Layout**: `on`, `under`, `+`, `beside`, `above`, `repeat`/`*`, `in_row`, `in_column`, `in_grid`, `in_ring`, `in_fan`, `in_spiral`, `scattered(seed:)`, `change_each { |one, t, i| ... }`.
- **Color & SVG Effects**: Solid fills, cycling palettes, linear/radial gradients (`colored(from:, to:, angle:, around:)`), `outlined`, `stroke`, `opacity`, `glowing`, `blurred`, `blended` (`:screen`, `:multiply`, `:overlay`, `:lighten`, `:darken`, `:difference`), `shadowed`, `clipped_by`, plus `grain: true` on `show`.
- **Looping Motion**: `spin`, `pulse`, `sway`, `orbit`, `fade`, `bounce`, `drift`, `shift_color`, `one_by_one`, `trail`, `animate(seconds) { |pic, t| ... }`, `at(seconds)`.
- **Built-in Player**: In-browser video capture (`R` → `.mp4`/`.webm`, including `asobi`'s own audio), code overlay (`C`), fullscreen (`F`), mute (`M`).

### Native Interactivity & Audio — **Supported Out of the Box**
- **Pointer & Keyboard**:
  - `when_clicked`, `while_hovered`, `when_pressed("a")` (or `:space`, `"ArrowUp"`, or any key).
  - Continuous `0.0..1.0` scrubbing: `by(:mouse_x)`, `by(:mouse_y)`.
  - Reactive parts are immutable pictures, so `dot.pulse.when_clicked.repeat(12).in_ring(60)` creates 12 independently clickable elements.
- **Live Audio Input (`:mic`)**:
  - Uses `getUserMedia` with `echoCancellation: false`, `noiseSuppression: false`, `autoGainControl: false` — works with microphones, USB audio interfaces, line-in, or macOS virtual loopback (e.g. BlackHole routing Ableton/Spotify/synths).
  - Beat trigger (low-frequency onset detection, 20–250 Hz): `on_beat` / `on_beat(:mic)`.
  - Continuous `0.0..1.0` analyzers (auto-leveled with noise gate):
    - `by(:mic)` — overall RMS loudness
    - `by(:mic, :low)` (20–250 Hz), `by(:mic, :mid)` (250–2000 Hz), `by(:mic, :high)` (2000–12000 Hz)
    - `by(:mic, :pitch)` — spectral centroid mapped logarithmically across 80–4000 Hz
- **Audio Track Playback (`:music`)**:
  - `play "track.mp3", volume: 0.7` loops a local audio file (`.mp3`, `.wav`, `.m4a`, `.aac`, `.ogg`, `.opus`, `.flac`, `.webm`; up to 20 MB embedded in standalone `.html`).
  - Feeds the same analyzers via `on_beat(:music)` and `by(:music, :low / :mid / :high / :pitch)`.
  - Saving code edits in `bin/live` keeps the same track playing without restarting.
- **Built-in Web Audio Synth (`sounding`)**:
  - Attach after `when_clicked`, `while_hovered`, `when_pressed`, or `on_beat` (never after `by(...)`).
  - 6 percussive/FX presets: `:pop`, `:kick`, `:snare`, `:hat`, `:clap`, `:bell`.
  - Musical notes (octaves 1–7, mapped internally to MIDI note numbers): `:c4`, `:cs4`, `"Bb3"`, etc. (lowpass-filtered triangle pluck, up to 16 voices with soft compression).

### Not Built In Natively
- **No native MIDI input** (`by(...)` only supports `:mouse_x`, `:mouse_y`, `:mic`, `:music`).
- **No native UI controls** (sliders, knobs, color pickers, dropdowns, toggles).
- **No native audio input device selector** (browser picks OS default device).
- **Audio limits**: One `play` song per sketch, no custom effect sample files for `sounding`, no exact-pitch/note detection triggers on audio input.

---

## 3. Planned Studio Ideas

### Idea A: Interactive Parameter Playground (`bin/playground <slug>`)

Build a local, zero-extra-gem browser playground in this repo using Ruby stdlib (HTTP + SSE) + `Asobi::Sketch` + `Asobi::Reel` + `AsobiPlayer`, keeping every sketch 100% compatible with `bin/live`, `bin/export`, and GitHub Pages.

#### Declarative Parameter API (`lib/studio/params.rb`)
Sketches declare adjustable parameters with sensible defaults. When evaluated outside the playground (`bin/live`, `bin/export`, CI), `Studio.params` simply returns the defaults so sketches remain self-contained and reproducible.

```ruby
p = Studio.params do |c|
  c.slider :count,   3..24,     default: 8, step: 1
  c.slider :spread,  10..120,   default: 42
  c.slider :speed,   1.0..10.0, default: 4.0, step: 0.5
  c.color  :accent,  default: "#e11d48"
  c.select :palette, Studio::Palettes.names, default: :neon
  c.toggle :grain,   default: true
end
```

#### Playground UX & Pipeline
- **Split UI**: Live `AsobiPlayer` stage + collapsible side drawer with sliders, numeric readouts, color pickers, selects, toggles, randomize-seed button, and reset-to-defaults.
- **Fast scrubbing with two-phase rendering**:
  1. While dragging a slider: immediately render and push a single-frame preview (`Asobi::Reel.preview` or `motion.at(t)`) for low-latency visual feedback.
  2. On release (or brief debounce): compute the full looping `Reel` incrementally via `Asobi::Reel.steps`, cancelling any in-flight build if another change arrives.
- **Editor-friendly live reload**: Watching `sketch.rb` on disk still works — saving code edits updates the sketch while keeping your current slider overrides intact (updating control ranges/new controls automatically).
- **Preset & Write-Back Workflow**:
  - Save / recall named presets locally (e.g., `presets.json` or browser `localStorage`).
  - **"Copy params"** and **"Write defaults to `sketch.rb`"** actions so discovered settings can be locked into the committed sketch cleanly.

---

### Idea B: Custom MIDI Input (Web MIDI API + Studio Bridge)

Add a **MIDI** section to the playground UI using the browser's native Web MIDI API (works in Chrome/Edge with USB hardware controllers and virtual macOS IAC Driver buses).

#### Mode 1 — 60 fps Real-Time Browser Modulation (Zero Ruby Latency)
- **MIDI Note On → Triggers**: Map incoming MIDI notes (or drum pads) directly to `when_pressed(...)` keys so hardware pads/keyboards trigger reactive animations and `sounding(...)` notes/drums instantaneously.
- **MIDI CC (`0..127` → `0.0..1.0`) → Continuous Frame Scrubbing**:
  - **Quick path (no gem changes)**: Route MIDI CC values into `AsobiPlayer._internals.feed("mic", { volume, low, mid, high, pitch, beat })` (and optionally `"music"`), giving up to 5–10 smooth 60 fps channels + 2 beat triggers that work with standard `by(:mic, ...)` sketches.
  - **Extended studio path**: Add arbitrary named `midi_cc` value channels in the playground player wrapper for sketches that need more independent 60 fps axes.

#### Mode 2 — MIDI Learn → Ruby Parameters
- Add a **MIDI Learn** button next to every slider/toggle in the playground drawer: click Learn, twist a knob on your controller, and bind that CC channel to the parameter.
- Incoming CC changes throttle smoothly into preview frames while moving, then finalize the full loop once the knob settles — letting physical knobs sculpt structural Ruby parameters (`count`, `columns`, `seed`, geometry math, palettes).

#### Optional Future Extension
- Native Ruby CoreMIDI or OSC receiver for driving `bin/playground` or live visuals directly from Ableton / TidalCycles / Strudel / Sonic Pi without needing browser focus.

---

### Idea C: Audio Input Picker, Live Meters & Silent Testing Panel

Enhance audio-reactive (`:mic` / `:music`) development inside `bin/playground`:

- **Input Device Selector**: List audio inputs via `navigator.mediaDevices.enumerateDevices()` and route the chosen stream (`AudioContext#createMediaStreamSource`) into `AsobiPlayer._internals.connect("mic", sourceNode)` so you can pick a USB interface or BlackHole loopback directly in the UI.
- **Real-Time Telemetry Meters**: Display live bars for `volume`, `low`, `mid`, `high`, `pitch`, and a `beat` indicator using `AsobiPlayer._internals.sound()` next to the canvas.
- **Drag-and-Drop Audio Tester**: Temporarily test any local `.mp3`/`.wav` against a `:music`-reactive sketch without editing `play "..."` lines.
- **Silent Test Signals**: Manual **Pulse Beat** button, tap-tempo beat generator, and simulated `low`/`mid`/`high`/`pitch` test faders (backed by `AsobiPlayer._internals.feed(...)`) so audio-reactive visuals can be designed and tuned even without playing loud audio.

---

## 4. Compatibility & Architecture Guardrails

- Every `sketches/<slug>/sketch.rb` must continue ending with `show ...` and run cleanly under `bundle exec asobi`, `bin/live <slug>`, `bin/export <slug>`, and `bin/build-site`.
- Keep all new studio code under `lib/studio/` (`params.rb`, `playground.rb`) and `bin/playground`, with zero additional gem dependencies.
- Because `Studio::Exporter.fingerprint` hashes `lib/**/*.rb`, changes to `lib/studio/params.rb` will automatically invalidate stale export caches when needed.

---

## 5. Starter Playground Sketch Ideas (to Validate Tooling)

1. **Parameterized Generative Bloom**: Sliders for petal count, inner radius, twist angle, glow size, color gradient, and loop duration — great for testing fast preview + full-loop rebuild + write-back to `sketch.rb`.
2. **Audio-Reactive VJ Rings / Grid**: `by(:mic, :low / :mid / :high / :pitch)` + `on_beat` paired with the playground's live FFT meters, device picker, and silent beat-tap tester.
3. **MIDI Visual Pad / Synth Instrument**: Grid of reactive shapes (`when_pressed` + `sounding` notes/drums) triggered by either computer keyboard or a MIDI controller pad/keyboard, with CC knobs modulating glow/scale/color.

---

## 6. Known Follow-Up Fixes (Sequence System Audit)

Audit notes from PR #9 (`Studio::Sequence`) to address in a dedicated follow-up code PR:

1. **Add `minitest` to `Gemfile`**: `Rakefile` defines `task :test` calling `ruby test/sequence_test.rb`, which currently fails under `bundle exec rake test` (`LoadError: cannot load such file -- minitest/autorun`) because `minitest` is missing from `Gemfile` (`group :development, :test`).
2. **Protect `exports/sequences/` from `Studio::Exporter.prune!`**: `bin/export --prune` and `bundle exec rake site` currently remove `exports/sequences/` because `Studio::Exporter.prune!` (`lib/studio/exporter.rb`) deletes any directory inside `exports/` that does not match a sketch slug.
3. **Expand `FrameRenderer.source_files_for` cache inputs**: `lib/studio/sequence/frame_renderer.rb` currently hashes `Gemfile.lock`, `lib/studio/sequence/**/*.rb`, and `sequence.source_dir/**/*.rb`, omitting `lib/studio/palettes.rb`, `lib/studio/sequence/chrome_rasterizer.mjs`, and `templates/sequence/preview.html.erb` (and `Studio::Sequence.load` should sort `Dir.glob` results for deterministic load order).

---

## 7. Future Primitives & Pure-Ruby Gem Use Cases

Guidelines for recognizing when a creative brief calls for either a new pure-Ruby gem from the approved list or promoting another shared module into `lib/studio/`.

### Approved Pure-Ruby Gems (Unbundled Until Needed)

| Gem | Trigger / When to Suggest | Creative Coding Use Cases |
| :--- | :--- | :--- |
| **`geom2d`** | Cutouts, boolean overlaps, exact intersections, or CAD-like vector masks that `clipped_by` or overlapping solid fills cannot express cleanly. | - **Laser-cut / stained-glass boolean shapes** (subtracting interlocking cutouts, unioning overlapping ribbons into one clean outline).<br>- **Raycasting & line-of-sight geometry** (computing exact segment intersections inside generative architectural grids or light beams).<br>- **True circular-arc-to-Bézier conversion** for plotting clean geometric lettering and mechanical gears. |
| **`perlin_noise`** | Organic, spatially coherent motion or fields where layered sine waves look too periodic/mechanical. | - **Seamless looping 3D/4D noise fields** (sample a circle in 3D/4D noise space `n[x, y, cos(TAU*t), sin(TAU*t)]` so flow fields loop seamlessly).<br>- **Flow-field streamlines, wind/water ripples, topographic contours, and atmospheric clouds**.<br>- **Organic brush wobble / hand-drawn jitter** along strokes without sudden frame-to-frame popping. |
| **`vector2d`** | Multi-agent simulations or physics-driven motion where `[x, y]` array math becomes noisy or error-prone. | - **Boids / flocking / murmurations** (cohesion, alignment, separation steering vectors).<br>- **Particle emitters, gravity wells, orbital slingshots, and spring-damper chains**.<br>- **Force-directed layouts** for node-link Object-to-Art diagrams. |

### Candidate `lib/studio/` Primitives to Watch For (Rule of Two)

- **`Studio::Camera25D` (1-point perspective + depth sorting)**: Already emerging independently in `08-lofi-space-roadway`, `11-lofi-space-roadway-reel`, and `13-starfield-mugs` (`z` depth wrapping, `VP + world / z` projection, far/near fade, and painter's-order `-z` sort). Promote if a 4th perspective-tunnel sketch or sequence scene uses the same projection loop.
- **`Studio::Layout.toroidal_wrap` (edge-wrapping copies)**: Used in `07-chromatic-orb-overlaps` (`x ± wrap_w`, `y ± wrap_h` ghost copies when straddling canvas edges). Promote when a 2nd looping toroidal drift sketch or scene needs seamless edge wrapping.
- **3D Surface Projection (`pitch`/`yaw`/`roll`)**: Used in `12-monstera-breeze` for botanical leaf curvature. Keep local until a 2nd 3D-tilted card/foliage/origami piece needs Euler rotation + perspective foreshortening.
