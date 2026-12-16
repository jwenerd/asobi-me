# Build-Ready Sketch `SPEC.md` Template

`Studio::SiteBuilder.parse_spec` (`lib/studio/site_builder.rb`) parses these exact markers to build GitHub Pages gallery cards:
- Title: first `# ...` heading (`^#\s+(.+)$`)
- Collections (optional): `- **Collections**: <Comma, Separated, Names>` (omit for untagged `Other` pieces)
- Created: `- **Created**: YYYY-MM-DD`
- Status: `- **Status**: Spec Ready` (updated to `Active` by `sketch-build` after QA)
- Canvas: `- **Canvas / Paper**: \`[W, H]\`` (must include `[W, H]`)
- Concept summary: the first paragraph immediately under `## Concept` (keep it crisp and spoiler-clear for the gallery card)

```markdown
# <NN> — <Title>

- **Slug**: `<NN>-<slug>`
- **Collections**: <Comma, Separated, Names> <!-- optional: omit for untagged Other pieces -->
- **Created**: <YYYY-MM-DD>
- **Status**: Spec Ready

## Concept
<One crisp paragraph describing the visual idea, focal story, and mood — this paragraph populates the gallery card.>

## Visual Direction
- **Palette**: <e.g., `Studio::Palettes::MIDNIGHT_NEON` or exact role-mapped `#hex` colors>
- **Background**: <e.g., `Studio::Palettes.bg(:night)` (`#070812`) or custom `#hex`>
- **Canvas / Paper**: `[W, H]` (<aspect ratio & framing/safe-zone notes>)
- **Texture / Effects**: <e.g., `none (clean vector)`, `glowing`/`blurred`/`blended`/`shadowed`/`grain: true`, optional `canvas_effect:` (`Studio::Effects` preset or parameterized call), or selective `Studio::Materials` / `Studio::Textures` fills>

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: <exact `asobi` shapes/combinators or custom `def to_art` classes>
- **Layers / Systems**: <foreground, midground, background elements and relationships>
- **Motion / Loop duration**: <static OR e.g. `8.0s` seamless loop (`240` frames at 30 fps) + hero moment timing>
- **Interactivity / Audio**: <none OR `when_clicked`, `while_hovered`, `when_pressed`, `by(:mouse_x)`, `on_beat`, `play "track.mp3"`, `sounding(...)`>

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. <Background / field layer>
  2. <Midground structure / system layer>
  3. <Foreground / hero moment layer>
- **Architecture & determinism**: <`::Random.new(SEED)`, explicit `seed:` on `.scattered`, `.reduce(:+)` / `.sum(Asobi.nothing)` rules, whether `lib/studio` palettes are required>
- **Frame budget**: <`duration * 30 <= 900` frames check, or static single frame>
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export <NN>-<slug> --at <hero_seconds> --force` (plus `--at 0` if different)
  - Framing & safe zones: <margins, focal balance, Reel safe-zone bounds if 9:16>
  - Contrast & effects: <legibility against background, glow/grain balance, no unintended clipping>
  - Loop seam: <verify periodic phase wraps cleanly between end of loop and `t = 0`>

## Export Targets
- [ ] Standalone HTML (`bin/export <NN>-<slug>`)
- [ ] Static SVG keyframe (`bin/export <NN>-<slug> --at <hero_seconds>`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill`.
```
