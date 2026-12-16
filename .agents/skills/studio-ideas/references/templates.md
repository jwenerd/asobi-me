# `ideas/` Document Templates

Use these lightweight bullet-header formats so every document in `ideas/` stays consistent, scannable on GitHub, and easy for `sketch-grill`, `sequence-grill`, and `idea-cleanup` to parse.

---

## 1. Concept Template (`ideas/concepts/<slug>.md`)

```markdown
# <Concept Title>

- **Status**: Living Concept
- **Themes / Mood**: <comma-separated motifs, atmosphere, sound/motion feel>
- **Related Technical Ideas**: <None, or relative links `[Title](../technical/<slug>.md)`>
- **Project Seeds**:
  - Sketches: <links `[Title](../sketches/<slug>.md)` or `None yet`>
  - Sequences: <links `[Title](../sequences/<slug>.md)` or `None yet`>
- **Built Pieces**: <optional — `sketches/<NN>-<slug>` / `sequences/<NN>-<slug>` as seeds ship>

## Core Aesthetic & Philosophy

<1–3 paragraphs capturing the creative world, emotional tone, and guiding principles.>

## Visual & Motion Language

- <Key composition, layering, palette/lighting, and pacing traits.>

## Musical / Interactive Mapping *(optional — include when interactive or audio/MIDI-driven)*

| Gesture / Signal | Visual Behavior |
| :--- | :--- |
| ... | ... |

## Seed Directions

- **[<Seed Title>](../sketches/<slug>.md)** — <1-sentence hook.>
```

---

## 2. Sketch or Sequence Seed Template (`ideas/sketches/<slug>.md` or `ideas/sequences/<slug>.md`)

```markdown
# <Seed Title>

- **Kind**: Sketch | Sequence (`Studio::Sequence`)
- **Status**: Ready to Grill | Needs Technical Unlock
- **Concept**: [<Concept Title>](../concepts/<slug>.md) *(or `Standalone`)*
- **Technical Dependencies**: None *(or `[<Tech Title>](../technical/<slug>.md)` — brief note on what capability it uses)*

## Vision & Scene

<1–2 concise paragraphs describing the world, subject, and focal atmosphere.>

## Motion & Reactivity Ideas

- <How the piece moves, loops, transitions across chapters, or responds to input/music/MIDI.>

## Visual Notes

- **Palette Direction**: <`Studio::Palettes` candidates, background mood, effects (`glowing`, `blurred`, `blended`, `grain`), and optional `Surface / Medium` (`Studio::Effects` preset/params or `Studio::Materials` / `Studio::Textures` when appropriate; otherwise clean vector)>
- **Format Candidates**: <e.g. `:widescreen` (`[480, 270]`), `:square` (`[360, 360]`), `:reel` (`[270, 480]`)>

## v1 Fallback (Optional Today-Ready Scope)

*(Include whenever `Status` is `Needs Technical Unlock`.)*
<1 short paragraph explaining how a self-contained v1 could be built with today's studio features before upgrading in v2.>
```

---

## 3. Technical Proposal Template (`ideas/technical/<slug>.md`)

```markdown
# <Technical Proposal Title>

- **Status**: Proposed | In Progress
- **Scope**: Studio Plugin | CLI Tooling | Core Library | Hygiene
- **Unlocks**: <relative links to concepts, sketches, or sequences enabled by this work>

## Goal & Motivation

<What creative or workflow limitation this solves and why.>

## Proposed Design / API

<Concise architecture notes and idiomatic Ruby / JS / CLI usage sketch.>

## Guardrails & Compatibility

- <Compatibility with `bin/live`, `bin/export`, `bin/build-site`, `bin/rubocop`, and pure-Ruby CI.>
- <Phased rollout or open engineering questions, if any.>
```

---

## 4. Archived Header Stamp (`ideas/archive/{technical,sketches,sequences}/<slug>.md`)

When moving a completed technical proposal or graduated seed into `ideas/archive/`, update the top metadata block to:

```markdown
- **Status**: Archived (YYYY-MM-DD)
- **Shipped In**: `<path(s) in lib/, bin/, sketches/<NN>-<slug>/, or sequences/<NN>-<slug>/>`
```
