# frozen_string_literal: true

require_relative "../../lib/studio"

# 116 — Eight-Bit Rocky Mountains
# Crisp 96x54 pixel-grid bluebird Colorado winter vista (triptych finale with
# 111-eight-bit-palm-beach and 115-eight-bit-saguaro-sunset): jagged sunlit
# Fourteeners, granite crags, summit spindrift plume, timberline evergreens,
# snow-dusted spruce trio, and diamond-dust meadow sparkles (no falling snow).
# (480x270 16:9, 8.0s seamless loop, 40 stepped states at 5 fps).

module EightBitRockyMountains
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
  SEED          = 113

  # Bluebird Colorado NES palette
  SKY_TOP      = "#1d64d8"
  SKY_MID      = "#3c94f4"
  SKY_HORIZ    = "#88ccff"
  SUN_CORE     = "#fffce8"
  SUN_RIM      = "#ffe478"
  CLOUD_WHITE  = "#fcfcfc"
  CLOUD_SHADE  = "#c8e4f8"
  FOOTHILL     = "#446894"
  SNOW_LIT     = "#fcfcfc"
  SNOW_DRIFT   = "#dce8fa"
  SNOW_SHADE   = "#b4ccf0"
  SNOW_DEEP    = "#7c9cd0"
  SNOW_SHADOW  = "#9cb8e4"
  PLUME_LIGHT  = "#dceeff"
  ROCK_LIT     = "#5c687c"
  ROCK_DARK    = "#343c4e"
  TREELINE_MID = "#244844"
  TREELINE_DK  = "#183434"
  PINE_DARK    = "#14382c"
  PINE_MID     = "#245c44"
  TRUNK        = "#4c3424"
  SNOW_CAP_SH  = "#c8dcf8"
  GLINT_GOLD   = "#fffce8"
  GLINT_ICE    = "#88d8ff"

  SUN_CX  = 80
  SUN_CY  = 9
  CLOUD_Y = 4

  CLOUD_SPRITE = [
    ".....WWWWWW.......",
    "...WWWWWWWWWW..W..",
    ".WWWWWWWWWWWWWWWW.",
    "WWWWWWWWWWWWWWWWWW",
    ".SSSSSSSSSSSSSSSS."
  ].freeze

  CLOUD_COLORS = {
    "W" => CLOUD_WHITE,
    "S" => CLOUD_SHADE
  }.freeze

  # Foreground left-third snow-dusted Colorado spruce trio.
  SPRUCE_TREES = [
    { cx: 8,  base_y: 44, tiers: 5, trunk_w: 1, half_span: 5 },
    { cx: 26, base_y: 45, tiers: 4, trunk_w: 1, half_span: 4 },
    { cx: 17, base_y: 47, tiers: 6, trunk_w: 2, half_span: 7 }
  ].freeze

  # Precomputed mountain silhouettes & directional ridge spines.
  FOOTHILL_Y = Array.new(GRID_W) do |gx|
    if gx < 20
      (28.0 + (gx * 0.42) + Math.sin(gx * 0.35) * 0.6).round
    elsif gx > 72
      (36.0 - ((gx - 72) * 0.32) + Math.sin(gx * 0.31) * 0.6).round
    else
      38
    end
  end.freeze

  RNG = ::Random.new(SEED)

  # Deterministic jagged timberline spruce tips hugging the valley edge.
  TIMBERLINE_Y = Array.new(GRID_W) do |gx|
    base = 37 + (Math.sin(gx * 0.12) * 0.7).round
    spire = ((gx % 3).zero? ? -2 : -1) + (RNG.rand < 0.28 ? -1 : 0)
    (base + spire).clamp(33, 38)
  end.freeze

  # Deterministic diamond-dust sunlight sparkles across the open sunlit snowfield.
  SNOW_GLINTS = Array.new(12) do |idx|
    gx = RNG.rand(33..92)
    gy = RNG.rand(41..51)
    period = [4, 5, 8, 10][idx % 4]
    offset = RNG.rand(0...period)
    color = idx.even? ? GLINT_GOLD : GLINT_ICE
    { gx:, gy:, period:, offset:, color: }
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
    (0..38).each do |gy|
      if gy < 11
        canvas.hline(0, GRID_W - 1, gy, SKY_TOP)
      elsif gy == 11
        (0...GRID_W).each { |gx| canvas.px(gx, gy, (gx + gy).even? ? SKY_TOP : SKY_MID) }
      elsif gy < 22
        canvas.hline(0, GRID_W - 1, gy, SKY_MID)
      elsif gy == 22
        (0...GRID_W).each { |gx| canvas.px(gx, gy, (gx + gy).even? ? SKY_MID : SKY_HORIZ) }
      else
        canvas.hline(0, GRID_W - 1, gy, SKY_HORIZ)
      end
    end
  end

  def draw_sun(canvas)
    (-6..6).each do |dy|
      (-6..6).each do |dx|
        dist_sq = dx * dx + dy * dy
        next if dist_sq > 27

        color = dist_sq <= 16 ? SUN_CORE : SUN_RIM
        canvas.px(SUN_CX + dx, SUN_CY + dy, color)
      end
    end
  end

  def draw_cloud(canvas, step)
    cx = ((46 + step * 3) % CLOUD_WRAP_W) - 20
    CLOUD_SPRITE.each_with_index do |row_str, ry|
      row_str.each_char.with_index do |ch, rx|
        color = CLOUD_COLORS[ch]
        canvas.px(cx + rx, CLOUD_Y + ry, color) if color
      end
    end
  end

  def draw_peak(canvas, peak_x:, peak_y:, left_slope:, right_slope:, ridge_drift:, rocks:, base_y: 38)
    (peak_y..base_y).each do |gy|
      dy = gy - peak_y
      left_x = (peak_x - dy * left_slope - Math.sin(dy * 0.45) * 0.9).round
      right_x = (peak_x + dy * right_slope + Math.cos(dy * 0.38) * 0.8).round
      ridge_x = (peak_x + dy * ridge_drift + Math.sin(dy * 0.55) * 1.1).round

      (left_x..right_x).each do |gx|
        west_face = gx < ridge_x
        edge_band = west_face && gx <= left_x + 2
        color = if west_face
                  edge_band && dy > 4 ? SNOW_DEEP : SNOW_SHADE
                else
                  SNOW_LIT
                end

        # Carve natural diagonal granite ledges and couloirs into steep faces
        rock_hit = rocks.any? do |band|
          next false unless dy.between?(band[:y0], band[:y1])

          rel_y = dy - band[:y0]
          shift = (west_face ? -rel_y : rel_y) * 0.45
          dx = gx - ridge_x - shift.round
          next false unless dx.between?(band[:dx0], band[:dx1])

          # Break edges organically along diagonal strata rather than vertical slits
          edge = dx == band[:dx0] || dx == band[:dx1]
          !edge || (gy + dx).even?
        end
        if rock_hit
          color = west_face ? ROCK_DARK : ROCK_LIT
        elsif west_face && gx == ridge_x - 1 && dy > 2 && dy.even?
          color = SNOW_DEEP
        end

        canvas.px(gx, gy, color)
      end
    end
  end

  def draw_mountains(canvas)
    (0...GRID_W).each do |gx|
      fy = FOOTHILL_Y[gx]
      (fy..38).each { |gy| canvas.px(gx, gy, FOOTHILL) }
    end

    # Secondary rugged left-center peak
    draw_peak(
      canvas,
      peak_x: 34,
      peak_y: 19,
      left_slope: 1.05,
      right_slope: 0.95,
      ridge_drift: -0.18,
      rocks: [
        { y0: 4, y1: 7, dx0: -6, dx1: -2, mod: 5 },
        { y0: 9, y1: 13, dx0: 1, dx1: 5, mod: 4 },
        { y0: 12, y1: 16, dx0: -10, dx1: -5, mod: 4 }
      ]
    )

    # Distant eastern shoulder spur framing the right horizon
    draw_peak(
      canvas,
      peak_x: 82,
      peak_y: 23,
      left_slope: 1.15,
      right_slope: 1.25,
      ridge_drift: -0.12,
      rocks: [
        { y0: 5, y1: 9, dx0: -6, dx1: -1, mod: 4 },
        { y0: 7, y1: 11, dx0: 2, dx1: 6, mod: 5 }
      ]
    )

    # Hero Fourteener peak towering center-right
    draw_peak(
      canvas,
      peak_x: 57,
      peak_y: 12,
      left_slope: 1.02,
      right_slope: 1.12,
      ridge_drift: -0.22,
      rocks: [
        { y0: 3, y1: 6, dx0: -5, dx1: -1, mod: 6 },
        { y0: 8, y1: 12, dx0: -10, dx1: -3, mod: 5 },
        { y0: 7, y1: 10, dx0: 2, dx1: 6, mod: 4 },
        { y0: 14, y1: 19, dx0: -14, dx1: -6, mod: 4 },
        { y0: 15, y1: 20, dx0: 4, dx1: 11, mod: 5 }
      ]
    )
  end

  def draw_spindrift_plume(canvas, step)
    # Delicate dry snow banner streaming leeward (rightward) off the main summit ridge
    phase = Studio::Ease::TAU * (step / 20.0)
    (1..13).each do |dist|
      wave = Math.sin(phase - dist * 0.45) * (0.35 + dist * 0.05)
      py = (12 + dist * 0.14 + wave).round
      gx = 57 + dist
      fade_gap = dist > 7 && ((gx + step) % 3).zero?
      next if fade_gap

      color = dist <= 6 ? SNOW_LIT : PLUME_LIGHT
      canvas.px(gx, py, color)
      canvas.px(gx, py + 1, PLUME_LIGHT) if dist <= 5 && ((gx - step) % 2).zero?
    end
  end

  def draw_treeline(canvas)
    (0...GRID_W).each do |gx|
      top_y = TIMBERLINE_Y[gx]
      (top_y..39).each do |gy|
        shade = gx.even? || gy > top_y + 1 ? TREELINE_DK : TREELINE_MID
        canvas.px(gx, gy, shade)
      end
    end
  end

  def draw_meadow(canvas, step)
    (0...GRID_W).each do |gx|
      drift1 = 41 + (Math.sin(gx * 0.09) * 0.9).round
      drift2 = 46 + (Math.sin(gx * 0.08 + 2.1) * 1.1).round
      drift3 = 50 + (Math.cos(gx * 0.11 + 0.8) * 0.8).round

      (39...GRID_H).each do |gy|
        color = if gy == drift1 || gy == drift2 || (gy > drift2 && gy < drift3 && gx < 44)
                  SNOW_DRIFT
                elsif gy == drift3 && (gx > 52 || gx < 30)
                  SNOW_SHADE
                else
                  SNOW_LIT
                end
        canvas.px(gx, gy, color)
      end
    end

    # Crisp cool blue-lavender cast shadows leftward away from the right-side sun
    SPRUCE_TREES.each do |tree|
      len = tree[:half_span] + 4
      canvas.hline(tree[:cx] - len, tree[:cx] - 1, tree[:base_y], SNOW_SHADOW)
      canvas.hline(tree[:cx] - len + 2, tree[:cx], tree[:base_y] + 1, SNOW_SHADOW)
    end

    # Diamond-dust sunlight glints strictly on the sunlit meadow (not falling snow)
    SNOW_GLINTS.each do |glint|
      active = ((step + glint[:offset]) % glint[:period]) < 2
      next unless active

      canvas.px(glint[:gx], glint[:gy], glint[:color])
    end
  end

  def draw_spruce(canvas, tree)
    cx = tree[:cx]
    base_y = tree[:base_y]
    tiers = tree[:tiers]

    # Grounded trunk base peeking cleanly beneath the lowest bough tier
    trunk_h = 2
    trunk_left = cx - (tree[:trunk_w] / 2)
    (0...trunk_h).each do |dy|
      canvas.hline(trunk_left, trunk_left + tree[:trunk_w] - 1, base_y - dy, TRUNK)
    end

    # Tiered evergreen boughs with crisp white snow pillows on upper sunlit shelves
    tiers.times do |tier_idx|
      frac = (tier_idx + 1) / Float(tiers)
      hw = [(tree[:half_span] * frac).round, 1].max
      tier_y = base_y - trunk_h - ((tiers - 1 - tier_idx) * 3)

      # Upper snow-dusted shelf
      (0..1).each do |row|
        row_hw = [hw - (1 - row), 0].max
        ((cx - row_hw)..(cx + row_hw)).each do |gx|
          is_bough = row.zero? ? ((gx - cx).abs <= [row_hw - 1, 0].max) : true
          next unless is_bough

          if row.zero?
            canvas.px(gx, tier_y - 2, gx < cx ? SNOW_CAP_SH : SNOW_LIT)
          elsif (gx - cx).abs >= row_hw - 1 || gx >= cx
            canvas.px(gx, tier_y - 1, gx < cx ? SNOW_CAP_SH : SNOW_LIT)
          else
            canvas.px(gx, tier_y - 1, PINE_MID)
          end
        end
      end

      # Deep evergreen foliage row underneath snow shelf
      ((cx - hw)..(cx + hw)).each do |gx|
        color = gx <= cx ? PINE_DARK : PINE_MID
        canvas.px(gx, tier_y, color)
      end

      # Hanging jagged bough tips on wider lower tiers
      next unless hw >= 3

      canvas.px(cx - hw, tier_y + 1, PINE_DARK)
      canvas.px(cx + hw, tier_y + 1, PINE_MID)
      canvas.px(cx - hw + 2, tier_y + 1, PINE_DARK) if hw >= 5
      canvas.px(cx + hw - 2, tier_y + 1, PINE_MID) if hw >= 5
    end

    # Sharp snow-kissed leader tip
    tip_y = base_y - trunk_h - ((tiers - 1) * 3) - 3
    canvas.px(cx, tip_y, SNOW_LIT)
  end

  def render_frame(step)
    canvas = PixelCanvas.new(GRID_W, GRID_H, SKY_TOP)

    draw_sky(canvas)
    draw_sun(canvas)
    draw_cloud(canvas, step)
    draw_mountains(canvas)
    draw_spindrift_plume(canvas, step)
    draw_treeline(canvas)
    draw_meadow(canvas, step)
    SPRUCE_TREES.each { |tree| draw_spruce(canvas, tree) }

    canvas.to_art
  end

  def build_scene
    Asobi.nothing.animate(every: LOOP_DURATION) do |_picture, t|
      step = Studio::Ease.frame_index(t, STEPS)
      render_frame(step)
    end
  end
end

show EightBitRockyMountains.build_scene,
     on: EightBitRockyMountains::SKY_TOP,
     paper: [EightBitRockyMountains::CANVAS_W, EightBitRockyMountains::CANVAS_H]
