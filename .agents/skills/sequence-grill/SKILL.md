---
name: sequence-grill
description: >-
  Interview the user one question at a time to turn a rough or detailed multi-scene
  idea into a build-ready Studio::Sequence specification (`sequences/<NN>-<slug>/SPEC.md`).
  Use whenever the user wants to ideate, plan, grill, or set up a new multi-scene
  sequence before coding (sequences only, not standalone sketches).
---

# Sequence Grill (`sequence-grill`)

Turn a rough spark or detailed storyboard outline into a build-ready `sequences/<NN>-<slug>/SPEC.md` through an adaptive, co-creative interview, then hand off cleanly to `sequence-build`.

## Scope Boundary

- This skill covers **multi-scene sequences (`sequences/<slug>/`) only**.
- If the user's idea is a simple single-loop animation (`<= 900` frames / `<= 30s`), a static SVG, or needs pointer/keyboard/audio reactivity (`when_clicked`, `while_hovered`, `when_pressed`, `:mic`, `play`), pause and suggest switching to `.agents/skills/sketch-grill/SKILL.md`.

## Step 0 — Silent Discovery (Before Asking Any Questions)

Run these lookups silently first so you never ask about settled facts or repo conventions:

1. List `sequences/` to find the highest existing `NN-` prefix and compute the next zero-padded two-digit number (e.g., `01-*` -> `02-`).
2. If the user references an existing sequence or sketch to branch or remix, read its `SPEC.md` and source files.
3. If the user references (or matches) a project seed in `ideas/sequences/<slug>.md`, read that seed, its parent `ideas/concepts/<slug>.md` (if linked), and any linked `ideas/technical/<slug>.md` docs.
   - **Unbuilt Technical Dependency Gate**: If the seed links to an unbuilt `ideas/technical/<slug>.md` capability, flag it immediately before interviewing and call `ask_question` with:
     1. `(Recommended) Scope a self-contained v1 now (save full vision for v2)` — adapt the sequence using today's `Studio::Sequence` capabilities (using the seed's `v1 Fallback` if present) and note the `v2` upgrade in `SPEC.md`.
     2. `Pause and build the technical feature first` — stop grilling so the user can plan/implement the `ideas/technical/` proposal first.
4. Read `lib/studio/palettes.rb`, `lib/studio/fonts.rb`, `lib/studio/stage.rb`, and `.agents/skills/studio-sequences/SKILL.md` so visual proposals, preset/paper options, typography choices (`Studio::Typography` + local `assets/fonts/` or recording a Google Font family/weight in `SPEC.md` for `bin/fetch-font`), transitions, and feasibility checks stay grounded in `Studio::Sequence`.
5. Extract every detail already settled in the user's prompt (and seed doc) so you skip resolved branches.

## Step 1 — Adaptive Co-Creative Interview Rules

