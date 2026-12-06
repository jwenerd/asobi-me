# frozen_string_literal: true

require_relative "../tree_world"

module FourSeasonsTree
  # Scene 1: Pure flat 2D green tree with 3-tier branching, small almond leaves,
  # kawaii sun, single flat cloud, and a cute grounded bunny peeking beside the trunk.
  class SummerScene < BaseScene
    def start_state
      @start_state ||= World.default_state.merge(
        sky:         World::SKY_SUMMER,
        hill:        World::HILL_SUMMER,
        sway_amp:    2.5,
        sway_phase:  0.0,
        leaf_colors: World::SUMMER_LEAVES,
        leaf_scale:  1.0
      ).freeze
    end

    def end_state
      @end_state ||= start_state.merge(sway_phase: 2.0 * World::Ease::TAU).freeze
    end

    def render(t)
      state = start_state.merge(sway_phase: sway_phase_at(t))
      World.render_world(
        state,
        leaves: canopy_leaves,
        bunny:  bunny_pose(t)
      )
    end

    private

    def bunny_pose(t)
      ease = World::Ease
      return nil if t < 0.12 || t > 0.88

      peek =
        if t < 0.28
          ease.apply(:out_back, ease.remap(t, 0.12, 0.28, 0.0, 1.0))
        elsif t <= 0.72
          1.0
        else
          1.0 - ease.apply(:in_cubic, ease.remap(t, 0.72, 0.88, 0.0, 1.0))
        end

      hop =
        if t.between?(0.26, 0.41)
          Math.sin(ease.remap(t, 0.26, 0.41, 0.0, Math::PI))
        elsif t.between?(0.57, 0.72)
          Math.sin(ease.remap(t, 0.57, 0.72, 0.0, Math::PI))
        else
          0.0
        end

      ear_wiggle = Math.sin(t * World::Ease::TAU * 4.0) * 6.0
      { peek:, hop:, ear_wiggle: }
    end
  end
end
