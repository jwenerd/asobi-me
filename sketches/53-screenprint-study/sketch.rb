# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 5301
LOOP_SECONDS = 6.0

VERMILION = "#D93829"
COBALT    = "#1D549F"
MUSTARD   = "#EAB308"
CHARCOAL  = "#1A1918"

def build_bauhaus_grid
  frame = square(308).outlined(CHARCOAL, width: 2.0)

  cobalt_block = rect(142, 168).colored(COBALT).opacity(0.88).move(right: -66, down: -44)
  mustard_arch = Studio::Geometry.arch(136, 178).colored(MUSTARD).opacity(0.88).move(right: 54, down: 42)
  vermilion_bar = rect(264, 24).colored(VERMILION).opacity(0.88).move(down: 118)

  diagonal_stripes = Array.new(5) do |i|
    offset = -32.0 + i * 16.0
    Studio::Geometry.world_path([[-128, -110 + offset], [-52, -34 + offset]]).outlined(CHARCOAL, width: 3.5)
  end

  Studio.compose(frame, cobalt_block, mustard_arch, vermilion_bar, *diagonal_stripes)
end

def build_kinetic_poster(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  shift_x = 18.0 * Math.sin(theta)
  shift_y = 12.0 * Math.cos(theta)

  vermilion_disc = circle(64).colored(VERMILION).opacity(0.86).move(right: 46 + shift_x, down: -48 + shift_y)

  triangle_pts = [
    [-78.0 + shift_x * 0.5, 96.0],
    [-12.0 + shift_x * 0.5, -18.0],
    [54.0 + shift_x * 0.5, 96.0]
  ]
  cobalt_tri = Studio::Geometry.world_path(triangle_pts, closed: true).colored(COBALT).opacity(0.84)

  cross_bar = Studio::Geometry.pill(110, 22).colored(CHARCOAL)
                .rotate(45.0 + 360.0 * t * 0.5).move(right: -52, down: -64)

  orbit_pt = Studio::Geometry.polar_point(64.0, -90.0 + 360.0 * t)
  marker = circle(11).colored(MUSTARD).opacity(0.95).move(right: 46 + shift_x + orbit_pt[0],
                                                          down: -48 + shift_y + orbit_pt[1])

  Studio.compose(vermilion_disc, cobalt_tri, cross_bar, marker)
end

BAUHAUS_BASE = build_bauhaus_grid

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :screenprint
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(BAUHAUS_BASE, build_kinetic_poster(t))
  end
end