- **One question at a time**: Always ask a single focused question via `ask_question`, placing a `(Recommended)` option first. Use plain text only when a freeform creative description is truly needed.
- **Adaptive pacing**: Aim for **~5–8 questions** on a rough idea and **~2–4 questions** on a detailed outline. Stop asking as soon as all unresolved branches are clear.
- **Co-creative ideation**: When an idea is rough, pitch 2–3 concrete narrative arcs, transition bridges, or visual twists to get ideas flowing.
- **Push back on vague adjectives**: Translate terms like "cinematic", "smooth", "organic", or "punchy" into concrete choices (e.g., `:camera` pan/zoom, OKLab background gradients, Tier 2 `:choreography`, Tier 3 `:swarm_morph`, custom stateful bridges, `grain`, or frame pacing).
- **Early feasibility checks**: Flag `Studio::Sequence` boundaries as soon as they appear:
  - No interactivity (`when_clicked`, `by(:mouse_x)`) or audio (`play`, `:mic`, `on_beat`) in `Studio::Sequence`.
  - `#background` must return a 6-digit hex string (`"#rrggbb"`) for OKLab color blending across transitions.
  - Durations quantize to exact integer frames at `fps` (`[(duration * fps).round, 1].max`).
  - Scene/transition classes load via `Kernel.load` into the global namespace — plan a distinct module namespace per sequence.
  - Distinguish **looping ambient scenes** (`loops: N`, periodic `t ∈ [0, 1)`) from **narrative single-pass scenes** (`loops: 1` + stateful custom bridge so progression doesn't snap at `t = 0`).
  See [references/grill-rubric.md](./references/grill-rubric.md).
- **Escape hatch**: If the user answers "surprise me" or "you decide" on any branch, pick cohesive opinionated defaults and move to the next unresolved branch.

## Step 2 — Design Tree (Walk Only Unresolved Branches)

1. **Narrative Arc, Chapters & Mega-Loop**: Scene count and story beats; identify the sequence archetype — **independent-scene** (distinct compositions per chapter, like `01-solar-greenhouse`) vs. **shared-world** (one persistent anchored environment/subject evolving across chapters, like `02-four-seasons-tree`); `loop: true` mega-loop vs. one-shot (`loop: false`).
2. **Stage Format, Aspect Ratio & Safe Zones**: `:reel` (`[270, 480]` -> `1080×1920`, 9:16 with IG safe-zone bounds), `:widescreen` (`[480, 270]` -> `1920×1080`, 16:9), `:square` (`[360, 360]` -> `1080×1080`), `:landscape` (`[400, 300]` -> `1200×900`), `:classic` (`[220, 220]` -> `880×880`), or custom `preset: nil, paper: [w, h], scale: s`.
3. **Visual Direction (2D Dimensionality, Silhouettes, Palettes & Grain)**: Explicitly settle **dimensionality** (pure flat 2D lineless `.colored(fill)` with zero highlights/shading vs. flat line-and-fill `.colored(fill).stroke(...)` vs. shaded/layered), **hero subject construction** (e.g., geometric abstraction vs. branching skeleton + individual leaves; iconic side-profile vs. front-facing silhouettes), per-scene 6-digit hex backgrounds and palettes, and paper `grain` (`false` or `0.01..0.05`). For optional physical mediums (`.agents/skills/_shared/surfaces-and-effects.md`), do not ask by default; pitch `canvas_effect:` only as a sequence-wide medium (per-scene `canvas_effect` overrides are not in `FrameRenderer` yet) and feel free to pitch per-scene `Studio::Materials` / `Studio::Textures` shifts (e.g., `:snow` in winter, `:moss_botanical` in spring).
4. **Scene Breakdown & Transition Strategy**: Built-in bridges (`:choreography` Tier 2, `:swarm_morph` Tier 3, `:camera` pan/zoom, `:crossfade`, `:cut`) vs custom `Studio::Sequence::Transition` subclass for persistent anchored world continuity.
5. **Pacing, Frame Budget & Loops**: Scene durations, `loops:` counts, bridge durations, `fps` (default `30`), and total seconds/frame count.
6. **Slug, Title, Collections, Poster Frame & Export Targets**: Auto-numbered `<NN>-<slug>`, optional `- **Collections**:` tags (scan existing `sketches/*/SPEC.md` and `sequences/*/SPEC.md` `- **Collections**:` values first so matching themes reuse existing collection names, or omit for one-off `Other` pieces), `poster: { scene:, t: }` gallery thumbnail moment, HTML timeline preview (`preview.html`) + gallery player (`player.html`) + `preview.svg`, and whether to render the final MP4 (`bin/render-sequence`).

## Step 3 — Write `sequences/<NN>-<slug>/SPEC.md` Only

1. **CRITICAL**: Do **NOT** run `bin/new-sequence` and do **NOT** create `sequence.rb`, `scenes/*.rb`, or `transitions/*.rb` during grilling. Both `bin/export` and `Studio::SiteBuilder` discover sequences by globbing `sequences/*/sequence.rb`, so keeping an unbuilt sequence spec-only prevents boilerplate starter scenes from leaking into exports or the GitHub Pages gallery.
2. Write `sequences/<NN>-<slug>/SPEC.md` using the exact structure and field formatting in [references/spec-template.md](./references/spec-template.md).
3. Verify every `Studio::SiteBuilder.parse_spec` field matches its expected syntax:
   - `# <NN> — <Title>`
   - `- **Slug**: \`<NN>-<slug>\``
   - `- **Collections**: <Comma, Separated, Names>` *(optional — omit completely for untagged `Other` pieces)*
   - `- **Preset**: \`<preset>\` (\`[W, H]\` → \`OutW×OutH\`, \`30\` fps)` (or custom `paper:` note)
   - `- **Canvas / Paper**: \`[W, H]\`` (must contain `[W, H]`)
   - `- **FPS**: \`30\``
   - `- **Duration**: \`<total>s\` (\`<frames>\` frames, ...)`
   - `- **Poster**: \`{ scene: :<name>, t: <0.0..0.99> }\``
   - `- **Created**: YYYY-MM-DD`
   - `- **Status**: Spec Ready`
   - A clean, single first paragraph under `## Concept`
4. Populate `## Scenes & Transitions` with every scene's duration, `loops`, integer frame count, 6-digit hex background, and transition bridge details, and populate `## Build Plan & Verification` with module namespace, shared helper layout (outside `scenes/`), scene/transition contracts, shared `lib/studio/` primitives to leverage (`Studio::Color.lerp_palette`, `Studio::Ease.window` / `lerp_angle` / `stepped_state`, `Studio::Geometry` curve/arc/rotation/capsule helpers), poster verification, and visual QA checkpoints across every scene and transition midpoint.
5. **Graduate `ideas/sequences/` seed (if applicable)**:
   - If the full vision of `ideas/sequences/<seed>.md` was grilled into `SPEC.md`, move the seed into `ideas/archive/sequences/<seed>.md` (`Status: Archived`, `Shipped In: sequences/<NN>-<slug>/SPEC.md`), update its parent `ideas/concepts/` doc (`Built Pieces`), and refresh `ideas/README.md`.
   - If scoped to a `v1` fallback while awaiting an unbuilt `ideas/technical/` unlock for `v2`, keep `ideas/sequences/<seed>.md` active with a note pointing to `sequences/<NN>-<slug>/SPEC.md` for `v1` and sync `ideas/README.md`.

## Step 4 — Handoff Gate

Summarize the written `sequences/<NN>-<slug>/SPEC.md` with a clickable link and 3–5 concise bullets covering the locked decisions, then call `ask_question` with:

1. `(Recommended) Build now in this session` — read `.agents/skills/sequence-build/SKILL.md` and implement `sequences/<NN>-<slug>/`.
2. `Tweak the spec first` — ask what to revise and update `SPEC.md`.
3. `Stop here for a fresh Build chat` — output a ready-to-paste handoff prompt (`Use the sequence-build skill to build sequences/<NN>-<slug>/SPEC.md`) and stop.
