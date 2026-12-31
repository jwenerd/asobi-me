# frozen_string_literal: true

require_relative "../../lib/studio"

module Series
  # Shared visual primitives for the Mirage Basin series: smooth clean-vector
  # undulating snow ribbons, perspective corduroy bands, wobbling suns,
  # kelp-swaying alpine pines with independent shadows, and tiny crisp skiers.
  module MirageBasin
    SIZE         = 360.0
    HALF         = SIZE / 2.0
    BLEED_X      = HALF + 24.0
    BLEED_BOTTOM = HALF + 36.0
    LOOP_SECONDS = 12.0
    TAU          = Studio::Ease::TAU

    module_function

    # Multi-stop vertical sky gradient rendered as overlapping OKLab-sampled strips.
    def sky_bands(colors, top_y: -HALF - 4.0, bottom_y: HALF + 4.0, strips: 22)
      total_h = Float(bottom_y - top_y)
      strip_h = total_h / strips
      overlap = 1.6

      Array.new(strips) do |idx|
        u = strips == 1 ? 0.5 : Float(idx) / (strips - 1)
        cy = top_y + (idx + 0.5) * strip_h
        hex = Studio::Color.sample(colors, u, space: :oklab)
        Asobi.rect(SIZE + 12.0, strip_h + overlap).colored(hex).move(down: cy)
      end.reduce(Asobi.nothing, :+)
    end

    # Single source of truth for undulating ridge height at horizontal coordinate `x`.
    def wave_y(x, base_y:, phase: 0.0, amp: 8.0, freq: 1.0, tilt: 0.0,
               secondary_amp: 0.0, secondary_freq: 2.3, secondary_phase: 0.0)
      u = (Float(x) + HALF) / SIZE
      primary = Math.sin(u * TAU * freq + phase) * amp
      secondary = Math.sin(u * TAU * secondary_freq + secondary_phase) * secondary_amp
      Float(base_y) + (u - 0.5) * tilt + primary + secondary
    end

    # Builds a smooth closed snow terrain ribbon anchored below `bottom_y` so wave
    # troughs never expose background gaps along the frame edges.
    def terrain_ribbon(base_y:, color:, phase: 0.0, amp: 8.0, freq: 1.0, tilt: 0.0,
                       secondary_amp: 0.0, secondary_freq: 2.3, secondary_phase: 0.0,
                       left_x: -BLEED_X, right_x: BLEED_X, bottom_y: BLEED_BOTTOM,
                       steps: 46, crest_color: nil, crest_width: 1.4, crest_opacity: 0.85,
                       y_fn: nil)
      top_pts = Array.new(steps + 1) do |idx|
        x = left_x + (right_x - left_x) * (Float(idx) / steps)
        y = if y_fn
              y_fn.call(x)
            else
              wave_y(x, base_y:, phase:, amp:, freq:, tilt:,
                        secondary_amp:, secondary_freq:, secondary_phase:)
            end
        [x, y]
      end

      poly = top_pts + [[right_x, bottom_y], [left_x, bottom_y]]
      body = Studio::Geometry.world_path(poly, smooth: false, closed: true).colored(color)
      return body unless crest_color && crest_width.positive?

      crest = Studio::Geometry.world_path(top_pts, smooth: false, closed: false)
                .outlined(crest_color, width: crest_width)
                .opacity(crest_opacity)
      body + crest
    end

    # Closed wavy band bounded between `top_fn(x)` and `bottom_fn(x)` for shadows,
    # snow sheen highlights, and sweeping contour ribbons.
    def contour_band(top_fn, bottom_fn, color:, left_x: -BLEED_X, right_x: BLEED_X,
                     steps: 42, opacity: 1.0)
      top_pts = Array.new(steps + 1) do |idx|
        x = left_x + (right_x - left_x) * (Float(idx) / steps)
        [x, Float(top_fn.call(x))]
      end
      bot_pts = Array.new(steps + 1) do |idx|
        x = right_x - (right_x - left_x) * (Float(idx) / steps)
        [x, Float(bottom_fn.call(x))]
      end

      art = Studio::Geometry.world_path(top_pts + bot_pts, smooth: false, closed: true).colored(color)
      opacity < 0.999 ? art.opacity(opacity) : art
    end

    # Organic gently breathing sun disk with optional concentric translucent rings.
    def wobbly_sun(cx:, cy:, radius:, core_color:, t:, ring_specs: [],
                   wobble_amp: 1.8, lobes: 5, steps: 56)
      ring_art = ring_specs.each_with_index.map do |spec, idx|
        r = Float(spec[:radius])
        hex = spec[:color]
        op = spec.fetch(:opacity, 0.25)
        amp = Float(spec.fetch(:wobble_amp, wobble_amp * (1.25 + idx * 0.28)))
        phase = t * TAU * (idx.even? ? 1.0 : -1.0) + idx * 1.15
        pts = wobble_ring_points(cx, cy, r, phase:, amp:, lobes: lobes + (idx % 2), steps:)
        Studio::Geometry.world_path(pts, smooth: false, closed: true).colored(hex).opacity(op)
      end.reduce(Asobi.nothing, :+)

      core_pts = wobble_ring_points(cx, cy, radius, phase: t * TAU, amp: wobble_amp, lobes:, steps:)
      core = Studio::Geometry.world_path(core_pts, smooth: false, closed: true).colored(core_color)
      ring_art + core
    end

    def wobble_ring_points(cx, cy, radius, phase:, amp:, lobes: 5, steps: 56)
      Array.new(steps) do |idx|
        ang = TAU * Float(idx) / steps
        dr = Math.sin(ang * lobes + phase) * amp +
             Math.cos(ang * (lobes - 2) - phase * 1.0) * (amp * 0.45)
        r = radius + dr
        [Float(cx) + Math.cos(ang) * r, Float(cy) + Math.sin(ang) * r]
      end
    end

    # Flat pastel lenticular cloud ribbon centered at `[cx, cy]`.
    def cloud_wisp(cx:, cy:, width:, height:, color:, opacity: 0.55)
      Studio::Geometry.pill(width, height)
        .colored(color)
        .opacity(opacity)
        .move(right: cx, down: cy)
    end

    # Minimal crisp alpine pine whose trunk and tiered needle silhouette bend
    # smoothly like kelp along a quadratic curve (`sway` in pixels at tip).
    def swaying_pine(x:, y:, height:, width:, color:, trunk_color:, sway: 0.0,
                     tiers: 4, trunk_ratio: 0.22, opacity: 1.0)
      bx = Float(x)
      by = Float(y)
      h = Float(height)
      w = Float(width)
      s = Float(sway)

      spine = lambda do |u|
        [bx + s * (u * u), by - h * u]
      end

      # Curved tapered trunk
      trunk_h = [trunk_ratio * 1.9, 0.72].min
      trunk_pts = [
        [bx - w * 0.085, by + 1.0],
        [spine.call(trunk_h)[0] - w * 0.055, spine.call(trunk_h)[1]],
        [spine.call(trunk_h)[0] + w * 0.055, spine.call(trunk_h)[1]],
        [bx + w * 0.085, by + 1.0]
      ]
      trunk = Studio::Geometry.world_path(trunk_pts, smooth: false, closed: true).colored(trunk_color)

      # Stacked tiered boughs following the curved spine
      boughs = Array.new(tiers) do |idx|
        u0 = trunk_ratio * 0.72 + (1.0 - trunk_ratio * 0.72) * (Float(idx) / tiers) * 0.82
        u1 = trunk_ratio * 0.72 + (1.0 - trunk_ratio * 0.72) * (Float(idx + 1) / tiers) * 1.04
        u1 = [u1, 1.02].min
        tier_hw = w * 0.5 * (1.0 - Float(idx) / (tiers + 0.55))
        p_base = spine.call(u0)
        p_tip = spine.call(u1)
        left_x = p_base[0] - tier_hw
        right_x = p_base[0] + tier_hw
        drop = h * 0.038 * (1.0 - Float(idx) / (tiers + 1.0))

        pts = [
          [p_tip[0], p_tip[1]],
          [right_x, p_base[1] + drop],
          [p_base[0] + tier_hw * 0.28, p_base[1] - drop * 0.35],
          [p_base[0] - tier_hw * 0.28, p_base[1] - drop * 0.35],
          [left_x, p_base[1] + drop]
        ]
        Studio::Geometry.world_path(pts, smooth: false, closed: true).colored(color)
      end.reduce(Asobi.nothing, :+)

      art = trunk + boughs
      opacity < 0.999 ? art.opacity(opacity) : art
    end

    # Long translucent tapered shadow projected from a pine base with an independent
    # sway offset so shadows can bend counter-phase to their trees.
    def pine_shadow(x:, y:, length:, base_width:, color:, dir_x: 0.75, dir_y: 0.52,
                    curve_sway: 0.0, opacity: 0.34, steps: 8)
      bx = Float(x)
      by = Float(y)
      norm = Math.hypot(dir_x, dir_y)
      ux = dir_x / norm
      uy = dir_y / norm
      px = -uy
      py = ux

      spine = Array.new(steps + 1) do |idx|
        u = Float(idx) / steps
        bend = Math.sin(u * Math::PI * 0.65) * curve_sway * u
        [bx + ux * length * u + px * bend, by + uy * length * u + py * bend]
      end

      pts = Studio::Geometry.tapered_ribbon(
        spine,
        start_hw: base_width * 0.5,
        end_hw:   base_width * 0.08,
        caps:     :end
      )
      Studio::Geometry.world_path(pts, smooth: false, closed: true).colored(color).opacity(opacity)
    end

    # Builds a tapered ribbon split into overlapping OKLab-gradient segments that
    # cycle smoothly through `colors` (closed seamlessly by repeating the first stop).
    # `phase_u` advances by integer counts per loop for a seamless animation cycle.
    def gradient_ribbon(spine, colors:, start_hw:, end_hw:, phase_u: 0.0, cycles: 1.0,
                        start_opacity: 0.25, end_opacity: 0.90, segments: nil, overlap: 0.04)
      n = spine.length
      return Asobi.nothing if n < 2 || colors.empty?

      cyclic_colors = colors.length > 1 ? colors + [colors.first] : colors
      normals = Array.new(n) do |idx|
        p0 = spine[[idx - 1, 0].max]
        p1 = spine[[idx + 1, n - 1].min]
        dx = Float(p1[0]) - Float(p0[0])
        dy = Float(p1[1]) - Float(p0[1])
        len = Math.hypot(dx, dy)
        len < 1e-6 ? [0.0, -1.0] : [-dy / len, dx / len]
      end

      left_pts = Array.new(n) do |idx|
        u = Float(idx) / (n - 1)
        hw = Studio::Ease.lerp(start_hw, end_hw, u)
        [Float(spine[idx][0]) + normals[idx][0] * hw, Float(spine[idx][1]) + normals[idx][1] * hw]
      end
      right_pts = Array.new(n) do |idx|
        u = Float(idx) / (n - 1)
        hw = Studio::Ease.lerp(start_hw, end_hw, u)
        [Float(spine[idx][0]) - normals[idx][0] * hw, Float(spine[idx][1]) - normals[idx][1] * hw]
      end

      seg_count = segments ? [Integer(segments), 1].max : (n - 1)
      step = Float(n - 1) / seg_count

      Array.new(seg_count) do |s_idx|
        i0 = (s_idx * step).floor
        i1 = [((s_idx + 1) * step).ceil, n - 1].min
        i1 = [i0 + 1, n - 1].min if i1 <= i0

        u_mid = (Float(i0 + i1) * 0.5) / (n - 1)
        color_u = (u_mid * cycles + phase_u) % 1.0
        hex = Studio::Color.sample(cyclic_colors, color_u, space: :oklab)
        op = Studio::Ease.lerp(start_opacity, end_opacity, u_mid)

        # Extend slightly past the next edge so anti-aliasing leaves zero seam hairlines.
        l_slice = left_pts[i0..i1].dup
        r_slice = right_pts[i0..i1].dup
        if i1 < n - 1 && overlap.positive?
          l_slice << [
            l_slice[-1][0] + (left_pts[i1 + 1][0] - l_slice[-1][0]) * overlap,
            l_slice[-1][1] + (left_pts[i1 + 1][1] - l_slice[-1][1]) * overlap
          ]
          r_slice << [
            r_slice[-1][0] + (right_pts[i1 + 1][0] - r_slice[-1][0]) * overlap,
            r_slice[-1][1] + (right_pts[i1 + 1][1] - r_slice[-1][1]) * overlap
          ]
        end

        poly = l_slice + r_slice.reverse
        Studio::Geometry.world_path(poly, smooth: false, closed: true)
          .colored(hex)
          .opacity(op)
      end.reduce(Asobi.nothing, :+)
    end

    # Minimal crisp carving skier silhouette centered at feet/skis contact `[x, y]`.
    def skier_silhouette(x:, y:, jacket:, pants:, helmet:, ski_color: "#221d40",
                         scale: 1.0, tilt: 0.0, facing: 1.0, ski_tilt: 0.0,
                         goggles: "#fff4d4", poles: true)
      parts = []

      # Twin curved skis
      ski_len = 22.0
      [-2.2, 2.2].each do |offset_y|
        pts = [
          [-ski_len * 0.45, offset_y],
          [ski_len * 0.35, offset_y],
          [ski_len * 0.52, offset_y - 2.6]
        ]
        parts << Studio::Geometry.world_path(pts, smooth: true, closed: false)
                   .outlined(ski_color, width: 1.9)
      end

      # Legs / pants (slight athletic crouch)
      parts << Studio::Geometry.world_path([[-2.4, -0.8], [0.8, -6.2], [-2.0, -11.5]], smooth: false, closed: false)
                 .outlined(pants, width: 3.1)
      parts << Studio::Geometry.world_path([[2.2, 0.2], [4.0, -5.6], [0.8, -11.2]], smooth: false, closed: false)
                 .outlined(pants, width: 2.8)

      # Torso jacket (compact leaning wedge)
      torso_pts = [
        [-4.2, -10.8],
        [2.6, -10.8],
        [4.8, -20.2],
        [-2.2, -20.8]
      ]
      parts << Studio::Geometry.world_path(torso_pts, smooth: false, closed: true).colored(jacket)

      # Arm holding ski pole
      if poles
        parts << Studio::Geometry.world_path([[3.0, -18.5], [7.2, -14.2]], smooth: false, closed: false)
                   .outlined(jacket, width: 2.4)
        parts << Studio::Geometry.world_path([[7.0, -14.4], [-6.8, -1.8]], smooth: false, closed: false)
                   .outlined(ski_color, width: 1.0)
        parts << Studio::Geometry.world_path([[0.5, -18.0], [4.8, -13.0]], smooth: false, closed: false)
                   .outlined(jacket, width: 2.2)
        parts << Studio::Geometry.world_path([[4.6, -13.2], [-10.2, -2.5]], smooth: false, closed: false)
                   .outlined(ski_color, width: 0.9)
      end

      # Helmet & visor glint
      parts << Asobi.circle(3.9).colored(helmet).move(right: 2.6, down: -24.0)
      parts << Asobi.rect(3.4, 1.5).colored(goggles).move(right: 4.8, down: -24.1)

      art = parts.reduce(Asobi.nothing, :+)
      art = art.rotate(ski_tilt) if ski_tilt.abs > 0.01
      art = art.mirror if facing.negative?
      art = art.rotate(tilt) if tilt.abs > 0.01
      art = art.scale(scale) if (scale - 1.0).abs > 0.001
      art.move(right: x, down: y)
    end
  end
end
