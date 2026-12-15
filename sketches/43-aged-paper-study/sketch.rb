# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 4301
LOOP_SECONDS = 6.0

GALL_INK = "#221912"
SEPIA    = "#5A3D24"
GOLD     = "#B88A3B"
SAGE_INK = "#4D5D46"

def build_manuscript_chart
  border_outer = square(310).outlined(GALL_INK, width: 1.3)
  border_inner = square(294).outlined(SEPIA, width: 0.7)

  corner_stars = [[-138, -138], [138, -138], [-138, 138], [138, 138]].map do |cx, cy|
    Studio::Geometry.diamond(7).colored(GOLD).move(right: cx, down: cy)
  end

  rings = [38, 72, 106, 128].map do |r|
    ring(r, r == 106 ? 1.2 : 0.75).colored(r == 72 ? SEPIA : GALL_INK)
  end

  degree_ticks = Array.new(36) do |i|
    deg = i * 10.0
    len = (i % 3).zero? ? 9.0 : 4.5
    p0 = Studio::Geometry.polar_point(128.0 - len * 0.5, deg)
    p1 = Studio::Geometry.polar_point(128.0 + len * 0.5, deg)
    Studio::Geometry.world_path([p0, p1]).outlined(GALL_INK, width: (i % 3).zero? ? 1.0 : 0.55)
  end

  axes = [
    Studio::Geometry.world_path([[-140, 0], [140, 0]]).outlined(SEPIA, width: 0.7),
    Studio::Geometry.world_path([[0, -140], [0, 140]]).outlined(SEPIA, width: 0.7)
  ]

  botanical_sprig = Studio.compose(
    Studio::Geometry.world_path([[-110, 114], [-96, 86], [-80, 62]], smooth: true).outlined(SAGE_INK, width: 1.4),
    ellipse(14, 6).colored(SAGE_INK).rotate(-45).move(right: -102, down: 92),
    ellipse(12, 5).colored(GOLD).rotate(22).move(right: -86, down: 74)
  )

  Studio.compose(border_outer, border_inner, *corner_stars, *rings, *degree_ticks, *axes, botanical_sprig)
end

def build_astrolabe_motion(t)
  deg = 360.0 * t
  dial_pts = Array.new(6) do |i|
    Studio::Geometry.polar_point(72.0, deg + i * 60.0)
  end
  dial_ring = Studio::Geometry.world_path(dial_pts, closed: true).outlined(GOLD, width: 1.3)

  pointer_a = Studio::Geometry.polar_point(106.0, -90.0 + deg)
  pointer_b = Studio::Geometry.polar_point(44.0, 90.0 + deg)
  alidade = Studio::Geometry.world_path([pointer_b, pointer_a]).outlined(GALL_INK, width: 1.5)

  lunar_pt = Studio::Geometry.polar_point(106.0, -90.0 + deg)
  lunar_disc = Studio.compose(
    circle(9.5).colored(GOLD),
    ring(9.5, 1.1).colored(GALL_INK),
    circle(3.5).colored(GALL_INK).move(right: 2.5)
  ).move(right: lunar_pt[0], down: lunar_pt[1])

  inner_orbit_pt = Studio::Geometry.polar_point(38.0, 90.0 - deg * 2.0)
  planet = circle(5.0).colored(SEPIA).move(right: inner_orbit_pt[0], down: inner_orbit_pt[1])

  pivot = Studio.compose(
    circle(6.5).colored(GOLD),
    ring(6.5, 1.2).colored(GALL_INK)
  )

  Studio.compose(dial_ring, alidade, lunar_disc, planet, pivot)
end

CHART = build_manuscript_chart

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :aged_paper
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(CHART, build_astrolabe_motion(t))
  end
end
