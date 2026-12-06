# MIDI Reactivity & Musical Signal Engine (`Studio::Midi`)

- **Status**: Proposed
- **Scope**: Studio Plugin (`lib/studio/midi.rb` + Web MIDI player extension)
- **Unlocks**:
  - Concept: [Ambient Botanical Landscapes](../concepts/ambient-botanical-landscapes.md)
  - Sketches: [Tidal Night Pond](../sketches/tidal-night-pond.md), [Wind-Swept Terraced Meadow](../sketches/wind-swept-meadow.md), [Breathing Conservatory](../sketches/breathing-conservatory.md)
  - Sequences: [Living Botanical Chapters](../sequences/living-botanical-chapters.md)

## Goal & Motivation

Enable `asobi` sketches (and optionally `Studio::Sequence` timeline players) to react smoothly at 60 fps to **MIDI notes, chords, control change (CC) signals, and tempo pulses** from USB/Bluetooth MIDI controllers or virtual DAW buses (macOS IAC Driver from Ableton, Logic, Strudel, TidalCycles, or Sonic Pi) — **without forking the `asobi` gem** and while keeping standalone `.html` exports working on GitHub Pages.

Beyond raw "button-press" triggers, the plugin should interpret incoming MIDI as **organic musical signals** (slow pad envelopes, chord harmony/tension, decaying visual delay echoes, register/scale-tone folding, and time-warped playback speed) suited to ambient and botanical visuals.

---

## Why `asobi` Fits MIDI Cleanly

1. **Pre-rendered Reactive Parts (`reel["parts"]`)**:
   - Event triggers (`turn: "click" | "key" | "beat"`) store 1 loop of SVG frames at 30 fps.
   - Continuous inputs (`turn: "value"`) store `61` pre-rendered frames spanning `0.0..1.0` (configurable up to `128` for 1:1 7-bit MIDI `0..127` precision).
2. **Linear Nesting (`Asobi::Parts`, `MAX_DEPTH = 32`)**:
   - Because reactive parts emit `<!--asobi:p1-->` markers inside SVG `<g>` wrappers, chaining outer CC transforms/colors/glows around inner note parts composes **additively** (`61 + 61 + 30` frames) rather than multiplying frame counts.
3. **Clean Extension Seams in `asobi 0.2.1`**:
   - `Asobi::Drawing.turn(reaction)` passes its returned Hash straight into `reel["parts"][id]`.
   - `Asobi::Reel.player_js` is the single JS runtime string embedded by both `Asobi::Live.page` (`bin/live`) and `Asobi::Reel.html` (`bin/export` + `_site/` gallery). Appending a self-contained Web MIDI enhancer to `Reel.player_js` makes MIDI sketches portable everywhere.
   - `Asobi::Sounds.of(:c4)` already compiles note names to MIDI note numbers (`0..127`) for optional Web Audio synthesis.

---

## Proposed Ruby DSL (`lib/studio/midi.rb`)

Mixed into `Asobi::Motion` and `Asobi::Art` when a sketch loads `require_relative "../../lib/studio/midi"`:

```ruby
require_relative "../../lib/studio"
require_relative "../../lib/studio/midi"

# 1. Note Triggers, Sustain Gates & Clock Pulses
ripple = ring(radius: 40, thickness: 2).colored(:cyan)
  .grow(to: 2.5).fade(to: 0.0)
  .when_note(:c4, channel: 1)              # One-shot on Note On (supports .sounding(...))

blossom = petal(length: 34, width: 12).repeat(6).in_fan.colored(:gold)
  .pulse(to: 1.35, every: 2.0)
  .while_note(:e4, attack: 1.5, release: 4.0) # Smooth gate while held (+ CC 64 sustain pedal)

shimmer = circle(8).colored(:white)
  .fade(to: 0.2, every: 0.5)
  .on_midi_clock(division: :dotted_eighth) # Tight 24-PPQN MIDI Clock divider

# 2. Raw Continuous 0..1 Signals (CC, Velocity, Pitch Bend, Aftertouch)
canopy = frond
  .sway(by: 18).by_cc(1, lag: 0.4)         # Mod wheel (CC 1) with organic smoothing
  .shift_color(from: "#1e3a2f", to: "#eab308").by_cc(74) # Filter cutoff (CC 74)
  .scale(1.4).by_velocity
  .rotate(20).by_pitch_bend                # Centered at 0.5 when untouched

# 3. Derived Musical & Botanical Signals
sky = rect(width: 480, height: 270)
  .shift_color(from: "#0f172a", to: "#f59e0b")
  .by_midi(:chord_warmth, attack: 2.0, release: 5.0)

mist = cloud_layer.fade(to: 0.0)
  .by_midi(:chord_density, attack: 2.5, release: 6.0)

ridge_2 = grass_row.sway(by: 14)
  .by_midi(:delay_tap, tap: 2, time_ms: 375, feedback: 0.68)
```

---

## Smart Musical & Botanical Signal Layer (Browser JS)

Instead of snapping between raw `0` and `127` MIDI bytes, the browser Web MIDI engine computes smoothed `0.0..1.0` signals every animation frame:

