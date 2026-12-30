# frozen_string_literal: true

require_relative "../../lib/studio"

# 115 — Eight-Bit Saguaro Sunset
# Crisp 96x54 pixel-grid Sonoran dusk vista (companion to 111-eight-bit-palm-beach):
# rim-lit saguaro cactus, stepped mesa saddle framing a huge low sun, drifting
# twilight clouds, twinkling evening stars, and subtle valley heat shimmer.
# (480x270 16:9, 8.0s seamless loop, 40 stepped states at 5 fps).

module EightBitSaguaroSunset
  GRID_W     = 96
  GRID_H     = 54
  PIXEL_SIZE = 5
  CANVAS_W   = GRID_W * PIXEL_SIZE # 480
  CANVAS_H   = GRID_H * PIXEL_SIZE # 270
  HALF_W     = CANVAS_W / 2
  HALF_H     = CANVAS_H / 2

  LOOP_DURATION = 8.0
  STEPS         = 40 # 5 fps authentic NES sprite-sheet cadence (6 video frames/step at 30 fps)
  CLOUD_WRAP_W  = 120
  SEED          = 112

  # Sonoran NES Dusk palette
  SKY_PLUM    = "#2b1e48"
  SKY_MAUVE   = "#5b2e5e"
  SKY_CORAL   = "#b84a56"
  SKY_APRICOT = "#e47840"
  SKY_GOLD    = "#f8b848"
  STAR_BRIGHT = "#fff4d2"
  STAR_SOFT   = "#d6b8e8"
  SUN_CORE    = "#fff098"
  SUN_MID     = "#fce050"
  SUN_RIM     = "#f89830"
  CLOUD_DARK  = "#5c2c52"
  CLOUD_MID   = "#a45068"
  CLOUD_LIT   = "#f8b878"
  MESA_FAR    = "#78344c"
  MESA_BODY   = "#4c2234"
  MESA_RIM    = "#944438"
  FLOOR_LIT   = "#c86838"
  FLOOR_MID   = "#9c4828"
  FLOOR_DARK  = "#6c2e20"
  PEBBLE_DARK = "#4c1e18"
  SHADOW      = "#441c1a"
  CACTUS_DARK = "#1c2620"
  CACTUS_MID  = "#2e4a30"
  CACTUS_LIT  = "#4a6e38"
  CACTUS_RIM  = "#f89830"

  SUN_CX    = 67
  SUN_CY    = 30
  HORIZON_Y = 37
  SAGUARO_X = 24
  SAGUARO_Y = 46

  STARS = [
    { gx: 8,  gy: 3,  period: 10, offset: 0 },
    { gx: 19, gy: 5,  period: 8,  offset: 3 },
    { gx: 36, gy: 2,  period: 20, offset: 6 },
    { gx: 49, gy: 4,  period: 10, offset: 5 },
    { gx: 60, gy: 9,  period: 8,  offset: 1 },
    { gx: 76, gy: 3,  period: 10, offset: 7 },
    { gx: 88, gy: 6,  period: 20, offset: 12 },
    { gx: 12, gy: 10, period: 10, offset: 2 },
    { gx: 42, gy: 11, period: 8,  offset: 4 }
  ].freeze

  CLOUD_HIGH = [
    ".......TTTTTT.......",
    "...TTMMMMMMMMMMMM...",
    ".MMMMMMMMMMMMMMMMMM.",
    "LLLLLLLLLLLLLLLLLLLL"
  ].freeze

  CLOUD_LOW = [
    "...MMMMMM.....",
    ".MMMMMMMMMMMM.",
    "LLLLLLLLLLLLLL"
  ].freeze

  CLOUD_COLORS = {
    "T" => CLOUD_DARK,
    "M" => CLOUD_MID,
    "L" => CLOUD_LIT
  }.freeze

  # Precomputed stepped mesa crest heights (far hazy ridge + midground canyon saddle).
  FAR_MESA_Y = Array.new(GRID_W) do |gx|
    if gx < 14 || gx >= 88
      30
    elsif gx < 19 || gx >= 80
      31
    elsif gx < 36
      32
    elsif gx < 43
      34
    elsif gx < 73
      36
    else
      33
    end
  end.freeze

  MID_MESA_Y = Array.new(GRID_W) do |gx|
    if gx < 10
      32
    elsif gx < 33 || (gx >= 76 && gx < 80)
      33
    elsif gx < 37
      34
    elsif gx < 44 || (gx >= 72 && gx < 76)
      35
    elsif gx < 72
      36
    elsif gx < 84
      31
    else
      29
    end
  end.freeze

  # Deterministic pebbles and valley heat-shimmer dashes.
  RNG = ::Random.new(SEED)
  PEBBLES = Array.new(20) do
    gx = RNG.rand(2...(GRID_W - 2))
    gy = RNG.rand(40...(GRID_H - 1))
    wide = RNG.rand < 0.35
    color = gy >= 46 || RNG.rand < 0.65 ? PEBBLE_DARK : FLOOR_MID
    { gx:, gy:, wide:, color: }
  end.freeze

  SHIMMERS = Array.new(9) do |idx|
    gy = 37 + (idx % 2)
    gx = SUN_CX + RNG.rand(-15..14)
    width = idx.even? ? 3 : 2
    period = [4, 5, 10][idx % 3]
    offset = RNG.rand(0...period)
    color = (idx % 3).zero? ? SUN_MID : SUN_RIM
    { gx:, gy:, width:, period:, offset:, color: }
  end.freeze

  # Integer grid buffer compiling horizontal RLE runs into one compound Asobi::Path per color.
  class PixelCanvas
    def initialize(width, height, bg_color)
      @width = width
      @height = height
      @bg_color = bg_color
      @grid = Array.new(height) { Array.new(width, bg_color) }
    end

    def px(gx, gy, color)
      return if gx.negative? || gy.negative? || gx >= @width || gy >= @height

      @grid[gy][gx] = color
    end

    def hline(gx0, gx1, gy, color)
      return if gy.negative? || gy >= @height

      x_start = [gx0, 0].max
      x_end = [gx1, @width - 1].min
      return if x_start > x_end

      (x_start..x_end).each { |gx| @grid[gy][gx] = color }
    end

    def vline(gx, gy0, gy1, color)
      return if gx.negative? || gx >= @width

      y_start = [gy0, 0].max
      y_end = [gy1, @height - 1].min
      return if y_start > y_end

      (y_start..y_end).each { |gy| @grid[gy][gx] = color }
    end

    def to_art
      commands_by_color = Hash.new { |hash, key| hash[key] = [] }
      color_order = []

      @height.times do |gy|
        row = @grid[gy]
        y0 = -HALF_H + gy * PIXEL_SIZE
        y1 = y0 + PIXEL_SIZE
        gx = 0
        while gx < @width
          color = row[gx]
          run_end = gx + 1
          run_end += 1 while run_end < @width && row[run_end] == color
          if color != @bg_color
            x0 = -HALF_W + gx * PIXEL_SIZE
            x1 = -HALF_W + run_end * PIXEL_SIZE
            color_order << color unless commands_by_color.key?(color)
            cmds = commands_by_color[color]
            cmds.push([:move, x0, y0], [:line, x1, y0], [:line, x1, y1], [:line, x0, y1], [:close])
          end
          gx = run_end
        end
      end

      layers = color_order.map do |color|
        Asobi::Path.new(commands: commands_by_color[color]).colored(color)
      end
      Studio.compose(*layers)
    end
  end

  module_function

  def draw_sky(canvas)
    bands = [
      [0,  6,  SKY_PLUM],
      [8,  13, SKY_MAUVE],
      [15, 20, SKY_CORAL],
      [22, 27, SKY_APRICOT],
      [29, 36, SKY_GOLD]
    ]
    bands.each do |y0, y1, color|
      (y0..y1).each { |gy| canvas.hline(0, GRID_W - 1, gy, color) }
    end

    dithers = [
      [7,  SKY_PLUM,    SKY_MAUVE],
      [14, SKY_MAUVE,   SKY_CORAL],
      [21, SKY_CORAL,   SKY_APRICOT],
      [28, SKY_APRICOT, SKY_GOLD]
    ]
    dithers.each do |gy, c_top, c_bot|
      (0...GRID_W).each { |gx| canvas.px(gx, gy, (gx + gy).even? ? c_top : c_bot) }
    end
  end

  def draw_stars(canvas, step)
    STARS.each do |star|
      phase = (step + star[:offset]) % star[:period]
      color = if phase < 2
                STAR_BRIGHT
              elsif phase < 4 || phase == star[:period] - 1
                STAR_SOFT
              end
      canvas.px(star[:gx], star[:gy], color) if color
    end
  end

  def draw_sun(canvas, step)
    # Slow breathing rim halo (clean stepped circle, 2 cycles per 8.0s loop)
    breath = Math.sin(Studio::Ease::TAU * (step / 20.0))
    outer_sq = breath > 0.25 ? 102 : 92
    mid_sq = breath > 0.45 ? 76 : 70

    (-11..11).each do |dy|
      (-11..11).each do |dx|
        dist_sq = dx * dx + dy * dy
        next if dist_sq > outer_sq

        color = if dist_sq <= 46
                  SUN_CORE
                elsif dist_sq <= mid_sq
                  SUN_MID
                else
                  SUN_RIM
                end
        canvas.px(SUN_CX + dx, SUN_CY + dy, color)
      end
    end
  end

  def draw_cloud_sprite(canvas, sprite, base_x, cy, step)
    cx = ((base_x + step * 3) % CLOUD_WRAP_W) - 20
    sprite.each_with_index do |row_str, ry|
      row_str.each_char.with_index do |ch, rx|
        color = CLOUD_COLORS[ch]
        canvas.px(cx + rx, cy + ry, color) if color
      end
    end
  end

  def draw_mesas(canvas)
    (0...GRID_W).each do |gx|
      far_y = FAR_MESA_Y[gx]
      (far_y...HORIZON_Y).each { |gy| canvas.px(gx, gy, MESA_FAR) }

      mid_y = MID_MESA_Y[gx]
      (mid_y...HORIZON_Y).each { |gy| canvas.px(gx, gy, MESA_BODY) }

      # Warm sunset rim-light kissing sun-facing cliff edges and saddle crest
      prev_y = gx.positive? ? MID_MESA_Y[gx - 1] : mid_y
      next_y = gx < GRID_W - 1 ? MID_MESA_Y[gx + 1] : mid_y
      rim_edge = (gx > SUN_CX && mid_y < prev_y) || (gx < SUN_CX && mid_y < next_y)
      if rim_edge
        top_edge = gx > SUN_CX ? prev_y : next_y
        (mid_y...top_edge).each { |ry| canvas.px(gx, ry, MESA_RIM) }
      elsif gx > 34 && gx < 80 && mid_y <= 36
        canvas.px(gx, mid_y, MESA_RIM)
      end
    end
  end

  def draw_desert_floor(canvas, step)
    (0...GRID_W).each do |gx|
      mid_start = 41 + (Math.sin(gx * 0.14) * 0.65).round
      dark_start = 46 + (Math.sin(gx * 0.11 + 1.6) * 0.65).round

      (HORIZON_Y...GRID_H).each do |gy|
        color = if gy < mid_start
                  FLOOR_LIT
                elsif gy < dark_start
                  FLOOR_MID
                else
                  FLOOR_DARK
                end
        canvas.px(gx, gy, color)
      end
    end

    # Calm amber heat-shimmer dashes along the sun-lit valley floor
    SHIMMERS.each do |shimmer|
      active = ((step + shimmer[:offset]) % shimmer[:period]) < 2
      next unless active

      canvas.hline(shimmer[:gx], shimmer[:gx] + shimmer[:width] - 1, shimmer[:gy], shimmer[:color])
    end

    # Sparse deterministic desert pebbles
    PEBBLES.each do |pebble|
      canvas.px(pebble[:gx], pebble[:gy], pebble[:color])
      canvas.px(pebble[:gx] + 1, pebble[:gy], pebble[:color]) if pebble[:wide]
    end

    # Long sunset cast shadow stretching left-down away from the low sun
    canvas.hline(SAGUARO_X - 21, SAGUARO_X - 1, SAGUARO_Y, SHADOW)
    canvas.hline(SAGUARO_X - 18, SAGUARO_X - 2, SAGUARO_Y + 1, SHADOW)
    canvas.hline(SAGUARO_X - 15, SAGUARO_X - 8, SAGUARO_Y + 2, SHADOW) # subtle soft taper
  end

  def draw_saguaro(canvas)
    # Main trunk (gx = 22..26, rooted at gy = 46, rising to dome at gy = 20)
    (21..SAGUARO_Y).each do |gy|
      canvas.px(22, gy, CACTUS_DARK)
      canvas.px(23, gy, CACTUS_MID)
      canvas.px(24, gy, CACTUS_DARK)
      canvas.px(25, gy, CACTUS_LIT)
      canvas.px(26, gy, CACTUS_RIM)
    end
    # Rounded trunk crown
    canvas.px(23, 20, CACTUS_MID)
    canvas.px(24, 20, CACTUS_LIT)
    canvas.px(25, 20, CACTUS_RIM)

    # Left arm (branches left at gy = 33..35, rounded outer elbow curving up at gx = 14..16)
    canvas.hline(16, 21, 35, CACTUS_DARK)
    canvas.hline(15, 21, 34, CACTUS_MID)
    canvas.hline(15, 21, 33, CACTUS_LIT)
    canvas.px(16, 33, CACTUS_RIM) # inner elbow catchlight
    canvas.px(21, 34, CACTUS_DARK)
    canvas.px(22, 33, CACTUS_MID)
    canvas.px(22, 34, CACTUS_MID)
    (25..33).each do |gy|
      canvas.px(14, gy, CACTUS_DARK)
      canvas.px(15, gy, CACTUS_MID)
      canvas.px(16, gy, CACTUS_LIT)
    end
    # Warm sunset kiss on sun-facing top inner lip of left arm
    canvas.px(16, 25, CACTUS_RIM)
    canvas.px(16, 26, CACTUS_RIM)
    canvas.px(15, 24, CACTUS_LIT)

    # Right arm (branches right at gy = 29..31, rounded outer elbow climbing toward sun)
    canvas.hline(27, 31, 31, CACTUS_DARK)
    canvas.hline(27, 32, 30, CACTUS_MID)
    canvas.hline(27, 32, 29, CACTUS_LIT)
    canvas.px(26, 29, CACTUS_LIT)
    canvas.px(26, 30, CACTUS_LIT)
    canvas.px(32, 30, CACTUS_RIM)
    (21..29).each do |gy|
      canvas.px(31, gy, CACTUS_MID)
      canvas.px(32, gy, CACTUS_LIT)
      canvas.px(33, gy, CACTUS_RIM)
    end
    canvas.px(32, 20, CACTUS_RIM)
    canvas.px(31, 21, CACTUS_DARK) # subtle rib shadow on back of upper right arm
  end

  def render_frame(step)
    canvas = PixelCanvas.new(GRID_W, GRID_H, SKY_PLUM)

    draw_sky(canvas)
    draw_stars(canvas, step)
    draw_sun(canvas, step)
    draw_cloud_sprite(canvas, CLOUD_HIGH, 54, 15, step)
    draw_cloud_sprite(canvas, CLOUD_LOW,  98, 22, step)
    draw_mesas(canvas)
    draw_desert_floor(canvas, step)
    draw_saguaro(canvas)

    canvas.to_art
  end

  def build_scene
    Asobi.nothing.animate(every: LOOP_DURATION) do |_picture, t|
      step = Studio::Ease.frame_index(t, STEPS)
      render_frame(step)
    end
  end
end

show EightBitSaguaroSunset.build_scene,
     on: EightBitSaguaroSunset::SKY_PLUM,
     paper: [EightBitSaguaroSunset::CANVAS_W, EightBitSaguaroSunset::CANVAS_H]
