---
name: sequence-build
description: >-
  Build a new `sequences/<slug>/sequence.rb` (and its scenes/transitions) from `SPEC.md`,
  or run versioned v2/v3 iterations on an existing Studio::Sequence, passing RuboCop,
  tests, headless `bin/export`, opt-in browser visual QA (when requested or debugging),
  optional MP4 rendering, and syncing `SPEC.md` for the GitHub Pages gallery.
---

# Sequence Build (`sequence-build`)

Implement or iterate on `sequences/<slug>/` from `sequences/<slug>/SPEC.md`, verify it with RuboCop, tests, and headless `bin/export`, run browser visual QA only when requested or debugging a visual issue, render MP4 when specified, and keep `SPEC.md` synced for `Studio::SiteBuilder`.

## Modes

- **Initial Build**: `sequences/<slug>/SPEC.md` exists without `sequence.rb` (typically handed off from `sequence-grill`). Implement `sequence.rb`, `scenes/*.rb`, and any shared world or custom `transitions/*.rb`.
- **Iteration (`v2`, `v3`, ...)**: `sequences/<slug>/sequence.rb` already exists. Read `SPEC.md`, `sequence.rb`, and existing `scenes/*.rb` / `transitions/*.rb`, apply the requested refinements, re-run lint/test/export (plus MP4 if enabled, and browser QA if requested), and append a versioned entry under `## Notes & Iterations`.

## Step 1 — Pre-Flight & Contract Check

1. Read `sequences/<slug>/SPEC.md`, `.agents/skills/studio-sequences/SKILL.md`, `.agents/skills/asobi/SKILL.md`, and the Shared Primitives Catalog in `AGENTS.md` (`Studio.compose`, `Studio::Ease`, `Studio::Color`, `Studio::Geometry`, `Studio::Layout`, `Studio::Voxel`, `Studio::Palettes`, `Studio::Fonts`, `Studio::Typography`), plus existing sequence files if iterating.
2. Validate feasibility and fetch any missing assets before writing code:
   - **Fonts**: If `SPEC.md` specifies a font role or Google Font family/weight not yet in `assets/fonts/`, download its static `.ttf` via `bin/fetch-font "<Family>" --weight <W>` so it commits with the sequence and renders identically in `preview.html` and Headless Chrome MP4s.
   - Stage preset (`:reel`, `:widescreen`, `:square`, `:landscape`, `:classic`) or explicit `preset: nil, paper: [w, h], scale: s` matches `SPEC.md`.
   - Every scene `#background` returns a 6-digit hex string (`"#rrggbb"`).
   - Transition tiers match storyboard requirements (Tier 2 `render_enter`/`render_exit` for `:choreography`, Tier 3 `elements_at` for `:swarm_morph`, or custom `Studio::Sequence::Transition` for shared stateful worlds).
   - If MP4 rendering is checked in `SPEC.md` (or requested), verify `node -v` (`>= 22`), `ffmpeg`, and Chrome/Chromium (`CHROME_BIN` or system Chrome).
3. If `SPEC.md` has a genuine blocking ambiguity (missing dimensions/preset, contradictory loop/transition behavior, or unspecified scene count), ask one targeted clarification question before coding.

## Style-Lock Gate (Hard Stop for Shared-World / New Illustrative Styles)

