# Ambient Botanical Landscapes

- **Status**: Living Concept
- **Themes / Mood**: Living nature ecosystems, serene atmospheric depth, botanical silhouettes, slow ambient synth pads, rhythmic tape-delay pulses, glassy arpeggios
- **Related Technical Ideas**:
  - [MIDI Reactivity & Musical Signal Engine (`Studio::Midi`)](../technical/midi-reactivity.md)
  - [Shared Primitives & Gems (`perlin_noise`, `Camera25D`, 3D foliage projection)](../technical/shared-primitives-and-gems.md)
- **Project Seeds**:
  - Sketches: [Tidal Night Pond](../sketches/tidal-night-pond.md), [Wind-Swept Terraced Meadow](../sketches/wind-swept-meadow.md), [Breathing Conservatory](../sketches/breathing-conservatory.md)
  - Sequences: [Living Botanical Chapters](../sequences/living-botanical-chapters.md)
- **Existing Studio Kinship**: `12-monstera-breeze`, `15-spring-flower-dance`, `01-solar-greenhouse`, `02-four-seasons-tree`

## Core Aesthetic & Philosophy

A series of living vector landscapes and botanical worlds designed to breathe alongside **slow ambient synth pads, dotted/rhythmic delay echoes, and delicate arpeggiated patterns**.

Most music-reactive visuals feel overly twitchy for ambient music because they map every `Note On` to an instant visual pop. Nature moves with **inertia, wind travel, and lingering light** — matching ambient music's exact **three timescales**:

1. **Geological & Atmospheric Tide (Slow Ambient Pads — 2s to 10s+)**:
   - Sustained chords act as **climate, sunlight, breath, and tide** rather than percussive triggers.
   - Slow attack (`1.5s–3s`) and lingering release (`4s–6s`, plus sustain pedal `CC 64`) let mist part gradually, corollas unfurl, and twilight/golden-hour sky ramps glide through OKLab space without sudden jumps.
2. **Traveling Ripples & Gusts (Delay Effect Pulses — 250ms to 600ms echoes)**:
   - A single chord strike or bass note sends **decaying waves through spatial depth** — foreground reeds bend first, followed by midground wildflowers, then distant hills or pond rings — mirroring an audio tape delay's feedback tail.
3. **Weightless Micro-Life (Arpeggiated Patterns — 8th/16th notes)**:
   - Fast or high-register melodic patterns leave heavy terrain undisturbed and instead awaken **delicate, low-mass details**: glowing fireflies, drifting pollen, raindrops dimpling water, or hanging tendrils nodding across the 12 scale tones (`note % 12`).

---

## Visual & Motion Language

- **Layered Depth Planes**: Clear separation between foreground silhouettes (reeds, arch frames, large fronds), midground subjects (lotus pads, wildflower ridges, canopy branches), and atmospheric background washes (sky gradients, mist bands, moons/sunbeams).
- **Luminous SVG Atmospherics**: Selective use of `glowing`, `blurred` bokeh/haze layers, `blended(:screen)` volumetric shafts, OKLab color ramps (`Studio::Color`), and subtle paper `grain`.
- **Organic Pacing & Rest State**: Even with zero MIDI input, every piece has a peaceful resting breath (`0.1×–0.2×` drift) so static exports (`.svg`) look like composed botanical prints and idle screens feel alive rather than frozen.

---

## Musical-to-Botanical Mapping Palette

| Musical Gesture | Botanical / Landscape Behavior |
| :--- | :--- |
| **Held Pad Density** (1 note → lush 5-note chord) | Parts morning mist, opens flower petals/fronds wider, deepens canopy glow |
| **Chord Warmth & Circle of Fifths** (Minor/5ths ↔ Maj7/Maj9) | Shifts sky/water OKLab gradients between cool slate/indigo/sage and warm amber/rose/gold |
| **Harmonic Tension** (Pure 5ths ↔ close clusters/tritones) | Moves from mirror-calm water & gentle sway to shimmering wind gusts & overlapping light rays |
| **Filter Cutoff / Mod Wheel (`CC 74` / `CC 1`)** | Cloud cover & sunbreak — sharpens silhouettes, lifts brightness, increases breeze speed |
| **Delay Pulse** (MIDI Clock or Visual Delay Line) | Concentric water rings or wind waves rolling front-to-back across 4–6 depth planes |
| **Arpeggio Notes (`note % 12`, high register)** | Scale-mapped blossoms chime, raindrops hit lily pads, fireflies/spores lift (up-arp) or drift down (down-arp) |

---

## Seed Directions

- **[Tidal Night Pond](../sketches/tidal-night-pond.md)** — Mirror water, shoreline reeds, opening lotus blossoms, concentric delay ripples, and raindrop/firefly arps.
- **[Wind-Swept Terraced Meadow](../sketches/wind-swept-meadow.md)** — Receding wildflower ridges where delay echoes roll visible gusts of wind from foreground to distant horizon.
- **[Breathing Conservatory](../sketches/breathing-conservatory.md)** — Architectural glass arches, rotating volumetric sunbeams, breathing tropical foliage, and chiming hanging vines.
- **[Living Botanical Chapters](../sequences/living-botanical-chapters.md)** — Multi-scene `Studio::Sequence` evolving through *Mist → Sunbreak → Golden Wind → Starlit Dew* at the pace of harmonic changes.