### 1. Envelopes & Sustain (`attack`, `release`, `CC 64`)
- Configurable exponential rise (`attack`, e.g. `1.5s–3.0s` for ambient pads) and decay (`release`, e.g. `4.0s–6.0s`) on any note, pitch-class, or harmony channel.
- Respects **Sustain Pedal (`CC 64 >= 64`)** so lifted fingers keep held-note states alive until the pedal releases.

### 2. Chord & Harmony Signals
- **`:chord_density`**: Smoothed active note count (`0` notes → `0.0`, `1` note → `0.2`, `4+` notes → `1.0`).
- **`:harmonic_tension`**: Interval consonance/dissonance score across held notes (`0.0` for octaves/open 5ths → `0.4` for 3rds/6ths/maj7 → `1.0` for minor 2nds/tritones/clusters).
- **`:chord_warmth`**: Major vs. minor interval balance (`0.0` cool/minor, `0.5` neutral/open 5th/sus, `1.0` bright/major).
- **`:tonal_angle`**: Center-of-gravity around the Circle of Fifths (`C → G → D → ...` mapped across `0.0..1.0`) for cohesive palette/orientation shifts.
- **`:voicing_spread`**: Semitone span between lowest held bass note and highest treble note (`0.0..1.0`).

### 3. Scale, Register & Arpeggio Signals
- **12 Pitch-Class Envelopes (`:pitch_c` .. `:pitch_b`)**: Folds all octaves (`note % 12`) so 12 visual anchors represent the entire chromatic/modal scale cleanly.
- **Register Split (`:bass`, `:mid`, `:high`)**: Separates ground/horizon (`< C3`), core flora (`C3–C5`), and weightless canopy sparks/fireflies (`> C5`).
- **`:note_rate` & `:melodic_direction`**: Rolling note arrival speed (distinguishing slow pads from active arpeggios on the same channel) and upward (`> 0.5`) vs. downward (`< 0.5`) melodic contour.
- **Optional Scale Outside Trigger (`on_scale_outside`)**: Fires an accent event when a chromatic/borrowed note outside a configured root+mode lands.

### 4. Visual Tape Delay Line (`:delay_tap`)
- Audio delay pedals/plugins sit *after* MIDI output, meaning raw MIDI only fires `Note On` once.
- A built-in multi-tap visual delay buffer (`tap: 0..5`, synced to MIDI Clock BPM or `time_ms` + `feedback`) echoes note/chord impulses with decaying amplitude across depth layers (pond ripples, wind gusts across hills, glass-pane shimmers).

### 5. Time-Warp Clock & Sequence Cueing
- **Phase Accumulator (`phase += dt * speed`)**: Allows MIDI signals (e.g. `:note_rate`, `:chord_density`, or a CC fader) to smoothly accelerate, coast down with inertia, or suspend ("bullet-time" on chord hold) the main Reel clock without frame jumps.
- **`Studio::Sequence` Integration (Phase 3)**: Allow `preview.html` / `player.html` to vamp on the current scene loop until cued by a chord change, bass root note, or N MIDI Clock bars — or scrub across the multi-scene timeline via a macro CC fader.

---

## Fallback UX & Dev Testing (No Gear Required)

- **Computer Keyboard Piano Fallback**: When no Web MIDI device is active (or on GitHub Pages gallery visits), keys `A W S E D F T G Y H U J K` play `C4..C5` (with `Z`/`X` octave shift and `Space` sustain toggle).
- **Ambient Test Generator Pill (Dev / Optional HUD)**: One-click presets in live preview (*"Hold Maj9 Pad"*, *"Dotted-8th Delay Pulse"*, *"Glass Up-Arp"*, plus virtual CC faders) so SVG artwork can be tuned without opening a DAW.
- **Browser Compatibility Note**: Native Web MIDI works in Chrome, Edge, Arc, Brave, and Firefox (`localhost` + `https://`). Safari lacks native Web MIDI; an optional local SSE MIDI relay in `bin/playground` can bridge CoreMIDI to Safari if ever needed.

---

## Guardrails & Phased Rollout

- Sketches using `Studio::Midi` must still end with `show ...` or `Studio.sketch { ... }` and pass `bin/rubocop`, `bin/export`, and `bin/build-site`.
- Zero native-extension gems in `Gemfile` (keep Linux GitHub Actions CI green).
- **Suggested Phases**:
  1. **Phase 1 (Core Plugin + Envelopes)**: `lib/studio/midi.rb` + Web MIDI JS enhancer supporting `when_note`, `while_note` (with `attack`/`release` + `CC 64`), `by_cc`, `by_velocity`, `by_pitch_bend`, keyboard fallback, and ambient test presets.
  2. **Phase 2 (Harmony, Visual Delay & Time-Warp)**: `:chord_density`, `:harmonic_tension`, `:chord_warmth`, `:tonal_angle`, 12 pitch-class envelopes, `:delay_tap` echoes, and main Reel speed modulation.
  3. **Phase 3 (`Studio::Sequence` Cueing + Playground MIDI Learn)**: Chord/bar-cued scene transitions in sequence players and knob-to-`Studio.params` binding in [Parameter Playground](./parameter-playground.md).