- **Shared-world sequences** (or whenever a brand-new illustrative aesthetic is being established): treat Scene 1 Style-Lock as a **hard stop** before writing Scenes 2–N or transitions (unless the user explicitly asks to build all scenes in one shot). Build the shared visual world + **Scene 1 only**, run `bin/rubocop` and `bin/export <slug>`, and hand `exports/sequences/<slug>/preview.svg` (1-frame still check) plus `bin/preview-sequence <slug>` to the user for visual sign-off before expanding to the remaining scenes and bridges.
- **Independent-scene sequences** (distinct compositions per chapter, like `01-solar-greenhouse`): Style-Lock is optional — ask the user whether to build all scenes in one shot or **style-lock each independent scene one by one** (exporting and getting sign-off on each scene's look before moving to the next scene and wiring transitions) so no distinct scene has to be redone later.

Only launch browser QA during Style-Lock if the user asks for it or you are debugging a rendering issue.

## Step 2 — Write or Update Sequence Code

Follow all studio Ruby conventions, `Studio::Sequence` contracts, and `.rubocop.yml` rules:

- **Namespace isolation**: Wrap all scene, transition, and shared world classes/modules inside a sequence-specific Ruby module (e.g., `module FourSeasonsTree`) because `Studio::Sequence.load` uses `Kernel.load` into the global namespace.
- **Shared world/helpers outside `scenes/`**: Never put shared base classes or helper modules inside `scenes/` or `transitions/` where `Dir.glob` load order could trigger `NameError` or constant redefinition warnings. Put shared helpers at `sequences/<slug>/<world>.rb` and load via `require_relative "../<world>"` (still hashed automatically by `FrameRenderer.source_files_for`, which globs `sequences/<slug>/**/*.rb`).
- **`sequence.rb`**: Start with `# frozen_string_literal: true`, `require_relative "../../lib/studio"`, require any custom `transitions/` or shared world if needed, and end with `Studio::Sequence.define(...) do ... end` including `poster: { scene: ..., t: ... }`.
- **Scenes (`scenes/*.rb`)**:
  - Subclass `Studio::Sequence::Scene` (or a shared base subclass under the sequence's module).
  - Return a 6-digit hex `"#rrggbb"` from `#background`.
  - Return `Asobi::Art` from `#render(t)` for `t ∈ [0.0, 1.0)`.
  - **Never call `show`** inside any scene.
  - **Path anchoring**: Always use `world_path(points, smooth:, closed:)` (or `Studio::Geometry.world_path`) for anchored paths — raw `Asobi.path` re-centers at `[0, 0]`.
  - **Flat vs. outlined fills**: Use pure `.colored(fill)` for flat 2D lineless shapes, or `.colored(fill).stroke(outline, width:)` for outlined illustrations; `.outlined(color, width:)` produces stroke-only (`fill="none"`).
  - **Deterministic RNG**:
    - For **independent-scene sequences**, use `rng(:subkey)` inside each scene so scenes stay isolated from `Kernel#rand` or unseeded `Random.new`.
    - For **shared-world sequences** where multiple scenes and custom bridges render the exact same procedural geometry (e.g., leaves/trees), seed those shared props from `stage.rng(:shared_key)` instead of `Scene#rng` (which hashes `self.class.name`), and in custom closing bridges unwrap cyclic phase forward (`phase_b += total_cycles * TAU if phase_b < phase_a`) so elements never walk backwards on loop wrap.
  - **Art composition**: Combine `Asobi::Art` collections with `Studio.compose(*items)`, `.reduce(:+)`, or `.sum(Asobi.nothing)` — never bare `.sum`.
  - **Reuse `lib/studio/` before writing local math, color, or geometry helpers**:
    - Use `Studio::Color.lerp_palette` inside custom transition bridges to blend shared-world palette Hashes or Arrays in OKLab space.
    - Use `Studio::Ease.lerp_angle` for shortest-arc angle morphs, `Ease.window` for rise-hold-fall gestures (blinks, pop-ins), `:in_out_sine` for soft sine curves, and `Ease.frame_index` / `stepped_state` for quantized boil/noise tables.
    - Use `Studio::Geometry` (`deg_to_rad`, `polar_point`, `rotate_point`, `rotate_points`, `arc_points`, `ellipse_points`, `cubic_point`, `cubic_tangent`, `tapered_capsule`, `tapered_ribbon(..., caps:)`, `sample_path_commands`) instead of reinventing point loops or manual end-cap circles.
    - Use `Studio::Voxel` for 3D orthographic/perspective voxel grids, variable-size solids (`box`, `slab`, `pillar`, `wedge`, `prism`), `face_projector`, `billboard`, `pixel_art` extrusions, and exact AABB topological occlusion sorting.
- **Formatting**: Double-quoted strings (`"`), Ruby 3.4 shorthand hash syntax (`key:`), max 120 characters per line.

## Step 3 — Lint, Test & Headless Export

In non-interactive shells, activate Ruby 3.4.1 first:

```sh
source /opt/homebrew/opt/chruby/share/chruby/chruby.sh && chruby 3.4.1
```

1. **Lint**: Run `bin/rubocop sequences/<slug>` and fix every offense until it exits `0`.
2. **Test**: Run `bundle exec rake test` (or `ruby test/sequence_test.rb`) to confirm studio contracts pass.
3. **Never run `bin/preview-sequence` without `--no-open`** (it launches a browser via `open` / `xdg-open`).
4. **Headless export**:
   ```sh
   bin/export <slug>
   ```
   Verify `exports/sequences/<slug>/preview.html`, `player.html`, `preview.svg`, and `.preview-meta.json` are generated cleanly. `FrameRenderer.segment_digest` already hashes `sequences/<slug>/**/*.rb`, so incremental `bin/export <slug>` is fast during normal code iterations; pass `--force` only after editing `templates/sequence/preview.html.erb`, `chrome_rasterizer.mjs`, or forcing a clean rebuild.
5. **Direct frame links on `v2`/`v3` tweaks**: When handing back after a targeted fix, point the user (or open `preview.html`) straight to the edited frame/bridge via `preview.html#frame=<N>` or `?frame=<N>&paused=1`.

## Step 4 — Browser Visual QA (Opt-In / Debugging Only)

Skip this step by default — hand the user `bin/preview-sequence <slug>` and the exported `preview.svg` / `preview.html` links so they can review visually without extra browser token burn.

Run browser inspection (via the `browser` subagent) **only when**:
- The user explicitly asks you to visually inspect or QA the sequence in the browser, OR
- You are actively debugging a visual/layout bug reported by the user or uncovered during export.

When inspecting `exports/sequences/<slug>/preview.html` and `preview.svg` against `SPEC.md`:
- **Jump directly to target frames** using URL params (`preview.html?frame=N&paused=1` or `#frame=N`) or the studio footer's `#frameInput` ("Go to frame") box instead of clicking Prev/Next repeatedly.
- Check key scene frames, transition midpoints (`u ≈ 0.5`), Reel safe zones (`:reel`), contrast/palette, anchored `world_path` geometry, and loop seams.
- When `SPEC.md` specifies `Studio::Effects` or `Studio::Materials`, verify effect intensity (`grain:`, `crumple:`, `scanlines:`, `misregistration:`, etc.) preserves silhouette legibility, contrast, and clean loop seams (`boil:` / `boil_fps:`); never add unrequested canvas effects if `SPEC.md` specifies clean vector.
- If a visual defect appears, refine the Ruby files and re-run Step 3 (`bin/rubocop` + `bin/export <slug>`).

## Step 5 — Post-Approval MP4 Render & Site Verification

1. **Defer MP4 until `preview.html` sign-off**: Even when MP4 export is checked in `SPEC.md`, treat `bin/render-sequence <slug>` as a **post-approval final step** after the user has reviewed `preview.html` (do not burn render time on unapproved v1 drafts). When approved or explicitly requested, run:
   ```sh
   bin/render-sequence <slug> --force
   ```
   Verify the rendered MP4 (`exports/sequences/<slug>/<slug>.mp4`) matches expected pixel dimensions, FPS, and duration with `ffprobe`.
2. Run `bin/build-site` (if verifying gallery integration) to confirm `_site/sequences/<slug>/` builds cleanly without errors.

## Step 6 — Sync `SPEC.md` & Hand Back

Update `sequences/<slug>/SPEC.md` so gallery metadata and iteration history stay accurate:

1. Set `- **Status**: Active`.
2. Check off completed boxes (`[x]`) under `## Export Targets`.
3. Update `## Concept`, `## Visual Direction`, `## Scenes & Transitions`, or header metadata (`Duration`, `Poster`, `Canvas / Paper`) if any timing or visual details evolved during build/QA so `Studio::SiteBuilder` cards match the actual piece.
4. Append a versioned note (`- v1: ...`, `- v2: ...`) under `## Notes & Iterations`.
5. In your final reply, share clickable links to `sequence.rb`, `SPEC.md`, and the exported `preview.html` / `preview.svg` (and `.mp4` if rendered), summarize what checks passed (plus any opt-in visual QA findings if run), propose any Rule-of-Two primitive candidates for `lib/studio/` (without modifying `lib/studio/` unless approved), and provide `bin/preview-sequence <slug>` for interactive live review.
