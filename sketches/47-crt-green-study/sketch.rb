# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 4701
LOOP_SECONDS = 6.0

BRIGHT = "#F0FFF5"
MID    = "#B6E8C8"
DIM    = "#4F7A5E"

TARGETS = [
  { r: 58.0,  deg: 42.0 },
  { r: 108.0, deg: 138.0 },
  { r: 84.0,  deg: 246.0 },
  { r: 124.0, deg: 312.0 }
].freeze

def build_sonar_dial
  outer = ring(142, 1.5).colored(BRIGHT)
  rings = [36, 72, 108].map do |r|
    ring(r, 0.85).colored(DIM).opacity(0.85)
  end

  crosshairs = [
    Studio::Geometry.world_path([[-142, 0], [142, 0]]).outlined(DIM, width: 0.75),
    Studio::Geometry.world_path([[0, -142], [0, 142]]).outlined(DIM, width: 0.75),
    Studio::Geometry.world_path([[-100, -100], [100, 100]]).outlined(DIM, width: 0.5).opacity(0.55),
    Studio::Geometry.world_path([[-100, 100], [100, -100]]).outlined(DIM, width: 0.5).opacity(0.55)
  ]

  ticks = Array.new(36) do |i|
    deg = i * 10.0
    len = (i % 3).zero? ? 9.0 : 4.5
    p0 = Studio::Geometry.polar_point(142.0 - len, deg)
    p1 = Studio::Geometry.polar_point(142.0, deg)
    Studio::Geometry.world_path([p0, p1]).outlined((i % 3).zero? ? BRIGHT : MID, width: (i % 3).zero? ? 1.1 : 0.6)
  end

  corner_ticks = [[-148, -148], [148, -148], [-148, 148], [148, 148]].map do |cx, cy|
    square(8).outlined(DIM, width: 0.8).move(right: cx, down: cy)
  end

  Studio.compose(outer, *rings, *crosshairs, *ticks, *corner_ticks)
end

def build_radar_sweep(t)
  sweep_deg = -90.0 + 360.0 * t

  trail_slices = Array.new(10) do |i|
    start_a = sweep_deg - (i + 1) * 5.0
    end_a = sweep_deg - i * 5.0
    arc_pts = Studio::Geometry.arc_points(140.0, 140.0, start_deg: start_a, end_deg: end_a, steps: 6)
    wedge_pts = [[0.0, 0.0], *arc_pts]
    alpha = 0.28 * (1.0 - Float(i) / 10.0)**1.6
    Studio::Geometry.world_path(wedge_pts, closed: true).colored(BRIGHT).opacity(alpha)
  end

  beam_end = Studio::Geometry.polar_point(141.0, sweep_deg)
  beam = Studio::Geometry.world_path([[0, 0], beam_end]).outlined(BRIGHT, width: 2.2)

  blips = TARGETS.map do |target|
    delta = ((sweep_deg - (target[:deg] - 90.0)) % 360.0) / 360.0
    fade = Math.exp(-delta * 4.5)
    pt = Studio::Geometry.polar_point(target[:r], target[:deg] - 90.0)
    Studio.compose(
      circle(4.2).colored(BRIGHT).opacity(0.25 + 0.75 * fade),
      ring(5.0 + (1.0 - fade) * 9.0, 0.9).colored(MID).opacity(0.7 * fade)
    ).move(right: pt[0], down: pt[1])
  end

  hub = circle(4.5).colored(BRIGHT)

  Studio.compose(*trail_slices, *blips, beam, hub)
end

SONAR_DIAL = build_sonar_dial

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :crt_green
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(SONAR_DIAL, build_radar_sweep(t))
  end
end
