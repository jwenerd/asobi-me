---
name: sketch-build
description: >-
  Build a new `sketches/<slug>/sketch.rb` from `SPEC.md` or run versioned v2/v3
  iterations on an existing asobi sketch, passing RuboCop, headless `bin/export`,
  opt-in browser visual QA (when requested or debugging), and syncing `SPEC.md` for
  the GitHub Pages gallery. Use when implementing a grilled sketch spec or iterating
  on an existing sketch.
---

# Sketch Build (`sketch-build`)

Implement or iterate on `sketches/<slug>/sketch.rb` from `sketches/<slug>/SPEC.md`, verify it with RuboCop and headless `bin/export`, run browser visual QA only when requested or debugging a visual issue, and keep `SPEC.md` synced for `Studio::SiteBuilder`.

## Modes

- **Initial Build**: `sketches/<slug>/SPEC.md` exists without `sketch.rb` (typically handed off from `sketch-grill`). Implement `sketch.rb` from the spec and build plan.
- **Iteration (`v2`, `v3`, ...)**: `sketches/<slug>/sketch.rb` already exists. Read both `sketch.rb` and `SPEC.md`, apply the requested visual/motion refinements, re-run lint and export (plus browser QA if requested), and append a versioned entry under `## Notes & Iterations`.

## Step 1 — Pre-Flight & Contract Check

1. Read `sketches/<slug>/SPEC.md`, `.agents/skills/asobi/SKILL.md`, and check the Shared Primitives Catalog in `AGENTS.md` (`lib/studio/palettes.rb`, `fonts.rb`, `typography.rb`, `ease.rb`, `color.rb`, `geometry.rb`, `layout.rb`, `voxel.rb`, `Studio.compose`) plus the current `sketch.rb` if iterating or the parent sketch if `SPEC.md` branches from another piece.
2. Validate feasibility and fetch any missing assets before writing code:
   - **Fonts**: If `SPEC.md` specifies a font role or Google Font family/weight not yet present in `assets/fonts/`, download its static `.ttf` from Google Fonts via `bin/fetch-font "<Family>" --weight <W>` (and verify with `bin/fetch-font --list`) so it commits with the piece and renders 100% offline.
   - Frame budget: `duration * 30 <= 900` frames for a single `Asobi::Reel`.
   - Audio prerequisites: if `play "track.mp3"` is specified, verify the audio file exists in `sketches/<slug>/` (<= 20 MB).
   - `asobi` rules: non-negative `every:`, `sounding(...)` only after event reactions (never `by(...)`), `array.to_art` never chained into `.in_fan`, positive `y` points down.
3. If `SPEC.md` has a genuine blocking ambiguity (missing `Canvas / Paper` dimensions, contradictory motion vs. interactivity requirements, or a missing audio asset), ask one targeted clarification question before coding.

## Step 2 — Write or Update `sketches/<slug>/sketch.rb`

Follow all studio Ruby conventions and custom `Studio/*` RuboCop cops (`.rubocop.yml`):

- Start with `# frozen_string_literal: true` and `require_relative "../../lib/studio"` when using `Studio::Palettes` or shared helpers.
- **End with `show`** (`Studio/SketchEndsWithShow`): `show <art_or_motion>, on: ..., paper: [w, h], grain: ...`.
- **Deterministic RNG**: use `::Random.new(SEED)` instead of top-level `rand`/`srand` (`Studio/TopLevelRandomInSketch`), and pass explicit `seed:` to `.scattered(...)` (`Studio/ExplicitSeedOnScattered`).
- **Non-negative `every:`**: pass `every: >= 0` (`Studio/NonNegativeEvery`); use `clockwise: false` to reverse rotation/orbit.
- **`sounding` placement**: attach `sounding(...)` only right after `when_clicked`, `while_hovered`, `when_pressed`, or `on_beat` (`Studio/SoundingAfterReaction`).
- **Summing art**: combine `Asobi::Art` collections with `.reduce(:+)` or `.sum(Asobi.nothing)` — never bare `.sum`.
- **Reuse `lib/studio/` before writing local math or geometry helpers**:
  - *Angles & rotations*: use `Studio::Ease.lerp_angle` for wrapping angles (`±180°`/`0°↔360°`), and `Studio::Geometry.deg_to_rad`, `polar_point`, `rotate_point`, or `rotate_points` instead of local trig helpers.
  - *Timing windows & stepped cadence*: use `Studio::Ease.window` for rise-hold-fall beats (blinks, pop-ins, pauses), `:in_out_sine` for soft sine easing, and `Ease.frame_index` / `stepped_state` for quantized harsh-noise or 10 fps line-boil tables.
  - *Arcs, paths & limbs*: use `Geometry.arc_points` for open arcs, `Geometry.ellipse_points` for closed polygons (avoids duplicate seam vertices), `Geometry.cubic_point` / `cubic_tangent` for travel along a Bézier, `Geometry.tapered_capsule` or `tapered_ribbon(..., caps: :end | :both)` for rounded limbs/arms, and `Geometry.sample_path_commands` for SVG/Asobi command arrays.
  - *Palette blending*: use `Studio::Color.lerp_palette` when interpolating Hash or Array palettes.
  - *3D / Voxels*: use `Studio::Voxel` (`camera`, `tones` / `Studio::Color.ramp`, `scene`, `set`/`voxel`, `box`, `slab`, `pillar`, `wedge`, `prism`, `quad`, `box_decal`, `face_projector`, `billboard`, `ground_shadow`, `pixel_art`, `with_offset`, `merge`) for isometric/perspective dioramas, variable-size solids, and extruded pixel art instead of hand-rolling 3D projection or sorting.
