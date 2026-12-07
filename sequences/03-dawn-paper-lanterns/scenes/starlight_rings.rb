# frozen_string_literal: true

module DawnPaperLanterns
  # Scene 2 (Pre-Dawn Twilight Indigo): Warm lantern light blossoms into three
  # concentric counter-rotating geometric gold starlight rings with fine dashed
  # orbital arcs, diffraction star spikes, diamond inlays, and pulsing core nodes.
  class StarlightRingsScene < Studio::Sequence::Scene
    TAU = Studio::Ease::TAU

    BG_TWILIGHT     = "#191d36"
    SKY_MID         = "#22284a"
    SKY_INNER       = "#2c335c"
    STAR_COOL       = "#95a2d1"
    FLAME_WHITE     = "#fff8df"
    CANDLE_CREAM    = Studio::Palettes::SUMI_GOLD[0]
    PAPER_GOLD      = Studio::Palettes::SUMI_GOLD[1]
    AMBER_VERMILION = Studio::Palettes::SUMI_GOLD[2]
    LACQUER_DEEP    = Studio::Palettes::SUMI_GOLD[3]
    TERRACOTTA_GLOW = "#d96846"

    def initialize(stage, **)
      super
      @sky_stars = build_sky_stars
    end

    def background = BG_TWILIGHT

    def render(t)
      Studio.compose(
        render_twilight_field(t),
        render_sky_stars(t),
        render_outer_ring(t),
        render_middle_ring(t),
        render_inner_ring(t),
        render_central_star(t)
      )
    end

    private

    def build_sky_stars
      r = rng(:twilight_stars)
      Array.new(26) do |idx|
        # Bias slightly toward the outer twilight corners while allowing faint dust anywhere
        x = r.rand(-168.0..168.0)
        y = r.rand(-168.0..168.0)
        dist = Math.hypot(x, y)
        {
          x:,
          y:,
          radius:     r.rand(0.7..1.45),
          base_alpha: dist > 136.0 ? r.rand(0.38..0.80) : r.rand(0.16..0.40),
          phase:      r.rand(0.0..TAU),
          diamond:    (idx % 5).zero?,
          color:      idx.even? ? CANDLE_CREAM : STAR_COOL
        }
      end
    end

    def render_twilight_field(t)
      breathe = 1.0 + 0.045 * Math.sin(TAU * t)
      Studio.compose(
        circle(162.0).colored(SKY_MID).opacity(0.55),
        circle(114.0).colored(SKY_INNER).opacity(0.42),
        circle(76.0 * breathe).colored(PAPER_GOLD).opacity(0.085),
        circle(42.0 * breathe).colored(CANDLE_CREAM).opacity(0.09)
      )
    end

    def render_sky_stars(t)
      Studio.compose(
        @sky_stars.map do |star|
          twinkle = 0.45 + 0.55 * (0.5 + 0.5 * Math.sin(TAU * t + star[:phase]))
          alpha = star[:base_alpha] * twinkle
          motif = if star[:diamond]
                    Studio::Geometry.diamond(star[:radius] * 1.4).colored(star[:color])
                  else
                    circle(star[:radius]).colored(star[:color])
                  end
          motif.opacity(alpha).move(right: star[:x], down: star[:y])
        end
      )
    end

    # Ring 3 (Outer, r = 132, 12-fold symmetry, CW +30 deg per loop — seam-exact)
    def render_outer_ring(t)
      rot = 30.0 * t
      pulse = 1.0 + 0.11 * Math.sin(TAU * t + 0.8)
      r_main = 132.0
      r_guide = 144.0

      guide = ring(radius: r_guide, thickness: 0.7).colored(CANDLE_CREAM).opacity(0.24)

      arcs = Array.new(12) do |i|
        a0 = i * 30.0 + 5.5
        a1 = i * 30.0 + 24.5
        arc(radius: r_main, from: a0, to: a1).outlined(PAPER_GOLD, width: 1.35).opacity(0.76)
      end

      # 12 delicate starlight glints on the 30-degree vertices
      star_nodes = Array.new(12) do |i|
        theta = TAU * Float(i) / 12.0 - Math::PI / 2.0
        px = r_main * Math.cos(theta)
        py = r_main * Math.sin(theta)
        glint = Studio.compose(
          circle(6.8 * pulse).colored(PAPER_GOLD).opacity(0.16),
          Studio::Geometry.star_spike(7.6 * pulse, 1.15).colored(CANDLE_CREAM),
          Studio::Geometry.star_spike(7.6 * pulse, 1.15).rotate(90).colored(CANDLE_CREAM),
          circle(1.25).colored(FLAME_WHITE)
        )
        glint.move(right: px, down: py)
      end

      # 12 warm amber-vermilion diamonds and outer tick marks at the 15-degree midpoints
      mid_accents = Array.new(12) do |i|
        theta = TAU * (Float(i) + 0.5) / 12.0 - Math::PI / 2.0
        cos_t = Math.cos(theta)
        sin_t = Math.sin(theta)
        tick = world_path(
          [[(r_main + 4.0) * cos_t, (r_main + 4.0) * sin_t],
           [(r_guide - 1.5) * cos_t, (r_guide - 1.5) * sin_t]]
        ).outlined(PAPER_GOLD, width: 0.85).opacity(0.45)

        jewel = Studio.compose(
          Studio::Geometry.diamond(3.4).colored(AMBER_VERMILION).opacity(0.90),
          circle(1.0).colored(CANDLE_CREAM)
        ).move(right: r_main * cos_t, down: r_main * sin_t)

        Studio.compose(tick, jewel)
      end

      Studio.compose(guide, arcs, mid_accents, star_nodes).rotate(rot)
    end

    # Ring 2 (Middle, r = 88, 8-fold symmetry, CCW -45 deg per loop — seam-exact)
    def render_middle_ring(t)
      rot = -45.0 * t
      pulse = 1.0 + 0.13 * Math.sin(TAU * t + 2.2)
      r_main = 88.0
      r_companion = 75.0

      # Inner companion amber dashed ring
      companion_arcs = Array.new(8) do |i|
        a0 = i * 45.0 + 9.0
        a1 = i * 45.0 + 36.0
        arc(radius: r_companion, from: a0, to: a1).outlined(AMBER_VERMILION, width: 1.05).opacity(0.58)
      end

      # Main luminous orbital arcs
      main_arcs = Array.new(8) do |i|
        a0 = i * 45.0 + 9.5
        a1 = i * 45.0 + 35.5
        arc(radius: r_main, from: a0, to: a1).outlined(CANDLE_CREAM, width: 1.5).opacity(0.86)
      end

      # 8 blossoming starlight bursts anchored along the ring
      bursts = Array.new(8) do |i|
        deg = i * 45.0
        theta = TAU * Float(i) / 8.0 - Math::PI / 2.0
        px = r_main * Math.cos(theta)
        py = r_main * Math.sin(theta)
        burst = Studio.compose(
          circle(14.5 * pulse).colored(PAPER_GOLD).opacity(0.17),
          circle(8.2 * pulse).colored(CANDLE_CREAM).opacity(0.24),
          Studio::Geometry.star_spike(7.6 * pulse, 1.15).rotate(45).colored(PAPER_GOLD).opacity(0.85),
          Studio::Geometry.star_spike(7.6 * pulse, 1.15).rotate(-45).colored(PAPER_GOLD).opacity(0.85),
          Studio::Geometry.star_spike(13.8 * pulse, 1.95).colored(CANDLE_CREAM),
          Studio::Geometry.star_spike(13.8 * pulse, 1.95).rotate(90).colored(CANDLE_CREAM),
          Studio::Geometry.diamond(3.1).colored(AMBER_VERMILION),
          circle(1.55 * pulse).colored(FLAME_WHITE)
        )
        burst.rotate(deg).move(right: px, down: py)
      end

      # 8 golden diamond inlays at the 22.5-degree midpoints
      inlays = Array.new(8) do |i|
        theta = TAU * (Float(i) + 0.5) / 8.0 - Math::PI / 2.0
        px = r_main * Math.cos(theta)
        py = r_main * Math.sin(theta)
        Studio.compose(
          Studio::Geometry.diamond(3.3).colored(PAPER_GOLD).opacity(0.92),
          circle(1.1).colored(FLAME_WHITE)
        ).move(right: px, down: py)
      end

      Studio.compose(companion_arcs, main_arcs, inlays, bursts).rotate(rot)
    end

    # Ring 1 (Inner, r = 46, 6-fold symmetry, CW +60 deg per loop — seam-exact)
    def render_inner_ring(t)
      rot = 60.0 * t
      pulse = 1.0 + 0.10 * Math.sin(TAU * t + 4.1)
      r_main = 46.0

      arcs = Array.new(6) do |i|
        a0 = i * 60.0 + 10.0
        a1 = i * 60.0 + 50.0
        arc(radius: r_main, from: a0, to: a1).outlined(PAPER_GOLD, width: 1.4).opacity(0.88)
      end

      # 6 radiating geometric blossom rays (echoing lantern light unfurling outward)
      rays = Array.new(6) do |i|
        deg = i * 60.0 + 30.0
        theta = deg * Math::PI / 180.0 - Math::PI / 2.0
        px = r_main * Math.cos(theta)
        py = r_main * Math.sin(theta)
        ray = Studio.compose(
          Studio::Geometry.star_spike(16.0 * pulse, 3.2).colored(PAPER_GOLD).opacity(0.82),
          Studio::Geometry.star_spike(11.0 * pulse, 1.5).colored(CANDLE_CREAM).opacity(0.92)
        )
        ray.rotate(deg + 90.0).move(right: px, down: py)
      end

      # 6 warm glowing core-ring lantern nodes
      nodes = Array.new(6) do |i|
        theta = TAU * Float(i) / 6.0 - Math::PI / 2.0
        px = r_main * Math.cos(theta)
        py = r_main * Math.sin(theta)
        Studio.compose(
          circle(8.2 * pulse).colored(PAPER_GOLD).opacity(0.20),
          circle(4.2).colored(AMBER_VERMILION),
          circle(2.4 * pulse).colored(CANDLE_CREAM),
          circle(1.2).colored(FLAME_WHITE)
        ).move(right: px, down: py)
      end

      Studio.compose(arcs, rays, nodes).rotate(rot)
    end

    # Central Dawn Star Emblem (counter-rotating 4-fold stars + pulsing core jewel)
    def render_central_star(t)
      pulse = 1.0 + 0.09 * Math.sin(TAU * t)
      rot_cw = 90.0 * t
      rot_ccw = -90.0 * t

      halo = Studio.compose(
        circle(34.0 * pulse).colored(PAPER_GOLD).opacity(0.16),
        circle(20.0 * pulse).colored(CANDLE_CREAM).opacity(0.26),
        ring(radius: 22.0, thickness: 0.9).colored(CANDLE_CREAM).opacity(0.52)
      )

      terracotta_ring = Studio.compose(
        ring(radius: 29.0 * pulse, thickness: 5.0).colored(TERRACOTTA_GLOW).opacity(0.09),
        ring(radius: 29.0 * pulse, thickness: 2.0).colored(TERRACOTTA_GLOW).opacity(0.18),
        ring(radius: 29.0 * pulse, thickness: 0.8).colored(TERRACOTTA_GLOW).opacity(0.30)
      )

      # Secondary diagonal gold 4-point star (CW 90 deg = exact 4-fold loop)
      gold_cross = Studio.compose(
        Studio::Geometry.star_spike(17.5 * pulse, 2.5).colored(PAPER_GOLD),
        Studio::Geometry.star_spike(17.5 * pulse, 2.5).rotate(90).colored(PAPER_GOLD)
      ).rotate(45.0 + rot_cw)

      # Primary luminous cream 4-point star (CCW 90 deg = exact 4-fold loop)
      cream_cross = Studio.compose(
        Studio::Geometry.star_spike(25.0 * pulse, 3.3).colored(CANDLE_CREAM),
        Studio::Geometry.star_spike(25.0 * pulse, 3.3).rotate(90).colored(CANDLE_CREAM)
      ).rotate(rot_ccw)

      # Layered warm lantern-heart medallion at origin
      medallion = Studio.compose(
        Studio::Geometry.diamond(7.4).colored(LACQUER_DEEP),
        Studio::Geometry.diamond(5.8).colored(AMBER_VERMILION),
        Studio::Geometry.diamond(3.6 * pulse).colored(PAPER_GOLD),
        circle(2.2 * pulse).colored(FLAME_WHITE)
      )

      Studio.compose(halo, terracotta_ring, gold_cross, cream_cross, medallion)
    end
  end
end
