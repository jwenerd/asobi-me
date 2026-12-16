# Build-Ready Sequence `SPEC.md` Template

`Studio::SiteBuilder.parse_spec` and `load_sequence_entry` (`lib/studio/site_builder.rb`) read these exact markers to populate GitHub Pages gallery cards (deriving final pixel dimensions from `.preview-meta.json` when exported and falling back to `- **Canvas / Paper**: \`[W, H]\``):
- Title: first `# ...` heading (`^#\s+(.+)$`)
- Collections (optional): `- **Collections**: <Comma, Separated, Names>` (omit for untagged `Other` pieces)
- Created: `- **Created**: YYYY-MM-DD`
- Status: `- **Status**: Spec Ready` (updated to `Active` by `sequence-build` after QA)
- Canvas / Paper: `- **Canvas / Paper**: \`[W, H]\`` (must include `[W, H]`)
- Concept summary: the first paragraph immediately under `## Concept` (keep it crisp and spoiler-clear for the gallery card)

```markdown
# <NN> — <Title>

- **Slug**: `<NN>-<slug>`
- **Collections**: <Comma, Separated, Names> <!-- optional: omit for untagged Other pieces -->
- **Preset**: `<reel|widescreen|square|landscape|classic|custom>` (`[W, H]` → `<OutW>×<OutH>`, `<fps>` fps)
- **Canvas / Paper**: `[W, H]` (<aspect ratio & safe-zone notes>)
- **FPS**: `30`
- **Duration**: `<total_seconds>s` (`<total_frames>` frames, <scene/loop summary>)
- **Poster**: `{ scene: :<scene_name>, t: <0.0..0.99> }`
- **Created**: <YYYY-MM-DD>
- **Status**: Spec Ready

## Concept
<One crisp paragraph describing the multi-scene narrative, visual world, mood, and transition arc — this paragraph populates the gallery card.>

## Visual Direction
- **Style & Finish**: <e.g., soft storybook picture-book with warm-brown outlines, Bauhaus cut-paper, etc.>
- **Palettes & Skies**: <per-scene 6-digit `#rrggbb` backgrounds and subject color palettes>
- **Grain & Seed**: `grain: <false|0.025>`, `seed: <42>`
- **Surface / Medium**: <optional — `none (clean vector)` or sequence-wide `canvas_effect:` (`Studio::Effects`)>
- **Framing & Safe Zones**: <focal placement, margins, IG Reel top 15% / bottom 22% / lower-right rail bounds if 9:16>

## Scenes & Transitions
1. **<SceneOne>** (`<dur>s` × `<loops>` = `<total>s` / `<frames>`f, `<#rrggbb>`) — <visual, optional per-scene `Studio::Materials`/`Studio::Textures` shifts, & motion beats>.
2. → **<TransitionName>** (`<dur>s` / `<frames>`f) — <bridge behavior from Scene 1 to Scene 2>.
3. **<SceneTwo>** (`<dur>s` × `<loops>` = `<total>s` / `<frames>`f, `<#rrggbb>`) — <visual & motion beats>.
4. → **<ClosingTransition>** (`<dur>s` / `<frames>`f) — <seamless wrap back to Scene 1 (or omit if `loop: false`)>.

## Build Plan & Verification
- **Module namespace & file layout**:
  - Namespace: `<PascalCaseModule>` (prevents `Kernel.load` collisions across sequences)
  - Shared world/helpers (if needed): `sequences/<NN>-<slug>/<shared_world>.rb` (kept outside `scenes/` and loaded via `require_relative`)
  - Scenes: `sequences/<NN>-<slug>/scenes/*.rb`
  - Custom transitions (if any): `sequences/<NN>-<slug>/transitions/*.rb`
- **Contracts & determinism**: `Studio::Sequence::Scene` subclasses (`#background` 6-digit hex, `#render(t)` for `t ∈ [0, 1)`), `world_path` for anchored paths, `rng(:subkey)` for deterministic randomness, `Studio.compose` / `.reduce(:+)` / `.sum(Asobi.nothing)`.
- **Visual QA checkpoints**:
  - Poster SVG: `exports/sequences/<NN>-<slug>/preview.svg` (`poster: { scene: :<name>, t: <t> }`)
  - Timeline HTML (`exports/sequences/<NN>-<slug>/preview.html`): inspect start/mid/end of every scene and midpoint (`u ≈ 0.5`) of every transition bridge
  - Continuity & safe zones: confirm zero trunk/prop jumps across bridges and clean framing within canvas safe zones

## Export Targets
- [ ] Timeline HTML preview & gallery player (`bin/export <NN>-<slug> --force`)
- [ ] Gallery poster SVG (`exports/sequences/<NN>-<slug>/preview.svg`)
- [ ] Rendered MP4 video (`bin/render-sequence <NN>-<slug> --force`) <!-- omit or leave unchecked if HTML-only -->

## Notes & Iterations
- Spec created via `sequence-grill`.
```
