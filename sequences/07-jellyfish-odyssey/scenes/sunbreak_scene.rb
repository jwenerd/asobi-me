# frozen_string_literal: true

require_relative "../ocean_world"

module JellyfishOdyssey
  # Act 4: Sunlit upper-water crest at 0.50x zoom with rippling surface caustics,
  # slanted pale-lime sunbeams, and rising bubble streams.
  class SunbreakScene < BaseScene
    SUNBEAMS = [
      { top_x: -115.0, top_w: 18.0, bottom_w: 58.0, angle_deg: 14.0, phase: 0.4, base_op: 0.16, length: 420.0 },
      { top_x: -64.0,  top_w: 22.0, bottom_w: 68.0, angle_deg: 16.0, phase: 1.8, base_op: 0.22, length: 460.0 },
      { top_x: -10.0,  top_w: 26.0, bottom_w: 76.0, angle_deg: 15.0, phase: 3.0, base_op: 0.26, length: 480.0 },
      { top_x: 42.0,   top_w: 20.0, bottom_w: 64.0, angle_deg: 18.0, phase: 4.3, base_op: 0.20, length: 440.0 },
      { top_x: 92.0,   top_w: 16.0, bottom_w: 54.0, angle_deg: 19.0, phase: 5.5, base_op: 0.15, length: 400.0 }
    ].freeze

    GLINTS = [
      { x: -72.0, y: -125.0, rx: 32.0, ry: 5.5, phase: 0.5 },
      { x: 18.0,  y: -142.0, rx: 42.0, ry: 6.5, phase: 1.9 },
      { x: 84.0,  y: -112.0, rx: 28.0, ry: 5.0, phase: 3.2 },
      { x: -34.0, y: -96.0,  rx: 36.0, ry: 5.5, phase: 4.6 },
      { x: 52.0,  y: -82.0,  rx: 26.0, ry: 4.5, phase: 5.8 }
    ].freeze

    BUBBLES = Array.new(26) do |i|
      rng = ::Random.new(OceanWorld::SEED ^ (5000 + i * 31))
      {
        x:       rng.rand(-118.0..118.0),
        y0:      rng.rand(0.0..1.0),
        r:       rng.rand(1.3..3.8),
        wobble:  rng.rand(4.0..8.5),
        phase:   rng.rand(0.0..OceanWorld::TAU),
        hollow:  (i % 3).zero?,
        color:   i.even? ? OceanWorld::LIME_PALE : OceanWorld::SEAFOAM_LIGHT,
        opacity: rng.rand(0.34..0.72)
      }.freeze
    end.freeze

    def background
      OceanWorld::TEAL
    end

    def hero_zoom
      0.50
    end

    def hero_anchor
      [4.0, 18.0]
    end

    def bright_water
      1.0
    end

    def hero_glow_boost(t)
      0.42 + 0.45 * OceanWorld::Ease.periodic_pulse(t, 0.50, 0.25, 0.25)
    end

    def render_backdrop(t, boil_idx:, fade: 1.0, in_bridge: false)
      _ = [boil_idx, in_bridge]
      return Asobi.nothing if fade <= 0.01

      top_glow = Asobi.ellipse(270.0, 200.0)
                   .colored(OceanWorld::TEAL_LIGHT)
                   .opacity(0.45 * fade)
                   .blurred(18.0)
                   .move(down: -195.0)

      caustics_back = OceanWorld.render_surface_caustics(
        t, y_base: -242.0, depth: 86.0, phase: 0.4,
           color: OceanWorld::SEAFOAM_LIGHT, opacity: 0.30 * fade, blur: 2.2
      )
      caustics_mid = OceanWorld.render_surface_caustics(
        t, y_base: -242.0, depth: 62.0, phase: 2.2,
           color: OceanWorld::LIME_LIGHT, opacity: 0.28 * fade, blur: 1.8
      )
      caustics_crest = OceanWorld.render_surface_caustics(
        t, y_base: -242.0, depth: 36.0, phase: 4.1,
           color: OceanWorld::LIME_PALE, opacity: 0.38 * fade, blur: 1.2
      )

      beams = SUNBEAMS.map do |b|
        pulse = 0.72 + 0.28 * Math.sin(OceanWorld::TAU * t + b[:phase])
        OceanWorld.render_sunbeam_shaft(
          top_x: b[:top_x], top_y: -248.0, length: b[:length],
          top_w: b[:top_w], bottom_w: b[:bottom_w], angle_deg: b[:angle_deg],
          color: OceanWorld::LIME_PALE, opacity: b[:base_op] * pulse * fade, blur: 3.4
        )
      end

      glints = GLINTS.map do |g|
        gx = g[:x] + 10.0 * Math.sin(OceanWorld::TAU * t + g[:phase])
        op = (0.16 + 0.12 * Math.sin(OceanWorld::TAU * t + g[:phase])) * fade
        Asobi.ellipse(g[:rx], g[:ry])
          .colored(OceanWorld::SEAFOAM_LIGHT)
          .opacity(op)
          .blurred(1.8)
          .move(right: gx, down: g[:y])
      end

      Studio.compose(top_glow, caustics_back, caustics_mid, caustics_crest, beams, glints)
    end

    def render_foreground(t, boil_idx:, fade: 1.0)
      _ = boil_idx
      return Asobi.nothing if fade <= 0.01

      bubbles = BUBBLES.map do |b|
        wrapped_u = (b[:y0] - t) % 1.0
        y = wrapped_u * 500.0 - 250.0
        x = b[:x] + b[:wobble] * Math.sin(OceanWorld::TAU * t + b[:phase])
        op = b[:opacity] * fade
        shape =
          if b[:hollow]
            Asobi.circle(b[:r]).outlined(b[:color], width: 1.0).opacity(op)
          else
            Asobi.circle(b[:r]).colored(b[:color]).opacity(op * 0.75)
          end
        shape.move(right: x, down: y)
      end

      Studio.compose(bubbles)
    end
  end
end
