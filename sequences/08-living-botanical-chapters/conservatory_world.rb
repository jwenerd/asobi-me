# frozen_string_literal: true

require_relative "../../lib/studio"

module LivingBotanicalChapters
  # Shared Ligne Claire + Energy Rings conservatory sanctuary rendered across
  # all four chapters and stateful `BreathBridge` transitions.
  #
  # Logical `:reel` canvas is `[270, 480]` (`x` in `-135..135`, `y` in `-240..240`).
  # Hero midground arch, hanging vines, flanking ferns, and mirror water-lily basin
  # sit inside Instagram Reel safe zones (`x` in `-105..105`, `y` in `-180..150`);
  # the foreground framing arch and corner fronds bleed to the outer canvas edges.
  module ConservatoryWorld
    Ease = Studio::Ease
    Color = Studio::Color
    Geom = Studio::Geometry
    TAU = Ease::TAU

    PALETTES = {
      morning_mist: {
        bg:          "#1B4954",
        ink:         "#102B33",
        glass:       "#25616E",
        glass_lit:   "#347B8A",
        vine:        "#2ECC9B",
        vine_hi:     "#4CE0B3",
        lily:        "#7C5CBF",
        lily_center: "#D4B8FF",
        mist:        "#5CC8D7",
        beam:        "#A8FFD6",
        ring:        "#A8FFD6",
        ring_alt:    "#5CC8D7",
        seed:        "#A8FFD6",
        shadow:      "#143640",
        basin:       "#153C46",
        basin_rim:   "#2A6B78"
      }.freeze,
      sunbreak:     {
        bg:          "#F5C77E",
        ink:         "#233B6E",
        glass:       "#D9A45B",
        glass_lit:   "#FFE8A3",
        vine:        "#18A558",
        vine_hi:     "#2ECC71",
        lily:        "#FF6B6B",
        lily_center: "#FFF066",
        mist:        "#FFE8A3",
        beam:        "#FFF066",
        ring:        "#FFF066",
        ring_alt:    "#FF6B6B",
        seed:        "#FFF066",
        shadow:      "#C78A40",
        basin:       "#3B7A9E",
        basin_rim:   "#E8B86B"
      }.freeze,
      golden_wind:  {
        bg:          "#F27D42",
        ink:         "#3B1C4A",
        glass:       "#D96832",
        glass_lit:   "#FF9E5E",
        vine:        "#0F7173",
        vine_hi:     "#1E9B94",
        lily:        "#E83F6F",
        lily_center: "#FFBE0B",
        mist:        "#FF9E5E",
        beam:        "#FFBE0B",
        ring:        "#4CC9F0",
        ring_alt:    "#FFBE0B",
        seed:        "#FFBE0B",
        shadow:      "#B84A27",
        basin:       "#5A2A5E",
        basin_rim:   "#D96832"
      }.freeze,
      starlit_dew:  {
        bg:          "#141842",
        ink:         "#090B24",
        glass:       "#1E245E",
        glass_lit:   "#2C347D",
        vine:        "#2D2A5E",
        vine_hi:     "#3E3578",
        lily:        "#6D59A8",
        lily_center: "#38F9D7",
        mist:        "#38F9D7",
        beam:        "#C77DFF",
        ring:        "#38F9D7",
        ring_alt:    "#C77DFF",
        seed:        "#38F9D7",
        shadow:      "#0C0F2E",
        basin:       "#0D1133",
        basin_rim:   "#262D6B"
      }.freeze
    }.freeze

    # Anchored hanging vine definitions along the midground arch inner curve.
    VINES = [
      { anchor_x: -76.0, anchor_y: -116.0, length: 132.0, leaves: 6, phase: 0.05 },
      { anchor_x: -50.0, anchor_y: -146.0, length: 164.0, leaves: 7, phase: 0.22 },
      { anchor_x: -22.0, anchor_y: -162.0, length: 118.0, leaves: 5, phase: 0.39 },
      { anchor_x: 22.0,  anchor_y: -162.0, length: 122.0, leaves: 5, phase: 0.56 },
      { anchor_x: 50.0,  anchor_y: -146.0, length: 160.0, leaves: 7, phase: 0.73 },
      { anchor_x: 76.0,  anchor_y: -116.0, length: 128.0, leaves: 6, phase: 0.90 }
    ].freeze

    # Flanking fern / fiddlehead anchors framing the mirror basin.
    FERNS = [
      { x: -86.0, y: 112.0, dir: 1.0,  length: 84.0, angle: -64.0, phase: 0.12 },
      { x: -94.0, y: 84.0,  dir: 1.0,  length: 68.0, angle: -42.0, phase: 0.28 },
      { x: -78.0, y: 128.0, dir: 1.0,  length: 58.0, angle: -24.0, phase: 0.44 },
      { x: 86.0,  y: 112.0, dir: -1.0, length: 84.0, angle: -64.0, phase: 0.58 },
      { x: 94.0,  y: 84.0,  dir: -1.0, length: 68.0, angle: -42.0, phase: 0.74 },
      { x: 78.0,  y: 128.0, dir: -1.0, length: 58.0, angle: -24.0, phase: 0.88 }
    ].freeze

    # Hero floating water lilies inside the mirror basin (centered at y = 126).
    LILIES = [
      { x: -42.0, y: 129.0, scale: 0.84, phase: 0.18, pad_angle: -18.0 },
      { x: 0.0,   y: 122.0, scale: 1.08, phase: 0.00, pad_angle: 12.0 },
      { x: 43.0,  y: 128.0, scale: 0.86, phase: 0.42, pad_angle: 26.0 }
    ].freeze

    BASIN_CY = 126.0
    BASIN_W = 172.0
    BASIN_H = 50.0
    SIDES = [-1.0, 1.0].freeze

    SCALAR_KEYS = %i[
      t mist_alpha beam_alpha beam_t wind_amp unfurl bud_open
      star_alpha spore_alpha dew_drop_w glints_alpha
      mist_ring_w solar_ring_w wind_ring_w dew_ring_w
      bg_scale mid_scale fg_scale
    ].freeze

    module_function

    def base_state(palette_key, t:, **overrides)
      {
        palette:      PALETTES.fetch(palette_key),
        t:            Float(t) % 1.0,
        mist_alpha:   0.0,
        beam_alpha:   0.0,
        beam_t:       0.5,
        wind_amp:     0.08,
        unfurl:       0.5,
        bud_open:     0.5,
        star_alpha:   0.0,
        spore_alpha:  0.0,
        dew_drop_w:   0.0,
        glints_alpha: 0.0,
        mist_ring_w:  0.0,
        solar_ring_w: 0.0,
        wind_ring_w:  0.0,
        dew_ring_w:   0.0,
        bg_scale:     1.0,
        mid_scale:    1.0,
        fg_scale:     1.0
      }.merge(overrides)
    end

    def interpolate_palette(pal_a, pal_b, u)
      pal_a.each_with_object({}) do |(key, hex_a), out|
        out[key] = Color.lerp(hex_a, pal_b.fetch(key), u, space: :oklab)
      end
    end

    def interpolate_state(state_a, state_b, u, breath_peak: 1.04)
      eased = Ease.in_out_cubic(u)
      breath = Math.sin(Math::PI * Ease.clamp(u))
      peak_delta = Float(breath_peak) - 1.0

      merged = {
        palette: interpolate_palette(state_a[:palette], state_b[:palette], eased)
      }
      SCALAR_KEYS.each do |key|
        merged[key] = Ease.lerp(state_a[key], state_b[key], eased)
      end

      # Unwrap cyclic phase forward so flora and particles never walk backwards across bridges.
      t_a = Float(state_a[:t])
      t_b = Float(state_b[:t])
      t_b += 1.0 if t_b < t_a
      merged[:t] = (t_a + (t_b - t_a) * u) % 1.0

      # 3-plane camera breath: swells smoothly at u = 0.5 and settles at exact 1.00x at u = 0 and u = 1.
      merged[:bg_scale]  = 1.0 + peak_delta * 0.25 * breath
      merged[:mid_scale] = 1.0 + peak_delta * 1.00 * breath
      merged[:fg_scale]  = 1.0 + peak_delta * 1.90 * breath
      merged
    end

    # Deterministic shared prop positions seeded from `stage.rng(:living_botanical_world)`.
    def shared_props(stage)
      rng = stage.rng(:living_botanical_world)
      stars = Array.new(26) do |idx|
        {
          x:     rng.rand(-102.0..102.0),
          y:     rng.rand(-192.0..-28.0),
          size:  rng.rand(2.4..5.4),
          phase: rng.rand(0.0..1.0),
          freq:  [1, 2, 3][idx % 3]
        }
      end
      pollen = Array.new(22) do
        {
          x:     rng.rand(-95.0..95.0),
          y:     rng.rand(-160.0..110.0),
          r:     rng.rand(1.1..2.3),
          phase: rng.rand(0.0..1.0),
          drift: rng.rand(10.0..24.0)
        }
      end
      seeds = Array.new(12) do |idx|
        {
          base_y: -110.0 + idx * 18.5 + rng.rand(-6.0..6.0),
          phase:  (idx.to_f / 12.0 + rng.rand(-0.04..0.04)) % 1.0,
          amp:    rng.rand(6.0..14.0),
          size:   rng.rand(2.2..3.6),
          ring:   idx.even?
        }
      end
      spores = Array.new(14) do |idx|
        {
          x:      rng.rand(-86.0..86.0),
          base_y: rng.rand(-125.0..95.0),
          phase:  (idx.to_f / 14.0 + rng.rand(-0.05..0.05)) % 1.0,
          r:      rng.rand(1.6..2.8),
          alt:    idx.odd?
        }
      end
      { stars:, pollen:, seeds:, spores: }
    end

    def render_world(state, stage:)
      props = shared_props(stage)
      pal = state[:palette]

      bg_plane = build_background_vault(state, pal, props)
      bg_plane = bg_plane.scale(state[:bg_scale]) if (state[:bg_scale] - 1.0).abs > 1e-4

      atmosphere = build_mid_back_atmosphere(state, pal, props)

      mid_plane = Studio.compose(
        build_midground_arch(state, pal),
        build_hanging_vines(state, pal),
        build_flanking_ferns(state, pal),
        build_mirror_basin(state, pal),
        build_water_lilies(state, pal)
      )
      mid_plane = mid_plane.scale(state[:mid_scale]) if (state[:mid_scale] - 1.0).abs > 1e-4

      energy_layer = build_energy_rings_and_particles(state, pal, props)

      fg_plane = build_foreground_arch(state, pal)
      fg_plane = fg_plane.scale(state[:fg_scale]) if (state[:fg_scale] - 1.0).abs > 1e-4

      Studio.compose(bg_plane, atmosphere, mid_plane, energy_layer, fg_plane)
    end

    # --- Plane 1: Background Vault (Atmospheric Plane, 0.8px hairline mullions) ---

    def build_background_vault(state, pal, props)
      t = state[:t]
      beam_center_x = Ease.lerp(-140.0, 145.0, state[:beam_t])
      panes = []

      # 5 vertical columns x 5 tiered dome rows forming a crisp cathedral mosaic
      col_edges = [-110.0, -66.0, -22.0, 22.0, 66.0, 110.0]
      row_edges = [-204.0, -142.0, -76.0, -8.0, 62.0, 134.0]

      (0...5).each do |row|
        y0 = row_edges[row]
        y1 = row_edges[row + 1]
        cy = (y0 + y1) * 0.5
        (0...5).each do |col|
          x0 = col_edges[col]
          x1 = col_edges[col + 1]
          cx = (x0 + x1) * 0.5

          # Trim outer top corners so panes follow the cathedral arch silhouette
          next if row.zero? && (col.zero? || col == 4)

          # Diagonal beam intersection test in :sunbreak (upper-left to lower-right)
          beam_x_at_y = beam_center_x + (cy + 80.0) * 0.42
          dist_to_beam = (cx - beam_x_at_y).abs
          beam_hit = state[:beam_alpha] > 0.05 ? Ease.clamp(1.0 - dist_to_beam / 58.0) * state[:beam_alpha] : 0.0

          # Dusk light band sweep in :golden_wind
          wind_band = if state[:wind_ring_w] > 0.05
                        band_wave = 0.5 + 0.5 * Math.sin(TAU * t - cx * 0.022 + cy * 0.012)
                        (band_wave**2) * state[:wind_ring_w] * 0.65
                      else
                        0.0
                      end

          lit_mix = Ease.clamp(beam_hit + wind_band)
          pane_fill = lit_mix > 0.02 ? Color.lerp(pal[:glass], pal[:glass_lit], lit_mix, space: :oklab) : pal[:glass]

          pane_pts = [
            [x0 + 2.5, y0 + 2.5],
            [x1 - 2.5, y0 + 2.5],
            [x1 - 2.5, y1 - 2.5],
            [x0 + 2.5, y1 - 2.5]
          ]
          panes << Geom.world_path(pane_pts, closed: true)
                     .colored(pane_fill)
                     .stroke(pal[:ink], width: 0.8)
                     .opacity(0.72)
        end
      end

      # Concentric hairline cathedral vault ribs in the background plane
      vault_ribs = [
        arch_ribbon_points(rx: 108.0, top_y: -198.0, base_y: 165.0),
        arch_ribbon_points(rx: 82.0,  top_y: -176.0, base_y: 165.0),
        arch_ribbon_points(rx: 50.0,  top_y: -158.0, base_y: 165.0)
      ].map do |pts|
        Geom.world_path(pts, smooth: true).outlined(pal[:ink], width: 0.85).opacity(0.65)
      end

      # Twinkling geometric stars visible behind/through the upper vault in :starlit_dew
      stars_art = if state[:star_alpha] > 0.02
                    props[:stars].map do |st|
                      twinkle = 0.35 + 0.65 * (0.5 + 0.5 * Math.sin(TAU * (t * st[:freq] + st[:phase])))
                      op = twinkle * state[:star_alpha]
                      col = st[:freq] == 2 ? pal[:ring_alt] : pal[:ring]
                      s = st[:size] * (0.78 + 0.28 * twinkle)
                      spike = Geom.star_spike(s, s * 0.24) + Geom.star_spike(s, s * 0.24).rotate(90)
                      spike.colored(col).opacity(op).move(right: st[:x], down: st[:y])
                    end
                  else
                    []
                  end

      Studio.compose(*panes, *vault_ribs, *stars_art)
    end

    # --- Layer 2: Atmospheric Mid-Back (Mist Ribbons, Volumetric Beams, Wind Streams) ---

    def build_mid_back_atmosphere(state, pal, props)
      t = state[:t]
      layers = []

      # Horizontal mist ribbons in :morning_mist (prime-ratio drift speeds)
      if state[:mist_alpha] > 0.01
        ribbon_specs = [
          { y: -88.0, w: 184.0, h: 16.0, speed: 1, phase: 0.10, op: 0.22 },
          { y: -22.0, w: 210.0, h: 20.0, speed: 2, phase: 0.38, op: 0.18 },
          { y: 42.0,  w: 196.0, h: 18.0, speed: 1, phase: 0.67, op: 0.24 },
          { y: 94.0,  w: 170.0, h: 15.0, speed: 2, phase: 0.85, op: 0.26 }
        ]
        ribbon_specs.each do |spec|
          dx = Math.sin(TAU * (t * spec[:speed] + spec[:phase])) * 26.0
          dy = Math.cos(TAU * (t + spec[:phase])) * 3.5
          layers << Geom.pill(spec[:w], spec[:h])
                      .colored(pal[:mist])
                      .opacity(spec[:op] * state[:mist_alpha])
                      .move(right: dx, down: spec[:y] + dy)
        end
      end

      # Two crisp diagonal volumetric sunbeams + beam-lit pollen motes in :sunbreak
      if state[:beam_alpha] > 0.01
        beam_shift = Ease.lerp(-125.0, 125.0, state[:beam_t])
        beam_defs = [
          { offset: -28.0, half_w: 22.0, op: 0.22 },
          { offset: 30.0,  half_w: 14.0, op: 0.17 }
        ]
        beam_defs.each do |bd|
          x_top = beam_shift + bd[:offset] - 58.0
          x_bot = beam_shift + bd[:offset] + 74.0
          pts = [
            [x_top - bd[:half_w], -230.0],
            [x_top + bd[:half_w], -230.0],
            [x_bot + bd[:half_w] * 1.45, 190.0],
            [x_bot - bd[:half_w] * 1.45, 190.0]
          ]
          layers << Geom.world_path(pts, closed: true)
                      .colored(pal[:beam])
                      .opacity(bd[:op] * state[:beam_alpha])
        end

        props[:pollen].each do |mote|
          px = mote[:x] + Math.sin(TAU * (t + mote[:phase])) * 8.0
          py = mote[:y] + Math.cos(TAU * (t + mote[:phase])) * 6.0
          # Visible only when intersecting either diagonal shaft
          beam_center = beam_shift + (py + 20.0) * 0.31
          dist = [(px - (beam_center - 28.0)).abs, (px - (beam_center + 30.0)).abs].min
          vis = Ease.clamp(1.0 - dist / 26.0) * state[:beam_alpha]
          next if vis < 0.08

          layers << Asobi.circle(mote[:r])
                      .colored(pal[:beam])
                      .opacity(vis * 0.92)
                      .move(right: px, down: py)
        end
      end

      # Horizontal golden wind air streams in :golden_wind
      if state[:wind_ring_w] > 0.02
        [-105.0, -35.0, 32.0, 86.0].each_with_index do |sy, idx|
          prog = (t + idx * 0.27) % 1.0
          sx = Ease.lerp(-145.0, 145.0, prog)
          env = Math.sin(Math::PI * prog)
          pts = (0..10).map do |step|
            frac = step / 10.0
            px = sx + (frac - 0.5) * 92.0
            py = sy + Math.sin(frac * Math::PI * 2.0 + TAU * t) * 4.5 - frac * 8.0
            [px, py]
          end
          layers << Geom.world_path(pts, smooth: true)
                      .outlined(pal[:beam], width: 1.1)
                      .opacity(0.32 * env * state[:wind_ring_w])
        end
      end

      Studio.compose(*layers)
    end

    # --- Plane 2: Midground Sanctuary (Hero Plane, 1.4px colored ink) ---

    def build_midground_arch(state, pal)
      t = state[:t]
      outer_pts = arch_ribbon_points(rx: 102.0, top_y: -174.0, base_y: 158.0)
      inner_pts = arch_ribbon_points(rx: 92.0,  top_y: -164.0, base_y: 158.0)
      frame_poly = outer_pts + inner_pts.reverse

      shadow = Geom.world_path(frame_poly, closed: true)
                 .colored(pal[:shadow])
                 .opacity(0.55)
                 .move(right: 3.5, down: 3.0)

      arch_body = Geom.world_path(frame_poly, closed: true)
                    .colored(pal[:basin_rim])
                    .stroke(pal[:ink], width: 1.4)

      # Horizontal transom & keystone ornament at arch crown
      keystone = Geom.diamond(7.5)
                   .colored(pal[:glass_lit])
                   .stroke(pal[:ink], width: 1.3)
                   .move(up: 169.0)

      # Specular white-gold glint gliding along inner arch curve in :sunbreak
      glint_art = if state[:beam_alpha] > 0.05
                    glint_frac = 0.18 + 0.64 * ((t + 0.15) % 1.0)
                    gx, gy = Geom.sample_polyline(inner_pts, glint_frac)
                    spark = Geom.star_spike(8.0, 1.8) + Geom.star_spike(8.0, 1.8).rotate(90)
                    spark.colored("#FFFFFF").opacity(0.88 * state[:beam_alpha]).move(right: gx, down: gy)
                  else
                    Asobi.nothing
                  end

      Studio.compose(shadow, arch_body, keystone, glint_art)
    end

    def build_hanging_vines(state, pal)
      t = state[:t]
      wind = state[:wind_amp]
      items = []

      VINES.each do |vine|
        ax = vine[:anchor_x]
        ay = vine[:anchor_y]
        len = vine[:length]

        # Traveling horizontal delay wave: sin(2*pi*t - x * 0.025)
        wave_primary = Math.sin(TAU * t - ax * 0.025 + vine[:phase] * 0.6)
        wave_second  = Math.sin(TAU * 2.0 * t - ax * 0.035 + vine[:phase] * 1.4)
        lean_bias = wind * 26.0
        sway_x = lean_bias + wave_primary * (4.0 + wind * 22.0) + wave_second * (wind * 5.0)

        spine = (0..10).map do |i|
          s = i / 10.0
          curve = s * s
          px = ax + sway_x * curve + Math.sin(s * Math::PI * 1.5 + TAU * t) * (1.8 + wind * 3.5) * s
          py = ay + len * s - (sway_x.abs * 0.12) * curve
          [px, py]
        end

        items << Geom.world_path(spine, smooth: true)
                   .outlined(pal[:shadow], width: 2.2)
                   .opacity(0.38)
                   .move(right: 2.2, down: 2.2)

        items << Geom.world_path(spine, smooth: true)
                   .outlined(pal[:ink], width: 1.45)

        # Paired flat Ligne Claire leaves along the vine
        vine[:leaves].times do |l_idx|
          frac = 0.20 + (l_idx.to_f / vine[:leaves]) * 0.76
          lx, ly = Geom.sample_polyline(spine, frac)
          side = l_idx.even? ? -1.0 : 1.0
          leaf_flutter = Math.sin(TAU * 2.0 * t - lx * 0.04 + l_idx * 0.9) * (4.0 + wind * 16.0)
          leaf_angle = side * (36.0 - wind * 14.0) + wind * 24.0 + leaf_flutter
          leaf_scale = (0.72 + 0.34 * (1.0 - frac * 0.45))
          fill = l_idx.even? ? pal[:vine] : pal[:vine_hi]

          leaf = Asobi.ellipse(10.5 * leaf_scale, 5.2 * leaf_scale)
                   .colored(fill)
                   .stroke(pal[:ink], width: 1.1)
                   .rotate(leaf_angle)
                   .move(right: lx + side * 4.2 * leaf_scale, down: ly + 1.5)
          items << leaf
        end
      end

      Studio.compose(*items)
    end

    def build_flanking_ferns(state, pal)
      t = state[:t]
      wind = state[:wind_amp]
      base_unfurl = state[:unfurl]
      items = []

      FERNS.each_with_index do |fern, idx|
        # Staggered beam unfurl pulse in :sunbreak
        beam_boost = if state[:beam_alpha] > 0.05
                       Ease.periodic_pulse(t, (0.18 + idx * 0.12) % 1.0, 0.22, 0.32) * 0.18 * state[:beam_alpha]
                     else
                       0.0
                     end
        unfurl = Ease.clamp(base_unfurl + beam_boost)

        # Delay-wave sway for ferns
        wave = Math.sin(TAU * t - fern[:x] * 0.025 + fern[:phase] * 0.5)
        wind_push = (wind * 18.0 + wave * (2.5 + wind * 14.0))

        # Build fern stem that coils into a spiral fiddlehead when unfurl -> 0
        steps = 12
        spine = (0..steps).map do |step|
          s = step.to_f / steps
          base_rad = (fern[:angle] * Math::PI / 180.0)
          curl = (1.0 - unfurl) * (s**1.7) * Math::PI * 2.1 * fern[:dir]
          reach = fern[:length] * (0.46 + 0.54 * unfurl) * s
          ang = base_rad + curl
          px = fern[:x] + Math.cos(ang) * reach * fern[:dir] + wind_push * (s * s)
          py = fern[:y] + Math.sin(ang) * reach - (1.0 - unfurl) * 4.0 * s
          [px, py]
        end

        items << Geom.world_path(spine, smooth: true)
                   .outlined(pal[:ink], width: 1.5)

        # Coiled fiddlehead spiral tip when unfurl < 0.75
        if unfurl < 0.80
          tip_x, tip_y = spine.last
          coil_r = Ease.lerp(6.8, 2.2, unfurl / 0.80)
          items << Asobi.circle(coil_r)
                     .colored(pal[:vine_hi])
                     .stroke(pal[:ink], width: 1.25)
                     .move(right: tip_x, down: tip_y)
        end

        # Paired fern leaflets open smoothly as unfurl increases
        next unless unfurl > 0.12

        leaflet_scale = Ease.smoothstep((unfurl - 0.12) / 0.88)
        (2..9).each do |p_idx|
          frac = p_idx / 11.0
          px, py = Geom.sample_polyline(spine, frac)
          sz = (1.0 - frac * 0.48) * leaflet_scale
          next if sz < 0.15

          SIDES.each do |side|
            l_fill = side.positive? ? pal[:vine_hi] : pal[:vine]
            rot = side * 42.0 * fern[:dir] + wind_push * 0.65
            items << Asobi.ellipse(10.0 * sz, 3.8 * sz)
                       .colored(l_fill)
                       .stroke(pal[:ink], width: 0.95)
                       .rotate(rot)
                       .move(right: px + side * 4.5 * sz, down: py)
          end
        end
      end

      Studio.compose(*items)
    end

    def build_mirror_basin(state, pal)
      t = state[:t]
      # Outer stone/iron rim + flat drop shadow
      rim_shadow = Asobi.ellipse(BASIN_W + 18.0, BASIN_H + 14.0)
                     .colored(pal[:shadow])
                     .opacity(0.6)
                     .move(right: 2.5, down: BASIN_CY + 5.5)

      rim = Asobi.ellipse(BASIN_W + 16.0, BASIN_H + 12.0)
              .colored(pal[:basin_rim])
              .stroke(pal[:ink], width: 1.6)
              .move(down: BASIN_CY + 2.0)

      water = Asobi.ellipse(BASIN_W, BASIN_H)
                .colored(pal[:basin])
                .stroke(pal[:ink], width: 1.4)
                .move(down: BASIN_CY)

      # Basin-bounded stylized reflection bands (strictly inside the ellipse — no clipPath needed)
      reflections = []
      LILIES.each do |lily|
        rx = lily[:x]
        ry = BASIN_CY + 10.0
        shimmer = 0.85 + 0.15 * Math.sin(TAU * t + lily[:phase] * TAU)
        reflections << Asobi.ellipse(18.0 * lily[:scale] * shimmer, 4.2 * lily[:scale])
                         .colored(pal[:lily])
                         .opacity(0.24)
                         .move(right: rx, down: ry)
      end

      # Horizontal mirror shimmer bars bounded strictly inside the water ellipse
      [-10.0, 0.0, 9.0, 16.0].each_with_index do |dy, idx|
        norm_y = dy / (BASIN_H * 0.5)
        max_w = BASIN_W * Math.sqrt([1.0 - norm_y * norm_y, 0.05].max) * 0.55
        bar_w = max_w * (0.55 + 0.25 * Math.sin(TAU * t + idx * 1.3))
        bar_x = Math.sin(TAU * t + idx * 0.9) * 12.0
        reflections << Geom.pill(bar_w, 2.0)
                         .colored(pal[:glass_lit])
                         .opacity(0.22 + 0.14 * state[:beam_alpha] + 0.12 * state[:dew_ring_w])
                         .move(right: bar_x, down: BASIN_CY + dy)
      end

      Studio.compose(rim_shadow, rim, water, *reflections)
    end

    def build_water_lilies(state, pal)
      t = state[:t]
      bud_open = state[:bud_open]
      wind = state[:wind_amp]
      items = []

      LILIES.each do |lily|
        sc = lily[:scale]
        bob_y = Math.sin(TAU * t + lily[:phase] * TAU) * (1.2 + wind * 1.4)
        rock_deg = Math.sin(TAU * t - lily[:x] * 0.025) * (1.5 + wind * 6.5)
        cx = lily[:x]
        cy = lily[:y] + bob_y

        # Breathing scale pulse in :morning_mist
        breathe = 1.0 + Math.sin(TAU * t + lily[:phase] * TAU) * (0.035 * (1.0 - bud_open * 0.5))

        # Flat shadow cutout under lily pad
        items << Asobi.ellipse(29.0 * sc, 11.0 * sc)
                   .colored(pal[:shadow])
                   .opacity(0.45)
                   .move(right: cx + 2.0, down: cy + 5.5)

        # Ligne Claire lily pad
        pad = Asobi.ellipse(28.0 * sc, 10.5 * sc)
                .colored(pal[:vine])
                .stroke(pal[:ink], width: 1.25)
                .move(right: cx, down: cy + 3.0)
        pad_vein = Geom.world_path([[cx, cy + 3.0], [cx + 10.0 * sc, cy + 1.0]], smooth: false)
                     .outlined(pal[:ink], width: 0.85)
                     .opacity(0.65)
        items << pad << pad_vein

        # Blossom petals smoothly opening from closed vertical bud (bud_open = 0)
        # to wide open multi-petal lotus (bud_open = 1)
        petal_angles = [-58.0, -30.0, 0.0, 30.0, 58.0]
        petal_angles.each_with_index do |max_ang, p_idx|
          ang = max_ang * (0.14 + 0.86 * bud_open) + rock_deg
          rad = (ang - 90.0) * Math::PI / 180.0
          p_len = (12.0 + (p_idx == 2 ? 2.5 : 0.0)) * sc * breathe
          p_wid = (5.4 + 2.0 * bud_open) * sc
          px = cx + Math.cos(rad) * (p_len * 0.45)
          py = cy + Math.sin(rad) * (p_len * 0.45) - 1.5 * sc

          p_fill = p_idx.even? ? pal[:lily] : Color.tint(pal[:lily], 0.16, space: :oklab)
          items << Asobi.ellipse(p_wid, p_len)
                     .colored(p_fill)
                     .stroke(pal[:ink], width: 1.15)
                     .rotate(ang)
                     .move(right: px, down: py)
        end

        # Glowing blossom center revealed as petals unfurl
        next unless bud_open > 0.18

        center_s = Ease.smoothstep((bud_open - 0.18) / 0.82) * sc
        items << Asobi.ellipse(7.5 * center_s, 4.4 * center_s)
                   .colored(pal[:lily_center])
                   .stroke(pal[:ink], width: 0.9)
                   .move(right: cx, down: cy - 3.5 * sc)
      end

      Studio.compose(*items)
    end

    # --- Layer 4: Energy Rings & Living Motion Accents ---

    def build_energy_rings_and_particles(state, pal, props)
      t = state[:t]
      items = []

      # 1. :morning_mist — Slow breathing concentric halos from buds & vine tips
      if state[:mist_ring_w] > 0.01
        w = state[:mist_ring_w]
        halo_sources = [
          { x: 0.0,   y: 116.0, phase: 0.00, max_r: 44.0 },
          { x: -42.0, y: 124.0, phase: 0.34, max_r: 32.0 },
          { x: 43.0,  y: 122.0, phase: 0.67, max_r: 32.0 },
          { x: -50.0, y: 14.0,  phase: 0.20, max_r: 28.0 },
          { x: 50.0,  y: 12.0,  phase: 0.55, max_r: 28.0 }
        ]
        halo_sources.each do |src|
          2.times do |ring_i|
            prog = (t + src[:phase] + ring_i * 0.5) % 1.0
            r = 6.0 + Ease.out_cubic(prog) * src[:max_r]
            op = Math.sin(Math::PI * prog) * 0.72 * w
            stroke_w = Ease.lerp(1.7, 0.55, prog)
            next if op < 0.03

            items << Asobi.circle(r)
                       .outlined(pal[:ring], width: stroke_w)
                       .opacity(op)
                       .move(right: src[:x], down: src[:y])
          end
        end
      end

      # 2. :sunbreak — Tight solar impact arcs pulsing like plucked strings
      if state[:solar_ring_w] > 0.01
        w = state[:solar_ring_w]
        impacts = [
          { x: -64.0, y: 66.0,  hit_t: 0.26, a0: -75.0, a1: 45.0 },
          { x: 0.0,   y: 116.0, hit_t: 0.50, a0: -145.0, a1: -35.0 },
          { x: 64.0,  y: 68.0,  hit_t: 0.74, a0: 135.0, a1: 255.0 }
        ]
        impacts.each do |imp|
          pulse = Ease.periodic_pulse(t, imp[:hit_t], 0.08, 0.34)
          next if pulse < 0.04

          3.times do |k|
            r = 12.0 + (1.0 - pulse) * 28.0 + k * 9.0
            op = pulse * (0.92 - k * 0.22) * w
            items << Asobi.arc(radius: r, from: imp[:a0], to: imp[:a1])
                       .outlined(pal[:ring], width: 1.8 - k * 0.35)
                       .opacity(op)
                       .move(right: imp[:x], down: imp[:y])
          end
        end
      end

      # 3. :golden_wind — Signature tilted wind-sheared cyan ellipses & drifting golden seeds
      if state[:wind_ring_w] > 0.01
        w = state[:wind_ring_w]
        wind_emitters = [
          { x: -56.0, y: -32.0, phase: 0.00, tilt: -18.0, span: 96.0 },
          { x: -34.0, y: 24.0,  phase: 0.25, tilt: -15.0, span: 108.0 },
          { x: -16.0, y: 98.0,  phase: 0.50, tilt: -20.0, span: 94.0 },
          { x: 18.0,  y: -14.0, phase: 0.72, tilt: -16.0, span: 84.0 },
          { x: -48.0, y: -84.0, phase: 0.40, tilt: -22.0, span: 98.0 }
        ]
        wind_emitters.each do |em|
          2.times do |k|
            prog = (t + em[:phase] + k * 0.5) % 1.0
            env = Math.sin(Math::PI * prog)
            next if env < 0.04

            ex = em[:x] + Ease.out_cubic(prog) * em[:span]
            ey = em[:y] - prog * 18.0 + Math.sin(TAU * prog) * 5.0
            ew = 16.0 + prog * 44.0
            eh = 7.0 + prog * 16.0
            stroke_w = Ease.lerp(2.0, 0.75, prog)

            items << Asobi.ellipse(ew, eh)
                       .outlined(pal[:ring], width: stroke_w)
                       .rotate(em[:tilt])
                       .opacity(0.88 * env * w)
                       .move(right: ex, down: ey)
          end
        end

        # Detached golden seeds drifting left-to-right with miniature wake rings
        props[:seeds].each do |sd|
          prog = (t + sd[:phase]) % 1.0
          env = Math.sin(Math::PI * prog)
          next if env < 0.05

          sx = Ease.lerp(-108.0, 108.0, prog)
          sy = sd[:base_y] + Math.sin(TAU * (prog * 1.5 + sd[:phase])) * sd[:amp] - prog * 16.0
          items << Asobi.ellipse(sd[:size] * 2.2, sd[:size] * 1.1)
                     .colored(pal[:seed])
                     .stroke(pal[:ink], width: 0.75)
                     .rotate(-18.0)
                     .opacity(0.95 * env * w)
                     .move(right: sx, down: sy)

          next unless sd[:ring]

          items << Asobi.ellipse(15.0 + prog * 8.0, 6.2 + prog * 3.0)
                     .outlined(pal[:ring], width: 1.0)
                     .rotate(-18.0)
                     .opacity(0.55 * env * w)
                     .move(right: sx - 8.0, down: sy + 2.0)
        end
      end

      # 4. :starlit_dew — Upper-vault bioluminescent spores + mirror-pool dewdrop impact ripples
      if state[:spore_alpha] > 0.01
        sa = state[:spore_alpha]
        props[:spores].each do |sp|
          prog = (t + sp[:phase]) % 1.0
          env = Math.sin(Math::PI * prog)
          next if env < 0.04

          sx = sp[:x] + Math.sin(TAU * (prog + sp[:phase])) * 10.0
          sy = sp[:base_y] - prog * 36.0
          col = sp[:alt] ? pal[:ring_alt] : pal[:ring]

          items << Asobi.circle(sp[:r])
                     .colored(col)
                     .opacity(0.92 * env * sa)
                     .move(right: sx, down: sy)

          # Vertical halo ring pulsing lazily around rising spore
          ring_r = sp[:r] * 2.4 + (0.5 + 0.5 * Math.sin(TAU * (t * 2.0 + sp[:phase]))) * 5.0
          items << Asobi.circle(ring_r)
                     .outlined(col, width: 0.95)
                     .opacity(0.58 * env * sa)
                     .move(right: sx, down: sy)
        end
      end

      if state[:dew_ring_w] > 0.01
        dw = state[:dew_ring_w]
        # Single luminous dewdrop falling from upper arch apex (t = 0.20 -> 0.42)
        if state[:dew_drop_w] > 0.01 && t >= 0.16 && t <= 0.43
          drop_u = Ease.clamp((t - 0.20) / 0.22)
          if t < 0.20
            swell = Ease.smoothstep((t - 0.16) / 0.04)
            items << Asobi.circle(1.8 + 2.2 * swell)
                       .colored(pal[:ring])
                       .opacity(0.95 * state[:dew_drop_w])
                       .move(up: 162.0)
          else
            dy = Ease.lerp(-162.0, BASIN_CY, drop_u * drop_u)
            items << Asobi.ellipse(3.2, 6.2 + drop_u * 3.5)
                       .colored(pal[:ring])
                       .opacity(0.95 * state[:dew_drop_w])
                       .move(down: dy)
          end
        end

        # Expanding flattened perspective ripples across the mirror waterline after impact (t = 0.42)
        ripple_age = (t - 0.42) % 1.0
        if ripple_age < 0.56
          prog = ripple_age / 0.56
          3.times do |k|
            local_p = prog - k * 0.14
            next if local_p <= 0.0 || local_p >= 1.0

            env = Math.sin(Math::PI * local_p)
            rw = 14.0 + Ease.out_cubic(local_p) * 134.0
            rh = 4.5 + Ease.out_cubic(local_p) * 38.0
            col = k.odd? ? pal[:ring_alt] : pal[:ring]
            items << Asobi.ellipse(rw, rh)
                       .outlined(col, width: Ease.lerp(1.9, 0.7, local_p))
                       .opacity(0.90 * env * dw)
                       .move(down: BASIN_CY)
          end
        end
      end

      Studio.compose(*items)
    end

    # --- Plane 3: Foreground Framing Arch (2.4px heavy colored ink, bleeds to outer edges) ---

    def build_foreground_arch(state, pal)
      t = state[:t]
      inner_arch = arch_ribbon_points(rx: 120.0, top_y: -216.0, base_y: 226.0)
      mid_idx = inner_arch.length / 2

      # Left & right iron arch spandrel bands hugging outer canvas edges
      left_spandrel = [[-144.0, -252.0], [0.0, -252.0]] +
                      inner_arch[0..mid_idx].reverse + [[-144.0, 252.0]]
      right_spandrel = [[0.0, -252.0], [144.0, -252.0], [144.0, 252.0]] +
                       inner_arch[mid_idx..].reverse

      left_rib = Geom.world_path(left_spandrel, closed: true)
                   .colored(pal[:shadow])
                   .stroke(pal[:ink], width: 2.4)
      right_rib = Geom.world_path(right_spandrel, closed: true)
                    .colored(pal[:shadow])
                    .stroke(pal[:ink], width: 2.4)
      bottom_sill = Geom.world_path(
        [[-144.0, 224.0], [144.0, 224.0], [144.0, 252.0], [-144.0, 252.0]],
        closed: true
      ).colored(pal[:shadow]).stroke(pal[:ink], width: 2.4)

      arch_outline = Geom.world_path(inner_arch, smooth: true)
                       .outlined(pal[:ink], width: 2.6)

      # Dark foreground corner fronds overlapping the frame corners (wind-responsive)
      wind = state[:wind_amp]
      sway = Math.sin(TAU * t) * (2.0 + wind * 8.0) + wind * 10.0
      corner_fronds = [
        { x: -124.0, y: -196.0, rot: 34.0 + sway,  w: 44.0, h: 15.0 },
        { x: -116.0, y: -174.0, rot: 18.0 + sway,  w: 36.0, h: 12.0 },
        { x: 124.0,  y: -196.0, rot: -34.0 + sway, w: 44.0, h: 15.0 },
        { x: 116.0,  y: -174.0, rot: -18.0 + sway, w: 36.0, h: 12.0 },
        { x: -122.0, y: 196.0,  rot: -26.0 + sway * 0.6, w: 48.0, h: 16.0 },
        { x: 122.0,  y: 196.0,  rot: 26.0 + sway * 0.6,  w: 48.0, h: 16.0 }
      ].map do |cf|
        Asobi.ellipse(cf[:w], cf[:h])
          .colored(pal[:ink])
          .stroke(pal[:shadow], width: 1.0)
          .rotate(cf[:rot])
          .move(right: cf[:x], down: cf[:y])
      end

      # Morning Mist: luminous dew bead swelling on upper-right arch rib near t = 0.85
      mist_bead = if state[:mist_ring_w] > 0.05
                    pulse = Ease.periodic_pulse(t, 0.85, 0.14, 0.14)
                    if pulse > 0.05
                      Asobi.circle(1.5 + 3.2 * pulse)
                        .colored(pal[:ring])
                        .opacity(0.92 * pulse * state[:mist_ring_w])
                        .move(right: 92.0, down: -162.0)
                    else
                      Asobi.nothing
                    end
                  else
                    Asobi.nothing
                  end

      # Starlit Dew: subtle cyan specular dew glints along inner foreground curve
      dew_glints = if state[:glints_alpha] > 0.02
                     [0.16, 0.34, 0.66, 0.84].each_with_index.map do |frac, idx|
                       gx, gy = Geom.sample_polyline(inner_arch, frac)
                       tw = 0.35 + 0.65 * (0.5 + 0.5 * Math.sin(TAU * (t * 2.0 + idx * 0.25)))
                       Asobi.circle(2.2 * tw)
                         .colored(pal[:ring])
                         .opacity(0.85 * tw * state[:glints_alpha])
                         .move(right: gx, down: gy)
                     end
                   else
                     []
                   end

      Studio.compose(left_rib, right_rib, bottom_sill, arch_outline, *corner_fronds, mist_bead, *dew_glints)
    end

    # Generates a symmetrical cathedral arch polyline from left base -> crown -> right base.
    def arch_ribbon_points(rx:, top_y:, base_y:, steps: 24)
      spring_y = top_y + rx * 0.92
      pts = [[-rx, base_y], [-rx, spring_y]]
      (1...steps).each do |i|
        frac = i.to_f / steps
        ang = Math::PI * (1.0 - frac) # PI -> 0
        # Slight gothic/cathedral lift near the crown
        lift = Math.sin(ang)**2 * (rx * 0.14)
        px = Math.cos(ang) * rx
        py = spring_y - Math.sin(ang) * (rx * 0.92) - lift
        pts << [px, py]
      end
      pts << [rx, spring_y]
      pts << [rx, base_y]
      pts
    end
  end
end
