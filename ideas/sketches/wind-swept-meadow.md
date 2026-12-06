# Wind-Swept Terraced Meadow

- **Kind**: Sketch
- **Status**: Needs Technical Unlock
- **Concept**: [Ambient Botanical Landscapes](../concepts/ambient-botanical-landscapes.md)
- **Technical Dependencies**: [MIDI Reactivity (`Studio::Midi`)](../technical/midi-reactivity.md) — uses `:delay_tap` rolling wind waves across depth ridges, `:chord_warmth` sky ramps, `:voicing_spread`, and 12 pitch-class wildflower triggers (also watches `Studio::Camera25D` in [Shared Primitives & Gems](../technical/shared-primitives-and-gems.md))

## Vision & Scene

Five to seven overlapping terraced hills and wildflower/grass bands receding into warm atmospheric haze beneath a wide open sky — blending the depth layering of `08-lofi-space-roadway` with the botanical delicacy of `15-spring-flower-dance`.

## Motion & Reactivity Ideas

- **Slow Ambient Pads**:
  - Controls time-of-day sky gradients (misty sage dawn → sunlit meadow → amber dusk) and how wide the foreground blossoms open.
  - **Voicing Spread** (distance between bass root and high chord extensions) expands the atmospheric haze/light separation between foreground and distant ridges.
- **Delay Pulse ("Visible Wind")**:
  - Each chord strike sends a visible gust of wind rolling front-to-back across the 5–7 hill bands at your delay rhythm (`tap 0` bends foreground grass → `tap 1` bends early midground → ... → `tap 4` shimmers the far horizon).
- **Arpeggiated Patterns**:
  - 12 clusters of foreground wildflowers correspond to the 12 scale pitch classes (`C..B`), nodding in sequence as arpeggios dance and releasing floating dandelion/pollen seeds on accented notes.
- **CC Controls**:
  - `CC 1` / `CC 74` acts as a wind & sun intensity macro (base sway angle + loop speed + sunlit rim glow).

## Visual Notes

- **Palette Direction**: `BOTANICAL` + `SOLAR_DRIFT` OKLab sky/ridge depth fog ramps (`Studio::Color.lerp` toward horizon haze).
- **Format Candidates**: `:widescreen` (`[480, 270]`) or `:reel` (`[270, 480]`) with stacked vertical valley terraces.

## v1 Fallback (Optional Today-Ready Scope)

Can be built today as a deterministic phase-staggered wind wave loop (or `:mic` / `:music` audio-reactive meadow using `by(:mic, :low/:mid/:high)` across the hills), upgrading to discrete MIDI chord harmony and multi-tap delay gusts in `v2`.
