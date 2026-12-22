# frozen_string_literal: true

require_relative "../../lib/studio"

# 111 — Eight-Bit Palm Beach
# Crisp 96x54 pixel-grid tropical vista with a swaying hero palm, rolling whitecap
# waves, dithered NES cyan sky, pixel sun, and a single drifting cloud.
# (480x270 16:9, 8.0s seamless loop, 40 stepped states at 5 fps).

module EightBitPalmBeach
  GRID_W     = 96
  GRID_H     = 54
  PIXEL_SIZE = 5
  CANVAS_W   = GRID_W * PIXEL_SIZE # 480
  CANVAS_H   = GRID_H * PIXEL_SIZE # 270
  HALF_W     = CANVAS_W / 2
  HALF_H     = CANVAS_H / 2

  LOOP_DURATION = 8.0
  STEPS         = 40 # 5 fps authentic NES sprite-sheet cadence (6 video frames/step at 30 fps)
  WAVE_PERIOD   = 20 # 4.0s per incoming wave roll (2 cycles per loop)
  CLOUD_WRAP_W  = 120
  SEED          = 111

  # Sunny Tropical NES palette
  SKY_TOP      = "#3cbcfc"
  SKY_MID      = "#70d8ff"
  SKY_HORIZ    = "#b8f0ff"
  SUN_CORE     = "#fce85c"
  SUN_RIM      = "#f8b800"
  CLOUD_WHITE  = "#fcfcfc"
  CLOUD_SHADE  = "#b8e4f8"
  SEA_DEEP     = "#0048b8"
  SEA_MID      = "#0078e8"
  SEA_SHALLOW  = "#24b4dc"
  FOAM_WHITE   = "#fcfcfc"
  FOAM_WASH    = "#b8f0ff"
  SAND_LIT     = "#f8e090"
  SAND_MID     = "#e8c068"
  SAND_WET     = "#c89448"
  SAND_SPECK   = "#b47c38"
  PALM_SHADOW  = "#c4984c"
  TRUNK_LIT    = "#c48844"
  TRUNK_MID    = "#9c6030"
  TRUNK_DARK   = "#6c4020"
  COCONUT_LIT  = "#8c5028"
  COCONUT_DARK = "#5c3018"
  FROND_LIT    = "#74d448"
  FROND_MID    = "#2ca83c"
  FROND_DARK   = "#186c28"

  HORIZON_Y = 27
  SUN_CX    = 76
  SUN_CY    = 10
  PALM_BX   = 24
  PALM_BY   = 46
  PALM_H    = 26
  CLOUD_Y   = 3

  CLOUD_SPRITE = [
    "......WWWW........",
    "....WWWWWWWW..WW..",
    "..WWWWWWWWWWWWWWW.",
    ".WWWWWWWWWWWWWWWW.",
    "WWWWWWWWWWWWWWWWWW",
    ".SSSSSSSSSSSSSSSS."
  ].freeze

  CLOUD_COLORS = {
    "W" => CLOUD_WHITE,
    "S" => CLOUD_SHADE
  }.freeze

  # Back-to-front palm fronds radiating from crown hub.
  # reach_x / rise_y control initial launch vector; droop pulls the tip downward.
  BACK_FRONDS = [
    { reach_x: -15.5, rise_y: -1.5, droop: 9.0, phase: 0.45, tone: :dark, max_leaf: 3 },
    { reach_x: 15.0,  rise_y: -0.5, droop: 8.5, phase: 0.85, tone: :dark, max_leaf: 3 },
    { reach_x: -13.0, rise_y: -9.5, droop: 7.5, phase: 0.25, tone: :mid,  max_leaf: 3 }
  ].freeze

  FRONT_FRONDS = [
    { reach_x: -7.5,  rise_y: -10.5, droop: 6.5, phase: 0.15, tone: :lit, max_leaf: 2 },
    { reach_x: 14.0,  rise_y: -10.0, droop: 7.5, phase: 0.65, tone: :lit, max_leaf: 3 },
    { reach_x: -17.0, rise_y: -5.0,  droop: 9.5, phase: 1.05, tone: :mid, max_leaf: 3 },
    { reach_x: 20.0,  rise_y: -4.5,  droop: 9.5, phase: 1.35, tone: :lit, max_leaf: 3 }
  ].freeze

  # Curved shore profile descending gracefully from left bank toward right edge.
  SHORE_Y = Array.new(GRID_W) do |gx|
    base = 41.0 + 8.5 * ((gx / Float(GRID_W - 1))**1.45) + 0.45 * Math.sin(gx * 0.13)
    base.round
  end.freeze

  # Deterministic sparse sand speckles (fixed across loop frames).
  RNG = ::Random.new(SEED)
  SAND_SPECKLES = Array.new(18) do
    gx = RNG.rand(2...(GRID_W - 2))
    min_y = [SHORE_Y[gx] + 3, GRID_H - 2].min
    next nil if min_y >= GRID_H - 1

    gy = RNG.rand(min_y...(GRID_H - 1))
    color = RNG.rand < 0.6 ? SAND_SPECK : SAND_MID
    [gx, gy, color]
  end.compact.freeze

  # Deterministic sun-glint pool fanning gently outward beneath the sun.
  SUN_GLINTS = Array.new(10) do |idx|
    gy = HORIZON_Y + 1 + (idx % 7)
    spread = 2 + ((gy - HORIZON_Y) * 0.9).round
    gx = SUN_CX + RNG.rand(-spread..spread)
    width = gy <= HORIZON_Y + 3 ? 2 : 3
    period = [4, 5, 10][idx % 3]
    offset = RNG.rand(0...period)
    color = gy <= HORIZON_Y + 4 ? SUN_CORE : FOAM_WHITE
    { gx:, gy:, width:, period:, offset:, color: }
  end.freeze

  # Integer grid buffer that compiles horizontal RLE runs into one compound
  # Asobi::Path per color (keeps SVG/HTML tiny with exact world-space integers).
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
    (0...HORIZON_Y).each do |gy|
      if gy < 11
        canvas.hline(0, GRID_W - 1, gy, SKY_TOP)
      elsif gy == 11
        (0...GRID_W).each { |gx| canvas.px(gx, gy, (gx + gy).even? ? SKY_TOP : SKY_MID) }
      elsif gy < 20
        canvas.hline(0, GRID_W - 1, gy, SKY_MID)
      elsif gy == 20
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
        next if dist_sq > 29

        color = dist_sq <= 17 ? SUN_CORE : SUN_RIM
        canvas.px(SUN_CX + dx, SUN_CY + dy, color)
      end
    end
  end

  def draw_cloud(canvas, step)
    cx = ((60 + step * 3) % CLOUD_WRAP_W) - 20
    CLOUD_SPRITE.each_with_index do |row_str, ry|
      row_str.each_char.with_index do |ch, rx|
        color = CLOUD_COLORS[ch]
        next unless color

        canvas.px(cx + rx, CLOUD_Y + ry, color)
      end
    end
  end

  def draw_ocean_base(canvas, step)
    (HORIZON_Y...GRID_H).each do |gy|
      color = if gy <= 30
                SEA_DEEP
              elsif gy <= 35
                SEA_MID
              else
                SEA_SHALLOW
              end

      (0...GRID_W).each do |gx|
        canvas.px(gx, gy, color) if gy <= SHORE_Y[gx] + 2
      end
    end

    # Shimmering warm sun glints beneath the sun
    SUN_GLINTS.each do |glint|
      active = ((step + glint[:offset]) % glint[:period]) < 2
      next unless active
      next if glint[:gy] >= SHORE_Y[glint[:gx].clamp(0, GRID_W - 1)] - 1

      canvas.hline(glint[:gx], glint[:gx] + glint[:width] - 1, glint[:gy], glint[:color])
    end
  end

  def draw_wave_band(canvas, step, phase_offset)
    u = ((step + phase_offset) % WAVE_PERIOD) / Float(WAVE_PERIOD)

    # Approach (0.0..0.72) sweeps smoothly shoreward; swash recedes (0.72..1.0).
    if u < 0.72
      approach = u / 0.72
      dist_from_shore = 12.0 * (1.0 - approach) - 0.5 * approach
      mid_roll = approach > 0.30 && approach < 0.85
      broken = approach < 0.18
    else
      recede = (u - 0.72) / 0.28
      dist_from_shore = -0.5 + 1.4 * recede
      mid_roll = false
      broken = recede > 0.45
    end

    (0...GRID_W).each do |gx|
      swell = Math.sin(gx * 0.16 + phase_offset * 0.5)
      wy = (SHORE_Y[gx] - dist_from_shore + swell * 0.35).round
      next if wy <= HORIZON_Y + 1 || wy >= GRID_H

      # Subtle dark trough just ahead of the incoming swell for 3D depth
      if u < 0.62 && wy + 1 < SHORE_Y[gx]
        trough = wy + 1 <= 35 ? SEA_DEEP : SEA_MID
        canvas.px(gx, wy + 1, trough)
      end

      skip_crest = broken && ((gx + step) % 4).zero?
      canvas.px(gx, wy, FOAM_WHITE) unless skip_crest

      # Gentle thicker curl on swell peaks during mid approach
      curl_peak = mid_roll && swell > 0.40 && wy - 1 > HORIZON_Y + 1
      canvas.px(gx, wy - 1, FOAM_WHITE) if curl_peak

      # Soft lacy wash behind the near-shore crest (avoids comb spikes on far swells)
      near_shore = u >= 0.42
      wash_y = curl_peak ? wy - 2 : wy - 1
      show_wash = near_shore && wash_y > HORIZON_Y + 1 && ((gx + step) % 3) != 0
      canvas.px(gx, wash_y, FOAM_WASH) if show_wash
    end
  end

  def draw_beach(canvas, step)
    tide_phase = Math.sin(Studio::Ease::TAU * (step % WAVE_PERIOD) / Float(WAVE_PERIOD))
    lap_shift = tide_phase > 0.35 ? -1 : 0

    (0...GRID_W).each do |gx|
      shore = SHORE_Y[gx] + (Math.sin(gx * 0.18).positive? ? lap_shift : 0)
      canvas.px(gx, shore, SAND_WET)
      canvas.px(gx, shore + 1, SAND_WET) if (gx + 2) % 5 != 0

      ((shore + 1)...GRID_H).each do |gy|
        next if gy == shore + 1 && (gx + 2) % 5 != 0

        depth = gy - shore
        sand_color = depth <= 3 ? SAND_MID : SAND_LIT
        canvas.px(gx, gy, sand_color)
      end
    end

    # Sparse deterministic dry sand speckles
    SAND_SPECKLES.each do |gx, gy, color|
      canvas.px(gx, gy, color) if gy > SHORE_Y[gx] + 2
    end

    # Grounded palm shadow cast down-left away from upper-right sun
    (0..11).each do |dist|
      sx = PALM_BX - dist
      sy = PALM_BY + (dist / 4)
      canvas.px(sx, sy, PALM_SHADOW)
      canvas.px(sx, sy + 1, PALM_SHADOW) if dist < 9
    end
    canvas.hline(PALM_BX - 16, PALM_BX - 8, PALM_BY + 3, PALM_SHADOW)
    canvas.hline(PALM_BX - 14, PALM_BX - 10, PALM_BY + 4, PALM_SHADOW)
  end

  def sway_value(step, phase_offset = 0.0)
    # 2 gentle breeze cycles per 8.0s loop + subtle 1-cycle breath modulation
    primary = Math.sin(Studio::Ease::TAU * (step / 20.0) - phase_offset)
    secondary = Math.sin(Studio::Ease::TAU * (step / Float(STEPS)) - phase_offset * 0.5)
    primary * 0.72 + secondary * 0.28
  end

  def trunk_point(height_idx, sway)
    p = height_idx / Float(PALM_H)
    curve_x = 8.5 * (p**1.35)
    flex_x = sway * 1.45 * (p**1.65)
    [(PALM_BX + curve_x + flex_x).round, PALM_BY - height_idx]
  end

  def draw_trunk(canvas, sway)
    prev_left = nil
    (0..PALM_H).each do |h|
      tx, ty = trunk_point(h, sway)
      width = if h < 4
                4
              elsif h < 15
                3
              else
                2
              end
      left_x = tx - (width / 2)
      # Clamp horizontal jump across width transitions so no bark pixel detaches
      left_x = left_x.clamp(prev_left - 1, prev_left + 1) if prev_left
      prev_left = left_x
      ring_row = (h % 3).zero? && h.positive?

      width.times do |i|
        dark_ring = ring_row && (i.zero? || (i == 1 && width >= 3))
        color = if i == width - 1
                  TRUNK_LIT
                elsif dark_ring
                  TRUNK_DARK
                else
                  TRUNK_MID
                end
        canvas.px(left_x + i, ty, color)
      end
    end

    # Slightly flared root toes anchoring base into sand mound
    canvas.px(PALM_BX - 3, PALM_BY, TRUNK_DARK)
    canvas.px(PALM_BX + 2, PALM_BY, TRUNK_LIT)
  end

  def draw_coconuts(canvas, crown_x, crown_y)
    positions = [
      [crown_x - 1, crown_y + 1],
      [crown_x + 1, crown_y + 1],
      [crown_x,     crown_y + 2]
    ]
    positions.each do |cx, cy|
      canvas.px(cx, cy, COCONUT_DARK)
      canvas.px(cx + 1, cy, COCONUT_LIT)
      canvas.px(cx, cy + 1, COCONUT_DARK)
    end
  end

  def frond_colors(tone)
    case tone
    when :dark
      [FROND_MID, FROND_DARK, FROND_DARK]
    when :mid
      [FROND_MID, FROND_MID, FROND_DARK]
    else
      [FROND_LIT, FROND_MID, FROND_DARK]
    end
  end

  def draw_frond(canvas, crown_x, crown_y, frond, step)
    local_sway = sway_value(step, frond[:phase])
    spine_color, leaf_color, tip_color = frond_colors(frond[:tone])

    samples = 24
    drawn_spine = {}
    (0..samples).each do |idx|
      u = idx / Float(samples)
      fx = (crown_x + (frond[:reach_x] + local_sway * 1.9) * u).round
      fy = (crown_y + frond[:rise_y] * u + frond[:droop] * (u**1.85) + local_sway * 0.95 * (u**1.4)).round
      canvas.px(fx, fy, spine_color)
      drawn_spine[fx] = fy if !drawn_spine.key?(fx) || fy > drawn_spine[fx]
    end

    # Feathered vertical pixel leaflets drooping under the arch spine
    drawn_spine.each do |gx, spine_y|
      dist = (gx - crown_x).abs
      max_dist = frond[:reach_x].abs
      next if dist <= 1 || max_dist < 1.0

      frac = dist / max_dist
      next if frac > 0.96

      # Occasional crisp 1px gap creates unmistakable serrated palm silhouette
      next if dist % 4 == 2 && frac > 0.25 && frac < 0.85

      envelope = Math.sin(Math::PI * frac)
      leaf_len = (frond[:max_leaf] * envelope).round
      leaf_len = 1 if leaf_len < 1 && frac > 0.15 && frac < 0.88

      (1..leaf_len).each do |dy|
        color = dy == leaf_len && leaf_len >= 2 ? tip_color : leaf_color
        canvas.px(gx, spine_y + dy, color)
      end
    end
  end

  def render_frame(step)
    canvas = PixelCanvas.new(GRID_W, GRID_H, SKY_TOP)
    sway = sway_value(step)
    crown_x, crown_y = trunk_point(PALM_H, sway)

    draw_sky(canvas)
    draw_sun(canvas)
    draw_cloud(canvas, step)
    draw_ocean_base(canvas, step)
    draw_wave_band(canvas, step, 0)
    draw_wave_band(canvas, step, WAVE_PERIOD / 2)
    draw_beach(canvas, step)

    BACK_FRONDS.each { |frond| draw_frond(canvas, crown_x, crown_y, frond, step) }
    draw_trunk(canvas, sway)
    draw_coconuts(canvas, crown_x, crown_y)
    FRONT_FRONDS.each { |frond| draw_frond(canvas, crown_x, crown_y, frond, step) }

    canvas.to_art
  end

  def build_scene
    Asobi.nothing.animate(every: LOOP_DURATION) do |_picture, t|
      step = Studio::Ease.frame_index(t, STEPS)
      render_frame(step)
    end
  end
end

show EightBitPalmBeach.build_scene,
     on: EightBitPalmBeach::SKY_TOP,
     paper: [EightBitPalmBeach::CANVAS_W, EightBitPalmBeach::CANVAS_H]
