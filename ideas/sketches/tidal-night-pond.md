# Tidal Night Pond

- **Kind**: Sketch
- **Status**: Needs Technical Unlock
- **Concept**: [Ambient Botanical Landscapes](../concepts/ambient-botanical-landscapes.md)
- **Technical Dependencies**: [MIDI Reactivity (`Studio::Midi`)](../technical/midi-reactivity.md) — uses smooth pad envelopes (`while_note` / `:chord_density` / `:chord_warmth`), multi-tap `:delay_tap` water ripples, and 12 pitch-class arpeggio triggers

## Vision & Scene

A serene twilight-to-midnight pond framed by dark foreground shoreline reeds, floating lily pads and lotus blossoms resting on mirror-like water, distant misty mountain silhouettes, and a soft moon reflection.

## Motion & Reactivity Ideas

- **Slow Ambient Pads**:
  - Holding a chord raises a soft bioluminescent glow beneath the water surface and slowly unfurls the central lotus petals (`2s` inhale, `5s` exhale).
  - Chord harmony (`:chord_warmth` / Circle of Fifths) shifts the sky and water reflection between deep midnight teal, indigo, violet, and warm moonlight gold.
- **Delay Pulse**:
  - Striking a chord or low bass note sends 4–5 decaying concentric `ellipse` ripples across the water at delay tempo, gently bobbing each lily pad as the wave passes underneath.
- **Arpeggiated Patterns**:
  - Upper-register notes (`note % 12`) land like luminous dewdrops onto 12 floating lily pads/blossoms; ascending arpeggio runs lift tiny glowing fireflies upward into the reeds.
- **CC Controls**:
  - `CC 1` / `CC 74` controls mist density (`blurred` veil) and shoreline reed breeze speed.

## Visual Notes

- **Palette Direction**: `OCEAN_GLASS` + `SUMI_GOLD` accents over `:night` / deep slate water (`blended(:screen)` for bioluminescence and moon shimmer, subtle `grain: true`).
- **Format Candidates**: `:widescreen` (`[480, 270]`) for expansive horizon reflection, or `:square` (`[360, 360]`) centered on the lotus cluster.

## v1 Fallback (Optional Today-Ready Scope)

Can be built today without MIDI as either:
1. An audio-reactive sketch (`by(:mic, :low / :mid / :high)` + `on_beat`) driven by routing synth/DAW audio into the browser, or
2. A self-contained 12–16s meditative loop with mouse-driven mist/bloom (`by(:mouse_x)`, `by(:mouse_y)`) and clickable lily pad ripples (`when_clicked`), then upgraded to `Studio::Midi` in `v2`.
