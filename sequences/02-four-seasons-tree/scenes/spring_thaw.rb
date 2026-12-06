# frozen_string_literal: true

require_relative "../tree_world"

module FourSeasonsTree
  # Scene 3b: Snow melts to uncover fresh green grass, snowman fades into a puddle,
  # and a cute flat mint-green snake slithers smoothly across the hill.
  class SpringThawScene < BaseScene
    def start_state
      @start_state ||= World.default_state.merge(
        sky:           World::SKY_THAW,
        hill:          World::HILL_SPRING,
        sun_scale:     1.0,
        sun_y_offset:  0.0,
        sun_mood:      0.0,
        cloud_color:   World::WHITE,
        cloud_mood:    0.0,
        sway_amp:      2.2,
        sway_phase:    9.45 * World::Ease::TAU,
        leaf_colors:   World::SPRING_LEAVES,
        leaf_scale:    0.0,
        snow_ground:   1.0,
        snow_branch:   1.0,
        snowman_scale: 1.0,
        snowman_melt:  0.0
      ).freeze
    end

    def end_state
      @end_state ||= start_state.merge(
        sway_phase:    10.95 * World::Ease::TAU,
        snow_ground:   0.0,
        snow_branch:   0.0,
        snowman_scale: 0.0,
        snowman_melt:  0.0
      ).freeze
    end

    def render(t)
      ease = World::Ease
      snow_b = 1.0 - ease.smoothstep(ease.remap(t, 0.04, 0.42, 0.0, 1.0))
      snow_g = 1.0 - ease.smoothstep(ease.remap(t, 0.08, 0.50, 0.0, 1.0))
      snowman_sc = t < 0.48 ? 1.0 - ease.remap(t, 0.06, 0.48, 0.0, 1.0) : 0.0
      puddle_amt = t.between?(0.06, 0.72) ? ease.remap(t, 0.06, 0.72, 0.0, 1.0) : 0.0

      state = start_state.merge(
        sway_phase:    sway_phase_at(t),
        snow_ground:   snow_g,
        snow_branch:   snow_b,
        snowman_scale: snowman_sc,
        snowman_melt:  puddle_amt
      )

      snake_opts =
        if t.between?(0.36, 0.96)
          u = ease.remap(t, 0.36, 0.96, 0.0, 1.0)
          { head_x: ease.lerp(-165.0, 195.0, u), phase: u * Math::PI * 10.0 }
        end

      World.render_world(state, leaves: canopy_leaves, snake: snake_opts)
    end
  end
end