- **Path anchoring**: `Asobi.path` auto-centers at `[0, 0]`; position paths explicitly with `.move(...)`.
- **Typography**: Use `Studio::Typography` (`shape`, `text`, `glyphs`, `sample_points`) with local `assets/fonts/` (`font: :cute` or any fetched family/stem) so styled or animated letters convert into deterministic `Asobi::Path` outlines and `(cx, cy)`-centered `local_art` rather than relying on system fonts or external URLs.
- **Formatting**: double-quoted strings, Ruby 3.4 shorthand hash syntax (`key:`), max 120 characters per line.

## Step 3 — Lint & Headless Export

In non-interactive shells, activate Ruby 3.4.1 first:

```sh
source /opt/homebrew/opt/chruby/share/chruby/chruby.sh && chruby 3.4.1
```

1. **Lint**: Run `bin/rubocop sketches/<slug>/sketch.rb` and fix every offense until it exits `0`.
2. **Never run `bin/live` or bare `bundle exec asobi` during headless checks** (it starts a blocking server; launch `bin/live <slug>` only at Step 5 as a background daemon for human review).
3. **Hero keyframes first (if specified in `SPEC.md`)**:
   ```sh
   bin/export <slug> --at <seconds> --force
   ```
4. **Primary export LAST**:
   ```sh
   bin/export <slug> --force
   ```
   Running `bin/export <slug> --force` last is essential because `--at` overwrites `.export-meta.json` and writes `<slug>_at_Xs.svg`. Ending with the primary export guarantees `exports/<slug>/<slug>.svg` and `exports/<slug>/<slug>.html` are fresh and cached for `Studio::SiteBuilder`.

## Step 4 — Browser Visual QA (Opt-In / Debugging Only)

Skip automated `browser`-subagent QA by default — rely on `bin/export` outputs and launch `bin/live <slug>` at hand-back for human review without extra browser token burn.

Run browser inspection (via the `browser` subagent) **only when**:
- The user explicitly asks you to inspect or QA the sketch in the browser, OR
- You are actively debugging a visual/layout bug reported by the user or uncovered during export.

When inspecting `exports/<slug>/<slug>.html` and `.svg` / `_at_Xs.svg` keyframes against `SPEC.md`:
- Check aspect ratio, framing & Reel safe zones (`9:16`), contrast/palette/effects, geometry/clipping, and seamless loop / hero moment timing.
- When `SPEC.md` specifies `Studio::Effects` or `Studio::Materials`, verify effect intensity (`grain:`, `crumple:`, `scanlines:`, `misregistration:`, etc.) preserves silhouette legibility, contrast, and clean loop seams (`boil:` / `boil_fps:`); never add unrequested canvas effects if `SPEC.md` specifies clean vector.
- If any visual defect appears, refine `sketch.rb` and repeat Step 3 (`bin/rubocop` + `bin/export`).

## Step 5 — Sync `SPEC.md` & Hand Back

Update `sketches/<slug>/SPEC.md` so gallery metadata and iteration history stay accurate:

1. Set `- **Status**: Active` (or preserve `Active Live Session` if already active).
2. Check off completed boxes (`[x]`) under `## Export Targets`.
3. Update `## Concept`, `## Visual Direction` (including `Canvas / Paper` `[W, H]`), or `## Motion / Object-to-Art Design` if any parameters evolved during build/QA so `Studio::SiteBuilder` cards match the actual piece.
4. Append a versioned note (`- v1: ...`, `- v2: ...`, etc.) under `## Notes & Iterations`.
5. Launch `bin/live <slug>` as a background daemon (`IsDaemon: true`) so the live browser preview opens for human review (unless running in a headless/CI-only environment).
6. In your final reply, share clickable links to `sketch.rb`, `SPEC.md`, and the exported `.html`/`.svg` artifacts, summarize what checks passed (plus any opt-in visual QA findings if run), propose any Rule-of-Two primitive candidates for `lib/studio/` (if a general reusable helper emerged; do not modify `lib/studio/` without user approval), and include the running live preview URL.
