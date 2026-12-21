---
name: photo-to-sketch
description: >-
  Adapt a real photograph into a realistic, geometrically and tonally aligned
  clean-vector `asobi` SVG using `bin/photo-ref` (world-coordinate grid,
  5-value notan study, Sobel edge map, empirical palette sampling, optional
  landscape ridgeline extraction, and onion-skin / side-by-side SVG QA). Use
  whenever the user uploads or references a photo to recreate as a faithful
  vector drawing before optionally layering surfaces, effects, or animation in
  `sketch-build`.
---

# Photo-to-Sketch (`photo-to-sketch`)

Going straight from **photo → `SPEC.md` → `sketch.rb`** forces the model to guess `(x, y)` coordinates, value anchors, and proportions in prose. This 5-phase workflow builds a **measurable, clean-vector static SVG baseline first**, verifies alignment and 1:1 tonal parity directly over the source photograph with onion-skin and side-by-side gates, and keeps layers modular for downstream handoff.

> **Scope — Clean Vector SVG First**: Default to a **static, clean-vector SVG** with no `Studio::Effects` canvas filters, paper multiply blends, or animation loops. Keeping the output clean lets `ref_palette.json` map 1:1 onto `side_by_side_final.png` without multiply-blend darkening. Once the SVG is locked and verified, hand off to `sketch-build` (or `sketch-grill`) to apply physical mediums (`paper`, `watercolor`, `risograph`, etc.), materials, ambient/soft-body animation, or MP4 rendering.

## Tooling (`bin/photo-ref`)

Zero-dependency Node `>= 22` + headless Chrome `<canvas>` utility (`lib/studio/photo_ref.mjs`):

```sh
# Phase 1 — Generate reference kit in scratch (never commit large PNGs into git)
sips -g pixelWidth -g pixelHeight <photo>
bin/photo-ref analyze <photo> --out <scratch_dir> --paper <W,H> --scale <S> [--grid 40] [--subgrid 10] [--samples <samples.json>]

# Phase 3 & 5 — Overlay exported SVG directly over photo + 2x2 color/grayscale QA grid
bin/photo-ref compare <photo> exports/<slug>/<slug>.svg --out <scratch_dir> --tag <massing|final> --paper <W,H> --scale <S> [--opacity 0.5]
```

> **Clean Repo Rule**: Always write generated PNG/JSON reference artifacts to `<appDataDir>/brain/<conversation-id>/scratch/<slug>-ref/` (or `/tmp`) so git and `Studio::Exporter` fingerprinting stay clean. Only `sketches/<NN>-<slug>/SPEC.md` and `sketch.rb` live in the repo.

## 5-Phase Workflow

### Phase 1 — Build the Visual Measurement Kit

1. Check source dimensions first (`sips -g pixelWidth -g pixelHeight <photo>`). Pick an **exact integer divisor** for `--paper W,H --scale S` to match the photo with **zero `drawCover` cropping** (e.g. `1320×1140` → `440,380` × `3`). Fall back to standard presets (`16:9` → `480,270` × `4`; `4:3` → `400,300` × `3`; `1:1` → `360,360` × `3`) only when cropping to a fixed gallery frame is intended.
2. Run `bin/photo-ref analyze <photo> --out <scratch_dir> --paper <W,H> --scale <S>`.
3. Inspect all generated outputs via `read_file`:
   - `ref_grid.png` — photo overlaid with labeled `asobi` world coordinates (`[-W/2..+W/2] × [-H/2..+H/2]`, positive `y` down). Read landmarks verbatim instead of estimating.
   - `ref_values.png` — 5-band posterized grayscale notan showing true dark value anchors vs. midtones and highlights.
   - `ref_edges.png` — Sobel edge-magnitude map distinguishing crisp structural contours from soft implied background masses.
   - `ref_ridge.json` — automatically detected, Douglas-Peucker simplified sky-to-horizon contour points in `asobi` world coordinates. **Landscape/horizon scenes only:** ignore `ref_ridge.json` on indoor, close-up, or portrait photos without a sky strip, where it traces arbitrary luminance drops across the subject.
4. *(Recommended)* After reading coordinates from `ref_grid.png`, write `<scratch_dir>/samples.json` mapping zone names to `[world_x, world_y, radius]` and re-run `bin/photo-ref analyze ... --samples <scratch_dir>/samples.json` to capture exact shadow/mid/highlight hex ramps in `ref_palette.json`.

### Phase 2 — Extract Scene Blueprint & Write `SPEC.md`

Draft `sketches/<NN>-<slug>/SPEC.md` (following `.agents/skills/sketch-grill/SKILL.md` header fields for `Studio::SiteBuilder`):

