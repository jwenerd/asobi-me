# frozen_string_literal: true

require_relative "../tree_world"

module FourSeasonsTree
  # Stateful continuous bridge between adjacent seasonal scenes.
  # Interpolates `from_scene.end_state` -> `to_scene.start_state` in OKLab color space
  # while keeping the shared 3-tier branching skeleton and individual leaves locked.
  class SeasonBridge < Studio::Sequence::Transition
    def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
      _ = t_from, t_to
      state = World.interpolate_state(from_scene.end_state, to_scene.start_state, u)
      leaves = World.generate_leaves(stage.rng(:four_seasons_canopy))
      {
        picture:    World.render_world(state, leaves:),
        background: state[:sky]
      }
    end
  end
end
