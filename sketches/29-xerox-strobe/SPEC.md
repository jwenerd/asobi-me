# 29 — Xerox Strobe

- **Slug**: `29-xerox-strobe`
- **Collections**: Harsh Noise
- **Created**: 2026-12-11
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept

A raw, photocopied black-metal noise assault built from frantic barbed-wire `line` scribbles, inward-stabbing scalene shard bursts, and harsh negative-film inversions. High-contrast dead black and blinding Xerox white dominate the frame while misregistered crimson and electric-violet duplicate shards bleed along the violent edges like damaged risograph/CRT registration. Across 8 seconds, the perimeter shards close inward to suffocate a hostile central barbed-wire knot before a 2-frame photocopy inversion shatters the wall back to frame zero.

## Visual Direction

- **Aspect Ratio & Framing**: `1:1` on `[360, 360]` (claustrophobic border-to-center aggression where jagged wedges pierce inward from all four edges).
- **Dimensionality & Line Style**: Flat 2D raw photocopy aesthetic—dense, jagged `0.7`–`2.2`px barbed-wire `line` clusters combined with razor-sharp, unstroked scalene `triangle` and `polygon` splinters.
- **Background / Ground**: `"#000000"` (dead toner black, flipping to `"#F2F2F2"` on negative-inversion strobe frames).
- **Palette**:
  - `"#000000"` — dead toner black (primary void & inverted shard fills)
  - `"#F2F2F2"` — blinding photocopy white (dominant scribble static & shard splinters)
  - `"#D90429"` — raw crimson (misregistered chromatic bleed & laceration slashes)
  - `"#5900FF"` — harsh electric violet (opposing chromatic edge-bleed & violent bruise accents)
- **Effects & Texture**: Deliberate misregistration offsets (`±3` to `±9`px) duplicating key shard layers in `#D90429` and `#5900FF` under `#F2F2F2` with `blended` edges (`:screen` on dark ground, `:multiply` on inverted white ground); `grain: true` at `show` for gritty Xerox toner texture.
- **Typography**: None.

## Motion / Object-to-Art Design

- **Focal Point & Hero Moment**: Claustrophobic inward pressure—razor shards lunge from all four edges toward a hostile, jittering knot of barbed-wire scribbles at `[0, 0]`. Macro density peaks at `t = 0.78` (`6.24s`), when inward shards nearly choke out the center, followed by a violent 2-frame negative inversion shatter at frames `223..224` (`7.43s`).
- **Loop Duration & Frame Budget**: `8.0s` at `30` fps (`240` frames; `<= 900` frame cap).
- **Loop Seam Strategy**: Driven by `animate(every: 8.0)` indexing integer frame `f = (t * 240).floor % 240`. All scribble networks, shard geometries, bleed offsets, and laceration slashes are pre-seeded with `::Random.new(SEED)` on step divisors of `240` (`2`, `3`, `4`, `6` frames), and post-shatter frames `225..239` step back to frame-0 perimeter reach for a clean loop wrap. Frame `0` opens with an active perimeter shard + barbed-wire boil so the static SVG preview hits immediately.
- **Timing & Easing**: Zero smooth easing—pure jagged tremor and sudden teleportation:
  - Background barbed-wire static and central knot re-seed every `2` frames (`15` Hz raw photocopy boil).
  - Perimeter scalene shard bursts snap rotation/reach in jarring `19°`–`37°` angular jumps every `4` frames.
  - Misregistered `#D90429` / `#5900FF` bleed copies jitter on an independent `3`-frame cadence so registration constantly slips and tears.
  - Full-diagonal laceration slashes strike across the canvas every `6` frames.
  - Full-canvas photocopy negative inversions (`#000000` ↔ `#F2F2F2`, swapping ground and foreground polarity) hit for 1–2 frames at prime indices: `23`, `67..68`, `113`, `163..164`, and `223..224`.

## Interactivity & Audio

- **Interactivity**: None (pure autonomous looping animation).
- **Audio & Sound**: None (silent visual harsh noise).

## Export Targets

- [x] Standalone HTML (`exports/29-xerox-strobe/29-xerox-strobe.html`)
- [x] Static SVG at rest (`exports/29-xerox-strobe/29-xerox-strobe.svg`)
- [x] Hero keyframe SVG (`bin/export 29-xerox-strobe --at 6.24`)
- [x] Shatter keyframe SVG (`bin/export 29-xerox-strobe --at 7.44`)
- [ ] Optional MP4 / GIF loop (`bin/render-loop 29-xerox-strobe`)

## Build Plan & Verification

### Layer Stack (Back to Front)

1. **Background**: Full-canvas ground (`#000000`, flipping to `#F2F2F2` on negative strobe frames) overlaid with a dense, chaotic web of 45–90 short jagged `line` scratches, acute barbed-wire `path` segments, and a tightening central barbed-wire knot.
2. **Midground (Misregistered Bleed Plane)**: Offset duplicate passes of the primary shard geometry in `#D90429` and `#5900FF` shifted by abrupt 3-frame jitter vectors and composited with `blended`.
3. **Hero Subject (Inward Shard Assault)**: 16–32 razor-sharp scalene `triangle` and irregular `polygon` wedges anchored along all four borders, lunging deeper toward `[0, 0]` as the 8s macro escalation tightens, rendered in `#F2F2F2` (or `#000000` during negative inversions), plus fractured center splinters on shatter frames `223..224`.
4. **Foreground / Laceration Layer**: Sudden full-diagonal `#F2F2F2` and `#D90429` slash `line` cuts that slice across the entire square on 6-frame intervals, culminating in the `223..224` negative-flash shatter.

### Ruby Structure & Primitives

- **Requires & Helpers**: `# frozen_string_literal: true`, `require_relative "../../lib/studio"`.
- **`asobi` Vocabulary**: `rect`, `path`, `colored`, `outlined`, `opacity`, `move`, `blended`, `animate`, `+`, `Studio.compose`, `Studio::Geometry.world_path`.
- **Deterministic Seed**: `SEED = 88_103` using `::Random.new(SEED)` for all scribble endpoints, shard vertices, bleed offsets, and laceration slash tables.
- **Ending `show` Call**: `show XeroxStrobe.build_scene, on: XeroxStrobe::BLACK, paper: [360, 360], grain: true`.

### Verification & QA Checkpoints

- **Hero Keyframe(s)**: `bin/export 29-xerox-strobe --at 6.24 --force` (peak inward choke, frame `187`) and `bin/export 29-xerox-strobe --at 7.44 --force` (negative inversion shatter, frame `223`) run BEFORE primary export.
- **Primary Export**: `bin/export 29-xerox-strobe --force` run LAST so `.export-meta.json` and primary `.svg`/`.html` stay fresh.
- **Visual QA Checks**:
  - High-contrast photocopy sharpness (`#000000` vs `#F2F2F2`) stays razor-crisp with `#D90429` / `#5900FF` acting as abrasive edge-bleed rather than overpowering the monochrome violence.
  - Negative inversion frames cleanly swap ground and foreground polarity without leaving orphaned white/black rectangles.
  - Macro inward tightening peaks at `6.24s` and wraps cleanly at `8.0s`.

## Notes & Iterations

- v1: Initial build of `29-xerox-strobe` with 2/3/4/6-frame stepped noise/bleed/shard/slash cadences, prime-frame negative photocopy inversions, central barbed-wire knot, and 2-frame shatter at frames `223..224`.
