# Interactive Parameter Playground (`Studio.params` + `bin/playground`)

- **Status**: Proposed
- **Scope**: CLI Tooling & Studio DSL (`lib/studio/params.rb`, `lib/studio/playground.rb`, `bin/playground`)
- **Unlocks**: Live slider/color/palette tweaking, preset saving, and structural MIDI knob sculpting (with [MIDI Reactivity](./midi-reactivity.md))

## Goal & Motivation

Pre-rendered `asobi` reactive parts (`61`-frame strips) excel at 60 fps transforms, opacity, color shifts, and single-axis morphs — **but** they cannot evaluate multi-parameter Ruby geometry math live (such as changing petal counts, grid columns, random `seed` values, or multi-variable Bezier curves simultaneously).

A local browser playground (`bin/playground <slug>`) built purely on Ruby stdlib (`TCPServer` + SSE) + `Asobi::Sketch` + `Asobi::Reel` + `AsobiPlayer` lets you sculpt structural Ruby parameters interactively, save presets, and write chosen defaults back to `sketch.rb` — while keeping every sketch 100% compatible with `bin/live`, `bin/export`, and GitHub Pages.

---

## Proposed Design / API

### 1. Declarative Parameter DSL (`lib/studio/params.rb`)

Sketches declare adjustable parameters with sensible defaults. Outside the playground (`bin/live`, `bin/export`, CI), `Studio.params` simply returns the frozen default values so sketches remain deterministic and self-contained:

```ruby
p = Studio.params do |c|
  c.slider :count,   3..24,     default: 8, step: 1
  c.slider :spread,  10..120,   default: 42
  c.slider :speed,   1.0..10.0, default: 4.0, step: 0.5
  c.color  :accent,  default: "#e11d48"
  c.select :palette, Studio::Palettes.names, default: :botanical
  c.toggle :grain,   default: true
end
```

### 2. Playground UX & Two-Phase Rendering Pipeline

- **Split UI**: Live `AsobiPlayer` stage alongside a collapsible side drawer with sliders, numeric readouts, color pickers, selects, toggles, a randomize-seed button, and reset-to-defaults.
- **Fast Scrubbing via Two-Phase Reels**:
  1. **While dragging**: Immediately evaluate and push a 1-frame preview (`Asobi::Reel.preview` or `motion.at(t)`) for low-latency visual feedback (~5–15 ms).
  2. **On release / debounce**: Build the full looping `Reel` incrementally via `Asobi::Reel.steps`, cancelling any in-flight build if a newer parameter edit arrives.
- **Coexists with File Watching**: Saving edits to `sketches/<slug>/sketch.rb` in your editor reloads the sketch while preserving active slider overrides and picking up newly declared controls.
- **Preset & Write-Back Workflow**:
  - Save and recall named parameter presets locally (`presets.json` or `localStorage`).
  - **"Copy params"** and **"Write defaults to `sketch.rb`"** actions to commit discovered compositions cleanly.

### 3. Optional MIDI Learn Integration

- Pair each slider/toggle with a **MIDI Learn** button (via Web MIDI; see [MIDI Reactivity](./midi-reactivity.md)) so physical rotary encoders can sculpt structural Ruby parameters tactilely.

---

## Guardrails & Compatibility

- Zero additional gem dependencies (Ruby 3.4 stdlib HTTP + SSE only).
- Every sketch using `Studio.params` must continue ending with `show ...` or `Studio.sketch { ... }` and render identically under `bundle exec asobi`, `bin/live <slug>`, `bin/export <slug>`, and `bin/build-site`.
- Because `Studio::Exporter.fingerprint` hashes `lib/**/*.rb`, updates to `lib/studio/params.rb` automatically invalidate stale export caches when needed.
