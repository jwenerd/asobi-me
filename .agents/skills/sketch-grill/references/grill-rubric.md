# Sketch Grill Reference Rubric

Use this rubric during `sketch-grill` to pitch concrete options, translate vague descriptions into `asobi` primitives, and catch feasibility limits before writing `SPEC.md`.

## Canvas Presets & Safe Zones

| Format | `Canvas / Paper` | Aspect | Notes |
| :--- | :--- | :--- | :--- |
| Square | `[360, 360]` | `1:1` | Balanced gallery study, centered radial/grid work |
| Classic 4:3 | `[400, 300]` | `4:3` | Generous landscape framing (used by `08-lofi-space-roadway`) |
| Widescreen | `[480, 270]` or `[360, 200]` | `16:9` | Panoramic scenes, horizons, side-by-side compositions |
| Instagram Reel / Story | `[270, 480]` | `9:16` | Scales cleanly 4x to `1080x1920`. Keep hero focal elements out of the **top ~15%** (`y < -168`), **bottom ~22%** (`y > 134`), and **right-edge UI rail** (`x > 85` in lower half). |

## Curated Studio Palettes (`lib/studio/palettes.rb`)

- `Studio::Palettes::MIDNIGHT_NEON` — `#ffd166`, `#ff4d6d`, `#00f5d4`, `#9b5de5`, `#f15bb5`
- `Studio::Palettes::SUMI_GOLD` — `#f4e8c1`, `#e0b354`, `#c85a32`, `#8c3b2b`, `#2b2d42`
- `Studio::Palettes::SOLAR_DRIFT` — `#ffbe0b`, `#fb5607`, `#ff006e`, `#8338ec`, `#3a86ff`
- `Studio::Palettes::OCEAN_GLASS` — `#caf0f8`, `#90e0ef`, `#00b4d8`, `#0077b6`, `#03045e`
- `Studio::Palettes::BOTANICAL` — `#dad7cd`, `#a3b18a`, `#588157`, `#3a5a40`, `#344e41`
- `Studio::Palettes::CYBER_ROSE` — `#ff70a6`, `#ff9770`, `#ffd670`, `#e9ff70`, `#70d6ff`
- `Studio::Palettes.bg(...)`: `:night` (`#070812`), `:ink` (`#11131c`), `:paper` (`#faf6ee`), `:charcoal` (`#181a20`), `:void` (`#000000`)

## Feasibility Quick-Check (`asobi`)

- **Frame budget**: One `Asobi::Reel` holds at most **900 frames** (`<= 30.0s` at 30 fps). Longer multi-scene pieces belong in `Studio::Sequence` (`studio-sequences` skill).
- **Audio limits**: One `play "track.mp3"` per sketch (`<= 20 MB` embedded in standalone `.html`), resolved inside `sketches/<NN>-<slug>/`. Ensure the track exists or note it as a prerequisite before building.
- **No native UI controls or MIDI**: `by(...)` supports `:mouse_x`, `:mouse_y`, `:mic`, and `:music` (`:low`, `:mid`, `:high`, `:pitch`) — no sliders, dropdowns, or MIDI CC inputs.
- **Sound rules**: `sounding(sound)` only attaches immediately after `when_clicked`, `while_hovered`, `when_pressed`, or `on_beat` — never after `by(...)` or plain loops.
- **Static SVG export**: `bin/export` writes `.svg` at rest (`t = 0` or `--at SECONDS`); looping/interactive/audio features live in `.html`.
- **Path centering**: `Asobi.path` centers coordinates at `[0, 0]`; account for explicit placement with `.move(...)` when anchoring multiple paths.
- **Typography & Google Fonts**: `Studio::Typography` (`shape`, `text`, `glyphs`, `sample_points`) converts local `assets/fonts/*.ttf` fonts into vector `Asobi::Path` shapes and per-glyph centroids (`:cute` / `:fredoka` = Fredoka SemiBold is built in). If a concept asks for another Google Font (e.g., `Gaegu`, `Fraunces`, `Space Mono`), record the exact Google Font family and weight (`400..900`) in `SPEC.md` so `sketch-build` downloads its `.ttf` via `bin/fetch-font` during build.

## Translating Vague Adjectives

When the user uses broad aesthetic terms, offer concrete choices like:
- **"Make it pop" / "punchy"** -> Native `glowing` bloom on peak accents, higher foreground/background luminance contrast, or a brief non-linear scale/color flare.
- **"Organic" / "alive"** -> Stratified jittered placement (`::Random.new(SEED)`), `path(..., smooth: true)`, overlapping multi-harmonic sway/pulse periods, and `grain: true`.
- **"Cinematic" / "moody"** -> Deep `:night`/`:void` ground, 3-tier depth parallax (distant static backdrop, midground rhythm, foreground hero), and one signature once-per-loop hero moment.
- **"Tactile" / "editorial"** -> Warm `:paper` (`#faf6ee`) ground, `SUMI_GOLD` or `BOTANICAL` palette, crisp `outlined` / `stroke` geometry, and subtle `grain: true`.
- **Optional physical medium check** -> If a tactile, print, or retro medium genuinely serves the concept, lock the exact `Studio::Effects` preset (`canvas_effect:`) or selective `Studio::Materials` / `Studio::Textures` constructor plus any non-default parameter overrides from `.agents/skills/_shared/surfaces-and-effects.md`; otherwise leave clean vector.
