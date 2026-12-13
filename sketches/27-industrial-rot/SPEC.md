# 27 — Industrial Rot

- **Slug**: `27-industrial-rot`
- **Collections**: Harsh Noise
- **Created**: 2026-12-10
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept

A filthy, overdriven wall of jagged sawtooth waveforms and teleporting industrial clipping slabs that feels like a rusted warning sign screaming through a blown amplifier. Horizontal and vertical spiky `path` signals rip across one another at mismatched stepped speeds while hazard-bile yellow, warning orange-red, and dried-blood blocks slam into the intersections. Across 8 relentless seconds, waveform overdrive and slab clutter escalate to a claustrophobic peak, choke violently into a 3-frame razor slit, and snap back into full-frame static.

## Visual Direction

- **Aspect Ratio & Framing**: `1:1` on `[360, 360]` (dense, claustrophobic full-bleed framing where waveform peaks clip aggressively past all four borders).
- **Dimensionality & Line Style**: Flat 2D harsh graphic print—mixed brutal stroke weights (`1.0`px scratch lines against `5.0`–`8.0`px jagged sawtooth strokes) paired with unsmoothed solid and `outlined` rectangular clipping blocks.
- **Background / Ground**: `"#050505"` (industrial soot black).
- **Palette**:
  - `"#050505"` — soot black ground and heavy opaque redaction bars
  - `"#E6FF00"` — sickly hazard bile (primary clipping slabs & blinding slams)
  - `"#FF2400"` — warning orange-red (overdriven horizontal waveforms)
  - `"#7A0019"` — dried blood (dense background vertical interference & deep grime)
  - `"#E8E3D5"` — blown-out Xerox paper (high-contrast razor spikes & strobe cuts)
- **Effects & Texture**: Harsh `:difference` `blended` intersections on select overlapping waveforms and `#E6FF00` slabs while keeping `#050505` redaction bars strictly opaque; crisp hard-edge `outlined` rectangles; `grain: true` at `show` for grimy analog grit.
- **Typography**: None.

## Motion / Object-to-Art Design

- **Focal Point & Hero Moment**: Perpetual collision across the center crosshairs where horizontal and vertical waveforms stab through each other. Peak overdrive hits at `t = 0.70` (`5.60s`), followed by a sudden 3-frame choke collapse at frames `197..199` (`6.57s`) where the entire wall crushes into a dead `#050505` blackout around a jittering 2–4px `#E6FF00` / `#E8E3D5` horizontal slit with sawtooth teeth biting through the slit edges before detonating back out.
- **Loop Duration & Frame Budget**: `8.0s` at `30` fps (`240` frames; `<= 900` frame cap).
- **Loop Seam Strategy**: Driven by `animate(every: 8.0)` mapped to integer frame `f = (t * 240).floor % 240`. All waveform vertex tables and slab positions are pre-generated deterministically via `::Random.new(SEED)` with stepped cycles dividing into `240` (`2`, `3`, `4`, `5`, `6` frames) and a macro overdrive envelope that ramps down from post-choke surge back to frame-0 amplitude across frames `216..239`.
- **Timing & Easing**: Zero easing; strictly stepped, conflicting multi-rate updates:
  - Background `#7A0019` vertical sawtooths snap every `5` frames (`48` states).
  - Midground `#FF2400` and `#E8E3D5` horizontal sawtooths snap every `3` frames (`80` states) in opposing directions.
  - Teleporting `#E6FF00` / `#050505` / `#FF2400` clipping slabs and opaque `#050505` redaction cuts jump to new seeded positions and aspect ratios every `4` frames (`60` states).
  - Foreground `#E8E3D5` diagonal scratch bursts snap every `2` frames (`120` states).
  - Irregular 1–2 frame full-canvas hazard slams (`#E6FF00` or `#FF2400` flood punched through with inverted `#050505` waveform silhouettes) hit at frames `37`, `97..98`, `149`, and `227`, plus the 3-frame choke collapse at `197..199`.

## Interactivity & Audio

