# Studio Ideas & Concept Hub

Living workspace for broad **creative concepts**, candidate **sketch & sequence seeds**, and **technical/architecture proposals** that unlock new creative directions in `asobi-me`.

- Use the **`studio-ideas`** skill to brainstorm new concepts, spin out sketch/sequence seeds, or propose technical capabilities.
- Use **`sketch-grill`** or **`sequence-grill`** to graduate a seed from `ideas/sketches/` or `ideas/sequences/` into a build-ready `SPEC.md`.
- Use **`idea-cleanup`** once a technical proposal is implemented (or a project seed ships) to archive finished docs, promote lasting rules to `PROJECT_SPEC.md` / `AGENTS.md`, and unblock waiting seeds.

---

## Creative Concepts (`concepts/`)

Enduring aesthetic worlds and interactive philosophies that can spawn multiple sketches and sequences over time:

| Concept | Themes & Focus | Active Seeds |
| :--- | :--- | :--- |
| [Ambient Botanical Landscapes](./concepts/ambient-botanical-landscapes.md) | 3-timescale nature (slow ambient pads = climate/light, delay pulses = depth waves, arpeggios = scale-tone micro-life) | 3 sketches · 1 sequence |
| [Molten Print Dunes](./concepts/molten-print-dunes.md) | Psychedelic 60s/70s blacklight voxel column oceans with elevation contour bands and risograph screenprint finish | 3 built sketches (`117`–`119`) |
| [Sonoran 24 Hours](./concepts/sonoran-twenty-four-hours.md) | Borderless full-bleed risograph (`boil: 6`), rotating 3D `Studio::Voxel` saguaro & mountain dioramas across a full desert day | 4 built sketches (`124`–`127`) |
| [Granville, OH — 24 Hours on Broadway](./concepts/granville-twenty-four-hours.md) | Borderless full-bleed risograph (`boil: 6`), locked 3D `Studio::Voxel` street scenes of historic Granville, Ohio across 24 hours | 4 built sketches (`128`–`131`) |
| [Denver, CO — 24 Hours in the Mile High City](./concepts/denver-twenty-four-hours.md) | Borderless full-bleed risograph (`boil: 6`), locked 3D `Studio::Voxel` Denver landmarks incl. Red Rocks, Union Station, Cash Register skyline & Blucifer at DIA | 4 built sketches (`132`–`135`) |
| [Alpine Lift Press](./concepts/alpine-lift-press.md) | Borderless full-bleed risograph (`boil: 6`), 3D `Studio::Voxel` ski mountain vignettes (gondola peak, powder glade, A-frame lodge & night snowcat) | 4 built sketches (`136`–`139`) |

---

## Sketch Seeds (`sketches/`)

Individual standalone sketch ideas ready to flesh out into `sketches/<NN>-<slug>/SPEC.md`:

| Seed | Concept | Status | Technical Dependencies |
| :--- | :--- | :--- | :--- |
| [Tidal Night Pond](./sketches/tidal-night-pond.md) | [Ambient Botanical Landscapes](./concepts/ambient-botanical-landscapes.md) | Needs Technical Unlock *(has v1 fallback)* | [MIDI Reactivity](./technical/midi-reactivity.md) |
| [Wind-Swept Terraced Meadow](./sketches/wind-swept-meadow.md) | [Ambient Botanical Landscapes](./concepts/ambient-botanical-landscapes.md) | Needs Technical Unlock *(has v1 fallback)* | [MIDI Reactivity](./technical/midi-reactivity.md), watches `Camera25D` |
| [Breathing Conservatory](./sketches/breathing-conservatory.md) | [Ambient Botanical Landscapes](./concepts/ambient-botanical-landscapes.md) | Needs Technical Unlock *(has v1 fallback)* | [MIDI Reactivity](./technical/midi-reactivity.md), watches 3D foliage |
| [Man & Goat Wine Struggle](./sketches/man-and-goat-wine-struggle.md) | Standalone | Needs Technical Unlock *(has v1 fallback)* | [SVG Asset Loader (`Studio::Svg`)](./technical/svg-asset-loader.md) |

