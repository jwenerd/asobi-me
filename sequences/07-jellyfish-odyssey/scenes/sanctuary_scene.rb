# frozen_string_literal: true

require_relative "../ocean_world"

module JellyfishOdyssey
  # Act 1: Quiet plum-indigo sanctuary (direct visual continuity with 26-jellyfish-drift).
  class SanctuaryScene < BaseScene
    PLANKTON = [
      [-112.0, 0.08, 1.8, 4.2, 0.5, OceanWorld::LIME,    0.62, 5],
      [-88.0,  0.64, 1.3, 3.6, 1.7, OceanWorld::SEAFOAM, 0.44, 19],
      [-64.0,  0.31, 2.1, 4.8, 2.8, OceanWorld::LIME,    0.58, 33],
      [-42.0,  0.86, 1.1, 3.2, 4.1, OceanWorld::SEAFOAM, 0.34, 47],
      [-18.0,  0.48, 1.5, 4.0, 0.9, OceanWorld::LIME,    0.36, 61],
      [16.0,   0.14, 1.4, 3.8, 3.3, OceanWorld::SEAFOAM, 0.40, 75],
      [46.0,   0.73, 2.0, 5.0, 5.1, OceanWorld::LIME,    0.64, 89],
      [72.0,   0.26, 1.2, 3.5, 2.0, OceanWorld::SEAFOAM, 0.38, 103],
      [94.0,   0.57, 1.9, 4.6, 4.6, OceanWorld::LIME,    0.54, 117],
      [114.0,  0.91, 1.5, 3.9, 1.2, OceanWorld::SEAFOAM, 0.46, 131],
      [-98.0,  0.42, 1.0, 3.0, 5.6, OceanWorld::LIME,    0.30, 145],
      [62.0,   0.03, 1.6, 4.4, 3.9, OceanWorld::LIME,    0.50, 159]
    ].map do |x, y0, r, wobble, phase, color, opacity, slot|
      { x:, y0:, r:, wobble:, phase:, color:, opacity:, slot: }.freeze
    end.freeze

    def background
      OceanWorld::BG_DEEP
    end

    def hero_zoom
      1.0
    end

    def hero_anchor
      [0.0, -52.0]
    end

    def hero_glow_boost(t)
      OceanWorld::Ease.periodic_pulse(t, 0.65, 0.18, 0.20)
    end

    def render_backdrop(t, boil_idx:, fade: 1.0, in_bridge: false)
      _ = in_bridge
      return Asobi.nothing if fade <= 0.01

      ambient = Asobi.ellipse(230.0, 290.0)
                  .colored(OceanWorld::SLATE)
                  .opacity(0.14 * fade)
                  .blurred(24.0)
                  .move(down: -24.0)

      kelp = OceanWorld::SANCTUARY_KELP.map do |cfg|
        OceanWorld.render_kelp_ribbon(
          cfg, t, boil_idx:, base_y: 265.0, lineless: false, opacity_scale: fade
        )
      end

      Studio.compose(ambient, kelp)
    end

    def render_foreground(t, boil_idx:, fade: 1.0)
      OceanWorld.render_plankton(PLANKTON, t, boil_idx:, opacity_scale: fade)
    end
  end
end
