# frozen_string_literal: true

module Studio
  # Reusable vector shapes, anchored paths, Bezier curves, and tapered ribbons built on `Asobi`.
  module Geometry
    RIBBON_CAPS = %i[none start end both].freeze

    module_function

    def deg_to_rad(deg)
      Float(deg) * Math::PI / 180.0
    end

    # Returns `[x, y]` stepped `radius` units from `origin` at `deg` degrees (screen-space clockwise).
    def polar_point(radius, deg, origin: [0.0, 0.0])
      rad = deg_to_rad(deg)
      len = Float(radius)
      [Float(origin[0]) + Math.cos(rad) * len, Float(origin[1]) + Math.sin(rad) * len]
    end

    # Rotates `[x, y]` clockwise by `deg` degrees around `pivot` (positive `y` points down).
    def rotate_point(point, deg, pivot: [0.0, 0.0])
      rad = deg_to_rad(deg)
      cos_a = Math.cos(rad)
      sin_a = Math.sin(rad)
      px = Float(pivot[0])
      py = Float(pivot[1])
      dx = Float(point[0]) - px
      dy = Float(point[1]) - py
      [px + dx * cos_a - dy * sin_a, py + dx * sin_a + dy * cos_a]
    end

    # Batch-rotates an array of `[x, y]` points clockwise by `deg` degrees around `pivot`.
    def rotate_points(points, deg, pivot: [0.0, 0.0])
      rad = deg_to_rad(deg)
      cos_a = Math.cos(rad)
      sin_a = Math.sin(rad)
      px = Float(pivot[0])
      py = Float(pivot[1])
      points.map do |pt_x, pt_y|
        dx = Float(pt_x) - px
        dy = Float(pt_y) - py
        [px + dx * cos_a - dy * sin_a, py + dx * sin_a + dy * cos_a]
      end
    end

    # Samples `steps + 1` points along a circular or elliptical arc from `start_deg` to `end_deg`.
    def arc_points(radius_x, radius_y = radius_x, center: [0.0, 0.0], start_deg: 0.0, end_deg: 360.0, steps: 24)
      count = Integer(steps)
      raise ArgumentError, "steps must be >= 1" if count < 1

      rx = Float(radius_x)
      ry = Float(radius_y)
      cx = Float(center[0])
      cy = Float(center[1])
      a0 = Float(start_deg)
      a1 = Float(end_deg)

      (0..count).map do |idx|
        rad = deg_to_rad(a0 + (a1 - a0) * (Float(idx) / count))
        [cx + rx * Math.cos(rad), cy + ry * Math.sin(rad)]
      end
    end

    # Samples `steps` distinct ring vertices around an ellipse (ready for `world_path(..., closed: true)`).
    def ellipse_points(radius_x, radius_y = radius_x, center: [0.0, 0.0], steps: 28)
      count = Integer(steps)
      raise ArgumentError, "steps must be >= 3" if count < 3

      arc_points(radius_x, radius_y, center:, start_deg: 0.0, end_deg: 360.0, steps: count)[0...-1]
    end

    # Builds an `Asobi.path` without losing world-space position.
    # `Asobi#path` subtracts its bounding-box midpoint `(cx, cy)` to center at `[0, 0]`;
    # restoring `(cx, cy)` keeps anchored geometry pinned at its true coordinates.
    def world_path(points, smooth: false, closed: false)
      pts = points.map { |px, py| [Float(px), Float(py)] }
      xs = pts.map(&:first)
      ys = pts.map(&:last)
      cx = xs.minmax.sum / 2.0
      cy = ys.minmax.sum / 2.0
      Asobi.path(pts, smooth:, closed:).move(right: cx, down: cy)
    end

    # Capsule centered at `[0, 0]` (supports horizontal or vertical aspect; collapses to circle).
    def pill(width, height)
      fw = Float(width)
      fh = Float(height)
      if fw >= fh
        r = fh / 2.0
        span = [fw - fh, 0.0].max
        return Asobi.circle(r) if span <= 0.01

        Asobi.rect(span, fh) + Asobi.circle(r).move(left: span / 2.0) + Asobi.circle(r).move(right: span / 2.0)
      else
        r = fw / 2.0
        span = [fh - fw, 0.0].max
        return Asobi.circle(r) if span <= 0.01

        Asobi.rect(fw, span) + Asobi.circle(r).move(up: span / 2.0) + Asobi.circle(r).move(down: span / 2.0)
      end
    end

    # Flat-bottomed arch centered at `[0, 0]` (top dome circle overlapping a rectangular stem).
    def arch(width, height)
      fw = Float(width)
      fh = Float(height)
      r = fw / 2.0
      stem_h = [fh - r, 0.0].max
      top_offset = fh / 2.0 - r
      dome = Asobi.circle(r).move(up: top_offset)
      return dome if stem_h <= 0.01

      dome + Asobi.rect(fw, stem_h).move(down: (fh - stem_h) / 2.0)
    end

    # 45-degree rotated square with half-extent matching `radius`.
    def diamond(radius)
      Asobi.square(Float(radius) * Math.sqrt(2.0)).rotate(45)
    end

    # Tapered 4-point diffraction needle along the horizontal axis centered at `[0, 0]`.
    def star_spike(length, thickness)
      len = Float(length)
      thick = Float(thickness)
      Asobi.path([-len, 0.0], [0.0, -thick], [len, 0.0], [0.0, thick], closed: true)
    end

    # Tapered capsule `Asobi::Art` between `pt0` (`radius_start`) and `pt1` (`radius_end`).
    def tapered_capsule(pt0, pt1, radius_start, radius_end = radius_start)
      x0 = Float(pt0[0])
      y0 = Float(pt0[1])
      x1 = Float(pt1[0])
      y1 = Float(pt1[1])
      r0 = Float(radius_start)
      r1 = Float(radius_end)

      dx = x1 - x0
      dy = y1 - y0
      len = Math.hypot(dx, dy)
      if len <= 1e-6 || len <= (r0 - r1).abs + 1e-6
        return r0 >= r1 ? Asobi.circle(r0).move(right: x0, down: y0) : Asobi.circle(r1).move(right: x1, down: y1)
      end

      ux = dx / len
      uy = dy / len
      nx = -uy
      ny = ux
      sin_a = (r0 - r1) / len
      cos_a = Math.sqrt(1.0 - sin_a * sin_a)

      p0_top = [x0 + r0 * (cos_a * nx + sin_a * ux), y0 + r0 * (cos_a * ny + sin_a * uy)]
      p1_top = [x1 + r1 * (cos_a * nx + sin_a * ux), y1 + r1 * (cos_a * ny + sin_a * uy)]
      p1_bot = [x1 + r1 * (-cos_a * nx + sin_a * ux), y1 + r1 * (-cos_a * ny + sin_a * uy)]
      p0_bot = [x0 + r0 * (-cos_a * nx + sin_a * ux), y0 + r0 * (-cos_a * ny + sin_a * uy)]

      body = world_path([p0_top, p1_top, p1_bot, p0_bot], smooth: false, closed: true)
      cap0 = Asobi.circle(r0).move(right: x0, down: y0)
      cap1 = Asobi.circle(r1).move(right: x1, down: y1)
      Studio.compose(body, cap0, cap1)
    end

    # Samples a quadratic Bezier curve from `pt0` through `pt1` to `pt2`.
    def quad_bezier(pt0, pt1, pt2, steps: 16, include_start: true)
      count = Integer(steps)
      raise ArgumentError, "steps must be >= 1" if count < 1

      start_idx = include_start ? 0 : 1
      (start_idx..count).map do |idx|
        s = Float(idx) / count
        u = 1.0 - s
        [
          u * u * Float(pt0[0]) + 2.0 * u * s * Float(pt1[0]) + s * s * Float(pt2[0]),
          u * u * Float(pt0[1]) + 2.0 * u * s * Float(pt1[1]) + s * s * Float(pt2[1])
        ]
      end
    end

    # Evaluates `[x, y]` along a cubic Bezier curve at `u` in `[0, 1]`.
    def cubic_point(pt0, pt1, pt2, pt3, u)
      s = Float(u)
      v = 1.0 - s
      v2 = v * v
      s2 = s * s
      [
        v2 * v * Float(pt0[0]) + 3.0 * v2 * s * Float(pt1[0]) + 3.0 * v * s2 * Float(pt2[0]) + s2 * s * Float(pt3[0]),
        v2 * v * Float(pt0[1]) + 3.0 * v2 * s * Float(pt1[1]) + 3.0 * v * s2 * Float(pt2[1]) + s2 * s * Float(pt3[1])
      ]
    end

    # Evaluates derivative tangent `[dx, dy]` along a cubic Bezier curve at `u` in `[0, 1]`.
    def cubic_tangent(pt0, pt1, pt2, pt3, u)
      s = Float(u)
      v = 1.0 - s
      [
        3.0 * v * v * (Float(pt1[0]) - Float(pt0[0])) +
          6.0 * v * s * (Float(pt2[0]) - Float(pt1[0])) +
          3.0 * s * s * (Float(pt3[0]) - Float(pt2[0])),
        3.0 * v * v * (Float(pt1[1]) - Float(pt0[1])) +
          6.0 * v * s * (Float(pt2[1]) - Float(pt1[1])) +
          3.0 * s * s * (Float(pt3[1]) - Float(pt2[1]))
      ]
    end

    # Samples a cubic Bezier curve from `pt0` to `pt3` with control points `pt1`, `pt2`.
    def cubic_bezier(pt0, pt1, pt2, pt3, steps: 18, include_start: true)
      count = Integer(steps)
      raise ArgumentError, "steps must be >= 1" if count < 1

      start_idx = include_start ? 0 : 1
      (start_idx..count).map { |idx| cubic_point(pt0, pt1, pt2, pt3, Float(idx) / count) }
    end

    # Chains `[ctrl1, ctrl2, target]` cubic segments starting from `start_pt` into polyline points.
    def sample_beziers(start_pt, segments, steps: 18)
      cur = [Float(start_pt[0]), Float(start_pt[1])]
      pts = [cur]
      segments.each do |ctrl1, ctrl2, target|
        pts.concat(cubic_bezier(cur, ctrl1, ctrl2, target, steps:, include_start: false))
        cur = target
      end
      pts
    end

    # Samples a single-contour list of SVG/Asobi path commands (`:M/:move`, `:L/:line`, `:Q/:quad`, `:C/:cubic`, `:Z/:close`).
    def sample_path_commands(commands, steps: 16)
      pts = []
      cur = nil

      commands.each do |cmd|
        op = cmd[0].to_sym
        case op
        when :M, :move
          cur = [Float(cmd[1]), Float(cmd[2])]
          pts << cur
        when :L, :line
          raise ArgumentError, "Path command #{op.inspect} requires a prior move" unless cur

          nxt = [Float(cmd[1]), Float(cmd[2])]
          pts << nxt
          cur = nxt
        when :Q, :quad
          raise ArgumentError, "Path command #{op.inspect} requires a prior move" unless cur

          ctrl = [Float(cmd[1]), Float(cmd[2])]
          nxt = [Float(cmd[3]), Float(cmd[4])]
          pts.concat(quad_bezier(cur, ctrl, nxt, steps:, include_start: false))
          cur = nxt
        when :C, :cubic
          raise ArgumentError, "Path command #{op.inspect} requires a prior move" unless cur

          c1 = [Float(cmd[1]), Float(cmd[2])]
          c2 = [Float(cmd[3]), Float(cmd[4])]
          nxt = [Float(cmd[5]), Float(cmd[6])]
          pts.concat(cubic_bezier(cur, c1, c2, nxt, steps:, include_start: false))
          cur = nxt
        when :Z, :close
          break
        else
          raise ArgumentError, "Unknown path command: #{cmd[0].inspect}"
        end
      end

      pts
    end

    # Linearly samples `[x, y]` along a polyline `points` at `frac` in `[0, 1]`.
    def sample_polyline(points, frac)
      raise ArgumentError, "points cannot be empty" if points.empty?

      f = Float(frac).clamp(0.0, 1.0)
      return [Float(points.first[0]), Float(points.first[1])] if points.size == 1 || f <= 0.0
      return [Float(points.last[0]), Float(points.last[1])] if f >= 1.0

      scaled = f * (points.size - 1)
      idx = scaled.floor
      local = scaled - idx
      a = points[idx]
      b = points[[idx + 1, points.size - 1].min]
      [
        Float(a[0]) + (Float(b[0]) - Float(a[0])) * local,
        Float(a[1]) + (Float(b[1]) - Float(a[1])) * local
      ]
    end

    # Builds closed polygon points outlining a tapered ribbon along `spine` (with optional root flare and end caps).
    def tapered_ribbon(spine, start_hw:, end_hw:, root_hw: nil, root_span: 0.08, caps: :none, cap_steps: 6)
      raise ArgumentError, "spine requires at least 2 points" if spine.size < 2

      cap_sym = caps.to_sym
      raise ArgumentError, "Unknown ribbon caps: #{caps.inspect}" unless RIBBON_CAPS.include?(cap_sym)

      c_steps = Integer(cap_steps)
      raise ArgumentError, "cap_steps must be >= 1" if c_steps < 1

      last_idx = spine.length - 1
      left_edge = []
      right_edge = []
      normals = []
      hw_start = Float(start_hw)
      hw_end = Float(end_hw)
      hw_root = root_hw.nil? ? nil : Float(root_hw)
      r_span = Float(root_span)

      spine.each_with_index do |(px, py), idx|
        s = Float(idx) / last_idx
        half_w = if hw_root && r_span.positive? && s < r_span
                   hw_root + (hw_start - hw_root) * (s / r_span)
                 else
                   hw_start + (hw_end - hw_start) * s
                 end

        prev = spine[[idx - 1, 0].max]
        nxt = spine[[idx + 1, last_idx].min]
        dx = Float(nxt[0]) - Float(prev[0])
        dy = Float(nxt[1]) - Float(prev[1])
        len = Math.hypot(dx, dy)
        nx, ny = len > 1e-9 ? [-dy / len, dx / len] : [0.0, -1.0]
        normals << [nx, ny]

        fx = Float(px)
        fy = Float(py)
        left_edge << [fx + nx * half_w, fy + ny * half_w]
        right_edge << [fx - nx * half_w, fy - ny * half_w]
      end

      poly = left_edge.dup
      if %i[end both].include?(cap_sym) && hw_end > 1e-6
        poly.concat(ribbon_cap_points(spine.last, normals.last, 1.0, hw_end, c_steps))
      end
      poly.concat(right_edge.reverse)

      start_cap_hw = hw_root || hw_start
      if %i[start both].include?(cap_sym) && start_cap_hw > 1e-6
        poly.concat(ribbon_cap_points(spine.first, normals.first, -1.0, start_cap_hw, c_steps))
      end

      poly
    end

    def ribbon_cap_points(anchor, normal, sign, half_w, steps)
      ax = Float(anchor[0])
      ay = Float(anchor[1])
      nx, ny = normal
      tx = ny
      ty = -nx
      (1...steps).map do |idx|
        ang = Math::PI * Float(idx) / steps
        c = Math.cos(ang) * sign
        s = Math.sin(ang) * sign
        [ax + (nx * c + tx * s) * half_w, ay + (ny * c + ty * s) * half_w]
      end
    end
    private_class_method :ribbon_cap_points
  end
end
