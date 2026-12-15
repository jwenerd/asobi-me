# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 3323
LOOP_SECONDS = 6.0

INK        = "#1E1B18"
TERRACOTTA = "#C85A3A"
SAGE       = "#5B7A62"
OCHRE      = "#D9A441"

def build_static_study
  # Overlapping flat mid-tone fills make multiply ink absorption and discoloration bleed obvious.
  terracotta_disc = circle(56).colored(TERRACOTTA).move(right: -38, down: -24)
  sage_arch       = Studio::Geometry.arch(88, 126).colored(SAGE).move(right: 34, down: 24)
  ochre_leaf      = ellipse(48, 22).colored(OCHRE).rotate(-32).move(right: -14, down: 48)
  ochre_seal      = circle(18).colored(OCHRE).move(right: 68, down: -64)

  # Crisp dark ink crosshairs, framing border, and concentric rings stress-test crease displacement.
  border = square(304).outlined(INK, width: 1.2)
  inner_frame = square(284).outlined(INK, width: 0.65)

  crosshair_h = Studio::Geometry.world_path([[-152, 0], [152, 0]]).outlined(INK, width: 0.8)
  crosshair_v = Studio::Geometry.world_path([[0, -152], [0, 152]]).outlined(INK, width: 0.8)
  diag_a = Studio::Geometry.world_path([[-110, -110], [110, 110]]).outlined(INK, width: 0.55)
  diag_b = Studio::Geometry.world_path([[-110, 110], [110, -110]]).outlined(INK, width: 0.55)

  rings = [34, 68, 102, 132].map do |r|
    ring(r, 0.9).colored(INK)
  end

  ticks = Array.new(12) do |i|
    deg = i * 30.0
    p0 = Studio::Geometry.polar_point(126, deg)
    p1 = Studio::Geometry.polar_point(138, deg)
    Studio::Geometry.world_path([p0, p1]).outlined(INK, width: 0.9)
  end

  botanical_stem = Studio::Geometry.world_path(
    [[-14, 96], [-18, 48], [-10, -6], [6, -54]],
    smooth: true
  ).outlined(INK, width: 1.4)

  Studio.compose(
    terracotta_disc,
    sage_arch,
    ochre_leaf,
    ochre_seal,
    border,
    inner_frame,
    crosshair_h,
    crosshair_v,
    diag_a,
    diag_b,
    *rings,
    *ticks,
    botanical_stem
  )
end

def build_orbiting_pendulum(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  bob_deg = -90.0 + 360.0 * t
  bob_pt = Studio::Geometry.polar_point(102.0, bob_deg)
  counter_pt = Studio::Geometry.polar_point(68.0, bob_deg + 180.0)

  arm = Studio::Geometry.world_path([counter_pt, bob_pt]).outlined(INK, width: 1.35)
  bob = Studio.compose(
    circle(9).colored(TERRACOTTA),
    ring(9, 1.2).colored(INK),
    circle(2.5).colored(INK)
  ).move(right: bob_pt[0], down: bob_pt[1])

  counter = ring(6, 1.1).colored(INK).move(right: counter_pt[0], down: counter_pt[1])

  swing_deg = 22.0 * Math.sin(theta)
  arc_pts = Studio::Geometry.arc_points(84.0, 84.0, start_deg: -55.0 + swing_deg, end_deg: 55.0 + swing_deg, steps: 28)
  arc_line = Studio::Geometry.world_path(arc_pts, smooth: true).outlined(INK, width: 1.5)

  pivot = Studio.compose(
    circle(4.5).colored(OCHRE),
    ring(4.5, 1.1).colored(INK)
  )

  Studio.compose(arm, arc_line, bob, counter, pivot)
end

STATIC_STUDY = build_static_study

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: Studio::Effects.paper(
    stock:         :cream,
    discoloration: 0.1,
    crumple:       0.52,
    grain:         0,
    seed:          SEED
  )
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(STATIC_STUDY, build_orbiting_pendulum(t))
  end
end
