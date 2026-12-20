---
name: photo-to-sketch
description: >-
  Adapt a real photograph into a realistic, geometrically aligned `asobi` vector
  drawing or subtly alive ambient loop using `bin/photo-ref` (world-coordinate grid,
  5-value notan study, Sobel edge map, empirical palette sampling, ridgeline contour
  extraction, and onion-skin / side-by-side SVG QA). Use whenever the user uploads
  or references a photo to recreate as a realistic sketch, urban sketch, ink/wash
  drawing, or architectural illustration.
---

# Photo-to-Sketch (`photo-to-sketch`)

Going straight from **photo → `SPEC.md` → `sketch.rb`** forces the model to guess `(x, y)` coordinates, value anchors, and proportions in prose. This 5-phase workflow builds a **measurable SVG baseline first**, verifies alignment directly over the source photograph with an onion-skin gate, and only then layers drawing texture, hatching, washes, and ambient motion.

## Tooling (`bin/photo-ref`)

Zero-dependency Node `>= 22` + headless Chrome `<canvas>` utility (`lib/studio/photo_ref.mjs`):

```sh
# Phase 1 — Generate reference kit in scratch (never commit large PNGs into git)
bin/photo-ref analyze <photo> --out <scratch_dir> --paper 480,270 --scale 4 [--grid 40] [--subgrid 10] [--samples <samples.json>]

# Phase 3 & 5 — Overlay exported SVG directly over photo + 2x2 color/grayscale QA grid
bin/photo-ref compare <photo> exports/<slug>/<slug>.svg --out <scratch_dir> --tag <massing|final> --paper 480,270 --scale 4 [--opacity 0.5]
```

> **Clean Repo Rule**: Always write generated PNG/JSON reference artifacts to `<appDataDir>/brain/<conversation-id>/scratch/<slug>-ref/` (or `/tmp`) so git and `Studio::Exporter` fingerprinting stay clean. Only `sketches/<NN>-<slug>/SPEC.md` and `sketch.rb` live in the repo.

## 5-Phase Workflow

### Phase 1 — Build the Visual Measurement Kit

1. Match `--paper` and `--scale` to the photo's aspect ratio (e.g. `16:9` → `:widescreen` `[480, 270]` × `4` = `1920×1080`; `4:3` → `:landscape` `[400, 300]` × `3`; `1:1` → `:square` `[360, 360]` × `3`).
2. Run `bin/photo-ref analyze <photo> --out <scratch_dir> --paper <W,H> --scale <S>`.
3. Inspect all generated outputs via `read_file`:
   - `ref_grid.png` — photo overlaid with labeled `asobi` world coordinates (`[-W/2..+W/2] × [-H/2..+H/2]`, positive `y` down). Read landmarks verbatim instead of estimating.
   - `ref_values.png` — 5-band posterized grayscale notan showing true dark value anchors vs. midtones and highlights.
   - `ref_edges.png` — Sobel edge-magnitude map distinguishing crisp structural contours from soft implied background masses.
   - `ref_ridge.json` — automatically detected, Douglas-Peucker simplified sky-to-horizon contour points in `asobi` world coordinates.
4. *(Recommended)* After reading coordinates from `ref_grid.png`, write `<scratch_dir>/samples.json` mapping zone names to `[world_x, world_y, radius]` and re-run `bin/photo-ref analyze ... --samples <scratch_dir>/samples.json` to capture exact shadow/mid/highlight hex ramps in `ref_palette.json`.

### Phase 2 — Extract Scene Blueprint & Write `SPEC.md`

Draft `sketches/<NN>-<slug>/SPEC.md` (following `.agents/skills/sketch-grill/SKILL.md` header fields for `Studio::SiteBuilder`):

- **Back-to-Front Depth Stack**: typically sky/wash → distant terrain/ridge → mid-far urban/background fabric → hero architecture/subject → midground foliage/value anchors → foreground high-contrast realism anchor.
- **Verified Landmarks**: key `(x, y)` coordinates, spans, centerlines, and bounding boxes read directly from `ref_grid.png`.
- **Hybrid Geometry Split**: use simplified polyline points (`ref_ridge.json`) only for organic silhouettes like mountain ridges; build all architecture, tile rows, window grids, foliage clusters, and hatching **100% procedurally in Ruby** (avoid raw auto-traced compound blobs).
- **Medium & Depth Hierarchy**: lock the drawing medium (e.g. urban-sketcher ink + watercolor wash with `Studio::Effects.paper`, or colored pencil/graphite), specifying line-weight taper from background (`0.35–0.50`) → midground (`0.55–0.90`) → foreground (`0.85–1.35`).
- **Motion Budget (if looping)**: keep architectural linework rock-solid; animate only soft atmospheric/botanical life (micro-sway, drifting leaves/petals, gentle vent vapor, subtle mist drift, rare passing birds). Cap standalone `Asobi::Reel` loops at `6.0s` (`180` frames) for rich architectural drawings so HTML exports stay snappy.

### Phase 3 — Pass 1 Massing Wireframe & Onion-Skin Alignment Gate

1. Write a lean Pass 1 `sketches/<NN>-<slug>/sketch.rb` containing **only** major silhouettes, horizon ridge, hero structural envelopes, tree masses, and foreground blocks (zero fine hatching, roof tiles, window grids, or animation yet).
2. Run `bin/export <slug> --force`.
3. Run `bin/photo-ref compare <photo> exports/<slug>/<slug>.svg --out <scratch_dir> --tag massing`.
4. Visually inspect `onion_skin_massing.png` via `read_file`. Fix any drifted horizon slopes, roof sweeps, building proportions, tree envelopes, or foreground anchors and re-run until silhouettes lock onto the photo within ~2–3 logical units.

### Phase 4 — Layered Detail & Subtle Ambient Loop

Upgrade the verified massing `sketch.rb` in back-to-front order:

- Follow all studio Ruby rules and `Studio/*` RuboCop cops (`# frozen_string_literal: true`, `require_relative "../../lib/studio"`, `::Random.new(SEED)`, `.reduce(:+)` / `Studio.compose`, `Studio::Geometry` helpers, `Studio::Ease` helpers).
- Build medium-authentic local drawing helpers (e.g., `ink_line` with slight corner overshoots, `hatch_band` for shadow cross-hatching, `wash_blob` for translucent multi-pass watercolor washes).
- Pre-build **all static layers once** outside `nothing.animate(every: LOOP_SECONDS)` so only lightweight ambient elements recompute per frame.
- Keep per-frame SVG lean (`<= ~130 KB` per frame) by favoring clean shared polylines and strategic hatch density over thousands of redundant micro-circles.

### Phase 5 — Lint, Export, Final Side-by-Side QA & Hand-Back

1. `bin/rubocop sketches/<slug>/sketch.rb` (0 offenses).
2. Hero keyframes first, then primary export **LAST**:
   ```sh
   bin/export <slug> --at 0.0 --force
   bin/export <slug> --at <mid_s> --force
   bin/export <slug> --force
   ```
3. Run `bin/photo-ref compare <photo> exports/<slug>/<slug>.svg --out <scratch_dir> --tag final` and inspect **both** `side_by_side_final.png` (color + grayscale notan value check) and `onion_skin_final.png` via `read_file`.
4. Confirm tonal contrast matches the photo's notan study, depth hierarchy reads cleanly, and loop exports stay responsive.
5. Sync `sketches/<slug>/SPEC.md` (`Status: Active`, checked export targets, `- v1:` notes) and launch `bin/live <slug>` as a background daemon (`IsDaemon: true`) for human review.
