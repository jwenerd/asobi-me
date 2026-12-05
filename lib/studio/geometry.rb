# frozen_string_literal: true

module Studio
  # Reusable vector shapes, anchored paths, Bezier curves, and tapered ribbons built on `Asobi`.
  module Geometry
    module_function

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

    # Samples a cubic Bezier curve from `pt0` to `pt3` with control points `pt1`, `pt2`.
    def cubic_bezier(pt0, pt1, pt2, pt3, steps: 18, include_start: true)
      count = Integer(steps)
      raise ArgumentError, "steps must be >= 1" if count < 1

      start_idx = include_start ? 0 : 1
      (start_idx..count).map do |idx|
        s = Float(idx) / count
        u = 1.0 - s
        u2 = u * u
        s2 = s * s
        [
          u2 * u * Float(pt0[0]) + 3.0 * u2 * s * Float(pt1[0]) + 3.0 * u * s2 * Float(pt2[0]) + s2 * s * Float(pt3[0]),
          u2 * u * Float(pt0[1]) + 3.0 * u2 * s * Float(pt1[1]) + 3.0 * u * s2 * Float(pt2[1]) + s2 * s * Float(pt3[1])
        ]
      end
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

    # Builds closed polygon points outlining a tapered ribbon along `spine` (with optional root flare).
    def tapered_ribbon(spine, start_hw:, end_hw:, root_hw: nil, root_span: 0.08)
      raise ArgumentError, "spine requires at least 2 points" if spine.size < 2

      last_idx = spine.length - 1
      left_edge = []
      right_edge = []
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

        fx = Float(px)
        fy = Float(py)
        left_edge << [fx + nx * half_w, fy + ny * half_w]
        right_edge << [fx - nx * half_w, fy - ny * half_w]
      end

      left_edge + right_edge.reverse
    end
  end
end
