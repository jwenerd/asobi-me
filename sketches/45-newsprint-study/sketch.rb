# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 4501
LOOP_SECONDS = 6.0

BLACK   = "#1D1B18"
CRIMSON = "#B54336"
TEAL    = "#3E6B6E"

def build_broadsheet_frame
  outer = square(308).outlined(BLACK, width: 2.2)
  masthead_rule_top = rect(288, 5).colored(BLACK).move(down: -130)
  masthead_rule_sub = rect(288, 1.5).colored(BLACK).move(down: -116)
  header_blocks = Studio.compose(
    rect(72, 10).colored(CRIMSON).move(right: -108, down: -140),
    rect(128, 10).colored(BLACK).move(right: 0, down: -140),
    rect(72, 10).colored(TEAL).move(right: 108, down: -140)
  )

  col_dividers = [-48, 48].map do |x|
    Studio::Geometry.world_path([[x, -110], [x, 142]]).outlined(BLACK, width: 0.9)
  end

  footer_rule = rect(288, 2).colored(BLACK).move(down: 142)

  col_bars = [
    rect(76, 6).colored(BLACK).move(right: -96, down: 92),
    rect(76, 4).colored(TEAL).move(right: -96, down: 104),
    rect(76, 4).colored(BLACK).move(right: -96, down: 114),
    rect(76, 6).colored(BLACK).move(right: 96, down: 92),
    rect(76, 4).colored(CRIMSON).move(right: 96, down: 104),
    rect(76, 4).colored(BLACK).move(right: 96, down: 114)
  ]

  Studio.compose(outer, masthead_rule_top, masthead_rule_sub, header_blocks, *col_dividers, footer_rule, *col_bars)
end

def build_woodcut_sunburst(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  spin_deg = 12.0 * Math.sin(theta)

  rays = Array.new(16) do |i|
    deg = spin_deg + i * 22.5
    p0 = Studio::Geometry.polar_point(26.0, deg)
    p1 = Studio::Geometry.polar_point(76.0, deg)
    Studio::Geometry.world_path([p0, p1]).outlined(i.even? ? BLACK : CRIMSON, width: i.even? ? 2.4 : 1.5)
  end

  hub = Studio.compose(
    circle(22).colored(CRIMSON),
    ring(22, 2.0).colored(BLACK),
    circle(7).colored(BLACK)
  )

  swing = 26.0 * Math.sin(theta)
  bob_pt = Studio::Geometry.polar_point(104.0, 90.0 + swing)
  arm = Studio::Geometry.world_path([[0, 0], bob_pt]).outlined(BLACK, width: 1.8)
  bob = Studio.compose(
    circle(13).colored(TEAL),
    ring(13, 1.8).colored(BLACK)
  ).move(right: bob_pt[0], down: bob_pt[1])

  Studio.compose(*rays, arm, bob, hub).move(down: -10)
end

BROADSHEET = build_broadsheet_frame

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :newsprint
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(BROADSHEET, build_woodcut_sunburst(t))
  end
end
