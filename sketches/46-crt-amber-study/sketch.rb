# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 4601
LOOP_SECONDS = 6.0

BRIGHT = "#FFF8E8"
MID    = "#D4C6AA"
DIM    = "#6B6150"

def build_terminal_bezel
  outer = square(312).outlined(MID, width: 1.3)
  header_line = Studio::Geometry.world_path([[-146, -120], [146, -120]]).outlined(BRIGHT, width: 1.1)
  footer_line = Studio::Geometry.world_path([[-146, 120], [146, 120]]).outlined(DIM, width: 0.9)

  scope_frame = rect(288, 126).outlined(DIM, width: 0.85).move(down: -48)
  grid_h = [-80, -48, -16].map do |y|
    Studio::Geometry.world_path([[-144, y], [144, y]]).outlined(DIM, width: 0.5).opacity(0.6)
  end
  grid_v = (-108..108).step(36).map do |x|
    Studio::Geometry.world_path([[x, -111], [x, 15]]).outlined(DIM, width: 0.5).opacity(0.6)
  end

  status_blocks = [
    rect(48, 8).colored(BRIGHT).move(right: -116, down: -136),
    rect(28, 8).colored(MID).move(right: -70, down: -136),
    rect(68, 6).colored(DIM).move(right: 102, down: -136),
    rect(82, 6).colored(MID).move(right: -102, down: 136)
  ]

  Studio.compose(outer, header_line, footer_line, scope_frame, *grid_h, *grid_v, *status_blocks)
end

def build_telemetry_motion(t)
  tau = Studio::Ease::TAU
  theta = tau * t

  wave_a_pts = Array.new(80) do |i|
    u = Float(i) / 79.0
    x = -140.0 + 280.0 * u
    y = -48.0 + 36.0 * Math.sin(u * tau * 3.0 + theta) * Math.cos(u * Math::PI - 0.5 * Math::PI)
    [x, y]
  end
  wave_a = Studio::Geometry.world_path(wave_a_pts, smooth: true).outlined(BRIGHT, width: 2.0)

  wave_b_pts = Array.new(80) do |i|
    u = Float(i) / 79.0
    x = -140.0 + 280.0 * u
    y = -48.0 + 20.0 * Math.sin(u * tau * 5.0 - theta * 2.0)
    [x, y]
  end
  wave_b = Studio::Geometry.world_path(wave_b_pts, smooth: true).outlined(MID, width: 1.2)

  bars = Array.new(12) do |i|
    x = -126.0 + i * 22.8
    level = 0.25 + 0.72 * (0.5 + 0.5 * Math.sin(theta + i * 0.55))
    h = 74.0 * level
    rect(14, h).colored(i.even? ? BRIGHT : MID).move(right: x, down: 106.0 - h * 0.5)
  end

  cursor_alpha = Math.sin(theta * 4.0) >= 0.0 ? 0.95 : 0.15
  cursor = rect(11, 14).colored(BRIGHT).opacity(cursor_alpha).move(right: 132, down: 136)

  Studio.compose(wave_b, wave_a, *bars, cursor)
end

BEZEL = build_terminal_bezel

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :crt_amber
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(BEZEL, build_telemetry_motion(t))
  end
end
