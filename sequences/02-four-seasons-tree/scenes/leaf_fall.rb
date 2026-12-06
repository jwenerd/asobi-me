# frozen_string_literal: true

require_relative "../tree_world"

module FourSeasonsTree
  # Scene 2b: Breezier gusts gradually detach every individual almond leaf from
  # the 3-tier branches and blow them off-screen to the right until the tree is bare.
  class LeafFallScene < BaseScene
    def start_state
      @start_state ||= World.default_state.merge(
        sky:          World::SKY_LEAF_FALL,
        hill:         World::HILL_LATE,
        sun_scale:    0.82,
        sun_y_offset: 6.0,
        sun_mood:     0.25,
        cloud_color:  "#f3edf5",
        cloud_mood:   0.95,
        sway_amp:     5.0,
        sway_phase:   4.20 * World::Ease::TAU,
        leaf_colors:  World::AUTUMN_LEAVES,
        leaf_scale:   1.0
      ).freeze
    end

    def end_state
      @end_state ||= start_state.merge(
        sway_amp:   2.8,
        sway_phase: 7.20 * World::Ease::TAU,
        leaf_scale: 0.0
      ).freeze
    end

    def render(t)
      ease = World::Ease
      gust_amp = ease.lerp(5.0, 2.8, ease.smoothstep(ease.remap(t, 0.65, 1.0, 0.0, 1.0)))
      phase = sway_phase_at(t)
      state = start_state.merge(sway_phase: phase, sway_amp: gust_amp)
      skeleton = World.compute_skeleton(phase, gust_amp)

      leaf_overrides = {}
      blown_leaves = []

      shed_specs.each_with_index do |spec, idx|
        lf = canopy_leaves[idx]
        branch = skeleton[lf[:tier]][lf[:idx]]
        pt, base_deg = World.spine_point_and_angle(branch[:spine], lf[:frac])
        col = World::AUTUMN_LEAVES[lf[:ci] % World::AUTUMN_LEAVES.size]

        if t < spec[:detach_t]
          tremble = Math.sin(t * 52.0 + idx) * 1.2 *
                    ease.remap(t, spec[:detach_t] - 0.14, spec[:detach_t], 0.0, 1.0)
          leaf_overrides[idx] = { scale: 1.0, dx: tremble, dy: 0.0 }
        else
          leaf_overrides[idx] = { scale: 0.0 }
          age = (t - spec[:detach_t]) / spec[:flight_span]
          next if age.negative? || age > 1.25

          lx = pt[0] + (195.0 + spec[:speed]) * ease.apply(:in_cubic, age * 0.92) +
               Math.sin(age * Math::PI * 3.5 + spec[:wave_p]) * 9.0
          ly = pt[1] + spec[:drop] * age + Math.sin(age * Math::PI * 4.2 + spec[:wave_p]) * 11.0
          alpha = lx > 135.0 ? ease.remap(lx, 135.0, 155.0, 1.0, 0.0) : 1.0
          rot = base_deg + lf[:angle_offset] + age * spec[:spin]

          blown_leaves << Asobi.petal(lf[:length], lf[:width]).colored(col)
                            .rotate(rot).opacity(ease.clamp(alpha)).move(right: lx, down: ly)
        end
      end

      World.render_world(state, leaves: canopy_leaves, leaf_overrides:, blown_leaves:)
    end

    private

    def shed_specs
      @shed_specs ||= begin
        r = rng(:leaf_shed)
        canopy_leaves.each_with_index.map do |_lf, idx|
          base = 0.03 + (Float(idx) / canopy_leaves.size) * 0.58
          detach_t = (base + r.rand(-0.04..0.04)).clamp(0.02, 0.65)
          {
            detach_t:,
            speed:       r.rand(12.0..55.0),
            drop:        r.rand(36.0..112.0),
            flight_span: r.rand(0.24..0.34),
            wave_p:      r.rand(0.0..6.28),
            spin:        r.rand(220.0..460.0) * (idx.even? ? 1.0 : -1.0)
          }
        end
      end
    end
  end
end
