---
name: asobi
description: Write creative coding sketches, generative SVG art, and pure-function looping animations in Ruby using the asobi gem (Object to Art. Art to Object.). Use when converting Ruby numbers, strings, arrays, hashes, or custom classes into SVG or standalone looping HTML, or when making pictures react to clicks, keys, a microphone or music and play sound.
---

# asobi (Ruby Creative Coding — Object to Art. Art to Object.)

`asobi` is a zero-dependency Ruby >= 3.2 creative coding library built around one loop:

1. **Object to Art**: Convert any Ruby value (`Numeric`, `String`, `Array`, `Range`, `Hash`, or custom classes defining `def to_art`) into a picture with `to_art`.
2. **Art to Object**: Every picture (`Asobi::Art`) and motion (`Asobi::Motion`) is an immutable Ruby value. Chain methods (`colored`, `move`, `rotate`, `in_fan`, `spin`, `glowing`) or combine with `+`, `on`, `beside`, `above` without mutating a shared canvas.

## Installation & Execution

- Install: `gem install asobi` (no native dependencies; Ruby >= 3.2 stdlib only).
- Pure mode (no core extensions on `Numeric`/`String`/`Array`/`Hash`): `require "asobi/pure"` (`Asobi.art(obj)` instead of `obj.to_art`).
- Local live coding: `asobi sketch.rb` (opens browser live view and reloads on save).
- Headless / Script export:
  - `art.save("out.svg")` exports static SVG (or `motion.save("out.html")` for standalone looping HTML).
  - `art.to_svg` returns SVG markup as a String.
  - Sketches evaluated interactively end with `show art, on: :black, grain: true`.
  - **Studio Surfaces & Effects (opt-in)**: `Studio.sketch(..., canvas_effect: :preset)` / `stage`, `stage.with_material(mat)` / `art.with_material(mat)` (`Studio::Materials`), and `Studio::Textures` keys are documented in `.agents/skills/_shared/surfaces-and-effects.md` (inspect `lib/studio/effects/*.rb` / `lib/studio/materials/*.rb` only for edge-case params).

## Critical Rules & Gotchas

- Coordinates are centered at `[0, 0]`, with positive `y` pointing down (`up:` subtracts `y`).
- All parameters have sensible defaults (`circle` works with zero arguments).
- **Canvas 2D default (`asobi >= 0.4.0`)**: standalone `.html` and live view render Canvas 2D Reels by default (60 fps, much smaller HTML); pass `renderer: :svg` only when SVG frames are required (this studio routes `Studio::Effects` and `Studio::Materials` sketches to `:svg` automatically).
- **Retired in `asobi 0.3.0` (do NOT call)**: `moon`, `drop`, `cloud`, `gray` (helper — the color `:gray` stays), `grow`, `shrink`, and `Numeric#turn` / `turns`. Use `scale(...)`, plain degree angles, `hsl(...)` / `:gray`, or `Studio::Geometry.crescent_moon` / `Studio::Geometry.cloud` instead.
- Motion durations (`spin(every: 6)`, `orbit(40, every: 6)`) must be **non-negative** (`>= 0`). To spin or orbit counter-clockwise, pass `clockwise: false` instead of a negative `every:`.
- Do not call `array.to_art` and then `.in_fan`: `array.to_art` lays items out in a row first; build centered items (`petal(...).repeat(n).in_fan`) or arrange with `.in_ring(r)`.
- `shift_color` and gradients interpolate in **Oklab** (`asobi >= 0.3.0`).
- To fill and outline the same shape on a single node, chain `.colored(fill).stroke(color, width:)` instead of `shape.colored(fill) + shape.outlined(color, width:)` (which doubles SVG elements). Use `outlined` only for stroke-only shapes or when fill and stroke need separate opacity.

## Reactions, Values, Screen Effects & Sound

- A reaction word moves **only the motion word right before it** (`flower.spin.pulse.when_clicked` keeps spinning and pulses on click). Words: `when_clicked`, `while_hovered`, `when_hovered`, `when_pressed("a")`, `on_beat` (or `on_beat(:music)`), `on_osc("/kick")`.
- `by` picks a value from `0` to `1`: `by(:mouse_x)`, `by(:mouse_y)`, `by(:slider, :size)`, `by(:mic[, :low|:mid|:high|:pitch])`, `by(:music[, :low|:mid|:high|:pitch])`, `by(:osc, "/bass", in: 0..127)`. Standalone `by(...)`, `on_beat`, `when_pressed("1", toggle: true)`, and `on_osc(...)` act as reactive values (Canvas renderer only).
- `play "song.mp3"` plays one looped song per sketch (`volume: 0.5`); `send_osc "/addr", val` sends OSC from the live view.
- `sounding(sound)` comes right after `when_clicked`, `while_hovered`, `when_hovered`, `when_pressed`, `on_beat`, or `on_osc`. Sounds: `:pop`, `:kick`, `:snare`, `:hat`, `:clap`, `:bell`, or a note such as `:c4`, `:cs4`, `"Bb3"`.
- Screen effects (Canvas/WebGL): `show art, crt:, chromatic:, glitch:, pixelated:, feedback:` (accepts `true`, `0..1`, or reactive values).
- `show art, controls: false` hides the buttons; in the player, `f` is full screen, `m` mutes, `p` pauses, and `l` shows the live sound/OSC meter.

## Vocabulary (Core Groups — `asobi 0.5.3`)

- **shapes / helpers**: `circle`, `ellipse`, `rect`, `square`, `triangle`, `polygon`, `star`, `line`, `text`, `path`, `arc`, `wave`, `ring`, `heart`, `petal`, `image`, `space`, `nothing`, `hsl`, `noise`, `bpm`, `beats`
- **combine**: `on`, `under`, `+`, `repeat`, `*`, `beside`, `above`, `kaleidoscope`
- **change**: `move`, `rotate`, `scale`, `mirror`, `flip`
- **color**: `colored` (supports `all: true`), `outlined`, `stroke`, `opacity`
- **effect**: `glowing`, `blurred`, `blended`, `shadowed`, `clipped_by`
- **arrange**: `in_row`, `in_column`, `in_grid`, `in_ring`, `in_fan`, `in_spiral`, `scattered`, `change_each`
- **to_art**: `to_art`
- **motion**: `spin`, `pulse`, `sway`, `orbit`, `fade` (supports `from:`), `flash`, `bounce`, `drift`, `shift_color`, `one_by_one`, `trail`, `animate`, `at` (`beats:` / `ease:`)
- **react / sound / osc**: `when_clicked`, `while_hovered`, `when_hovered`, `when_pressed`, `on_beat`, `on_osc`, `by`, `sounding`, `play`, `send_osc`
- **show**: `show` (`renderer: :svg | :canvas`), `save`, `to_svg`, `bounds`

## Documentation Endpoints

- Human Reference: https://asobi.myura.me/reference (Markdown: https://asobi.myura.me/reference.md)
- Full LLM Context: https://asobi.myura.me/llms-full.txt
- Interactive ruby.wasm Playground: https://asobi.myura.me/playground
