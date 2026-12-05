# frozen_string_literal: true

require_relative "../../lib/studio"

# Canonical 4-scene 9:16 pilot sequence exercising :swarm_morph, :camera, and
# :choreography transitions across a seamless 45.0s / 1,350-frame mega-loop.
Studio::Sequence.define(
  slug:   "01-solar-greenhouse",
  title:  "Solar Greenhouse",
  preset: :reel,
  fps:    30,
  grain:  0.03,
  seed:   42,
  loop:   true
) do
  scene :sun_blocks, SunBlocksScene, duration: 4.5, loops: 2
  transition :swarm_morph, duration: 1.8, swirl: 0.45, stagger: 0.35, edge_fade: 0.16

  scene :vine_canopy, VineCanopyScene, duration: 5.0, loops: 2
  transition :camera, duration: 1.6, direction: :up, ease: :in_out_cubic

  scene :petal_orbit, PetalOrbitScene, duration: 4.5, loops: 2
  transition :choreography, duration: 1.8, overlap: 0.40, ease: :in_out_cubic

  scene :arch_garden, ArchGardenScene, duration: 5.0, loops: 2
  transition :choreography, duration: 1.8, overlap: 0.45, ease: :in_out_cubic
end
