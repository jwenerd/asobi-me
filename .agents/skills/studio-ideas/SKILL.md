---
name: studio-ideas
description: >-
  Brainstorm, capture, cross-link, and organize creative concepts (`ideas/concepts/`),
  candidate sketch and sequence seeds (`ideas/sketches/`, `ideas/sequences/`), and
  engineering/architecture proposals (`ideas/technical/`), keeping `ideas/README.md`
  synced. Use whenever the user wants to explore open-ended ideas, capture a broad
  aesthetic/interactive concept, spin out future sketch or sequence seeds, or write a
  technical studio feature proposal before committing to a build-ready `SPEC.md`.
---

# Studio Ideas (`studio-ideas`)

Turn open-ended creative riffing or engineering thoughts into structured, cross-linked living documents inside `ideas/`, cleanly separating **broad creative concepts**, **individual sketch/sequence project seeds**, and **technical capability proposals**.

## Scope Boundary

- **Upstream of `sketch-grill` / `sequence-grill`**: Use `studio-ideas` when exploring themes, capturing multiple candidate pieces, or proposing studio engineering features — **not** when writing a build-ready `sketches/<NN>-<slug>/SPEC.md` or `sequences/<NN>-<slug>/SPEC.md`.
- **When the user wants to build or spec one concrete piece right now**: Hand off to `.agents/skills/sketch-grill/SKILL.md` or `.agents/skills/sequence-grill/SKILL.md`.
- **When a technical proposal or seed has shipped**: Hand off to `.agents/skills/idea-cleanup/SKILL.md`.

## Directory & Role Map

| Folder | Purpose | Lifecycle |
| :--- | :--- | :--- |
| `ideas/README.md` | Central scannable dashboard across all active concepts, seeds, and technical proposals | Updated on every add/edit/archive |
| `ideas/concepts/<slug>.md` | Broad aesthetic worlds, interactive philosophies, or thematic series (e.g., *Ambient Botanical Landscapes*) | **Living** — stays active even as individual seeds ship |
| `ideas/sketches/<slug>.md` | Individual standalone sketch seeds spun out of a concept or spark (vision-focused, not bogged down in code) | Archived to `ideas/archive/sketches/` when grilled into `sketches/<NN>-<slug>/SPEC.md` |
| `ideas/sequences/<slug>.md` | Individual multi-scene `Studio::Sequence` seeds | Archived to `ideas/archive/sequences/` when grilled into `sequences/<NN>-<slug>/SPEC.md` |
| `ideas/technical/<slug>.md` | Engineering proposals: plugins, CLI tools, `lib/studio/` extractions, hygiene, or gem evaluations | Archived to `ideas/archive/technical/` via `idea-cleanup` once implemented |

## Step 0 — Silent Discovery

Before pitching ideas or writing files, silently inspect:
1. `ideas/README.md` and relevant files in `ideas/{concepts,sketches,sequences,technical}/` so you build on existing themes and avoid duplicate slugs.
2. `.agents/skills/asobi/SKILL.md`, `.agents/skills/studio-sequences/SKILL.md`, and `AGENTS.md` (Shared Primitives Catalog — including `Studio::Fonts` + `Studio::Typography` + `bin/fetch-font`) so you accurately distinguish **what works out of the box today** from **what requires an `ideas/technical/` unlock**.
3. Existing `sketches/*/SPEC.md` and `sequences/*/SPEC.md` when referencing visual kinship with finished studio pieces.

## Modes & Workflows

### Mode 1 — Co-Creative Brainstorming & Concept Capture (`ideas/concepts/`)
1. Riff with the user on mood, visual metaphors, motion timescales, palette/lighting sensibilities, and optional audio/interactive mappings.
2. Treat clean vector as default; if a physical medium strengthens a concept, pitch an exact `Studio::Effects` preset (+ params) or selective `Studio::Materials`/`Studio::Textures` from `.agents/skills/_shared/surfaces-and-effects.md` (for sequences, per-scene material shifts are encouraged).
3. Ask light, open-ended questions (1–2 at a time) only while narrowing the creative territory; once the user says "save/capture this", write `ideas/concepts/<slug>.md` using [references/templates.md](./references/templates.md).
4. Cross-link any existing studio sketches/sequences that share DNA, plus any `ideas/technical/` proposals that deepen the concept.

### Mode 2 — Spinning Out Sketch & Sequence Seeds (`ideas/sketches/` & `ideas/sequences/`)
1. Keep seeds **vision-first**: focus on the scene, focal point, motion/reactivity feel, and palette vibe — **do not** write low-level Ruby build plans, exact frame math, or boilerplate `SPEC.md` fields yet (that belongs in `sketch-grill` / `sequence-grill`).
2. **Choose Sketch vs. Sequence**:
   - `ideas/sketches/<slug>.md` for single-world loops (`<= 30s` at 30 fps), static plates, or real-time pointer/keyboard/audio/MIDI interactive pieces.
   - `ideas/sequences/<slug>.md` for multi-chapter storyboards, structured transitions (`:choreography`, `:camera`, `:swarm_morph`), or `> 900`-frame narrative arcs.
3. **Check Technical Dependencies Automatically**:
   - If every feature in the seed is supported natively by `asobi` + `lib/studio/` today, set `- **Status**: Ready to Grill` and `- **Technical Dependencies**: None`.
   - If the seed relies on unbuilt studio capabilities (e.g., `Studio::Midi`, `Studio.params`, a new pure-Ruby gem, or a custom player hook):
     - Set `- **Status**: Needs Technical Unlock`.
     - Link the matching `ideas/technical/<slug>.md` (creating a concise technical proposal if none exists yet).
     - Include a brief `## v1 Fallback (Optional Today-Ready Scope)` section describing how a simpler `v1` could be built today if desired before the technical feature lands.
4. Link each new seed back from its parent `ideas/concepts/<slug>.md` (`Project Seeds`) and add it to `ideas/README.md`.

### Mode 3 — Technical & Architecture Proposals (`ideas/technical/`)
1. Capture engineering motivation, `asobi` / `Studio::Sequence` architectural constraints, proposed Ruby/JS API sketch, compatibility guardrails (`bin/live`, `bin/export`, `bin/build-site`, zero native gems), and phased rollout in `ideas/technical/<slug>.md` (see [references/templates.md](./references/templates.md)).
2. Populate `- **Unlocks**:` with relative links to every `ideas/concepts/`, `ideas/sketches/`, and `ideas/sequences/` doc that benefits from it, and update `ideas/README.md`.

### Mode 4 — Backlog Triage ("What should I build next?")
Read `ideas/README.md` and highlight:
1. **Ready-to-Grill Seeds** (zero blockers — can jump straight into `sketch-grill` or `sequence-grill`).
2. **High-Leverage Technical Unlocks** (which `ideas/technical/` proposal unblocks the most creative seeds).
3. **v1-Ready Seeds** (blocked on full vision, but have a clean today-ready `v1` fallback).

## Final Checklist Before Hand-Back

- Every created/updated file in `ideas/` follows [references/templates.md](./references/templates.md).
- Bidirectional relative Markdown links resolve cleanly (`concepts` ↔ `sketches`/`sequences` ↔ `technical`, plus `ideas/README.md`).
- Never create `sketches/<slug>/` or `sequences/<slug>/` files from `studio-ideas` — offer a clear handoff to `sketch-grill`, `sequence-grill`, or ` technical implementation` when the user is ready to move from ideation to building.
