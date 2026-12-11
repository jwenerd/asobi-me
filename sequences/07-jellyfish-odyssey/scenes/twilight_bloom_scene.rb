# frozen_string_literal: true

require_relative "../ocean_world"

module JellyfishOdyssey
  # Act 5: Cool descending twilight eddy at 0.58x zoom with a bioluminescent bloom
  # of lineless companion jellyfish pulsing in gentle call-and-response with the hero.
  class TwilightBloomScene < BaseScene
    FAR_JELLIES = [
      { x: -94.0, y: -138.0, scale: 0.25, phase_off: 0.15, color: OceanWorld::TEAL,    op: 0.44, tilt: -6.0 },
      { x: 90.0,  y: -116.0, scale: 0.28, phase_off: 0.48, color: OceanWorld::SEAFOAM, op: 0.42, tilt: 8.0 },
      { x: -82.0, y: 122.0,  scale: 0.24, phase_off: 0.72, color: OceanWorld::TEAL,    op: 0.40, tilt: 5.0 },
      { x: 96.0,  y: 134.0,  scale: 0.30, phase_off: 0.32, color: OceanWorld::SEAFOAM, op: 0.46, tilt: -7.0 }
    ].freeze

    MID_JELLIES = [
      { x: -86.0, y: -26.0, scale: 0.40, phase_off: 0.12, color: OceanWorld::SEAFOAM, op: 0.62, tilt: 7.0 },
      { x: 82.0,  y: 28.0,  scale: 0.38, phase_off: 0.24, color: OceanWorld::SEAFOAM, op: 0.60, tilt: -8.0 },
      { x: -64.0, y: 112.0, scale: 0.36, phase_off: 0.36, color: OceanWorld::TEAL,    op: 0.56, tilt: 5.0 }
    ].freeze

    MARINE_SNOW = Array.new(22) do |i|
      rng = ::Random.new(OceanWorld::SEED ^ (6000 + i * 43))
      {
        x:       rng.rand(-124.0..124.0),
        y0:      rng.rand(0.0..1.0),
        r:       rng.rand(0.9..2.2),
        wobble:  rng.rand(4.0..7.0),
        phase:   rng.rand(0.0..OceanWorld::TAU),
        color:   i.even? ? OceanWorld::LIME : OceanWorld::SEAFOAM,
        opacity: rng.rand(0.32..0.68),
        slot:    (i * 11) % 240
      }.freeze
    end.freeze

    def background
      OceanWorld::SLATE
    end

    def hero_zoom
      0.58
    end

    def hero_anchor
      [0.0, -10.0]
    end

    def hero_glow_boost(t)
      0.24 + 0.62 * OceanWorld::Ease.periodic_pulse(t, 0.50, 0.20, 0.22)
    end

    def render_backdrop(t, boil_idx:, fade: 1.0, in_bridge: false)
      _ = [boil_idx, in_bridge]
      return Asobi.nothing if fade <= 0.01

      veil_top = Asobi.ellipse(270.0, 175.0)
                   .colored(OceanWorld::BG_DEEP)
                   .opacity(0.34 * fade)
                   .blurred(16.0)
                   .move(down: -215.0)
      veil_bot = Asobi.ellipse(270.0, 175.0)
                   .colored(OceanWorld::BG_DEEP)
                   .opacity(0.34 * fade)
                   .blurred(16.0)
                   .move(down: 215.0)

      bloom_wave = OceanWorld::Ease.periodic_pulse(t, 0.62, 0.22, 0.26)

      far = FAR_JELLIES.map do |j|
        OceanWorld.render_companion_jelly(
          x: j[:x] + 5.0 * Math.sin(OceanWorld::TAU * t + j[:phase_off] * OceanWorld::TAU),
          y: j[:y],
          scale: j[:scale],
          pulse_phase: t + j[:phase_off],
          color: j[:color],
          heart_color: OceanWorld::LIME,
          opacity: j[:op] * fade,
          heart_glow: 0.25 + 0.65 * bloom_wave,
          blur: 1.2,
          tilt_deg: j[:tilt]
        )
      end

      mid = MID_JELLIES.map do |j|
        OceanWorld.render_companion_jelly(
          x: j[:x] + 6.5 * Math.sin(OceanWorld::TAU * t + j[:phase_off] * OceanWorld::TAU),
          y: j[:y],
          scale: j[:scale],
          pulse_phase: t + j[:phase_off],
          color: j[:color],
          heart_color: OceanWorld::LIME,
          opacity: j[:op] * fade,
          heart_glow: 0.30 + 0.70 * bloom_wave,
          blur: 0.0,
          tilt_deg: j[:tilt]
        )
      end

      Studio.compose(veil_top, veil_bot, far, mid)
    end

    def render_foreground(t, boil_idx:, fade: 1.0)
      OceanWorld.render_plankton(MARINE_SNOW, t, boil_idx:, opacity_scale: fade)
    end
  end
end
