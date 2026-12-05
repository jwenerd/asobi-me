# Agent Instructions — Asobi Creative Studio

This repository is a Ruby creative coding studio powered by the `asobi` gem (`>= 0.2.1`).

## Before Writing or Editing Sketches
1. Read `.agents/skills/asobi/SKILL.md` for the full 78-word `asobi` API vocabulary and critical gotchas.
2. When ideating, planning, or writing a new spec from a rough or detailed idea, use `.agents/skills/sketch-grill/SKILL.md` to produce `sketches/<NN>-<slug>/SPEC.md`.
3. When building `sketch.rb` from `SPEC.md` or iterating (`v2`/`v3`) on an existing sketch, use `.agents/skills/sketch-build/SKILL.md` (lint, headless export, browser visual QA, and `SPEC.md` sync).
4. Follow the studio structure and conventions documented in `PROJECT_SPEC.md`.

## Before Writing or Editing Sequences
1. Read `.agents/skills/studio-sequences/SKILL.md` for the `Studio::Sequence` contracts (`Stage`, 3-tier `Scene`, `Element`, `Ease`, `Timeline`, and built-in transitions).
2. Read `PROJECT_SPEC.md` (Section 5) and inspect `sequences/01-solar-greenhouse/` as the canonical pilot reference.

## Environment & Commands
- Ruby version is pinned to `3.4.1` in `.ruby-version` (managed by `chruby` at `~/.rubies/ruby-3.4.1`).
- In non-interactive shells where `~/.zshrc` is not loaded, activate Ruby before running commands:
  ```sh
  source /opt/homebrew/opt/chruby/share/chruby/chruby.sh && chruby 3.4.1
  ```
- Scaffold a new sketch: `bin/new-sketch <slug> --type generative|object|interactive`
- Live preview: `bin/live <slug>` (uses `bundle exec asobi`)
- Headless export (SVG / HTML, cached per sketch): `bin/export <slug>` (or `bin/export` for all; supports `--force` and `--prune`)
- Build static GitHub Pages gallery (`_site/`): `bin/build-site` (or `bundle exec rake site`)
- Lint / format Ruby files: `bin/rubocop` (or `bundle exec rake lint` / `bundle exec rake format`)
- Convert browser recordings: `bin/convert-video <input.webm> --mp4 --gif`
- Scaffold a new sequence: `bin/new-sequence <slug> [--preset reel|widescreen|square]`
- Build sequence HTML preview (headless-safe): `bin/preview-sequence <slug> --no-open` (supports `--force`)
- Render sequence MP4 video: `bin/render-sequence <slug>` (supports `--force`, `--repeat N`, `--out PATH`; requires Node `>= 22`, Google Chrome/Chromium or `CHROME_BIN`, and `ffmpeg`)
- List sequences: `bundle exec rake sequences`
- Run sequence test suite: `ruby test/sequence_test.rb`

## Studio Rules
- Every sketch in `sketches/<slug>/sketch.rb` must end with `show ...` so both `bin/live` and `bin/export` work seamlessly.
- Never run `bundle exec asobi` without `--no-open` or `ASOBI_LIVE=0` in headless/CI checks (it starts a blocking server). Use `bin/export <slug>` to verify sketches render without errors.
- Keep `sketches/<slug>/SPEC.md` updated when changing a sketch's creative concept, parameters, canvas dimensions, or export targets — its header fields (`# Title`, `Category`, `Created`, `Status`, `Canvas / Paper`, `## Concept`) automatically populate the published GitHub Pages gallery cards.
- Keep `exports/` and `_site/` gitignored; GitHub Actions (`.github/workflows/pages.yml`) builds and deploys `_site/` on pushes to `main`.

## Sequence Rules
- Never run `bin/preview-sequence` without `--no-open` in headless/CI checks (it launches the system browser via `open` / `xdg-open`).
- Every `sequences/<slug>/sequence.rb` must evaluate to a `Studio::Sequence` via `Studio::Sequence.define(...)`.
- Scenes subclass `Studio::Sequence::Scene`, receive a locked `stage`, return `Asobi::Art` from `#render(t)` (`t` in `[0, 1)`), return a 6-digit hex string from `#background`, and must **never** call `show`.
- Use `world_path(points, smooth:, closed:)` for anchored stems/paths (`Asobi.path` centers at `[0, 0]`), `rng(:subkey)` for deterministic randomness, and `.reduce(:+)` / `.sum(Asobi.nothing)` instead of bare `.sum` when combining `Asobi::Art` values.
- Keep scene/transition class names distinct or namespaced across sequences (`Studio::Sequence.load` uses `Kernel.load` into the global namespace).
- Keep `sequences/<slug>/SPEC.md` updated with scene durations, transitions, and stage preset.

## Known Issues / Memory (Do Not Trip Over)
- `bundle exec rake test` currently fails with `LoadError: cannot load such file -- minitest/autorun` because `minitest` is omitted from `Gemfile`. Run `ruby test/sequence_test.rb` directly instead.
- `bin/export --prune` (and `bundle exec rake site`) currently deletes `exports/sequences/` because `Studio::Exporter.prune!` treats any directory inside `exports/` not matching a sketch slug as stale.
- `Studio::Sequence::FrameRenderer.source_files_for` hashes `Gemfile.lock`, `lib/studio/sequence/**/*.rb`, and `sequences/<slug>/**/*.rb`, but NOT `lib/studio/palettes.rb`, `lib/studio/sequence/chrome_rasterizer.mjs`, or `templates/sequence/preview.html.erb` — pass `--force` when editing those.
