# frozen_string_literal: true

require_relative "../ocean_world"

module JellyfishOdyssey
  # Act 2: Dense swaying kelp cathedral at 0.65x zoom with layered parallax.
  class KelpCathedralScene < BaseScene
    DEEP_KELP = [
      { base_x: -145.0, top_y: -255.0, start_hw: 13.0, end_hw: 4.0, sway_amp: 14.0, phase: 0.2,
        color: OceanWorld::BG_DEEP, opacity: 0.56, blur: 2.0, blades: [0.22, 0.45, 0.68, 0.85], blade_scale: 1.35 },
      { base_x: -102.0, top_y: -248.0, start_hw: 11.5, end_hw: 3.4, sway_amp: 16.0, phase: 1.1,
        color: OceanWorld::BG_DEEP, opacity: 0.54, blur: 2.0, blades: [0.30, 0.56, 0.80], blade_scale: 1.25 },
      { base_x: -64.0,  top_y: -236.0, start_hw: 10.5, end_hw: 3.0, sway_amp: 13.0, phase: 2.3,
        color: OceanWorld::BG_DEEP, opacity: 0.50, blur: 2.0, blades: [0.28, 0.62, 0.84], blade_scale: 1.15 },
      { base_x: -18.0,  top_y: -242.0, start_hw: 9.5,  end_hw: 2.8, sway_amp: 15.0, phase: 3.4,
        color: OceanWorld::BG_DEEP, opacity: 0.46, blur: 2.2, blades: [0.35, 0.70], blade_scale: 1.1 },
      { base_x: 34.0,   top_y: -245.0, start_hw: 10.0, end_hw: 3.0, sway_amp: 14.0, phase: 4.2,
        color: OceanWorld::BG_DEEP, opacity: 0.48, blur: 2.0, blades: [0.26, 0.54, 0.78], blade_scale: 1.2 },
      { base_x: 78.0,   top_y: -252.0, start_hw: 11.5, end_hw: 3.5, sway_amp: 16.0, phase: 5.1,
        color: OceanWorld::BG_DEEP, opacity: 0.54, blur: 2.0, blades: [0.22, 0.48, 0.74], blade_scale: 1.3 },
      { base_x: 118.0,  top_y: -256.0, start_hw: 12.5, end_hw: 3.8, sway_amp: 15.0, phase: 0.8,
        color: OceanWorld::BG_DEEP, opacity: 0.56, blur: 2.0, blades: [0.32, 0.60, 0.86], blade_scale: 1.35 },
      { base_x: 158.0,  top_y: -248.0, start_hw: 12.0, end_hw: 3.6, sway_amp: 14.0, phase: 2.9,
        color: OceanWorld::BG_DEEP, opacity: 0.54, blur: 2.0, blades: [0.25, 0.55, 0.82], blade_scale: 1.3 }
    ].freeze

    MID_KELP = [
      { base_x: -132.0, top_y: -220.0, start_hw: 8.5, end_hw: 2.4, sway_amp: 20.0, phase: 0.6,
        color: OceanWorld::TEAL, opacity: 0.48, blades: [0.25, 0.48, 0.72, 0.88], blade_scale: 1.15 },
      { base_x: -88.0,  top_y: -195.0, start_hw: 7.4, end_hw: 2.0, sway_amp: 22.0, phase: 1.9,
        color: OceanWorld::TEAL, opacity: 0.46, blades: [0.30, 0.58, 0.80], blade_scale: 1.05 },
      { base_x: -54.0,  top_y: -145.0, start_hw: 6.2, end_hw: 1.8, sway_amp: 18.0, phase: 3.1,
        color: OceanWorld::TEAL, opacity: 0.40, blades: [0.36, 0.68], blade_scale: 0.95 },
      { base_x: 56.0,   top_y: -165.0, start_hw: 6.8, end_hw: 2.0, sway_amp: 19.0, phase: 4.5,
        color: OceanWorld::TEAL, opacity: 0.42, blades: [0.32, 0.62, 0.82], blade_scale: 1.0 },
      { base_x: 92.0,   top_y: -210.0, start_hw: 7.8, end_hw: 2.2, sway_amp: 22.0, phase: 5.4,
        color: OceanWorld::TEAL, opacity: 0.48, blades: [0.26, 0.52, 0.78], blade_scale: 1.1 },
      { base_x: 134.0,  top_y: -228.0, start_hw: 8.8, end_hw: 2.4, sway_amp: 20.0, phase: 1.3,
        color: OceanWorld::TEAL, opacity: 0.50, blades: [0.24, 0.50, 0.74, 0.88], blade_scale: 1.18 }
    ].freeze

    FORE_KELP = [
      { base_x: -126.0, top_y: -180.0, start_hw: 14.5, end_hw: 4.2, sway_amp: 24.0, phase: 1.5,
        color: OceanWorld::BG_DEEP, opacity: 0.36, blur: 2.6, blades: [0.30, 0.60], blade_scale: 1.4 },
      { base_x: 128.0,  top_y: -155.0, start_hw: 14.0, end_hw: 4.0, sway_amp: 22.0, phase: 4.1,
        color: OceanWorld::BG_DEEP, opacity: 0.36, blur: 2.6, blades: [0.35, 0.68], blade_scale: 1.4 }
    ].freeze

    MOTES = Array.new(18) do |i|
      rng = ::Random.new(OceanWorld::SEED ^ (1000 + i * 37))
      {
        x:       rng.rand(-120.0..120.0),
        y0:      rng.rand(0.0..1.0),
        r:       rng.rand(1.0..2.1),
        wobble:  rng.rand(3.0..5.5),
        phase:   rng.rand(0.0..OceanWorld::TAU),
        color:   i.even? ? OceanWorld::SEAFOAM : OceanWorld::LIME,
        opacity: rng.rand(0.32..0.62),
        slot:    (i * 13) % 240
      }.freeze
    end.freeze

    def background
      OceanWorld::SLATE
    end

    def hero_zoom
      0.65
    end

    def hero_anchor
      [-14.0, -22.0]
    end

    def hero_tilt(t)
      7.5 + 2.5 * Math.sin(OceanWorld::TAU * t)
    end

    def hero_glow_boost(t)
      0.18 + 0.30 * OceanWorld::Ease.periodic_pulse(t, 0.5, 0.25, 0.25)
    end

    def render_backdrop(t, boil_idx:, fade: 1.0, in_bridge: false)
      _ = [boil_idx, in_bridge]
      return Asobi.nothing if fade <= 0.01

      columns = [-85.0, 5.0, 95.0].each_with_index.map do |cx, i|
        shimmer = 0.14 + 0.05 * Math.sin(OceanWorld::TAU * t + i * 2.1)
        OceanWorld.render_sunbeam_shaft(
          top_x: cx, top_y: -255.0, length: 530.0, top_w: 36.0, bottom_w: 72.0,
          angle_deg: 11.0, color: OceanWorld::TEAL, opacity: shimmer * fade, blur: 6.0
        )
      end

      deep_drift = -22.0 * Math.sin(OceanWorld::TAU * t * 0.5)
      deep = DEEP_KELP.map do |cfg|
        OceanWorld.render_kelp_ribbon(
          cfg, t, base_x_offset: deep_drift, base_y: 272.0, lineless: true, opacity_scale: fade
        )
      end

      mid_drift = -38.0 * Math.sin(OceanWorld::TAU * t * 0.5)
      mid = MID_KELP.map do |cfg|
        OceanWorld.render_kelp_ribbon(
          cfg, t, base_x_offset: mid_drift, base_y: 272.0, lineless: true, opacity_scale: fade
        )
      end

      Studio.compose(columns, deep, mid)
    end

    def render_foreground(t, boil_idx:, fade: 1.0)
      return Asobi.nothing if fade <= 0.01

      fore_drift = -18.0 * Math.sin(OceanWorld::TAU * t)
      veil = FORE_KELP.map do |cfg|
        OceanWorld.render_kelp_ribbon(
          cfg, t, base_x_offset: fore_drift, base_y: 274.0, lineless: true, opacity_scale: fade
        )
      end

      motes = OceanWorld.render_plankton(
        MOTES, t, boil_idx:, opacity_scale: fade, drift_x: -14.0 * Math.sin(OceanWorld::TAU * t)
      )

      Studio.compose(veil, motes)
    end
  end
end
