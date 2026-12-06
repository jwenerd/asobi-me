# frozen_string_literal: true

require_relative "../tree_world"

module FourSeasonsTree
  # Scene 3: Bare winter tree with falling snow sticking onto branches and hill,
  # plus a flat kawaii scarf-wearing snowman popping out of the ground.
  class WinterScene < BaseScene
    def start_state
      @start_state ||= World.default_state.merge(
        sky:           World::SKY_WINTER,
        hill:          World::HILL_LATE,
        sun_scale:     0.64,
        sun_y_offset:  12.0,
        sun_mood:      1.0,
        cloud_color:   "#eef6fc",
        cloud_mood:    0.9,
        sway_amp:      2.0,
        sway_phase:    7.60 * World::Ease::TAU,
        leaf_colors:   World::AUTUMN_LEAVES,
        leaf_scale:    0.0,
        snow_ground:   0.0,
        snow_branch:   0.0,
        snowman_scale: 0.0
      ).freeze
    end

    def end_state
      @end_state ||= start_state.merge(
        sway_phase:    9.10 * World::Ease::TAU,
        snow_ground:   1.0,
        snow_branch:   1.0,
        snowman_scale: 1.0
      ).freeze
    end

    def render(t)
      ease = World::Ease
      snow_g = ease.smoothstep(ease.remap(t, 0.05, 0.56, 0.0, 1.0))
      snow_b = ease.smoothstep(ease.remap(t, 0.10, 0.62, 0.0, 1.0))
      snowman_sc =
        if t < 0.28
          0.0
        elsif t < 0.56
          ease.apply(:out_back, ease.remap(t, 0.28, 0.56, 0.0, 1.0))
        else
          1.0 + Math.sin(ease.remap(t, 0.56, 1.0, 0.0, Math::PI * 4.0)) * 0.025
        end

      state = start_state.merge(
        sway_phase:    sway_phase_at(t),
        snow_ground:   snow_g,
        snow_branch:   snow_b,
        snowman_scale: snowman_sc
      )

      World.render_world(state, leaves: canopy_leaves, snow_flakes: render_snowflakes(t))
    end

    private

    def render_snowflakes(t)
      ease = World::Ease
      global_fade = ease.remap(t, 0.0, 0.10, 0.0, 1.0) * ease.remap(t, 0.82, 0.98, 1.0, 0.0)
      return [] if global_fade <= 0.02

      snowflake_specs.map do |fl|
        y_frac = (fl[:y0] + t * fl[:speed]) % 1.0
        y = ease.lerp(-205.0, 125.0, y_frac)
        x = fl[:x] + Math.sin(t * World::Ease::TAU * fl[:wobble_freq] + fl[:phase]) * 10.0
        edge_alpha = ease.remap(y, -205.0, -175.0, 0.0, 1.0) * ease.remap(y, 92.0, 125.0, 1.0, 0.0)
        alpha = fl[:alpha] * global_fade * edge_alpha
        next Asobi.nothing if alpha <= 0.02

        Asobi.circle(fl[:r]).colored(World::WHITE).opacity(alpha).move(right: x, down: y)
      end
    end

    def snowflake_specs
      @snowflake_specs ||= begin
        r = rng(:snow)
        Array.new(30) do
          {
            x:           r.rand(-128.0..128.0),
            y0:          r.rand(0.0..1.0),
            speed:       r.rand(1.1..1.85),
            wobble_freq: r.rand(1..2),
            phase:       r.rand(0.0..6.28),
            r:           r.rand(1.8..3.3),
            alpha:       r.rand(0.65..0.95)
          }
        end
      end
    end
  end
end
