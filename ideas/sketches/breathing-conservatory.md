# Breathing Conservatory

- **Kind**: Sketch
- **Status**: Needs Technical Unlock
- **Concept**: [Ambient Botanical Landscapes](../concepts/ambient-botanical-landscapes.md)
- **Technical Dependencies**: [MIDI Reactivity (`Studio::Midi`)](../technical/midi-reactivity.md) — uses slow `while_note` / `:chord_density` foliage breathing, `CC 74` volumetric sunbeam sweeps, `:delay_tap` glass-pane shimmers, and pitch-class hanging vine bells (also watches 3D leaf projection in [Shared Primitives & Gems](../technical/shared-primitives-and-gems.md))

## Vision & Scene

Looking upward into an ornate iron-and-glass botanical conservatory (a cousin to `01-solar-greenhouse` and `12-monstera-breeze`): layered palm and fenestrated monstera silhouettes, hanging vine tendrils along the upper arch, and diagonal shafts of volumetric sunlight (`blended(:screen)`).

## Motion & Reactivity Ideas

- **Slow Ambient Pads**:
  - Sustained chords slowly tilt and unfurl the large foreground monstera/palm leaves (3D pitch/yaw foreshortening) and brighten volumetric sunbeams pouring through the glass roof.
  - Harmonic tension subtly shifts the light shafts between unified golden beams (consonant 5ths/triads) and prismatic multi-hue rays (rich 7ths/9ths/clusters).
- **Delay Pulse**:
  - Individual glass panes in the arched dome shimmer outward from the center arch in decaying rhythmic echoes.
- **Arpeggiated Patterns**:
  - Twelve hanging vine tendrils / bell orchids along the upper conservatory frame glow and sway softly as their corresponding scale notes (`note % 12`) are played.
- **CC Controls**:
  - `CC 74` sweeps the sun angle across the glass roof; `Pitch Bend` gives a gentle parallax camera lean.

## Visual Notes

- **Palette Direction**: Deep conservatory emerald/charcoal ironwork (`Studio::Palettes.bg(:ink)`) contrasted against warm `SOLAR_DRIFT` and `BOTANICAL` translucent greens.
- **Format Candidates**: `:reel` (`[270, 480]`) or `:square` (`[360, 360]`) to emphasize vertical arch height and hanging tendrils.

## v1 Fallback (Optional Today-Ready Scope)

Can be built today with mouse-steered sunbeam angles (`by(:mouse_x)`) and keyboard/click-triggered hanging chime orchids (`when_pressed` / `when_clicked` + `sounding`), ready for full MIDI pad/arp integration once `Studio::Midi` lands.
