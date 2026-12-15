# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 5901
LOOP_SECONDS = 6.0

TERRACOTTA = "#C85A3A"
CLAY_HI    = "#DF7452"
LEAF_DARK  = "#3E8440"
LEAF_LIGHT = "#78BF5A"
BEE_GOLD   = "#F2BE36"
WING_BLUE  = "#A8D4EA"
CHEEK_PINK = "#F07B8B"
HEART_RED  = "#D64550"
ESPRESSO   = "#2E221D"
CREAM_INK  = "#FFF6E5"

def build_heart(size, color)
  r = size * 0.52
  lobe_l = circle(r).colored(color).move(right: -r * 0.85, down: -r * 0.25)
  lobe_r = circle(r).colored(color).move(right: r * 0.85, down: -r * 0.25)
  tip = Studio::Geometry.world_path(
    [[-r * 1.72, -r * 0.05], [r * 1.72, -r * 0.05], [0, size * 1.25]],
    closed: true
  ).colored(color)
  Studio.compose(lobe_l, lobe_r, tip)
end

def build_sampler_border
  dots = (-135..135).step(30).flat_map do |pos|
    next [] if pos.abs >= 130

    c = ((pos / 30).abs.even? ? LEAF_DARK : TERRACOTTA)
    [
      rect(10, 10).colored(c).move(right: pos, down: -150),
      rect(10, 10).colored(c).move(right: pos, down: 150),
      rect(10, 10).colored(c).move(right: -150, down: pos),
      rect(10, 10).colored(c).move(right: 150, down: pos)
    ]
  end

  hearts = [[-136, -136], [136, -136], [-136, 136], [136, 136]].map do |hx, hy|
    build_heart(13.0, HEART_RED).move(right: hx, down: hy)
  end

  Studio.compose(*dots, *hearts)
end

def build_pot_and_sprout(t)
  theta = Studio::Ease::TAU * t
  bob_y = 4.0 * Math.sin(theta)
  sway = 9.0 * Math.sin(theta)
  sec = t * LOOP_SECONDS

  # Blink once cleanly around mid-loop using Studio::Ease.window
  blink = Studio::Ease.window(sec, start_s: 2.5, in_s: 0.14, hold_s: 0.10, out_s: 0.16)
  eye_ry = 7.5 * (1.0 - 0.82 * blink)

  # Plump terracotta pot (sized boldly for 7.5px stitch quantization)
  pot_body = Studio::Geometry.world_path(
    [[-58, 30], [58, 30], [42, 114], [-42, 114]],
    closed: true
  ).colored(TERRACOTTA)
  pot_rim = rect(132, 24).colored(CLAY_HI).move(down: 26)
  pot_band = rect(94, 12).colored(CREAM_INK).move(down: 88)

  # Kawaii face on the pot
  eyes = [-22, 22].map do |ex|
    ellipse(7.5, eye_ry).colored(ESPRESSO).move(right: ex, down: 58)
  end
  cheeks = [-36, 36].map do |cx|
    ellipse(11, 7.5).colored(CHEEK_PINK).move(right: cx, down: 70)
  end
  mouth = Studio::Geometry.world_path(
    [[-10, 68], [0, 76], [10, 68]],
    smooth: true
  ).outlined(ESPRESSO, width: 9.0)

  pot = Studio.compose(pot_body, pot_rim, pot_band, *eyes, *cheeks, mouth).move(down: bob_y * 0.45)

  # Swaying botanical sprout rising from the pot
  stem_pts = [
    [0, 20 + bob_y * 0.45],
    [sway * 0.45, -18 + bob_y * 0.3],
    [sway, -58 + bob_y * 0.2]
  ]
  stem = Studio::Geometry.world_path(stem_pts, smooth: true).outlined(LEAF_DARK, width: 11.0)

  leaf_l = ellipse(36, 18).colored(LEAF_LIGHT).rotate(-28 + sway * 0.9)
             .move(right: -30 + sway * 0.8, down: -58 + bob_y * 0.2)
  leaf_r = ellipse(36, 18).colored(LEAF_DARK).rotate(26 + sway * 0.9)
             .move(right: 30 + sway * 0.8, down: -54 + bob_y * 0.2)
  bud = circle(10).colored(BEE_GOLD).move(right: sway, down: -72 + bob_y * 0.2)

  Studio.compose(stem, leaf_l, leaf_r, bud, pot)
end

def build_honeybee(t)
  theta = Studio::Ease::TAU * t
  bx = 78.0 * Math.cos(theta)
  by = -104.0 + 14.0 * Math.sin(2.0 * theta)
  facing = Math.sin(theta) >= 0 ? -1.0 : 1.0
  wing_y = -15.0 - 4.0 * Math.sin(theta * 8.0)

  wing_back = ellipse(14, 11).colored(WING_BLUE).move(right: 5 * facing, down: wing_y - 2)
  wing_front = ellipse(15, 11).colored(CREAM_INK).move(right: -5 * facing, down: wing_y)

  body = ellipse(24, 17).colored(BEE_GOLD)
  stripe_a = rect(9, 30).colored(ESPRESSO).move(right: -6)
  stripe_b = rect(9, 28).colored(ESPRESSO).move(right: 8)
  eye = circle(5.5).colored(ESPRESSO).move(right: 16 * facing, down: -2)

  Studio.compose(wing_back, wing_front, body, stripe_a, stripe_b, eye).move(right: bx, down: by)
end

SAMPLER_BORDER = build_sampler_border

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :cross_stitch
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(SAMPLER_BORDER, build_pot_and_sprout(t), build_honeybee(t))
  end
end
