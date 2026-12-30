# frozen_string_literal: true

module Studio
  # Integer pixel-grid buffer that compiles horizontal RLE runs into one compound
  # `Asobi::Path` per color for tiny, crisp, integer-aligned SVGs.
  class PixelGrid
    DEFAULT_TRANSPARENT = [" ", "."].freeze

    attr_reader :width, :height, :pixel_size, :background, :origin

    def initialize(width, height, pixel_size: 1.0, background: nil, origin: nil)
      w = Integer(width)
      h = Integer(height)
      raise ArgumentError, "width and height must be positive" unless w.positive? && h.positive?

      px_size = Float(pixel_size)
      raise ArgumentError, "pixel_size must be positive" unless px_size.positive?

      @width = w
      @height = h
      @pixel_size = px_size
      @background = background
      @origin = if origin
                  [Float(origin[0]), Float(origin[1])].freeze
                else
                  [-w * px_size * 0.5, -h * px_size * 0.5].freeze
                end
      @grid = Array.new(h) { Array.new(w, background) }
    end

    def [](col, row)
      ix = Integer(col)
      iy = Integer(row)
      return nil unless in_bounds?(ix, iy)

      @grid[iy][ix]
    end

    def px(col, row, color)
      ix = Integer(col)
      iy = Integer(row)
      return self unless in_bounds?(ix, iy)

      @grid[iy][ix] = color
      self
    end

    def hline(col0, col1, row, color)
      iy = Integer(row)
      return self if iy.negative? || iy >= @height

      x_start, x_end = [Integer(col0), Integer(col1)].minmax
      x_start = 0 if x_start.negative?
      x_end = @width - 1 if x_end >= @width
      return self if x_start > x_end

      cells = @grid[iy]
      (x_start..x_end).each { |col| cells[col] = color }
      self
    end

    def vline(col, row0, row1, color)
      ix = Integer(col)
      return self if ix.negative? || ix >= @width

      y_start, y_end = [Integer(row0), Integer(row1)].minmax
      y_start = 0 if y_start.negative?
      y_end = @height - 1 if y_end >= @height
      return self if y_start > y_end

      (y_start..y_end).each { |row| @grid[row][ix] = color }
      self
    end

    def fill_rect(col, row, rect_w, rect_h, color)
      x0 = Integer(col)
      y0 = Integer(row)
      rw = Integer(rect_w)
      rh = Integer(rect_h)
      return self unless rw.positive? && rh.positive?

      x1 = x0 + rw - 1
      y1 = y0 + rh - 1
      (y0..y1).each { |row_y| hline(x0, x1, row_y, color) }
      self
    end

    # Stamps an array of ASCII sprite strings onto the grid starting at top-left `(x, y)`.
    def blit(rows, x:, y:, palette:, transparent: DEFAULT_TRANSPARENT)
      ox = Integer(x)
      oy = Integer(y)
      skip = Array(transparent)

      rows.each_with_index do |line, ry|
        line.each_char.with_index do |ch, rx|
          next if skip.include?(ch)

          color = palette.key?(ch) ? palette[ch] : palette[ch.to_sym]
          px(ox + rx, oy + ry, color) if color
        end
      end
      self
    end

    # Compiles horizontal runs into one compound `Asobi::Path` per distinct color.
    def to_art(skip: @background)
      commands_by_color = Hash.new { |hash, key| hash[key] = [] }
      color_order = []
      ox, oy = @origin
      sz = @pixel_size

      @height.times do |row_idx|
        top_y = oy + row_idx * sz
        record_row_runs(@grid[row_idx], top_y, top_y + sz, ox, sz, skip, commands_by_color, color_order)
      end

      layers = color_order.map { |color| Asobi::Path.new(commands: commands_by_color[color]).colored(color) }
      Studio.compose(layers)
    end

    private

    def record_row_runs(row, top_y, bot_y, origin_x, size, skip, commands_by_color, color_order)
      col = 0
      while col < @width
        color = row[col]
        run_end = col + 1
        run_end += 1 while run_end < @width && row[run_end] == color
        if !color.nil? && color != skip
          left_x = origin_x + col * size
          right_x = origin_x + run_end * size
          color_order << color unless commands_by_color.key?(color)
          commands_by_color[color].push(
            [:move, left_x, top_y], [:line, right_x, top_y],
            [:line, right_x, bot_y], [:line, left_x, bot_y], [:close]
          )
        end
        col = run_end
      end
    end

    def in_bounds?(col, row)
      col >= 0 && row >= 0 && col < @width && row < @height
    end
  end
end
