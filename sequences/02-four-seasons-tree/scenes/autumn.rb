# frozen_string_literal: true

require_relative "../tree_world"

module FourSeasonsTree
  # Scene 2: Canopy finishes turning flat warm autumn red, orange, and gold,
  # with a few early individual almond leaves drifting down.
  class AutumnScene < BaseScene
    def start_state
      @start_state ||= World.default_state.merge(
        sky:          World::SKY_AUTUMN,
        hill:         World::HILL_AUTUMN,
        sun_scale:    0.94,
        sun_y_offset: 3.0,
        sway_amp:     2.8,
        sway_phase:   2.35 * World::Ease::TAU,
        leaf_colors:  World.blend_palette(World::SUMMER_LEAVES, World::AUTUMN_LEAVES, 0.30),
        leaf_scale:   1.0
      ).freeze
    end

    def end_state
      @end_state ||= start_state.merge(
        sway_phase:  3.85 * World::Ease::TAU,
        leaf_colors: World::AUTUMN_LEAVES
      ).freeze
    end

    def render(t)
      ease = World::Ease
      mix = ease.lerp(0.30, 1.0, ease.apply(:in_out_cubic, t))
      state = start_state.merge(
        sway_phase:  sway_phase_at(t),
        leaf_colors: World.blend_palette(World::SUMMER_LEAVES, World::AUTUMN_LEAVES, mix)
      )
      World.render_world(state, leaves: canopy_leaves, blown_leaves: preview_leaves(t))
    end

    private

    def preview_leaves(t)
      ease = World::Ease
      seeds = [
        { start_t: 0.25, span: 0.58, x0: -26.0, y0: -24.0, ci: 0 },
        { start_t: 0.44, span: 0.50, x0: 24.0,  y0: -40.0, ci: 1 },
        { start_t: 0.58, span: 0.40, x0: -6.0,  y0: -56.0, ci: 2 }
      ]

      seeds.map do |lf|
        next Asobi.nothing if t < lf[:start_t] || t > lf[:start_t] + lf[:span]

        p = (t - lf[:start_t]) / lf[:span]
        alpha =
          if p < 0.15
            p / 0.15
          elsif p > 0.80
            (1.0 - p) / 0.20
          else
            1.0
          end
        x = lf[:x0] + 66.0 * p + Math.sin(p * Math::PI * 3.0) * 12.0
        y = lf[:y0] + 125.0 * ease.apply(:in_cubic, p * 0.88) + Math.cos(p * Math::PI * 4.0) * 3.5
        rot = p * 260.0 + Math.sin(p * 12.0) * 25.0
        Asobi.petal(9.5, 5.2).colored(World::AUTUMN_LEAVES[lf[:ci]])
          .rotate(rot).opacity(ease.clamp(alpha)).move(right: x, down: y)
      end
    end
  end
end
