# frozen_string_literal: true

require_relative "../../lib/studio"

# Compact 2-scene 1:1 square looping sequence (7.0s / 168 frames at 24 fps):
# warm paper lanterns drifting upward over indigo ink, crossfading smoothly into
# counter-rotating geometric gold starlight rings and back seamlessly.
Studio::Sequence.define(
  slug:   "03-dawn-paper-lanterns",
  title:  "Dawn Paper Lanterns",
  preset: :square,
  fps:    24,
  grain:  0.02,
  seed:   42,
  loop:   true,
  poster: { scene: :rising_lanterns, t: 0.25 }
) do
  scene :rising_lanterns, DawnPaperLanterns::RisingLanternsScene, duration: 3.0, loops: 1
  transition :crossfade, duration: 0.5, ease: :in_out_cubic

  scene :starlight_rings, DawnPaperLanterns::StarlightRingsScene, duration: 3.0, loops: 1
  transition :crossfade, duration: 0.5, ease: :in_out_cubic
end
