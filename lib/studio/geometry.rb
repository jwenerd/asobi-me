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

    # Rotates an `Asobi::Art` clockwise by `deg` degrees around an arbitrary 2D `pivot` `[x, y]`.
    def rotate_around(art, deg, pivot)
      px = Float(pivot[0])
      py = Float(pivot[1])
      art.move(right: -px, down: -py).rotate(deg).move(right: px, down: py)
    end

    # Forward kinematics for a two-bone limb returning `[shoulder, elbow, wrist]` in screen-space degrees.
    # `fore_deg` is an absolute angle matching `polar_point` conventions.
    def fk_two_bone(shoulder, upper_len, upper_deg, fore_len, fore_deg)
      sx = Float(shoulder[0])
      sy = Float(shoulder[1])
      elbow = polar_point(upper_len, upper_deg, origin: [sx, sy])
      wrist = polar_point(fore_len, fore_deg, origin: elbow)
      [[sx, sy], elbow, wrist]
    end

    # Analytic two-bone inverse kinematics returning `[shoulder, elbow, wrist]`.
    # Clamps reach to avoid NaNs; `bend_sign: 1.0 / -1.0` selects the elbow bend side.
    def ik_two_bone(shoulder, target, upper_len, fore_len, bend_sign: 1.0)
      sx = Float(shoulder[0])
      sy = Float(shoulder[1])
      l1 = Float(upper_len)
      l2 = Float(fore_len)
      raise ArgumentError, "bone lengths must be positive" unless l1.positive? && l2.positive?

      dx = Float(target[0]) - sx
      dy = Float(target[1]) - sy
      raw_dist = Math.hypot(dx, dy)
      min_reach = (l1 - l2).abs + 1e-4
      max_reach = l1 + l2 - 1e-4
      dist = raw_dist.clamp(min_reach, max_reach)

      base_angle = Math.atan2(dy, dx)
      cos_a = ((l1 * l1) + (dist * dist) - (l2 * l2)) / (2.0 * l1 * dist)
      angle_a = Math.acos(cos_a.clamp(-1.0, 1.0))
      elbow_angle = base_angle + (Float(bend_sign) * angle_a)

      elbow = [sx + Math.cos(elbow_angle) * l1, sy + Math.sin(elbow_angle) * l1]
      wrist = if raw_dist > 1e-9
                scale = dist / raw_dist
                [sx + dx * scale, sy + dy * scale]
              else
                [sx + dist, sy]
              end
      [[sx, sy], elbow, wrist]
    end

    # Deterministically jitters each `[x, y]` vertex within `[-amp, amp]` using `rng`.
    def jitter_points(points, rng:, amp: 1.0)
      a = Float(amp)
      points.map { |px, py| [Float(px) + rng.rand(-a..a), Float(py) + rng.rand(-a..a)] }
    end

    # Stateless deterministic line-boil vertex jitter for frame-stepped hand-drawn animation.
    # Pair `state:` with `Studio::Ease.stepped_state(t, total_frames:, hold_frames:, states:)` for seamless loops.
    def boil_points(points, state:, id: 0, amp: 0.3)
      st = Float(state)
      seed_id = Float(id)
      a = Float(amp)
      points.each_with_index.map do |(px, py), idx|
        h1 = Math.sin(seed_id * 37.3 + idx * 19.7 + st * 91.1)
        h2 = Math.cos(seed_id * 53.1 + idx * 29.3 + st * 67.9)
        [Float(px) + h1 * a, Float(py) + h2 * a]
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

    CLOUD_BUMPS = [
      [-0.62, -0.3, 0.3],
      [-0.2, -0.45, 0.45],
      [0.3, -0.38, 0.38],
      [0.68, -0.28, 0.28]
    ].freeze

    # Crescent moon centered at `[0, 0]` scaled to `height: size` (ports retired `asobi 0.2.1` `moon`).
    def crescent_moon(size = 20.0)
      target = Float(size)
      offset = 0.45
      inner = 0.8
      cross_x = (offset * offset + 1.0 - inner * inner) / (2.0 * offset)
      tip = Math.asin(cross_x) * 180.0 / Math::PI
      back = Math.asin((cross_x - offset) / inner) * 180.0 / Math::PI
      tip_rad = deg_to_rad(tip)
      raw = Asobi::Path.build do |pen|
        pen.move(Math.sin(tip_rad), -Math.cos(tip_rad))
        cubic_arc_to(pen, 0.0, 0.0, 1.0, tip, -180.0 - tip)
        cubic_arc_to(pen, offset, 0.0, inner, 180.0 - back, 360.0 + back)
        pen.close
      end
      fit_path(raw, height: target)
    end

    # Scalloped flat-bottom cloud centered at `[0, 0]` scaled to `width: size` (ports retired `asobi 0.2.1` `cloud`).
    def cloud(size = 30.0)
      target = Float(size)
      cuts = CLOUD_BUMPS.each_cons(2).map { |left_bump, right_bump| upper_crossing(left_bump, right_bump) }
      raw = Asobi::Path.build do |pen|
        CLOUD_BUMPS.each_with_index do |(cx, cy, rad), idx|
          from_deg = idx.zero? ? 180.0 : clock_angle_deg(cx, cy, *cuts[idx - 1])
          to_deg = idx == CLOUD_BUMPS.size - 1 ? 180.0 : clock_angle_deg(cx, cy, *cuts[idx])
          to_deg += 360.0 while to_deg <= from_deg
          if idx.zero?
            start_rad = deg_to_rad(from_deg)
            pen.move(cx + rad * Math.sin(start_rad), cy - rad * Math.cos(start_rad))
          end
          cubic_arc_to(pen, cx, cy, rad, from_deg, to_deg)
        end
        pen.close
      end
      fit_path(raw, width: target)
    end

    def cubic_arc_to(pen, center_x, center_y, radius, from_deg, to_deg)
      span = Float(to_deg) - Float(from_deg)
      pieces = [(span.abs / 90.0 - 1e-9).ceil, 1].max
      theta = deg_to_rad(span / pieces)
      handle = 4.0 / 3.0 * Math.tan(theta / 4.0)
      pieces.times do |idx|
        a0 = deg_to_rad(Float(from_deg) + span / pieces * idx)
        a1 = a0 + theta
        pen.curve(
          center_x + radius * (Math.sin(a0) + handle * Math.cos(a0)),
          center_y + radius * (-Math.cos(a0) + handle * Math.sin(a0)),
          center_x + radius * (Math.sin(a1) - handle * Math.cos(a1)),
          center_y + radius * (-Math.cos(a1) - handle * Math.sin(a1)),
          center_x + radius * Math.sin(a1),
          center_y - radius * Math.cos(a1)
        )
      end
    end
    private_class_method :cubic_arc_to

    def clock_angle_deg(center_x, center_y, pt_x, pt_y)
      Math.atan2(pt_x - center_x, center_y - pt_y) * 180.0 / Math::PI
    end
    private_class_method :clock_angle_deg

    def upper_crossing(bump_a, bump_b)
      dx = bump_b[0] - bump_a[0]
      dy = bump_b[1] - bump_a[1]
      dist = Math.hypot(dx, dy)
      along = (bump_a[2]**2 - bump_b[2]**2 + dist * dist) / (2.0 * dist)
      height = Math.sqrt([bump_a[2]**2 - along**2, 0.0].max)
      cand_a = [bump_a[0] + (along * dx - height * dy) / dist, bump_a[1] + (along * dy + height * dx) / dist]
      cand_b = [bump_a[0] + (along * dx + height * dy) / dist, bump_a[1] + (along * dy - height * dx) / dist]
      cand_a[1] < cand_b[1] ? cand_a : cand_b
    end
    private_class_method :upper_crossing

    def fit_path(raw, width: nil, height: nil)
      box = raw.box(Asobi::IDENTITY)
      factor = width ? width / box.width : height / box.height
      commands = raw.commands.map do |cmd, *coords|
        [cmd, *coords.each_slice(2).flat_map { |px, py| [(px - box.cx) * factor, (py - box.cy) * factor] }]
      end
      Asobi::Path.new(commands:, fill_rule: raw.fill_rule)
    end
    private_class_method :fit_path
  end
end
