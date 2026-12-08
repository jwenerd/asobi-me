# 22 — Orbital Satellite

- **Slug**: `22-orbital-satellite`
- **Category**: `generative`
- **Created**: 2026-12-08
- **Status**: Active

## Concept
A dark, mysterious deep-space opening filled with faintly shimmering stars pans smoothly downward to reveal a playful, cartoony Earth horizon resting in the bottom third of the frame, where a classic emoji-style satellite glides slowly across orbit with a blinking beacon and subtle radio-ping arcs before the camera pans back up into the void for a seamless 12-second loop.

## Visual Direction
- **Palette**: Deep Space & Playful Orbital Cartoon (`Studio::Palettes.bg(:night)` + `Studio::Palettes::OCEAN_GLASS` + warm foil & lush botanical accents)
  - Background: deep night space (`Studio::Palettes.bg(:night)` = `#070812`) with a faint indigo nebula whisper (`#131836`)
  - Starfield: cool ice-white (`#e8f1ff`, `#caf0f8`), pale sky blue (`#90e0ef`), and faint warm gold (`#ffd166`)
  - Cartoony Earth: vibrant ocean blues (`#0077b6`, `#0096c7`, `#00b4d8`, `#023e8a`), rounded lush continents (`#52b788`, `#74c69d`, `#40916c`) with warm sandy accents (`#e9c46a`), puffy clouds (`#ffffff`, `#e2f1f8`), and a glowing cyan atmospheric limb (`#48cae4`, `#90e0ef`)
  - Emoji-style Satellite: brushed metallic silver (`#e2e8f0`, `#94a3b8`, `#ffffff`), warm gold thermal foil band (`#f59e0b`, `#fbbf24`), deep cobalt gridded solar panels (`#1d4ed8`, `#60a5fa`, `#38bdf8`), dark-ink outlines (`#1e293b`), coral-red beacon (`#ff4d6d`), and cyan radio-ping arcs (`#00f5d4`)
- **Background**: `#070812` (`:night`)
- **Canvas / Paper**: `[270, 480]` (`:reel`, 4× = 1080×1920)
- **Texture / Effects**: Crisp vector art (`grain: false`) pairing `glowing` atmospheric/beacon halos and `blurred` nebula depth with bold, clean cartoony silhouettes and subtle specular glints.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `OrbitalSatellite` module inside `sketches/22-orbital-satellite/sketch.rb` built on `lib/studio` (`Studio.sketch(preset: :reel, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`, `Studio::Palettes`).
  - Uses `Studio::Geometry.world_path`, `Studio::Geometry.star_spike`, `Asobi.circle`, `Asobi.ellipse`, `Asobi.rect`, `Asobi.line`, and `.clipped_by(...)` for the curved Earth horizon.
- **Layers / Systems**:
  - **Deep Space & Subtle Nebula**: `#070812` ground with a whisper-soft blurred deep-indigo glow shifting gently with camera pan.
  - **3-Tier Parallax Starfield**: Deterministic stars (`stage.rng(:stars)`) spanning far dust, mid shimmer stars, and 4-point sparkle stars, each using integer-frequency sinusoidal shimmer or `Ease.periodic_pulse` flares and parallaxing upward as the camera pans down.
  - **Cartoony Earth Horizon**: Large curved planet (`R = 390`) clipped cleanly to its disc, rising into the bottom 1/3 (`y = +95..+240`) with a layered glowing atmospheric limb, bright ocean bands, plump rounded continents, and drifting puffy cloud clusters.
  - **Emoji-Style Satellite**: Chunky silver-and-gold body, dual gridded cobalt solar panel wings with a mid-pass specular glint, Earth-facing parabolic dish antenna, rhythmic glowing red beacon, and expanding cyan radio-ping arcs.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at `30` fps):
  - `0.00–0.18`: Quiet deep space with faintly shimmering and sparkling stars.
  - `0.18–0.36`: Smooth `smootherstep` camera pan down revealing the curved cartoony Earth in the bottom third.
  - `0.34–0.80`: Slow orbital pass of the emoji-style satellite left-to-right along a gentle arc above Earth, pulsing its beacon and emitting radio-ping arcs while Earth's clouds drift lazily below.
  - `0.78–0.96`: Smooth `smootherstep` camera pan back up into deep space.
  - `0.96–1.00`: Return to deep-space stillness for an exact seamless loop at `t = 0 / 1`.
- **Interactivity / Audio**: None — pure passive seamless looping sketch.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Deep `:night` backdrop (`#070812`, `grain: false`) + faint parallax nebula whisper
  2. 3-tier parallax shimmering/sparkling starfield (`render_stars`)
  3. Cartoony Earth horizon (`render_earth`) with outer atmospheric glow, clipped ocean/continents/drifting clouds, and inner limb rim highlight
  4. Emoji-style satellite (`render_satellite`) with solar wings, core body, dish antenna, blinking beacon, and expanding radio-ping arcs
- **Architecture & determinism**: `Studio.sketch(preset: :reel, on: Studio::Palettes.bg(:night), grain: false, seed: 2201)` with deterministic `stage.rng(:stars)` and `Studio.compose` / `.sum(Asobi.nothing)`.
- **Frame budget**: `12.0s × 30 fps = 360` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Opening keyframe at `t = 0.0` (dark mysterious starfield, Earth completely off-screen).
  - Hero orbital keyframe at `--at 6.72` (`t = 0.56`, Earth framed cleanly in the bottom 1/3, satellite centered above with glowing beacon and expanding radio-ping arcs).
  - Verify exact seamless loop closure (`t = 0` matches `t = 1`), crisp Earth disc clipping, and clean 9:16 framing.

## Export Targets
- [x] Standalone HTML (`bin/export 22-orbital-satellite`)
- [x] Static SVG keyframe (`bin/export 22-orbital-satellite --at 6.72`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `22-orbital-satellite` (`[270, 480]` 9:16 Reel, 12s seamless loop) with a dark, mysterious shimmering starfield opening, smooth vertical parallax pan revealing a cartoony Earth horizon in the bottom third, a classic emoji-style orbiting satellite with blinking beacon and radio-ping arcs, and a smooth pan back up into space.
