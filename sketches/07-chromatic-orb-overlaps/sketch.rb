# frozen_string_literal: true

require_relative "../../lib/studio"

# --- Tunable Parameters (edit live & save to hot-reload) -------------------
# Exact 16:9 widescreen (480x270 -> 4x = 1920x1080).
PAPER        = [480, 270].freeze
WRAP_W       = PAPER[0].to_f
WRAP_H       = PAPER[1].to_f
BACKGROUND   = "#101218" # Deep charcoal so screen-blended overlaps stay vivid
GRAIN        = true

LOOP_SECONDS = 20.0      # Slow, hypnotic seamless toroidal loop
ORB_OPACITY  = 0.64      # Semi-transparent stained glass; prevents early whiteout

# 5 very large stained-glass circles with mid-intensity jewel colors.
# Using native GPU `blended(:screen)`, every 2-, 3-, 4-, and 5-way overlap
# smoothly blooms into a brighter, distinct color with zero flicker.
# Paths are anchored around t = 0.5 so all 5 converge near center mid-loop
# while curving freely and wrapping seamlessly across opposite screen edges.
ORBS = [
  {
    color: "#c43058", # Rose Crimson
    radius: 78.0,
    cx: -26.0, cy: -14.0,
    vx: 1, vy: 1,
    ax: 66.0, ay: 42.0, fx: 1, fy: 2, px: 0.3, py: 1.1
  },
  {
    color: "#2c64cc", # Cobalt Blue
    radius: 84.0,
    cx: 28.0, cy: -12.0,
    vx: -1, vy: 1,
    ax: 58.0, ay: 48.0, fx: 2, fy: 1, px: 1.4, py: 0.4
  },
  {
    color: "#22a876", # Emerald Seafoam
    radius: 74.0,
    cx: -18.0, cy: 18.0,
    vx: 1, vy: -1,
    ax: 70.0, ay: 38.0, fx: 1, fy: 2, px: 2.5, py: 2.0
  },
  {
    color: "#c87e22", # Warm Amber
    radius: 80.0,
    cx: 22.0, cy: 16.0,
    vx: -1, vy: -1,
    ax: 54.0, ay: 46.0, fx: 2, fy: 1, px: 0.8, py: 2.7
  },
  {
    color: "#883ec4", # Soft Violet
    radius: 70.0,
    cx: 0.0, cy: -2.0,
    vx: 0, vy: 2,
    ax: 94.0, ay: 34.0, fx: 1, fy: 1, px: 1.9, py: 0.6
  }
].freeze

TAU        = 2.0 * Math::PI
CONVERGE_T = 0.5

# Smooth curved position wrapped seamlessly onto the 16:9 canvas torus.
def orb_position(orb, t)
  dt    = t - CONVERGE_T
  x_ref = orb[:ax] * Math.sin(TAU * orb[:fx] * CONVERGE_T + orb[:px])
  y_ref = orb[:ay] * Math.sin(TAU * orb[:fy] * CONVERGE_T + orb[:py])

  ux = orb[:cx] + orb[:vx] * WRAP_W * dt + orb[:ax] * Math.sin(TAU * orb[:fx] * t + orb[:px]) - x_ref
  uy = orb[:cy] + orb[:vy] * WRAP_H * dt + orb[:ay] * Math.sin(TAU * orb[:fy] * t + orb[:py]) - y_ref

  wx = ((ux + WRAP_W / 2.0) % WRAP_W) - WRAP_W / 2.0
  wy = ((uy + WRAP_H / 2.0) % WRAP_H) - WRAP_H / 2.0
  [wx, wy]
end

# Render the orb plus any wrapped counterpart(s) when straddling an edge/corner.
def build_orb(orb, t)
  x, y = orb_position(orb, t)
  r    = orb[:radius]

  xs = [x]
  xs << (x - WRAP_W) if x + r > WRAP_W / 2.0
  xs << (x + WRAP_W) if x - r < -WRAP_W / 2.0

  ys = [y]
  ys << (y - WRAP_H) if y + r > WRAP_H / 2.0
  ys << (y + WRAP_H) if y - r < -WRAP_H / 2.0

  base = circle(r).colored(orb[:color]).opacity(ORB_OPACITY)
  copies = []
  xs.each do |dx|
    ys.each do |dy|
      copies << base.move(right: dx, down: dy)
    end
  end

  copies.reduce(:+).blended(:screen)
end

chromatic_orbs = nothing.animate(every: LOOP_SECONDS) do |_picture, t|
  ORBS.map { |orb| build_orb(orb, t) }.reduce(:+)
end

show chromatic_orbs, on: BACKGROUND, paper: PAPER, grain: GRAIN
