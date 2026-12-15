# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 4401
LOOP_SECONDS = 6.0

INK       = "#1C1A18"
VERMILION = "#C94A34"
SLATE     = "#4B6478"

def build_drafting_grid
  frame = square(304).outlined(INK, width: 1.3)
  h_lines = (-120..120).step(40).map do |y|
    Studio::Geometry.world_path([[-152, y], [152, y]]).outlined(INK, width: y.zero? ? 1.0 : 0.45)
  end
  v_lines = (-120..120).step(40).map do |x|
    Studio::Geometry.world_path([[x, -152], [x, 152]]).outlined(INK, width: x.zero? ? 1.0 : 0.45)
  end

  diagonals = [
    Studio::Geometry.world_path([[-152, -152], [152, 152]]).outlined(SLATE, width: 0.7),
    Studio::Geometry.world_path([[-152, 152], [152, -152]]).outlined(SLATE, width: 0.7)
  ]

  Studio.compose(frame, *h_lines, *v_lines, *diagonals)
end

def build_origami_kite(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  breathe = 1.0 + 0.08 * Math.sin(theta)
  tilt = 14.0 * Math.sin(theta)

  top_pt    = Studio::Geometry.rotate_point([0.0, -108.0 * breathe], tilt)
  right_pt  = Studio::Geometry.rotate_point([82.0 * breathe, -12.0], tilt)
  bottom_pt = Studio::Geometry.rotate_point([0.0, 114.0 * breathe], tilt)
  left_pt   = Studio::Geometry.rotate_point([-82.0 * breathe, -12.0], tilt)
  center_pt = Studio::Geometry.rotate_point([0.0, -12.0], tilt)

  left_wing = Studio::Geometry.world_path([top_pt, center_pt, bottom_pt, left_pt], closed: true)
                .colored(SLATE)
  right_wing = Studio::Geometry.world_path([top_pt, right_pt, bottom_pt, center_pt], closed: true)
                 .colored(VERMILION)
  crease_lines = Studio.compose(
    Studio::Geometry.world_path([top_pt, right_pt, bottom_pt, left_pt], closed: true).outlined(INK, width: 1.6),
    Studio::Geometry.world_path([top_pt, bottom_pt]).outlined(INK, width: 1.3),
    Studio::Geometry.world_path([left_pt, right_pt]).outlined(INK, width: 1.3)
  )

  corner_seal = circle(13).colored(VERMILION).move(right: 98, down: 98)
  orbit_ring = ring(116, 0.9).colored(INK)

  Studio.compose(orbit_ring, left_wing, right_wing, crease_lines, corner_seal)
end

GRID = build_drafting_grid

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :crumpled_paper
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(GRID, build_origami_kite(t))
  end
end