- **Back-to-Front Depth Stack**: organize as modular Ruby builder methods (e.g. `build_background`, `build_midground`, `build_subject`, `build_foreground`, `build_contours`) so downstream surfaces or animation in `sketch-build` can plug in cleanly.
- **Verified Landmarks**: key `(x, y)` coordinates, spans, centerlines, and bounding boxes read directly from `ref_grid.png`.
- **Hybrid Geometry Split**: use simplified polyline points (`ref_ridge.json`) only for organic sky-to-terrain horizons; build all architecture, tile rows, window grids, foliage clusters, drapery, and anatomical contours **100% procedurally in Ruby** (avoid raw auto-traced compound blobs).
- **Drawing Style & Line-Weight Hierarchy**: choose crisp architectural/structural ink lines (tapering background `0.35–0.50` → midground `0.55–0.90` → foreground `0.85–1.35`) or soft-shaded chiaroscuro modeling (zero harsh outlines on lit planes, feathered internal tonal washes, and gentle softened contours). Use sampled `ref_palette.json` hex values directly without compensating for paper multiply blending.

### Phase 3 — Pass 1 Massing Wireframe & Onion-Skin Alignment Gate

1. Write a lean Pass 1 `sketches/<NN>-<slug>/sketch.rb` containing **only** major silhouettes, structural envelopes, horizon/room lines, and focal anchors (zero fine hatching, surface texture, or feathered shading yet).
2. Run `bin/export <slug> --force`.
3. Run `bin/photo-ref compare <photo> exports/<slug>/<slug>.svg --out <scratch_dir> --tag massing --paper <W,H> --scale <S>`.
4. Visually inspect `onion_skin_massing.png` via `read_file`. Fix any drifted slopes, roof sweeps, proportions, curves, or foreground anchors and re-run until silhouettes lock onto the photo within ~2–3 logical units.
   - **Smooth-spline border corner pitfall**: On closed `Studio::Geometry.world_path(..., smooth: true, closed: true)` silhouettes whose edges meet the canvas border at sharp corners (e.g. shoulders at `y = -H/2`), Catmull-Rom interpolation creates outward "ears." Anchor straight border edges with close paired corner control points.

### Phase 4 — Layered Clean-Vector Detail

Upgrade the verified massing `sketch.rb` in back-to-front order:

- Follow all studio Ruby rules and `Studio/*` RuboCop cops (`# frozen_string_literal: true`, `require_relative "../../lib/studio"`, `::Random.new(SEED)`, `.reduce(:+)` / `Studio.compose`, `Studio::Geometry` helpers, `Studio::Ease` helpers).
- Match the rendering technique to the subject:
  - **Architectural / crisp structural scenes**: build clean local helpers like `ink_line` (subtle corner overshoots), `hatch_band` (directional cross-hatching in cast shadows), and layered translucent polygon washes.
  - **Organic / soft-shaded / portrait scenes**: avoid stepped polygon bands and harsh cartoon outlines. Feather internal highlight blooms, form shadows, and cast shadows with `.blurred(...)` and clip the entire internal shading group cleanly to the subject silhouette (`.clipped_by(silhouette_mask)`) so blur never bleeds onto the backdrop. Pair with two-pass soft contours (a wider blurred atmospheric halo beneath a thinner, lighter core stroke) and soft organic stippling where appropriate.
- Keep static SVG lean by favoring shared polylines and strategic hatch density over thousands of redundant micro-circles.

### Phase 5 — Lint, Export, Final Side-by-Side QA & Hand-Back

1. `bin/rubocop sketches/<slug>/sketch.rb` (0 offenses).
2. Export the primary clean-vector SVG:
   ```sh
   bin/export <slug> --force
   ```
3. Run `bin/photo-ref compare <photo> exports/<slug>/<slug>.svg --out <scratch_dir> --tag final --paper <W,H> --scale <S>` and inspect **both** `side_by_side_final.png` (1:1 color + grayscale notan value check) and `onion_skin_final.png` via `read_file`.
4. Confirm tonal contrast matches the photo's notan study, edges align cleanly without blur-clipping artifacts, and no unrequested canvas effects or animation boilerplate were added.
5. Sync `sketches/<slug>/SPEC.md` (`Status: Active`, checked `.svg` export target, `- v1:` notes) and launch `bin/live <slug>` as a background daemon (`IsDaemon: true`, using `--port 0` if fixed ports report false-positive collisions) for human review. If the user next wants physical mediums/surfaces, animation, or MP4 export, continue in `sketch-build`.
