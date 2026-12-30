---
name: series-build
description: >-
  Build a cohesive series from `series/<slug>/SERIES.md` and its member
  `sketches/<NN>-<slug>/SPEC.md` files (with optional `series/<slug>/shared.rb`),
  validating an anchor plate first, exporting all members, generating a unified
  contact-sheet PNG via `bin/series-sheet`, syncing statuses, and building the
  live polyptych page.
---

# Series Build (`series-build`)

Implement or iterate on a multi-sketch series from `series/<slug>/SERIES.md` using a staged anchor-first workflow and unified cross-series visual QA.

## Step 1 — Pre-Flight & Contract Check

1. Read `series/<slug>/SERIES.md` and **all** member `sketches/<NN>-<slug>/SPEC.md` files.
2. Read `.agents/skills/asobi/SKILL.md` and `.agents/skills/sketch-build/SKILL.md` for all single-sketch Ruby/RuboCop rules (`::Random.new(SEED)`, explicit `seed:` on `.scattered`, `.reduce(:+)` / `.sum(Asobi.nothing)`, `show` at end, non-negative `every:`).
3. If the series uses `series/<slug>/shared.rb`:
   - Namespace all helpers inside `module Series::<CamelSlug>` so loading multiple series in one Ruby process never collides.
   - Require it from each member via `require_relative "../../series/<slug>/shared"`.
   - Note: `Studio::Exporter.source_files_for` tracks nested `require_relative` dependencies inside `series/<slug>/`, and `.github/workflows/pages.yml` hashes `series/**/*.rb` (the web page code accordion currently displays `series/<slug>/shared.rb` specifically). `bin/live <slug>` watches `sketch.rb`, so touch `sketch.rb` or restart `bin/live` after editing `shared.rb`.
4. Confirm every member `SPEC.md` lists `- **Series**: <Series Title>` matching `SERIES.md`.

## Step 2 — Build `shared.rb` (Optional) + Anchor Piece 1

1. Implement `series/<slug>/shared.rb` if planned, keeping only **series-specific** framing/props/helpers there (general reusable helpers belong in `lib/studio/` per Rule-of-Two).
2. Implement **Member 1 (Anchor Plate)** in `sketches/<NN>-<slug>/sketch.rb`.
3. Activate Ruby and lint + export the anchor first:
   ```sh
   source /opt/homebrew/opt/chruby/share/chruby/chruby.sh && chruby 3.4.1
   bin/rubocop series/<slug>/ sketches/<anchor-slug>/sketch.rb
   bin/export <anchor-slug> --at <hero_seconds> --force
   bin/export <anchor-slug> --force
   ```
4. Validate Anchor Piece 1 before cloning its grammar to the remaining plates (run `sketch-build` polish until framing, contrast, and effect settings feel crisp).

## Step 3 — Build Pieces 2..N

1. Implement each remaining member `sketches/<NN>-<slug>/sketch.rb` against the validated Anchor Piece 1 and `shared.rb`.
2. Lint all touched files together:
   ```sh
   bin/rubocop series/<slug>/ sketches/<member-2>/sketch.rb sketches/<member-3>/sketch.rb ...
   ```
3. Export all members (end each with primary `--force`, without leaving `--at` as the last cached export):
   ```sh
   bin/export <member-1> <member-2> ... --force
   ```

## Step 4 — Unified Contact-Sheet QA

1. Generate the composite labeled contact sheet PNG via headless Chrome:
   ```sh
   bin/series-sheet <slug>
   ```
   *(Pass `--at <seconds>` to inspect a shared hero beat across members that have `_at_Xs.svg` exported.)*
2. Inspect `exports/series/<slug>/contact-sheet.png` across the full set for:
   - Cohesive palette progression and value separation across chapters
   - Consistent framing, mat/border symmetry, and camera scale
   - Balanced visual density and effect grain/boil consistency
   - Clear silhouettes for mixed-aspect series
3. Fix any outlier plate, re-lint, re-export, and regenerate the contact sheet.

## Step 5 — Sync Manifest, Verify Site Build & Hand Back

1. Update `- **Status**: Active` in `series/<slug>/SERIES.md` and every member `sketches/<NN>-<slug>/SPEC.md`, check completed `## Export Targets`, and append versioned notes under `## Notes & Iterations`.
2. Rebuild the static gallery without re-exporting and verify `_site/series/<slug>/index.html` builds cleanly:
   ```sh
   bin/build-site --skip-export
   ```
3. Run `bundle exec rake test` if `shared.rb` or `SERIES.md` membership changed.
4. Share clickable links to `SERIES.md`, optional `shared.rb`, each member `sketch.rb` / `SPEC.md`, and `exports/series/<slug>/contact-sheet.png`, plus any Rule-of-Two primitive candidates for `lib/studio/`.
