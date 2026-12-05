# frozen_string_literal: true

module Studio
  # Deterministic centered grids, stratified jitter scatter, and min-distance sampling.
  module Layout
    Point = Data.define(:idx, :row, :col, :x, :y, :row_norm, :col_norm)

    module_function

    # Returns `count` evenly spaced coordinates centered at `0.0` across `span`.
    def positions(count, span)
      n = Integer(count)
      return [] if n <= 0
      return [0.0] if n == 1

      step = Float(span) / (n - 1)
      start = -Float(span) / 2.0
      Array.new(n) { |idx| start + idx * step }.freeze
    end

    # Centered 2D lattice inside `width - 2*margin_x` by `height - 2*margin_y`.
    def grid(cols:, rows:, width:, height:, margin_x: 0.0, margin_y: 0.0)
      c = Integer(cols)
      r = Integer(rows)
      raise ArgumentError, "cols and rows must be positive" unless c.positive? && r.positive?

      inner_w = Float(width) - 2.0 * Float(margin_x)
      inner_h = Float(height) - 2.0 * Float(margin_y)
      xs = positions(c, inner_w)
      ys = positions(r, inner_h)

      points = []
      ys.each_with_index do |y, row|
        row_norm = r > 1 ? Float(row) / (r - 1) : 0.5
        xs.each_with_index do |x, col|
          col_norm = c > 1 ? Float(col) / (c - 1) : 0.5
          points << Point.new(idx: row * c + col, row:, col:, x:, y:, row_norm:, col_norm:)
        end
      end
      points.freeze
    end

    # Cell-jittered scatter across `width - 2*margin_x` by `height - 2*margin_y`.
    def stratified_grid(cols:, rows:, width:, height:, rng:, jitter: 0.72, fill: 1.0,
                        margin_x: 0.0, margin_y: 0.0)
      c = Integer(cols)
      r = Integer(rows)
      raise ArgumentError, "cols and rows must be positive" unless c.positive? && r.positive?

      jit = Float(jitter).clamp(0.0, 1.0)
      pad = (1.0 - jit) / 2.0
      fill_prob = Float(fill).clamp(0.0, 1.0)

      inner_w = Float(width) - 2.0 * Float(margin_x)
      inner_h = Float(height) - 2.0 * Float(margin_y)
      cell_w = inner_w / c
      cell_h = inner_h / r
      left = -inner_w / 2.0
      top = -inner_h / 2.0

      points = []
      r.times do |row|
        row_norm = r > 1 ? Float(row) / (r - 1) : 0.5
        c.times do |col|
          next if fill_prob < 1.0 && rng.rand > fill_prob

          col_norm = c > 1 ? Float(col) / (c - 1) : 0.5
          x = left + (col + pad + rng.rand * jit) * cell_w
          y = top + (row + pad + rng.rand * jit) * cell_h
          points << Point.new(idx: points.length, row:, col:, x:, y:, row_norm:, col_norm:)
        end
      end
      points.freeze
    end

    # Deterministically samples up to `count` points separated by at least `min_dist`.
    # Items may respond to `.x`/`.y` or `[:x]`/`[:y]`.
    def min_distance_sample(points, count:, min_dist:, rng:)
      limit = Integer(count)
      return [].freeze if limit <= 0 || points.empty?

      min_d2 = Float(min_dist)**2
      chosen = []

      points.shuffle(random: rng).each do |pt|
        break if chosen.length >= limit

        px, py = point_coords(pt)
        too_close = chosen.any? do |other|
          ox, oy = point_coords(other)
          (ox - px)**2 + (oy - py)**2 < min_d2
        end
        next if too_close

        chosen << pt
      end

      chosen.freeze
    end

    def point_coords(point)
      if point.respond_to?(:x) && point.respond_to?(:y)
        [Float(point.x), Float(point.y)]
      else
        [Float(point[:x]), Float(point[:y])]
      end
    end
    private_class_method :point_coords
  end
end
