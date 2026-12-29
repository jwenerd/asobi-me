---
name: sketch-grill
description: >-
  Interview the user one question at a time to turn a rough or detailed creative coding
  idea into a build-ready asobi sketch specification (`sketches/<NN>-<slug>/SPEC.md`).
  Use whenever the user wants to ideate, plan, grill, or set up a new standalone sketch
  before coding (sketches only, not multi-scene Studio::Sequence pieces).
---

# Sketch Grill (`sketch-grill`)

Turn a rough spark or detailed outline into a build-ready `sketches/<NN>-<slug>/SPEC.md` through an adaptive, co-creative interview, then hand off cleanly to `sketch-build`.

## Scope Boundary

- This skill covers **standalone sketches (`sketches/<slug>/`) only**.
- If the user's idea clearly needs multi-scene storyboards, structured transitions (`:choreography`, `:camera`, `:swarm_morph`), or `> 900` frames (`> 30s` at 30 fps), pause and ask whether to trim it into a single-loop sketch or switch to `.agents/skills/sequence-grill/SKILL.md` (with `.agents/skills/studio-sequences/SKILL.md`).

## Step 0 — Silent Discovery (Before Asking Any Questions)

Run these lookups silently first so you never ask about settled facts or repo conventions:

1. List `sketches/` to find the highest existing `NN-` prefix and compute the next zero-padded two-digit number (e.g., `11-*` -> `12-`).
2. If the user references an existing sketch to branch or remix, read its `SPEC.md` and `sketch.rb`.
3. If the user references (or matches) a project seed in `ideas/sketches/<slug>.md`, read that seed, its parent `ideas/concepts/<slug>.md` (if linked), and any linked `ideas/technical/<slug>.md` docs.
   - **Unbuilt Technical Dependency Gate**: If the seed links to an unbuilt `ideas/technical/<slug>.md` capability, flag it immediately before interviewing and call `ask_question` with:
     1. `(Recommended) Scope a self-contained v1 now (save full vision for v2)` — adapt the piece using today's native `asobi` + `lib/studio/` capabilities (using the seed's `v1 Fallback` if present) and note the `v2` upgrade in `SPEC.md`.
     2. `Pause and build the technical feature first` — stop grilling so the user can plan/implement the `ideas/technical/` proposal first.
4. Read `lib/studio/palettes.rb`, `lib/studio/fonts.rb`, and `.agents/skills/asobi/SKILL.md` so visual proposals, typography choices, and feasibility checks stay grounded in curated studio palettes, local fonts (`Studio::Fonts` + `Studio::Typography` with `:cute` / Fredoka SemiBold built in, or any Google Font family/weight recorded in `SPEC.md` for `bin/fetch-font` at build time), and the 78-word `asobi` vocabulary.
5. Extract every detail already settled in the user's prompt (and seed doc) so you skip resolved branches.

## Step 1 — Adaptive Co-Creative Interview Rules

- **One question at a time**: Always ask a single focused question via `ask_question`, placing a `(Recommended)` option first. Use plain text only when a freeform creative description is truly needed.
- **Adaptive pacing**: Aim for **~5–8 questions** on a rough vibe and **~2–4 questions** on a detailed outline. Stop asking as soon as all unresolved branches are clear.
- **Co-creative ideation**: When an idea is rough, pitch 2–3 concrete visual or motion twists to get ideas flowing.
- **Push back on vague adjectives**: Translate terms like "pop", "dynamic", "organic", or "cinematic" into concrete choices (e.g., `glowing` bloom, contrast lift, scale pulse, jittered seed, or a signature once-per-loop hero beat).
- **Early feasibility checks**: Flag `asobi` boundaries as soon as they appear (900-frame Reel cap = `<= 30s` at 30 fps; single `play` audio file `<= 20 MB`; no native UI sliders or MIDI; `sounding(...)` only after event reactions and never after `by(...)`; `.svg` exports show the picture at rest). See [references/grill-rubric.md](./references/grill-rubric.md).
- **Escape hatch**: If the user answers "surprise me" or "you decide" on any branch, pick cohesive opinionated defaults and move to the next unresolved branch.

## Step 2 — Design Tree (Walk Only Unresolved Branches)

