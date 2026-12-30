# Molten Print Dunes

- **Status**: Living Concept
- **Themes / Mood**: Psychedelic 60s/70s blacklight poster, liquid lava-lamp calm without the lamp, undulating voxel terrain, tactile risograph/screenprint texture
- **Related Technical Ideas**: None (pure silent loops built natively with `Studio::Voxel`, `Studio::Color`, `Studio::Ease`, and `Studio::Effects.risograph`)
- **Project Seeds**:
  - Sketches: None active (all initial seeds shipped directly below)
  - Sequences: None yet
- **Built Pieces**: ([Series manifest](../../series/molten-print-dunes/SERIES.md))
  - `sketches/117-velvet-slick-monolith` — Locked 3/4 isometric square diorama slice inside a cream risograph poster margin
  - `sketches/118-mustard-horizon-tide` — Low perspective widescreen horizon with a giant flat mustard sun-disc
  - `sketches/119-psych-dunes-turntable` — Full-bleed dark velvet plum vertical reel with slow hypnotic orbital camera drift

## Core Aesthetic & Philosophy

**Molten Print Dunes** translates the viscous, hypnotic calm of a 1960s/70s lava lamp into pure continuous 3D voxel landscape geometry — no glass cylinder, no floating droplets, just a unified ocean of chunky vertical columns heaving slowly like molten oil on water. Each composition treats the 3D scene like a freshly pulled blacklight screenprint or risograph poster rather than a glossy digital render.

## Visual & Motion Language

- **Pure Continuous Column Ocean**: Regular grids of `Studio::Voxel` columns (`pillar`/`box`) driven by layered seamless trigonometric waves so `t = 0` matches `t = 1` with zero pops or floating detached blobs.
- **60s/70s Blacklight Elevation Bands**: Deep plum/charcoal and olive/avocado oil-slick valleys climbing through burnt orange and magenta flanks into glowing mustard-gold crests, blended smoothly in OKLab via `Studio::Color.sample`.
- **Risograph / Screenprint Finish**: Whole-canvas `Studio::Effects.risograph` with static paper tooth, subtle subtractive misregistration, and warm organic ink bleed. Cream/newsprint margins let mottled uncoated paper show around a deep plum print window, while full-bleed pieces push dark velvet plum edge-to-edge.
- **Viscous Pacing**: Slow `12–16s` silent loops with calm interference swells and zero jarring cuts.

## Camera & Framing Lineup

- **Locked 3/4 Diorama (`117-velvet-slick-monolith`)**: Framed square collectible slice anchored on a dark plinth.
- **Low Monumental Horizon (`118-mustard-horizon-tide`)**: Widescreen mild-perspective vista gazing over rolling columns toward a flat retro mustard sun-disc.
- **Hypnotic Turntable (`119-psych-dunes-turntable`)**: Vertical 9:16 full-bleed velvet orbit drifting smoothly through 360° around an octagonal liquid column basin.
