# frozen_string_literal: true

require_relative "../../lib/studio"

# --- Tunable Parameters (edit live & save to hot-reload) -------------------
# Exact 9:16 vertical portrait for Instagram Reel (270x480 -> 4x = 1080x1920).
# 11 x 19 circles @ 20.5 spacing = 205 x 369 with uniform ~11.8% breathing margin.
COLS           = 11       # Columns of circles
ROWS           = 19       # Rows of circles
SPACING        = 20.5     # Center-to-center grid spacing
DOT_RADIUS     = 3.2      # Small solid circle radius

JITTER_X       = 3.2      # Max side-by-side horizontal drift (canvas units)
JITTER_Y       = 0.7      # Subtle vertical micro-drift for organic feel
SEED           = 42       # Deterministic per-circle randomness

HOLD_GREEN_SEC = 3.0      # Solid forest green hold before wave begins
SWEEP_SEC      = 3.5      # Duration of each color wave sweep across the grid
HOLD_MATCH_SEC = 1.0      # Brief settle in the matching color before returning
LOOP_SECONDS   = HOLD_GREEN_SEC + SWEEP_SEC + HOLD_MATCH_SEC + SWEEP_SEC # 11.0s

WAVE_BAND      = 0.36     # Softness of the color wave transition front
WAVE_CURVE     = 0.14     # Gentle vertical bow so the sweep feels fluid
WAVE_PULSE     = 0.08     # Subtle radius breath as the wave crest passes (0 = off)
RETURN_REVERSE = false    # false = continuous rolling wave; true = receding tide

BASE_COLOR     = "#3f9c62" # Solid forest green
SWEEP_COLOR    = "#d6ab56" # Matching warm sunlit gold
BACKGROUND     = "#080c0a" # Deep dark pine-black background
PAPER          = [270, 480].freeze
GRAIN          = true

TAU = 2.0 * Math::PI

def hex_to_rgb(hex)
  hex.delete("#").scan(/../).map { |c| c.to_i(16) }
end

def rgb_to_hex(r, g, b)
  format("#%02x%02x%02x", r.round.clamp(0, 255), g.round.clamp(0, 255), b.round.clamp(0, 255))
end

def lerp_color(rgb_a, rgb_b, mix)
  return BASE_COLOR if mix <= 0.0
  return SWEEP_COLOR if mix >= 1.0

  rgb_to_hex(
    rgb_a[0] + (rgb_b[0] - rgb_a[0]) * mix,
    rgb_a[1] + (rgb_b[1] - rgb_a[1]) * mix,
    rgb_a[2] + (rgb_b[2] - rgb_a[2]) * mix
  )
end

def smoothstep(x)
  c = x.clamp(0.0, 1.0)
  c * c * (3.0 - 2.0 * c)
end

BASE_RGB  = hex_to_rgb(BASE_COLOR).freeze
SWEEP_RGB = hex_to_rgb(SWEEP_COLOR).freeze

# Precompute deterministic grid positions, organic per-dot jitter harmonics,
# and normalized wave coordinates so the 11s cycle loops seamlessly at the
# same calm drift rate as the 18s square study.
rng = ::Random.new(SEED)
grid_w = (COLS - 1) * SPACING
grid_h = (ROWS - 1) * SPACING

raw_dots = []
ROWS.times do |row|
  row_norm = ROWS > 1 ? row.to_f / (ROWS - 1) : 0.5
  y = -grid_h / 2.0 + row * SPACING

  COLS.times do |col|
    col_norm = COLS > 1 ? col.to_f / (COLS - 1) : 0.5
    x = -grid_w / 2.0 + col * SPACING

    raw_dots << {
      x: x,
      y: y,
      wave_raw: col_norm + WAVE_CURVE * Math.sin(row_norm * Math::PI),
      fx1: rng.rand(1..2),
      fx2: rng.rand(3..4),
      fy1: rng.rand(1..2),
      px1: rng.rand * TAU,
      px2: rng.rand * TAU,
      py1: rng.rand * TAU,
      amp_x: 0.65 + rng.rand * 0.50,
      amp_y: 0.45 + rng.rand * 0.55
    }
  end
end

min_u, max_u = raw_dots.map { |d| d[:wave_raw] }.minmax
span_u = (max_u - min_u).zero? ? 1.0 : (max_u - min_u)

DOTS = raw_dots.map do |d|
  d.merge(u: (d[:wave_raw] - min_u) / span_u).freeze
end.freeze

# Returns color blend factor in 0.0 (forest green) .. 1.0 (matching gold)
# for a circle at normalized wave coordinate +u+ at elapsed time +sec+.
def wave_mix(u, sec)
  return 0.0 if sec <= HOLD_GREEN_SEC

  forward_end = HOLD_GREEN_SEC + SWEEP_SEC
  if sec < forward_end
    p = (sec - HOLD_GREEN_SEC) / SWEEP_SEC
    front = p * (1.0 + WAVE_BAND)
    return smoothstep((front - u) / WAVE_BAND)
  end

  return_start = forward_end + HOLD_MATCH_SEC
  return 1.0 if sec < return_start

  p = (sec - return_start) / SWEEP_SEC
  front = p * (1.0 + WAVE_BAND)
  u_ret = RETURN_REVERSE ? (1.0 - u) : u
  1.0 - smoothstep((front - u_ret) / WAVE_BAND)
end

BASE_DOT = circle(DOT_RADIUS).colored(BASE_COLOR)

verdant_grid = nothing.animate(every: LOOP_SECONDS) do |_picture, t|
  sec = t * LOOP_SECONDS

  DOTS.map do |dot|
    # Slow, gently irregular side-by-side jitter (integer harmonics = seamless loop)
    wander_x = 0.68 * Math.sin(TAU * dot[:fx1] * t + dot[:px1]) +
               0.32 * Math.sin(TAU * dot[:fx2] * t + dot[:px2])
    dx = JITTER_X * dot[:amp_x] * wander_x
    dy = JITTER_Y * dot[:amp_y] * Math.sin(TAU * dot[:fy1] * t + dot[:py1])

    mix = wave_mix(dot[:u], sec)

    shape = if mix <= 0.0
              BASE_DOT
            else
              crest = 4.0 * mix * (1.0 - mix) # Peaks at 1.0 right along the wave front
              r = DOT_RADIUS * (1.0 + WAVE_PULSE * crest)
              circle(r).colored(lerp_color(BASE_RGB, SWEEP_RGB, mix))
            end

    shape.move(right: dot[:x] + dx, down: dot[:y] + dy)
  end.reduce(:+)
end

show verdant_grid, on: BACKGROUND, paper: PAPER, grain: GRAIN
