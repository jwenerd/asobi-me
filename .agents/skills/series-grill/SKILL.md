---
name: series-grill
description: >-
  Interview the user in a spine-first session to turn a cohesive thematic idea into a
  series manifest (`series/<slug>/SERIES.md`) plus 3–6 build-ready sketch specifications
  (`sketches/<NN>-<slug>/SPEC.md`). Use whenever the user wants to plan, grill, or set
  up a multi-sketch thematic series before coding.
---

# Series Grill (`series-grill`)

Turn a cohesive multi-sketch theme into `series/<slug>/SERIES.md` plus **3–6** (soft cap ~8) build-ready `sketches/<NN>-<slug>/SPEC.md` files through a fast, spine-first interview, then hand off cleanly to `series-build`.

## Scope Boundary

- Covers **thematic series of standalone sketches (`series/<slug>/` + `sketches/<NN>-<slug>/`) only** (v1 does not mix `sequences/`).
- For a single standalone sketch, use `.agents/skills/sketch-grill/SKILL.md`.
- For a multi-scene storyboarded animation, use `.agents/skills/sequence-grill/SKILL.md`.
- For open-ended brainstorming before committing to a lineup, use `.agents/skills/studio-ideas/SKILL.md`.

## Step 0 — Silent Discovery

1. List `sketches/` to find the highest existing `NN-` prefix and compute the consecutive starting number (e.g., `139-*` -> `140..143`).
2. List `series/` and `ideas/concepts/` to avoid duplicate slugs and reuse any matching upstream concept doc.
3. Scan existing `Collections` tags in `sketches/*/SPEC.md` so matching themes reuse canonical collection names.
4. Read `lib/studio/palettes.rb`, `lib/studio/fonts.rb`, and `.agents/skills/_shared/surfaces-and-effects.md` when proposing visual direction, effects, or shared materials.

## Step 1 — Phase 1: Shared Spine (~3–4 Questions)

Use `ask_question` with one focused question at a time (`(Recommended)` first) to lock the invariants shared across the whole series:

1. **Theme & Progression Axis**: Core aesthetic world + how pieces progress (e.g., 24-hour light arc, seasons, altitude, viewpoints, color ramp).
2. **Piece Count & Canvas**: Typically **3–6** pieces (soft cap ~8); uniform canvas (e.g., `[360, 360]` square, `[270, 480]` reel, `[480, 270]` widescreen) vs intentional mixed aspects.
3. **Visual Grammar, Effects & Loop Cadence**: Palette family, framing (full-bleed vs gallery mat/seal), camera grammar (locked 3/4 vs rotating turntable), `Studio::Effects` preset + `boil:` cadence or clean vector, loop duration (`duration * 30 <= 900` frames).
4. **Shared Kit & Collections**: Whether to plan an optional `series/<slug>/shared.rb` kit (`module Series::<CamelSlug>`) for series-specific framing/props, plus shared `Collections` tags.

## Step 2 — Phase 2: Lineup Table (~1–2 Questions)

Present a proposed lineup table covering all **N** pieces at once:
- Plate number (`<NN>-<slug>`) & title
- Progression slot / palette mood
- Focal subject & signature hero motion
- Key visual accent / framing variation

Iterate once if the user wants to swap subjects, reorder, or tune palettes.

## Step 3 — Write `series/<slug>/SERIES.md` & All `SPEC.md` Files Only

1. **CRITICAL**: Do **NOT** run `bin/new-sketch`, do **NOT** create `sketch.rb`, and do **NOT** create `shared.rb` during grilling. Both `bin/export` and `Studio::SiteBuilder` discover sketches by globbing `sketches/*/sketch.rb`.
2. Write `series/<slug>/SERIES.md` following [references/series-template.md](./references/series-template.md).
   - `## Members` is the **authoritative ordered list** used by `Studio::SiteBuilder` and `bin/series-sheet`.
3. Write each `sketches/<NN>-<slug>/SPEC.md` using `.agents/skills/sketch-grill/references/spec-template.md`, adding:
   - `- **Series**: <Series Title>` right below `- **Collections**:`
4. Cross-link any parent `ideas/concepts/<slug>.md` document back to `../../series/<slug>/SERIES.md`.

## Step 4 — Handoff Gate

Summarize the created `series/<slug>/SERIES.md` and member `SPEC.md` links in 3–5 bullets, then call `ask_question` with:

1. `(Recommended) Build now with series-build` — read `.agents/skills/series-build/SKILL.md`, build optional `shared.rb` + Anchor Piece 1, QA, then build 2..N and run `bin/series-sheet`.
2. `Tweak the lineup or specs first` — revise `SERIES.md` / `SPEC.md` files before coding.
3. `Stop here for a fresh Build chat` — output a ready-to-paste handoff prompt (`Use the series-build skill to build series/<slug>/SERIES.md`) and stop.
