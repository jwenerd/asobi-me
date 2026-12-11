# frozen_string_literal: true

require_relative "../conservatory_world"

module LivingBotanicalChapters
  # Chapter 3: Golden Wind — tangerine-marigold dusk, plum Ligne Claire arches,
  # delay-wave teal vines and ferns, rocking magenta lilies, drifting golden seeds,
  # and signature tilted wind-sheared cyan ellipses.
  class GoldenWindScene < Studio::Sequence::Scene
    def background
      ConservatoryWorld::PALETTES[:golden_wind][:bg]
    end

    def world_state(t)
      ConservatoryWorld.base_state(
        :golden_wind,
        t:,
        wind_amp:    1.0,
        unfurl:      0.96,
        bud_open:    1.0,
        wind_ring_w: 1.0
      )
    end

    def render(t)
      ConservatoryWorld.render_world(world_state(t), stage:)
    end
  end
end
