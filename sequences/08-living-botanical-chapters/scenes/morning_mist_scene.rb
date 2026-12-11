# frozen_string_literal: true

require_relative "../conservatory_world"

module LivingBotanicalChapters
  # Chapter 1: Morning Mist — hushed teal-slate glasshouse, slow horizontal mist ribbons,
  # tightly coiled fern fiddleheads, closed violet lily buds, and soft breathing halos.
  class MorningMistScene < Studio::Sequence::Scene
    def background
      ConservatoryWorld::PALETTES[:morning_mist][:bg]
    end

    def world_state(t)
      ConservatoryWorld.base_state(
        :morning_mist,
        t:,
        mist_alpha:  1.0,
        wind_amp:    0.08,
        unfurl:      0.06,
        bud_open:    0.05,
        mist_ring_w: 1.0
      )
    end

    def render(t)
      ConservatoryWorld.render_world(world_state(t), stage:)
    end
  end
end
