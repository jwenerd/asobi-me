# Living Botanical Chapters

- **Kind**: Sequence (`Studio::Sequence`)
- **Status**: Needs Technical Unlock
- **Concept**: [Ambient Botanical Landscapes](../concepts/ambient-botanical-landscapes.md)
- **Technical Dependencies**: [MIDI Reactivity — Phase 3 Sequence Cueing](../technical/midi-reactivity.md) for live chord-cued transitions and CC timeline scrubbing (can also be built today as a deterministic looping `Studio::Sequence`!)

## Vision & Scene

A 4-chapter shared-world (or vertically connected) botanical sequence tracing one living sanctuary across four atmospheric states:
1. **Morning Mist** — Hushed slate-sage fog, closed buds, slow breathing silhouettes.
2. **Sunbreak** — Clouds part, volumetric warm shafts pierce the canopy, fronds unfurl.
3. **Golden Wind** — Rhythmic delay-like waves sweep across open blossoms and drifting seeds.
4. **Starlit Dew** — Deep indigo night, bioluminescent spores, mirror stillness returning to mist.

## Motion & Reactivity Ideas

- **Live Performance Mode (with `Studio::Midi` Phase 3)**:
  - **Vamp & Cue**: Each chapter loops seamlessly in place for as long as you improvise on a pad; striking a new root chord (or every *N* bars of MIDI Clock) cues the transition (`:choreography` / `:camera` / custom stateful bridge) into the next chapter.
  - **Velocity-Scaled Bridges**: Soft `pp` chord changes dissolve dreamingly over `3.5s`; stronger accents transition briskly.
  - **Macro CC Scrubbing**: Alternatively, sweeping a designated fader (`CC 1` or `CC 2`) walks continuously across all four chapters from dawn mist to starlit night.

## Visual Notes

- **Palette Direction**: Smooth 6-digit hex `#background` OKLab journey across chapters (misty sage → warm cream/amber → golden dusk → midnight indigo).
- **Format Candidates**: `:widescreen` (`[480, 270]` → `1920×1080`) for projection/ambient video sets, or `:reel` (`[270, 480]` → `1080×1920`).

## v1 Fallback (Optional Today-Ready Scope)

Fully buildable **today** as a standard deterministic `Studio::Sequence` (with `preview.html` + 1080p `.mp4` export for setting ambient music to picture), then enhanced with live MIDI vamp-and-cue playback controls in `preview.html` when `Studio::Midi` Phase 3 ships.