- **Interactivity**: None (pure autonomous looping animation).
- **Audio & Sound**: None (silent visual harsh noise).

## Export Targets

- [x] Standalone HTML (`exports/27-industrial-rot/27-industrial-rot.html`)
- [x] Static SVG at rest (`exports/27-industrial-rot/27-industrial-rot.svg`)
- [x] Hero keyframe SVG (`bin/export 27-industrial-rot --at 5.60`)
- [x] Choke keyframe SVG (`bin/export 27-industrial-rot --at 6.57`)
- [ ] Optional MP4 / GIF loop (`bin/render-loop 27-industrial-rot`)

## Build Plan & Verification

### Layer Stack (Back to Front)

1. **Background**: `#050505` ground crossed by 5 overdriven vertical `#7A0019` sawtooth `path` waveforms whose acute peaks blow past `x = ±180`.
2. **Midground**: 7 horizontal sawtooth `path` waveforms in `#FF2400` and `#E8E3D5` with mismatched stroke widths (`1.1`px–`7.8`px) and `:difference` `blended` overlaps; vertex amplitude and spike jaggedness escalate with the 8s macro curve.
3. **Hero Subject (Clipping Slabs & Redaction Bars)**: 7–14 harsh solid and `outlined` `rect` blocks (`#E6FF00`, `#050505`, `#FF2400`, `#E8E3D5`) with `:difference` on select hazard-bile slabs, plus opaque asymmetric `#050505` horizontal redaction cuts teleporting every 4 frames.
4. **Foreground / Choke & Slam Layer**: Razor-thin `1.0`px `#E8E3D5` diagonal scratch `line` bursts snapping every 2 frames, irregular 1–2 frame `#E6FF00` / `#FF2400` full-canvas slams with inverted `#050505` sawtooth cutouts, and the 3-frame horizontal slit choke at frames `197..199`.

### Ruby Structure & Primitives

- **Requires & Helpers**: `# frozen_string_literal: true`, `require_relative "../../lib/studio"`.
- **`asobi` Vocabulary**: `path` (via `Studio::Geometry.world_path`), `rect`, `line`, `colored`, `outlined`, `opacity`, `move`, `rotate`, `blended`, `animate`, `+`. Combine collections via `Studio.compose`.
- **Deterministic Seed**: `SEED = 44019` using `::Random.new(SEED)` for all waveform spike heights, slab coordinates, scratch bursts, and choke/slam state tables.
- **Ending `show` Call**: `show IndustrialRot.build_scene, on: IndustrialRot::BG, paper: [360, 360], grain: true`.

### Verification & QA Checkpoints

- **Lint**: `bin/rubocop sketches/27-industrial-rot/sketch.rb` exits `0`.
- **Hero Keyframe(s)**: `bin/export 27-industrial-rot --at 5.60 --force` (peak overdrive) and `bin/export 27-industrial-rot --at 6.57 --force` (choke slit) run BEFORE primary export.
- **Primary Export**: `bin/export 27-industrial-rot --force` run LAST to refresh `.export-meta.json` and primary exports.
- **Visual QA Checks**:
  - Overdriven waveforms remain sharp and legible against `#050505` without muddy over-blurring.
  - Hazard yellow `#E6FF00` and `#FF2400` clash aggressively without losing contrast on `#E8E3D5` spikes.
  - Choke slit at `6.57s` reads as a sudden violent vacuum and the `8.0s` loop wraps cleanly.

## Notes & Iterations

- v1: Built `sketches/27-industrial-rot/sketch.rb` with multi-rate stepped sawtooth waveforms (`5`-frame vertical `#7A0019`, `3`-frame opposing horizontal `#FF2400`/`#E8E3D5`), `4`-frame teleporting clipping slabs and opaque `#050505` redaction bars, `2`-frame `#E8E3D5` diagonal scratch bursts, inverted-silhouette full-canvas hazard slams (`37`, `97..98`, `149`, `227`), and the 3-frame razor-slit choke collapse (`197..199`).
