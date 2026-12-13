# 28 — Retinal Buzz

- **Slug**: `28-retinal-buzz`
- **Collections**: Harsh Noise
- **Created**: 2026-12-11
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept

A relentless, silent harsh-noise wall engineered for maximum retinal discomfort on a 1:1 square canvas *(Photosensitivity warning: contains rapid flashing and high-contrast strobe inversions)*. Two opposing razor-thin moiré hatch grids grind out of phase beneath jagged, overdriven chromatic shards that are physically torn sideways through horizontal signal-shear bands. Zero smooth easing, coprime frame jumps, searing red-on-green-on-cobalt `blended` collisions, and unannounced 1–2 frame strobe inversions escalate in density across an 8-second loop before collapsing cleanly back to the seam.

## Visual Direction

- **Aspect Ratio & Framing**: `1:1` on `[360, 360]` (full-bleed edge-to-edge hostility; geometry intentionally bleeds past `[-180, 180]` on both axes so lateral shear never exposes canvas gaps).
- **Dimensionality & Line Style**: Flat 2D high-contrast vector abrasion combining hair-thin `0.9`–`1.5`px moiré hatching with harsh unstroked angular polygons and jagged `2.0`–`4.5`px signal slashes.
- **Background / Ground**: `"#040404"` (dead black).
- **Palette**:
  - `"#040404"` — dead black ground and negative-space void
  - `"#FF002E"` — arterial red (primary horizontal shear layer & optical clash)
  - `"#00FF2A"` — toxic phosphor green (opposing moiré grid & chromatic burn)
  - `"#1400FF"` — crushed cobalt (offset interference plane & secondary shards)
  - `"#F5F5F5"` — blinding strobe white (1–2 frame polarity flashes & razor tear lines)
- **Effects & Texture**: `blended(:screen)` on overlapping moiré and midground chromatic shards so `#FF002E` / `#00FF2A` / `#1400FF` intersections burn into harsh yellow/cyan/magenta artifacts; `clipped_by` horizontal bands with `blended(:difference)` for violent signal-shear inversions; `grain: true` at `show`.
- **Typography**: None.

## Motion / Object-to-Art Design

- **Focal Point & Hero Moment**: No stable focal point—visual attention is intentionally fractured across the entire frame. The macro peak hits around `t = 0.72` (`5.76s`, frame `172`), where moiré density, shard count, and horizontal band shear reach maximum violence just before a 2-frame `#F5F5F5` / `#FF002E` strobe slam (`173..174`).
- **Loop Duration & Frame Budget**: `8.0s` at `30` fps (`240` frames; well within the `<= 900` frame sketch cap).
- **Loop Seam Strategy**: Driven by `animate(every: 8.0)` indexing exact integer frame `f = (t * 240).floor % 240`. Every stepped cadence (`2`, `3`, `4`, `5` frames) divides cleanly into `240` using deterministic precomputed lookup tables (`::Random.new(19_037)`), while the quantized macro density envelope steps back to frame-0 baseline across frames `204..239` so `f = 0` and `f = 240` match seamlessly.
- **Timing & Easing**: Strictly zero smooth easing—100% quantized stepped jumps on conflicting cadences:
  - Opposing moiré hatch grids step every `2` frames (`15` Hz) and `3` frames (`10` Hz).
  - Chromatic shard clusters re-seed every `4` frames.
  - Horizontal `clipped_by` shear bands snap left/right (`±14` to `±48`px, scaled by macro escalation) every `5` frames.
  - Irregular 1–2 frame full-canvas strobe inversions fire at prime frame indices: `29..30`, `83`, `137..138`, `173..174`, and `211`.

## Interactivity & Audio

- **Interactivity**: None (pure autonomous looping animation).
- **Audio & Sound**: None (silent visual harsh noise).

## Export Targets

- [x] Standalone HTML (`exports/28-retinal-buzz/28-retinal-buzz.html`)
- [x] Static SVG at rest (`exports/28-retinal-buzz/28-retinal-buzz.svg`)
- [x] Hero keyframe SVG (`bin/export 28-retinal-buzz --at 5.76`)
- [x] Strobe keyframe SVG (`bin/export 28-retinal-buzz --at 2.77`)
- [ ] Optional MP4 / GIF loop (`bin/render-loop 28-retinal-buzz`)

## Build Plan & Verification

### Layer Stack (Back to Front)

1. **Background**: Full-canvas `#040404` base with two overlapping dense `line` hatch fields tilted at clashing non-orthogonal angles (`11°` in `#00FF2A` and `79°` in `#FF002E`), stepping in opposite directions with `blended(:screen)` to generate constant moiré buzz.
2. **Midground**: Clashing clusters of acute scalene closed `world_path` shards and jagged `world_path` signal slashes in `#1400FF` and `#FF002E` layered with `blended(:screen)`, expanding in count and scale as the quantized 8s macro density curve climbs.
3. **Hero Subject (Sheared Signal Bands)**: 7–11 uneven horizontal `rect` clip masks (`clipped_by`) slicing an overscanned composite layer of `#00FF2A` / `#FF002E` / `#F5F5F5` jagged spikes and interference bars, displacing each strip laterally by sudden stepped offsets with `blended(:difference)`.
4. **Foreground / Strobe Overlay**: Razor-thin `#F5F5F5` horizontal tear hairlines along band seams plus full-canvas 1–2 frame `#F5F5F5` / `#FF002E` polarity strobe slabs triggered strictly on the irregular prime frame indices.

### Ruby Structure & Primitives

- **Requires & Helpers**: `# frozen_string_literal: true`, `require_relative "../../lib/studio"` using `Studio::Geometry.world_path` and `Studio.compose`.
- **`asobi` Vocabulary**: `line`, `rect`, `path` (via `Studio::Geometry.world_path`), `colored`, `outlined`, `opacity`, `move`, `rotate`, `blended`, `clipped_by`, `animate`.
- **Deterministic Seed**: `SEED = 19_037` using `::Random.new(SEED)` to precompute deterministic state tables.
- **Ending `show` Call**: `show RetinalBuzz.build_scene, on: RetinalBuzz::BG, paper: [360, 360], grain: true`.

### Verification & QA Checkpoints

- **Hero Keyframe(s)**: `bundle exec bin/export 28-retinal-buzz --at 5.76 --force` (peak macro shear, frame `172`) and `bundle exec bin/export 28-retinal-buzz --at 2.77 --force` (strobe frame `83`) run BEFORE primary export.
- **Primary Export**: `bundle exec bin/export 28-retinal-buzz --force` run LAST so `.export-meta.json` and primary `.svg`/`.html` stay current.
- **Visual QA Checks**:
  - Full-bleed `[360, 360]` framing with no accidental border gaps when strips shear laterally.
  - Visible moiré interference and chromatic `blended` artifacts without turning into unreadable solid mush.
  - Peak shear chaos at `--at 5.76`, clean strobe hit at `--at 2.77`, and zero jump at the `8.0s` loop wrap.

## Notes & Iterations

- v1: Built `sketches/28-retinal-buzz/sketch.rb` with deterministic `SEED = 19_037`, opposing `11°`/`79°` stepped moiré hatch grids (`2`/`3` frame cadences), `blended(:screen)` cobalt/red shard clusters (`4` frame cadence), vertically culled `clipped_by` horizontal shear bands with `blended(:difference)` (`5` frame cadence), and prime-frame full-canvas strobe inversions (`29..30`, `83`, `137..138`, `173..174`, `211`). Verified `--at 5.76`, `--at 2.77`, and primary `.svg`/`.html` exports.
