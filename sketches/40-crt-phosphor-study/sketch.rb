# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 4001
LOOP_SECONDS = 6.0

CYAN    = "#5CE1E6"
MAGENTA = "#FF4D8D"
PHOSPHOR_WHITE = "#F4F7FA"
GRID_CYAN = "#2A6B78"

def build_reticle_overlay
  outer_box = square(312).outlined(GRID_CYAN, width: 1.0).opacity(0.55)
  inner_box = square(288).outlined(GRID_CYAN, width: 0.6).opacity(0.42)

  grid_lines = [-100, -50, 0, 50, 100].flat_map do |pos|
    [
      Studio::Geometry.world_path([[-156, pos], [156, pos]]).outlined(GRID_CYAN, width: pos.zero? ? 0.9 : 0.45)
        .opacity(pos.zero? ? 0.55 : 0.30),
      Studio::Geometry.world_path([[pos, -156], [pos, 156]]).outlined(GRID_CYAN, width: pos.zero? ? 0.9 : 0.45)
        .opacity(pos.zero? ? 0.55 : 0.30)
    ]
  end

  rings = [46, 92, 134].map do |r|
    ring(r, 0.75).colored(CYAN).opacity(0.32)
  end

  ticks = Array.new(24) do |i|
    deg = i * 15.0
    len = (i % 2).zero? ? 10.0 : 5.0
    p0 = Studio::Geometry.polar_point(134.0 - len * 0.5, deg)
    p1 = Studio::Geometry.polar_point(134.0 + len * 0.5, deg)
    Studio::Geometry.world_path([p0, p1]).outlined(PHOSPHOR_WHITE, width: (i % 2).zero? ? 1.0 : 0.6).opacity(0.55)
  end

  axis_ticks = (-120..120).step(20).flat_map do |pos|
    next [] if pos.zero?

    [
      Studio::Geometry.world_path([[pos, -3.5], [pos, 3.5]]).outlined(PHOSPHOR_WHITE, width: 0.7).opacity(0.45),
      Studio::Geometry.world_path([[-3.5, pos], [3.5, pos]]).outlined(PHOSPHOR_WHITE, width: 0.7).opacity(0.45)
    ]
  end

  Studio.compose(outer_box, inner_box, *grid_lines, *rings, *ticks, *axis_ticks)
end

def lissajous_points(freq_x:, freq_y:, phase:, amp:, steps: 140)
  tau = Studio::Ease::TAU
  Array.new(steps) do |i|
    u = tau * Float(i) / steps
    [
      amp * Math.sin(freq_x * u + phase),
      amp * Math.sin(freq_y * u)
    ]
  end
end

def build_oscilloscope(t)
  tau = Studio::Ease::TAU
  phase = tau * t

  primary_pts = lissajous_points(freq_x: 3.0, freq_y: 2.0, phase:, amp: 108.0, steps: 160)
  primary_wave = Studio::Geometry.world_path(primary_pts, smooth: true, closed: true)
                   .outlined(CYAN, width: 2.1)

  harmonic_pts = lissajous_points(freq_x: 5.0, freq_y: 4.0, phase: -phase * 0.5, amp: 84.0, steps: 180)
  harmonic_wave = Studio::Geometry.world_path(harmonic_pts, smooth: true, closed: true)
                    .outlined(MAGENTA, width: 1.55)
                    .opacity(0.9)

  tracer_u = tau * t
  dot_x = 108.0 * Math.sin(3.0 * tracer_u + phase)
  dot_y = 108.0 * Math.sin(2.0 * tracer_u)
  beam_dot = Studio.compose(
    circle(7.5).colored(CYAN).opacity(0.35),
    circle(3.8).colored(PHOSPHOR_WHITE),
    ring(11.0, 0.9).colored(PHOSPHOR_WHITE).opacity(0.7)
  ).move(right: dot_x, down: dot_y)

  orbit_pt = Studio::Geometry.polar_point(134.0, -90.0 + 360.0 * t)
  marker = Studio.compose(
    circle(3.2).colored(MAGENTA),
    ring(6.5, 0.85).colored(PHOSPHOR_WHITE).opacity(0.8)
  ).move(right: orbit_pt[0], down: orbit_pt[1])

  Studio.compose(harmonic_wave, primary_wave, beam_dot, marker)
end

RETICLE = build_reticle_overlay

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: Studio::Effects.crt(
    phosphor:  :rgb,
    scanlines: 0.55,
    bloom:     0.5,
    chromatic: 0.45,
    hum_bar:   0.3,
    flicker:   0.1,
    seed:      SEED
  )
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(RETICLE, build_oscilloscope(t))
  end
end
