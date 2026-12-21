# frozen_string_literal: true

require_relative "../world"

module GreatAcornLeekMixup
  # Pure #000000 loop-wrap bridge between S7 fade-to-black and S1 fade-in.
  class BlackCut < Studio::Sequence::Transition
    def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
      _ = from_scene, to_scene, t_from, t_to, u, stage
      {
        picture:    Asobi.rect(520.0, 310.0).colored(World::BG_BLACK),
        background: World::BG_BLACK
      }
    end
  end
end