---

## Sequence Seeds (`sequences/`)

Multi-scene storyboarded `Studio::Sequence` ideas ready to flesh out into `sequences/<NN>-<slug>/SPEC.md`:

| Seed | Concept | Status | Technical Dependencies |
| :--- | :--- | :--- | :--- |
| [Living Botanical Chapters](./sequences/living-botanical-chapters.md) | [Ambient Botanical Landscapes](./concepts/ambient-botanical-landscapes.md) | Needs Technical Unlock *(v1 deterministic sequence ready today)* | [MIDI Reactivity (Phase 3)](./technical/midi-reactivity.md) |

---

## Technical Proposals (`technical/`)

Engineering features, plugins, studio tooling, and hygiene items that unlock creative workflows:

| Proposal | Scope | Status | Unlocks / Purpose |
| :--- | :--- | :--- | :--- |
| [MIDI Reactivity & Musical Signal Engine (`Studio::Midi`)](./technical/midi-reactivity.md) | Studio Plugin | Proposed | Smooth pad envelopes, chord/tension signals, visual tape delay, time-warp speed, sequence cueing (unlocks 4 botanical seeds) |
| [Interactive Parameter Playground (`Studio.params`)](./technical/parameter-playground.md) | CLI & Studio DSL | Proposed | Live browser sliders/color pickers, 2-phase preview/steps, presets, and MIDI Learn |
| [Audio Input Picker, Live Meters & Silent Testing Panel](./technical/audio-testing-panel.md) | Tooling | Proposed | Audio device selector, FFT bars, drag-and-drop track test, silent signal faders |
| [Sequence Cache Inputs & Deterministic Load Order](./technical/sequence-cache-and-load-hygiene.md) | Hygiene | Proposed | Sort `Dir.glob` in `Sequence.load`; hash `preview.html.erb` & `chrome_rasterizer.mjs` |
| [Cloud Agent Worker & Webhook Hygiene](./technical/cloud-agent-worker-hygiene.md) | Cloud Infra | Completed | Steps A, B (`infra/shared/` dedup) & C + Biome/tsc JS hygiene shipped (ready for `idea-cleanup` archive) |
| [Fast MP4 Rasterization (`resvg` & Static Grain Overlay)](./technical/fast-mp4-rasterization.md) | Rendering & Cloud Infra | Proposed | Replace Headless Chrome frame loop with multi-core `resvg` raw RGBA pipe + 1-time `ffmpeg` static grain overlay (~10×–30× speedup) |
| [Shared `lib/studio/` Primitives & Approved Gems](./technical/shared-primitives-and-gems.md) | Core Library | Proposed (Living) | Triggers for `geom2d`, `perlin_noise`, `vector2d` + Rule-of-Two watch list (`Camera25D`, `toroidal_wrap`, 3D projection) |
| [Canvas Effects Ideas Backlog (`Studio::Effects`)](./technical/canvas-effects-backlog.md) | Core Library | Proposed (Living) | 25 surface/optical/print/signal effects for `Studio::Effects` (`Lenticular` shipped; Optical, Printmaking, Tactile, Lo-Fi Signal) |
| [SVG Asset Loader & Cutout Rigging (`Studio::Svg`)](./technical/svg-asset-loader.md) | Core Library | Proposed | Import external SVG `<path>` artwork into `Asobi::Path` with auto-crop & cutout rigging (unlocks Man & Goat Wine Struggle) |

---

## Archive (`archive/`)

Completed technical proposals and graduated sketch/sequence seeds move into `ideas/archive/{technical,sketches,sequences}/` via `idea-cleanup` (or automatically upon grilling a full-scope seed into `SPEC.md`), preserving design history while keeping active folders focused.
