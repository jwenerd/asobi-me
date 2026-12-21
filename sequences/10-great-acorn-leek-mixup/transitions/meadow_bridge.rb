# frozen_string_literal: true

require_relative "../world"

module GreatAcornLeekMixup
  # Stateful continuous bridge between adjacent meadow scenes.
  # Ignores wrapped t_from/t_to from single-pass narrative scenes and smoothly
  # interpolates `from_scene.end_state` -> `to_scene.start_state` in place
  # using OKLab sky blending and optional parabolic hop/fade flags.
  class MeadowBridge < Studio::Sequence::Transition
    def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
      _ = t_from, t_to, stage
      @leek_parts ||= World.build_leek_parts
      state = World.interpolate_state(
        from_scene.end_state,
        to_scene.start_state,
        u,
        bunny_hop:     options.fetch(:bunny_hop, false),
        leek_hop:      options.fetch(:leek_hop, false),
        squirrel_dash: options.fetch(:squirrel_dash, false),
        fade_non_leek: options.fetch(:fade_non_leek, false)
      )
      {
        picture:    World.render_state(state, leek_parts: @leek_parts),
        background: state[:sky]
      }
    end
  end
end