1. **Concept, Focal Point & Hero Moment**: Fresh concept vs. branching an existing sketch; foreground/midground/background hierarchy; signature once-per-loop beat or focal interaction.
2. **Canvas, Aspect Ratio & Safe Zones**: `[360, 360]` (1:1), `[400, 300]` (4:3), `[480, 270]` / `[360, 200]` (16:9), or `[270, 480]` (9:16 Reel/Story with safe-zone margins).
3. **Visual Direction (Palette, Ground & Effects)**: `Studio::Palettes` preset or custom hexes, background (`:night`, `:ink`, `:paper`, `:charcoal`, `:void`, or custom hex), and effects (`glowing`, `blurred`, `blended`, `shadowed`, `grain: true`). Refer to `.agents/skills/_shared/surfaces-and-effects.md` for `Studio::Effects`, `Studio::Materials`, and `Studio::Textures`: **do not ask about canvas effects or material fills by default**; only pitch an exact preset/material (and tuning adjustments) when it authentically serves the concept.
4. **Motion & Loop Rhythm**: Static vs. looping motion, duration (`duration * 30 <= 900` frames), and seamless loop seam strategy.
5. **Interactivity & Audio**: None vs. pointer/keyboard (`when_clicked`, `while_hovered`, `when_pressed`, `by(:mouse_x)`/`by(:mouse_y)`), `:mic` or `play "track.mp3"` + `on_beat`, and optional `sounding(...)`.
6. **Slug, Title, Collections & Export Targets**: Auto-numbered `<NN>-<slug>`, optional `- **Collections**:` tags (scan existing `sketches/*/SPEC.md` and `sequences/*/SPEC.md` `- **Collections**:` values first so matching themes reuse existing collection names, or omit for one-off `Other` pieces), standalone `.html`, `--at <seconds>` hero SVG keyframe, and optional MP4/GIF targets.

## Step 3 — Write `sketches/<NN>-<slug>/SPEC.md` Only

1. **CRITICAL**: Do **NOT** run `bin/new-sketch` and do **NOT** create `sketch.rb` during grilling. Both `bin/export` and `Studio::SiteBuilder` discover sketches by globbing `sketches/*/sketch.rb`, so keeping an unbuilt sketch spec-only prevents boilerplate starter art from leaking into exports or the GitHub Pages gallery.
2. Write `sketches/<NN>-<slug>/SPEC.md` using the exact structure and field formatting in [references/spec-template.md](./references/spec-template.md).
3. Verify every `Studio::SiteBuilder.parse_spec` field matches its expected syntax:
   - `# <NN> — <Title>`
   - `- **Slug**: \`<NN>-<slug>\``
   - `- **Collections**: <Comma, Separated, Names>` *(optional — omit completely for untagged `Other` pieces)*
   - `- **Created**: YYYY-MM-DD`
   - `- **Status**: Spec Ready`
   - `- **Canvas / Paper**: \`[W, H]\`` (must contain `[W, H]`)
   - A clean, single first paragraph under `## Concept`
4. Populate `## Build Plan & Verification` with a concrete back-to-front layer stack, Ruby structure/primitives (using `.agents/skills/asobi/SKILL.md` and `AGENTS.md`'s Shared Primitives Catalog — e.g. `Studio::Ease.window` / `lerp_angle` / `stepped_state`, `Studio::Geometry.arc_points` / `ellipse_points` / `tapered_capsule` / `cubic_point` / `rotate_point`, `Studio::Color.lerp_palette`, `Studio::Voxel`), deterministic seed & frame budget math, `--at` hero keyframe timestamp(s), and visual QA checkpoints.
5. **Graduate `ideas/sketches/` seed (if applicable)**:
   - If the full vision of `ideas/sketches/<seed>.md` was grilled into `SPEC.md`, move the seed into `ideas/archive/sketches/<seed>.md` (`Status: Archived`, `Shipped In: sketches/<NN>-<slug>/SPEC.md`), update its parent `ideas/concepts/` doc (`Built Pieces`), and refresh `ideas/README.md`.
   - If scoped to a `v1` fallback while awaiting an unbuilt `ideas/technical/` unlock for `v2`, keep `ideas/sketches/<seed>.md` active with a note pointing to `sketches/<NN>-<slug>/SPEC.md` for `v1` and sync `ideas/README.md`.

## Step 4 — Handoff Gate

Summarize the written `sketches/<NN>-<slug>/SPEC.md` with a clickable link and 3–5 concise bullets covering the locked decisions, then call `ask_question` with:

1. `(Recommended) Build now in this session` — read `.agents/skills/sketch-build/SKILL.md` and implement `sketches/<NN>-<slug>/sketch.rb`.
2. `Tweak the spec first` — ask what to revise and update `SPEC.md`.
3. `Stop here for a fresh Build chat` — output a ready-to-paste handoff prompt (`Use the sketch-build skill to build sketches/<NN>-<slug>/SPEC.md`) and stop.
