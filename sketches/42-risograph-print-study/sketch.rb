# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 4201
LOOP_SECONDS = 6.0

RISO_PINK   = "#FF48B0"
RISO_BLUE   = "#0078BF"
RISO_YELLOW = "#FFB511"
CHARCOAL    = "#22201E"

def build_registration_marks
  corners = [[-144, -144], [144, -144], [-144, 144], [144, 144]]
  marks = corners.map do |cx, cy|
    Studio.compose(
      ring(8.5, 0.9).colored(CHARCOAL),
      Studio::Geometry.world_path([[-13, 0], [13, 0]]).outlined(CHARCOAL, width: 0.8),
      Studio::Geometry.world_path([[0, -13], [0, 13]]).outlined(CHARCOAL, width: 0.8)
    ).move(right: cx, down: cy)
  end

  frame = square(312).outlined(CHARCOAL, width: 1.0).opacity(0.65)
  Studio.compose(frame, *marks)
end

def build_poster_composition(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  sway = Math.sin(theta)
  pulse = 1.0 + 0.04 * Math.sin(theta)

  # Overlapping bold 3-ink forms showcase overprint mixing & shifted plate misregistration halos.
  blue_arch = Studio::Geometry.arch(128, 178).colored(RISO_BLUE).opacity(0.86)
                .move(right: -36, down: 24)
  pink_disc = circle(66 * pulse).colored(RISO_PINK).opacity(0.84)
                .move(right: 44, down: -34)
  yellow_sun = circle(52).colored(RISO_YELLOW).opacity(0.88)
                 .move(right: -54 + 8.0 * sway, down: -66 + 5.0 * Math.cos(theta))
  yellow_pill = Studio::Geometry.pill(116, 44).colored(RISO_YELLOW).opacity(0.85)
                  .rotate(-14 + 4.0 * sway).move(right: 28, down: 76)

  stem_pts = [
    [-6, 118],
    [-12 + 4.0 * sway, 56],
    [4 + 7.0 * sway, -6],
    [18 + 10.0 * sway, -64]
  ]
  stem = Studio::Geometry.world_path(stem_pts, smooth: true).outlined(CHARCOAL, width: 2.2)

  pink_leaf = ellipse(38, 16).colored(RISO_PINK).opacity(0.86)
                .rotate(-38 + 6.0 * sway).move(right: -28 + 4.0 * sway, down: 24)
  blue_leaf = ellipse(36, 15).colored(RISO_BLUE).opacity(0.86)
                .rotate(28 + 6.0 * sway).move(right: 32 + 7.0 * sway, down: -6)

  seal = Studio.compose(
    circle(20).colored(RISO_PINK).opacity(0.9),
    ring(26, 1.4).colored(CHARCOAL)
  ).rotate(360.0 * t).move(right: 84, down: -90)

  Studio.compose(
    blue_arch,
    yellow_sun,
    pink_disc,
    yellow_pill,
    pink_leaf,
    blue_leaf,
    stem,
    seal
  )
end

REG_MARKS = build_registration_marks

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: Studio::Effects.risograph(
    misregistration: 0.5,
    grain:           0.55,
    ink_bleed:       0.25,
    stock:           :cream,
    seed:            SEED
  )
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(build_poster_composition(t), REG_MARKS)
  end
end
