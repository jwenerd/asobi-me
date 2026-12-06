---
name: idea-cleanup
description: >-
  Audit and clean up `ideas/` after a technical feature is implemented, a sketch or
  sequence seed ships, or during repo hygiene checks: verify shipped code, promote
  lasting contracts to `PROJECT_SPEC.md` / `AGENTS.md` / skills, move finished docs into
  `ideas/archive/`, unblock waiting sketch/sequence seeds, and sync `ideas/README.md`.
---

# Idea Cleanup (`idea-cleanup`)

Keep `ideas/` trustworthy and clutter-free after engineering features or creative seeds ship, ensuring lasting contracts graduate into studio documentation while newly unlocked creative seeds flip from blocked to ready.

## When to Use

- Right after implementing an `ideas/technical/<slug>.md` proposal (or completing one of its phases).
- After a sketch or sequence originating from `ideas/sketches/` or `ideas/sequences/` is grilled/built, if not already archived.
- Anytime the user asks to audit, prune, or reconcile `ideas/` against the current codebase.

## Step 1 — Verify Against the Codebase

Never archive blindly — inspect the repository first:

1. Read `ideas/README.md` and target files under `ideas/technical/`, `ideas/sketches/`, `ideas/sequences/`, and `ideas/concepts/`.
2. Check actual implementation state across `lib/`, `bin/`, `Gemfile`, `test/`, `sketches/`, and `sequences/`:
   - **Fully implemented**: Every core goal in the doc is live and tested on the branch.
   - **Partially implemented (phased or multi-item doc)**:
     - For a phased proposal (e.g., Phase 1 shipped, Phase 2–3 still open): keep `ideas/technical/<slug>.md` active with `- **Status**: In Progress (Phase 1 Shipped)`, trim or mark Phase 1 complete with pointers to the live code in `lib/`, and unblock any seeds that only needed Phase 1!
     - For a living watch-list catalog (such as `shared-primitives-and-gems.md`): remove the specific primitive/gem entry that graduated into `lib/studio/` or `Gemfile`, leaving remaining candidates intact.
   - **Graduated project seed**: Confirm `sketches/<NN>-<slug>/SPEC.md` (or `sequences/<NN>-<slug>/SPEC.md`) exists. (If only a non-tech `v1` fallback was built and the user wants to keep the `v2` vision visible, note `v1 built in sketches/<NN>-<slug>; awaiting <tech> for v2` instead of archiving prematurely — ask if unsure.)

## Step 2 — Promote Durable Knowledge Before Archiving

Before moving a finished `ideas/technical/<slug>.md` out of active view, ensure any permanent studio knowledge lives in the canonical docs:

1. **`PROJECT_SPEC.md`**: Add new architecture sections, directory layout entries, CLI commands, or workflow rules; remove outdated "Known Caveats" that the fix resolved.
2. **`AGENTS.md`**: Add new shared primitives (`lib/studio/`), environment commands, or studio rules; remove resolved "Known Issues / Memory" bullets.
3. **`.agents/skills/*`**: Update `sketch-grill`, `sketch-build`, `sequence-grill`, `sequence-build`, or `studio-sequences` (or add a dedicated skill) if the feature introduces new DSL words, RuboCop cops, or feasibility rules.

## Step 3 — Archive Completed Docs (`ideas/archive/`)

For each **fully completed** `ideas/technical/<slug>.md`, `ideas/sketches/<slug>.md`, or `ideas/sequences/<slug>.md`:

1. Move the file preserving git history (`git mv` when tracked, or move cleanly) into its matching archive subfolder:
   - `ideas/technical/<slug>.md` → `ideas/archive/technical/<slug>.md`
   - `ideas/sketches/<slug>.md` → `ideas/archive/sketches/<slug>.md`
   - `ideas/sequences/<slug>.md` → `ideas/archive/sequences/<slug>.md`
   *(Note: Never archive `ideas/concepts/<slug>.md` unless the user explicitly asks to retire an entire concept — concepts stay active as ongoing creative wellsprings.)*
2. Update the archived file's metadata header:
   - `- **Status**: Archived (YYYY-MM-DD)`
   - `- **Shipped In**: \`<paths in lib/, bin/, sketches/<NN>-<slug>/, or sequences/<NN>-<slug>/>\``
3. Fix any relative links inside the archived file itself (`../` → `../../` since it moved one directory deeper under `ideas/archive/<kind>/`).

## Step 4 — Unblock Dependent Seeds & Update Concepts

Grep across `ideas/`, `AGENTS.md`, `PROJECT_SPEC.md`, and `.agents/skills/` for the archived filename (`<slug>.md`):

1. **In `ideas/sketches/*.md` and `ideas/sequences/*.md`**:
   - Replace the unbuilt technical dependency note with the shipped capability (e.g., `Uses Studio::Midi (lib/studio/midi.rb)` or `None`).
   - If **no unbuilt `ideas/technical/` dependencies remain**, flip `- **Status**: Needs Technical Unlock` → `- **Status**: Ready to Grill`!
2. **In `ideas/concepts/*.md`**:
   - When a technical idea ships: update `Related Technical Ideas` to note the capability is now live in `lib/studio/...` (or link the archived doc if helpful).
   - When a sketch/sequence seed graduates: move it from `Project Seeds` to `- **Built Pieces**: \`sketches/<NN>-<slug>\`` (or `sequences/<NN>-<slug>`).

## Step 5 — Sync `ideas/README.md` & Verify Links

1. Update all tables in `ideas/README.md` (removing archived items from active tables, flipping newly unblocked seeds to `Ready to Grill`, and updating concept seed counts).
2. Verify every relative Markdown link across `ideas/**/*.md`, `AGENTS.md`, `PROJECT_SPEC.md`, and `.agents/skills/**/*.md` points to an existing file on disk.
3. Run `bin/rubocop` and `bundle exec rake test` if any Ruby or test files were touched, then summarize:
   - Archived docs (`ideas/archive/...`)
   - Docs promoted to `PROJECT_SPEC.md` / `AGENTS.md` / skills
   - Newly unblocked sketch/sequence seeds now `Ready to Grill`!
