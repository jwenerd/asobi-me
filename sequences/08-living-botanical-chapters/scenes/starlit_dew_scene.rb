# frozen_string_literal: true

require_relative "../conservatory_world"

module LivingBotanicalChapters
  # Chapter 4: Starlit Dew — midnight ultramarine vault with twinkling geometric stars,
  # nocturnal silhouettes, rising cyan/violet bioluminescent spores, and a single falling
  # dewdrop triggering flattened neon ripples across the mirror basin.
  class StarlitDewScene < Studio::Sequence::Scene
    def background
      ConservatoryWorld::PALETTES[:starlit_dew][:bg]
    end

    def world_state(t)
      ConservatoryWorld.base_state(
        :starlit_dew,
        t:,
        wind_amp:     0.05,
        unfurl:       0.42,
        bud_open:     0.38,
        star_alpha:   1.0,
        spore_alpha:  1.0,
        dew_drop_w:   1.0,
        glints_alpha: 1.0,
        dew_ring_w:   1.0
      )
    end

    def render(t)
      ConservatoryWorld.render_world(world_state(t), stage:)
    end
  end
end
