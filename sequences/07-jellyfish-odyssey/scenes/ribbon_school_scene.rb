# frozen_string_literal: true

require_relative "../ocean_world"

module JellyfishOdyssey
  # Act 3 (Poster Scene at t = 0.45): Open ocean vista at 0.42x zoom with a colossal
  # humpback whale gliding behind the glowing hero and parting ribbons of schooling fish.
  class RibbonSchoolScene < BaseScene
    FAR_FISH = Array.new(18) do |i|
      rng = ::Random.new(OceanWorld::SEED ^ (2000 + i * 41))
      {
        u0:      Float(i) / 18.0 + rng.rand(-0.02..0.02),
        lane_y:  rng.rand(-150.0..150.0),
        amp:     rng.rand(14.0..28.0),
        length:  rng.rand(10.0..15.0),
        phase:   rng.rand(0.0..OceanWorld::TAU),
        opacity: rng.rand(0.42..0.54)
      }.freeze
    end.freeze

    NEAR_FISH = Array.new(18) do |i|
      rng = ::Random.new(OceanWorld::SEED ^ (3000 + i * 53))
      # Split into upper and lower streams that arc around the hero at [0, -18].
      upper = i.even?
      {
        u0:      Float(i) / 18.0 + rng.rand(-0.025..0.025),
        stream:  upper ? :upper : :lower,
        offset:  rng.rand(-26.0..26.0),
        length:  rng.rand(14.0..21.0),
        phase:   rng.rand(0.0..OceanWorld::TAU),
        opacity: rng.rand(0.58..0.74)
      }.freeze
    end.freeze

    SPECKS = Array.new(16) do |i|
      rng = ::Random.new(OceanWorld::SEED ^ (4000 + i * 29))
      {
        x:       rng.rand(-125.0..125.0),
        y0:      rng.rand(0.0..1.0),
        r:       rng.rand(1.0..1.9),
        wobble:  rng.rand(3.0..5.5),
        phase:   rng.rand(0.0..OceanWorld::TAU),
        color:   i.even? ? OceanWorld::LIME_LIGHT : OceanWorld::SEAFOAM_LIGHT,
        opacity: rng.rand(0.35..0.68),
        slot:    (i * 17) % 240
      }.freeze
    end.freeze

    def background
      OceanWorld::TEAL
    end

    def hero_zoom
      0.42
    end

    def hero_anchor
      [0.0, -18.0]
    end

    def bright_water
      0.85
    end

    def hero_glow_boost(t)
      0.38 + 0.25 * OceanWorld::Ease.periodic_pulse(t, 0.45, 0.28, 0.28)
    end

    def render_backdrop(t, boil_idx:, fade: 1.0, in_bridge: false)
      _ = boil_idx
      return Asobi.nothing if fade <= 0.01

      upper_wash = Asobi.ellipse(240.0, 210.0)
                     .colored(OceanWorld::SEAFOAM_LIGHT)
                     .opacity(0.16 * fade)
                     .blurred(14.0)
                     .move(down: -165.0)
      lower_depth = Asobi.ellipse(260.0, 220.0)
                      .colored(OceanWorld::SLATE)
                      .opacity(0.26 * fade)
                      .blurred(16.0)
                      .move(down: 185.0)

      # Single-pass humpback whale gliding right-to-left from fully off-frame right (+265)
      # to fully off-frame left (-265), omitted during bridge pre-roll/post-roll so it never jumps.
      whale =
        if in_bridge
          Asobi.nothing
        else
          whale_x = OceanWorld::Ease.lerp(265.0, -265.0, t)
          whale_y = 24.0 + 10.0 * Math.sin(OceanWorld::TAU * t)
          OceanWorld.render_humpback_whale(
            x: whale_x, y: whale_y, scale: 0.92,
            swim_phase: OceanWorld::TAU * t,
            color: OceanWorld::SLATE, opacity: 0.38 * fade, blur: 2.8, facing: :left
          )
        end

      far_school = FAR_FISH.map do |f|
        u = (f[:u0] + t) % 1.0
        fx = OceanWorld::Ease.lerp(165.0, -165.0, u)
        fy = f[:lane_y] - 42.0 * (u - 0.5) + f[:amp] * Math.sin(OceanWorld::TAU * u + f[:phase])
        edge_fade = OceanWorld::Ease.smoothstep(OceanWorld::Ease.remap(u, 0.0, 0.08, 0.0, 1.0)) *
                    (1.0 - OceanWorld::Ease.smoothstep(OceanWorld::Ease.remap(u, 0.92, 1.0, 0.0, 1.0)))
        OceanWorld.render_fish_silhouette(
          x: fx, y: fy, length: f[:length], heading_deg: 190.0 + 12.0 * Math.cos(OceanWorld::TAU * u + f[:phase]),
          tail_phase: OceanWorld::TAU * 3.0 * t + f[:phase],
          color: OceanWorld::SLATE, opacity: f[:opacity] * edge_fade * fade
        )
      end

      Studio.compose(upper_wash, lower_depth, whale, far_school)
    end

    def render_foreground(t, boil_idx:, fade: 1.0)
      return Asobi.nothing if fade <= 0.01

      hx, hy = hero_anchor
      near_school = NEAR_FISH.map do |f|
        u = (f[:u0] + t) % 1.0
        fx = OceanWorld::Ease.lerp(170.0, -170.0, u)
        base_curve =
          if f[:stream] == :upper
            -78.0 - 28.0 * Math.sin(Math::PI * u) + f[:offset]
          else
            56.0 + 30.0 * Math.sin(Math::PI * u) + f[:offset]
          end
        fy = base_curve + 10.0 * Math.sin(OceanWorld::TAU * u * 1.5 + f[:phase])

        # Gentle repulsion around hero bell [0, -18] so no fish obscures the hero silhouette.
        dx = fx - hx
        dy = fy - hy
        dist = Math.hypot(dx, dy)
        if dist < 52.0 && dist > 0.1
          push = (52.0 - dist) * 0.85
          fy += (dy >= 0.0 ? push : -push)
        end

        edge_fade = OceanWorld::Ease.smoothstep(OceanWorld::Ease.remap(u, 0.0, 0.08, 0.0, 1.0)) *
                    (1.0 - OceanWorld::Ease.smoothstep(OceanWorld::Ease.remap(u, 0.92, 1.0, 0.0, 1.0)))

        OceanWorld.render_fish_silhouette(
          x: fx, y: fy, length: f[:length],
          heading_deg: 180.0 + (f[:stream] == :upper ? -8.0 : 8.0) * Math.cos(Math::PI * u),
          tail_phase: OceanWorld::TAU * 4.0 * t + f[:phase],
          color: OceanWorld::SEAFOAM_LIGHT, opacity: f[:opacity] * edge_fade * fade
        )
      end

      specks = OceanWorld.render_plankton(SPECKS, t, boil_idx:, opacity_scale: fade)
      Studio.compose(near_school, specks)
    end
  end
end
