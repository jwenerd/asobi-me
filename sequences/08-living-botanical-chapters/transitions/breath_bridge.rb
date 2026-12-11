# frozen_string_literal: true

require_relative "../conservatory_world"

module LivingBotanicalChapters
  # Stateful OKLab bridge between consecutive conservatory chapters.
  # Blends live periodic scene states (`from_scene.world_state(t_from)` ->
  # `to_scene.world_state(t_to)`) while executing a swell-and-settle 3-plane
  # parallax camera breath that returns seamlessly to `1.00x` at `u = 1.0`.
  class BreathBridge < Studio::Sequence::Transition
    def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
      state_a = from_scene.world_state(t_from)
      state_b = to_scene.world_state(t_to)
      breath_peak = Float(options.fetch(:zoom_peak, 1.04))
      state = ConservatoryWorld.interpolate_state(state_a, state_b, u, breath_peak:)
      {
        picture:    ConservatoryWorld.render_world(state, stage:),
        background: state[:palette][:bg]
      }
    end
  end
end
