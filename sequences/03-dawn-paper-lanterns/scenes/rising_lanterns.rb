# frozen_string_literal: true

module DawnPaperLanterns
  # Scene 1 (Deep Indigo Ink): Nine layered flat 2D paper lanterns across three
  # depth planes drifting steadily upward with seamless vertical wrapping, gentle
  # sine breeze sway, soft translucent candle halos, and distant twinkling stars.
  class RisingLanternsScene < Studio::Sequence::Scene
    TAU = Studio::Ease::TAU

    BG_INDIGO       = "#0e1326"
    HORIZON_HAZE    = "#1b2140"
    TWILIGHT_MIST   = "#272e52"
    STAR_COOL       = "#9aa7d6"
    FLAME_WHITE     = "#fff8df"
    CANDLE_CREAM    = Studio::Palettes::SUMI_GOLD[0]
    PAPER_GOLD      = Studio::Palettes::SUMI_GOLD[1]
    AMBER_VERMILION = Studio::Palettes::SUMI_GOLD[2]
    LACQUER_DEEP    = Studio::Palettes::SUMI_GOLD[3]
    TERRACOTTA_GLOW = "#d96846"
    CAP_DARK        = "#4a221d"

    TONE_COLORS = {
      hero:      "#d96c34",
      amber:     AMBER_VERMILION,
      gold:      "#d99a42",
      vermilion: "#bd4e2a"
    }.freeze

    # Art-directed constellation coordinates targeted for the poster frame (t = 0.25),
    # ordered back-to-front across far, mid, and near/hero depth layers.
    LANTERN_SPECS = [
      # Far layer (smaller, softer, slightly shorter vertical wrap for subtle parallax)
      { px: -128.0, py: -92.0,  scale: 0.54, opacity: 0.68, wrap_h: 400.0, sway: 5.5, phase: 0.15, tone: :gold },
      { px: -22.0,  py: -136.0, scale: 0.50, opacity: 0.64, wrap_h: 400.0, sway: 4.5, phase: 0.62, tone: :amber },
      { px: 130.0,  py: -52.0,  scale: 0.58, opacity: 0.72, wrap_h: 400.0, sway: 6.0, phase: 0.84, tone: :gold },
      # Mid layer
      { px: -90.0,  py: 42.0,   scale: 0.82, opacity: 0.88, wrap_h: 430.0, sway: 8.0, phase: 0.31, tone: :amber },
      { px: 86.0,   py: -82.0,  scale: 0.86, opacity: 0.90, wrap_h: 430.0, sway: 7.5, phase: 0.74, tone: :gold },
      { px: 114.0,  py: 86.0,   scale: 0.78, opacity: 0.86, wrap_h: 430.0, sway: 8.5, phase: 0.08, tone: :vermilion },
      # Near / hero foreground layer
      { px: -24.0,  py: -20.0,  scale: 1.20, opacity: 1.00, wrap_h: 460.0, sway: 10.5, phase: 0.45, tone: :hero },
      { px: 48.0,   py: 44.0,   scale: 1.04, opacity: 0.98, wrap_h: 460.0, sway: 9.5,  phase: 0.92, tone: :amber },
      { px: -16.0,  py: 128.0,  scale: 0.98, opacity: 0.96, wrap_h: 460.0, sway: 9.0,  phase: 0.22, tone: :gold }
    ].freeze

    POSTER_T = 0.25

    def initialize(stage, **)
      super
      @stars = build_stars
      @embers = build_embers
      @lanterns = build_lanterns
    end

    def background = BG_INDIGO

    def render(t)
      Studio.compose(
        render_sky_glow(t),
        render_stars(t),
        render_embers(t),
        render_lanterns(t)
      )
    end

    private

    def build_stars
      r = rng(:night_stars)
      Array.new(28) do |idx|
        {
          x:          r.rand(-170.0..170.0),
          y:          r.rand(-170.0..125.0),
          radius:     r.rand(0.75..1.55),
          base_alpha: r.rand(0.28..0.72),
          phase:      r.rand(0.0..TAU),
          glint:      (idx % 6).zero?,
          color:      idx.even? ? CANDLE_CREAM : STAR_COOL
        }
      end
    end

    def build_embers
      r = rng(:rising_embers)
      Array.new(16) do
        {
          base_x: r.rand(-162.0..162.0),
          base_y: r.rand(-200.0..200.0),
          radius: r.rand(0.9..1.8),
          sway:   r.rand(5.0..14.0),
          phase:  r.rand(0.0..TAU),
          alpha:  r.rand(0.22..0.55)
        }
      end
    end

    def build_lanterns
      LANTERN_SPECS.each_with_index.map do |spec, idx|
        top_bound = -spec[:wrap_h] / 2.0
        # Back-solve base_y from poster_y so the art-directed layout lands cleanly at t = 0.25.
        base_y = top_bound + ((spec[:py] - top_bound + POSTER_T * spec[:wrap_h]) % spec[:wrap_h])
        spec.merge(
          id:            idx,
          top_bound:,
          base_y:,
          sway_phase:    spec[:phase] * TAU,
          flicker_phase: ((spec[:phase] * 1.7 + idx * 0.23) % 1.0) * TAU
        )
      end
    end

    def render_sky_glow(t)
      breathe = 1.0 + 0.03 * Math.sin(TAU * t)
      Studio.compose(
        ellipse(440.0, 210.0).colored(HORIZON_HAZE).opacity(0.52).move(down: 152.0),
        ellipse(310.0, 128.0).colored(TWILIGHT_MIST).opacity(0.32).move(down: 166.0),
        ellipse(250.0 * breathe, 78.0 * breathe).colored(PAPER_GOLD).opacity(0.055).move(down: 178.0)
      )
    end

    def render_stars(t)
      Studio.compose(
        @stars.map do |star|
          twinkle = 0.42 + 0.58 * (0.5 + 0.5 * Math.sin(TAU * t + star[:phase]))
          alpha = star[:base_alpha] * twinkle
          shape = if star[:glint]
                    len = star[:radius] * 3.1
                    thick = star[:radius] * 0.52
                    Studio.compose(
                      Studio::Geometry.star_spike(len, thick).colored(star[:color]),
                      Studio::Geometry.star_spike(len, thick).rotate(90).colored(star[:color])
                    )
                  else
                    circle(star[:radius]).colored(star[:color])
                  end
          shape.opacity(alpha).move(right: star[:x], down: star[:y])
        end
      )
    end

    def render_embers(t)
      wrap_h = 400.0
      top_bound = -200.0
      Studio.compose(
        @embers.map do |ember|
          y = top_bound + ((ember[:base_y] - top_bound - wrap_h * t) % wrap_h)
          x = ember[:base_x] + ember[:sway] * Math.sin(TAU * t + ember[:phase])
          pulse = 0.6 + 0.4 * Math.sin(TAU * 2.0 * t + ember[:phase])
          circle(ember[:radius]).colored(PAPER_GOLD).opacity(ember[:alpha] * pulse).move(right: x, down: y)
        end
      )
    end

    def render_lanterns(t)
      Studio.compose(@lanterns.map { |lantern| render_lantern(lantern, t) })
    end

    def render_lantern(lantern, t)
      wrap_h = lantern[:wrap_h]
      top_bound = lantern[:top_bound]
      y = top_bound + ((lantern[:base_y] - top_bound - wrap_h * t) % wrap_h)

      angle = TAU * t + lantern[:sway_phase]
      x = lantern[:px] + lantern[:sway] * Math.sin(angle)
      # Couple tilt gently to horizontal breeze velocity so each lantern leans naturally.
      tilt = 3.8 * Math.cos(angle)
      tassel_swing = -4.2 * Math.cos(angle)
      flicker = 1.0 + 0.055 * Math.sin(TAU * 2.0 * t + lantern[:flicker_phase])

      body_color = TONE_COLORS.fetch(lantern[:tone])
      pic = build_lantern_motif(
        body_color:,
        flicker:,
        tassel_swing:,
        hero: lantern[:tone] == :hero
      )
      pic = pic.scale(lantern[:scale]) if (lantern[:scale] - 1.0).abs > 1e-4
      pic = pic.rotate(tilt).move(right: x, down: y)
      lantern[:opacity] < 0.995 ? pic.opacity(lantern[:opacity]) : pic
    end

    def build_lantern_motif(body_color:, flicker:, tassel_swing:, hero: false)
      # Soft translucent candle halos layered behind the paper body
      halo = Studio.compose(
        circle(44.0 * flicker).colored(PAPER_GOLD).opacity(0.065),
        circle(29.0 * flicker).colored(PAPER_GOLD).opacity(0.11),
        circle(18.5 * flicker).colored(CANDLE_CREAM).opacity(0.16)
      )

      terracotta_ring = if hero
                          Studio.compose(
                            ring(radius: 31.5 * flicker, thickness: 5.5).colored(TERRACOTTA_GLOW).opacity(0.08),
                            ring(radius: 31.5 * flicker, thickness: 2.2).colored(TERRACOTTA_GLOW).opacity(0.16),
                            ring(radius: 31.5 * flicker, thickness: 0.9).colored(TERRACOTTA_GLOW).opacity(0.28)
                          )
                        end

      # Handcrafted tapered paper lantern silhouette in local coordinates centered at [0, 0]
      body_pts = [
        [0.0, -18.2],
        [10.2, -16.8],
        [14.8, -8.5],
        [14.6, 2.5],
        [11.8, 12.2],
        [8.6, 17.5],
        [-8.6, 17.5],
        [-11.8, 12.2],
        [-14.6, 2.5],
        [-14.8, -8.5],
        [-10.2, -16.8]
      ]
      outer_shell = world_path(body_pts, smooth: true, closed: true).colored(body_color)

      # Translucent glowing paper interior and candle core
      paper_glow = Studio.compose(
        ellipse(21.5, 25.0).colored(PAPER_GOLD).opacity(0.76).move(down: 2.2),
        ellipse(13.2 * flicker, 16.0 * flicker).colored(CANDLE_CREAM).opacity(0.88).move(down: 6.2),
        circle(4.6 * flicker).colored(FLAME_WHITE).opacity(0.95).move(down: 8.6)
      )

      # Subtle curved horizontal bamboo ribs across the lantern paper
      ribs = Studio.compose(
        world_path([[-13.2, -8.8], [0.0, -6.8], [13.2, -8.8]], smooth: true)
          .outlined(LACQUER_DEEP, width: 0.7).opacity(0.28),
        world_path([[-14.2, 0.2], [0.0, 2.4], [14.2, 0.2]], smooth: true)
          .outlined(LACQUER_DEEP, width: 0.7).opacity(0.26),
        world_path([[-11.6, 9.4], [0.0, 11.4], [11.6, 9.4]], smooth: true)
          .outlined(LACQUER_DEEP, width: 0.65).opacity(0.24)
      )

      # Top lacquer cap + hanging loop, and lit bottom aperture rim
      fittings = Studio.compose(
        ring(radius: 2.2, thickness: 0.75).colored(PAPER_GOLD).opacity(0.75).move(up: 20.4),
        Studio::Geometry.pill(16.0, 3.0).colored(CAP_DARK).move(up: 18.2),
        Studio::Geometry.pill(17.2, 2.6).colored(LACQUER_DEEP).move(down: 17.8),
        ellipse(10.8, 2.0).colored(CANDLE_CREAM).opacity(0.72).move(down: 16.8)
      )

      # Delicate trailing gold cord & vermilion diamond tassel
      tassel = Studio.compose(
        world_path([[0.0, 19.0], [tassel_swing * 0.45, 23.6], [tassel_swing, 28.4]], smooth: true)
          .outlined(PAPER_GOLD, width: 0.85).opacity(0.68),
        Studio::Geometry.diamond(2.2).colored(AMBER_VERMILION).opacity(0.85)
          .move(right: tassel_swing, down: 29.8),
        circle(0.95).colored(CANDLE_CREAM).opacity(0.85)
          .move(right: tassel_swing, down: 29.8)
      )

      Studio.compose(halo, terracotta_ring, tassel, outer_shell, paper_glow, ribs, fittings)
    end
  end
end
