# frozen_string_literal: true

require_relative "../conservatory_world"

module LivingBotanicalChapters
  # Chapter 2: Sunbreak — apricot-gold sanctuary, sweeping diagonal sunbeams illuminating
  # vault panes and pollen motes, unfurling emerald ferns, open coral lilies, and solar arcs.
  class SunbreakScene < Studio::Sequence::Scene
    def background
      ConservatoryWorld::PALETTES[:sunbreak][:bg]
    end

    def world_state(t)
      # Smooth periodic sweep of the diagonal sunbeams across the dome
      beam_t = 0.5 - 0.5 * Math.cos(ConservatoryWorld::TAU * t)
      ConservatoryWorld.base_state(
        :sunbreak,
        t:,
        beam_alpha:   1.0,
        beam_t:,
        wind_amp:     0.16,
        unfurl:       0.84,
        bud_open:     0.94,
        solar_ring_w: 1.0
      )
    end

    def render(t)
      ConservatoryWorld.render_world(world_state(t), stage:)
    end
  end
end
