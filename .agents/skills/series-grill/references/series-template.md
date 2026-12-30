# Build-Ready Series `SERIES.md` Template

`Studio::SiteBuilder` (`lib/studio/site_builder.rb`) and `bin/series-sheet` parse these exact markers:
- Title: first `# ...` heading (`^#\s+(.+)$`)
- Slug: `- **Slug**: \`<slug>\`` (matches directory name `series/<slug>/`)
- Collections (optional): `- **Collections**: <Comma, Separated, Names>` (if omitted, `SiteBuilder` derives the union of member collections)
- Created: `- **Created**: YYYY-MM-DD`
- Status: `- **Status**: Spec Ready` (updated to `Active` by `series-build`)
- Concept summary: first paragraph immediately under `## Concept`
- Authoritative member list: ordered slugs under `## Members` (``1. `<NN>-<slug>` — <role / note>``)

```markdown
# <Series Title>

- **Slug**: `<slug>`
- **Collections**: <Comma, Separated, Names> <!-- optional -->
- **Created**: <YYYY-MM-DD>
- **Status**: Spec Ready

## Concept
<One crisp paragraph describing the cohesive theme, mood, and progression across all plates.>

## Shared Spine
- **Progression axis**: <e.g., 24-hour desert light cycle (Dawn → Noon → Sunset → Midnight)>
- **Canvas / Aspect**: <e.g., `[360, 360]` uniform square, or mixed `[360, 360]` / `[480, 270]` / `[270, 480]`>
- **Loop & Boil**: <e.g., `16.0s` (`480` frames at 30 fps), `boil: 6`>
- **Medium / Effects**: <e.g., `Studio::Effects.risograph(grain: 0.16, misregistration: 0.24, boil: 6)` or clean vector>
- **Camera / Framing**: <e.g., locked 3/4 isometric, full-bleed borderless>
- **Shared Kit**: <`none (self-contained sketches)` OR `series/<slug>/shared.rb` (`module Series::<CamelSlug>`)>

## Members
1. `<NN>-<slug-1>` — <Progression slot & one-line focus>
2. `<NN>-<slug-2>` — <Progression slot & one-line focus>
3. `<NN>-<slug-3>` — <Progression slot & one-line focus>
4. `<NN>-<slug-4>` — <Progression slot & one-line focus>

## Notes & Iterations
- Manifest and member specs created via `series-grill`.
```
