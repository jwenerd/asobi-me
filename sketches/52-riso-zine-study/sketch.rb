# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 5201
LOOP_SECONDS = 6.0

RISO_PINK   = "#FF48B0"
RISO_BLUE   = "#0078BF"
RISO_YELLOW = "#FFB511"
ZINE_BLACK  = "#1D1B18"

def build_zine_collage_base
  border = square(310).outlined(ZINE_BLACK, width: 2.0)

  cutout_blue = rect(146, 198).colored(RISO_BLUE).opacity(0.86).rotate(-7).move(right: -54, down: 24)
  cutout_yellow = Studio::Geometry.pill(168, 54).colored(RISO_YELLOW).opacity(0.88).rotate(14)
                    .move(right: 46, down: 92)

  dot_cluster = Array.new(12) do |i|
    col = i % 4
    row = i / 4
    circle(5.5).colored(ZINE_BLACK).move(right: 78 + col * 17, down: -116 + row * 17)
  end

  zig_pts = Array.new(9) do |i|
    x = -132.0 + i * 24.0
    y = -114.0 + (i.even? ? -10.0 : 10.0)
    [x, y]
  end
  zigzag = Studio::Geometry.world_path(zig_pts).outlined(ZINE_BLACK, width: 3.0)

  Studio.compose(border, cutout_blue, cutout_yellow, *dot_cluster, zigzag)
end

def build_zine_motion(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  spin_deg = 360.0 * t
  pulse = 1.0 + 0.06 * Math.sin(theta * 2.0)

  spikes = Array.new(12) do |i|
    deg = spin_deg * 0.5 + i * 30.0
    len = i.even? ? 72.0 * pulse : 50.0 * pulse
    Studio::Geometry.star_spike(len, 16.0).colored(RISO_PINK).opacity(0.86)
      .rotate(deg).move(right: 32, down: -20)
  end

  burst_core = Studio.compose(
    circle(24 * pulse).colored(RISO_YELLOW).opacity(0.92),
    ring(30 * pulse, 2.2).colored(ZINE_BLACK)
  ).move(right: 32, down: -20)

  stamp = Studio.compose(
    square(46).colored(RISO_PINK).opacity(0.88),
    circle(14).colored(ZINE_BLACK)
  ).rotate(-spin_deg).move(right: -74, down: -52)

  bar_set = Array.new(4) do |i|
    shift = 8.0 * Math.sin(theta + i * 0.7)
    rect(72, 10).colored(ZINE_BLACK).move(right: -68 + shift, down: 68 + i * 18)
  end

  Studio.compose(*spikes, burst_core, stamp, *bar_set)
end

ZINE_BASE = build_zine_collage_base

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :riso_zine
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(ZINE_BASE, build_zine_motion(t))
  end
end
