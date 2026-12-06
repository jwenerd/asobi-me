# frozen_string_literal: true

require_relative "../tree_world"

module FourSeasonsTree
  # Scene 4: Individual spring leaves bud back across all 3 branch tiers,
  # then 7 bright flat smiling flowers pop up from the grass and wave happily.
  class SpringScene < BaseScene
    def start_state
      @start_state ||= World.default_state.merge(
        sky:          World::SKY_SPRING,
        hill:         World::HILL_SPRING,
        sun_scale:    1.0,
        sun_y_offset: 0.0,
        sun_mood:     0.0,
        cloud_color:  World::WHITE,
        cloud_mood:   0.0,
        sway_amp:     2.4,
        sway_phase:   11.30 * World::Ease::TAU,
        leaf_colors:  World::SPRING_LEAVES,
        leaf_scale:   0.0,
        flower_scale: 0.0,
        flower_wave:  0.0
      ).freeze
    end

    def end_state
      @end_state ||= start_state.merge(
        sway_phase:   13.50 * World::Ease::TAU,
        leaf_scale:   1.0,
        flower_scale: 1.0,
        flower_wave:  1.0
      ).freeze
    end

    def render(t)
      ease = World::Ease
      state = start_state.merge(
        sway_phase:   sway_phase_at(t),
        leaf_scale:   ease.smoothstep(ease.remap(t, 0.02, 0.48, 0.0, 1.0)),
        flower_scale: ease.smoothstep(ease.remap(t, 0.34, 0.72, 0.0, 1.0)),
        flower_wave:  ease.smoothstep(ease.remap(t, 0.50, 0.80, 0.0, 1.0))
      )

      leaf_overrides = {}
      canopy_leaves.each_index do |idx|
        delay = (Float(idx) / canopy_leaves.size) * 0.26
        local = ease.remap(t, 0.02 + delay, 0.22 + delay, 0.0, 1.0)
        leaf_overrides[idx] = { scale: ease.apply(:out_back, local) }
      end

      flower_items = World::FLOWER_SPOTS.map do |fl|
        local = ease.remap(t, 0.34 + fl[:delay], 0.54 + fl[:delay], 0.0, 1.0)
        wave = ease.smoothstep(ease.remap(t, 0.50 + fl[:delay] * 0.5, 0.78 + fl[:delay] * 0.5, 0.0, 1.0))
        { scale: ease.apply(:out_back, local), wave: }
      end

      World.render_world(state, leaves: canopy_leaves, leaf_overrides:, flower_items:)
    end
  end
end
