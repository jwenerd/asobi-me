# frozen_string_literal: true

require_relative "../../lib/studio"

# 94 Santa Capybara — Deadpan Santa Rodents Quartet (1 of 4)
# Ultra-clean geometric vector portrait with uniform charcoal hairline ink on warm bone white.

SEED         = 9401
LOOP_SECONDS = 5.0

# Shared Deadpan Santa Rodents suite tokens
BG_BONE      = "#f6f2e9"
INK          = "#24211e"
STROKE_W     = 1.35
HAT_RED      = "#a62c2b"
HAT_RED_DK   = "#8e2221"
HAT_CREAM    = "#efe9da"
HAT_CREAM_DK = "#e2dac7"

# Capybara naturalistic fur palette
FUR_MAIN     = "#9c7e62"
FUR_SHADOW   = "#7d6148"
FUR_MUZZLE   = "#b59a7e"
FUR_CHEST    = "#a88b6f"

def fill_ink(shape, fill:, stroke: INK, width: STROKE_W)
  shape.colored(fill) + shape.outlined(stroke, width:)
end

def wpath(points, smooth: true, closed: true)
  Studio::Geometry.world_path(points, smooth:, closed:)
end

def draw_bust
  shoulders = wpath([
    [-64, 146], [-72, 114], [-60, 82], [-34, 68],
    [34, 68], [60, 82], [72, 114], [64, 146]
  ])
  chest_panel = wpath([
    [-34, 145], [-36, 116], [-22, 92],
    [22, 92], [36, 116], [34, 145]
  ])
  neck_shadow = wpath([
    [-34, 72], [0, 88], [34, 72], [28, 86], [0, 96], [-28, 86]
  ])

  Studio.compose(
    fill_ink(shoulders, fill: FUR_MAIN),
    chest_panel.colored(FUR_CHEST),
    neck_shadow.colored(FUR_SHADOW),
    wpath([[-64, 146], [64, 146]], smooth: false, closed: false).outlined(INK, width: STROKE_W)
  )
end

def draw_ears
  left_outer = circle(16).move(right: -50, down: -52)
  right_outer = circle(16).move(right: 50, down: -52)
  left_inner = circle(8.5).move(right: -50, down: -51)
  right_inner = circle(8.5).move(right: 50, down: -51)

  Studio.compose(
    fill_ink(left_outer, fill: FUR_MAIN),
    left_inner.colored(FUR_SHADOW),
    fill_ink(right_outer, fill: FUR_MAIN),
    right_inner.colored(FUR_SHADOW)
  )
end

def draw_head
  head = wpath([
    [-54, -56], [0, -64], [54, -56],
    [68, -28], [66, 20], [56, 60], [32, 76],
    [0, 80], [-32, 76], [-56, 60], [-66, 20], [-68, -28]
  ])
  brow_shade = wpath([
    [-52, -52], [0, -60], [52, -52], [58, -32], [0, -38], [-58, -32]
  ])
  muzzle = wpath([
    [-36, 4], [0, -4], [36, 4],
    [40, 44], [26, 66], [0, 72], [-26, 66], [-40, 44]
  ])
  snout_tip = wpath([
    [-22, 18], [0, 12], [22, 18], [20, 38], [0, 44], [-20, 38]
  ])

  # Iconic capybara vertical-ish slit nostrils & deadpan horizontal mouth
  nostril_l = wpath([[-13, 24], [-6, 30], [-9, 34]], smooth: false, closed: false)
                .outlined(INK, width: STROKE_W)
  nostril_r = wpath([[13, 24], [6, 30], [9, 34]], smooth: false, closed: false)
                .outlined(INK, width: STROKE_W)
  philtrum = wpath([[0, 36], [0, 49]], smooth: false, closed: false)
               .outlined(INK, width: STROKE_W)
  mouth = wpath([[-22, 50], [0, 49], [22, 50]], smooth: false, closed: false)
            .outlined(INK, width: STROKE_W)

  Studio.compose(
    fill_ink(head, fill: FUR_MAIN),
    brow_shade.colored(FUR_SHADOW).opacity(0.28),
    fill_ink(muzzle, fill: FUR_MUZZLE, width: 1.05),
    snout_tip.colored(FUR_SHADOW).opacity(0.22),
    nostril_l, nostril_r, philtrum, mouth
  )
end

def draw_eyes(blink)
  [-34, 34].map do |ex|
    ey = -16.0
    # Solid dark horizontal bead eye (no sparkle)
    eye_h = Studio::Ease.lerp(7.5, 1.4, blink)
    eye = ellipse(13.0, eye_h).move(right: ex, down: ey).colored(INK)

    # Heavy flat upper eyelid cutting across the top of the eye
    lid_y = Studio::Ease.lerp(ey - 3.6, ey + 0.5, blink)
    lid_cover = rect(18.0, 9.0).move(right: ex, down: lid_y - 4.5).colored(FUR_MAIN)
    lid_line = wpath([[ex - 9.0, lid_y], [ex + 9.0, lid_y]], smooth: false, closed: false)
                 .outlined(INK, width: STROKE_W)

    # Subtle flat lower-lid crease for bureaucratic exhaustion
    under_eye = wpath([[ex - 5.5, ey + 7.2], [ex + 5.5, ey + 7.2]], smooth: false, closed: false)
                  .outlined(FUR_SHADOW, width: 0.9)

    Studio.compose(eye, lid_cover, lid_line, under_eye)
  end.reduce(:+)
end

def draw_hat(droop)
  # Modestly perched smallish Santa hat sitting high on the broad capybara crown
  cone_base = wpath([
    [-42, -62], [-26, -112], [6, -138], [46, -124], [62, -92 + droop],
    [34, -98], [42, -62]
  ])
  cone_shade = wpath([
    [6, -138], [46, -124], [62, -92 + droop], [34, -98], [26, -68], [2, -104]
  ])
  brim = wpath([
    [-46, -64], [0, -72], [46, -64],
    [48, -50], [0, -56], [-48, -50]
  ])
  brim_shade = wpath([
    [-46, -54], [0, -60], [46, -54], [48, -50], [0, -56], [-48, -50]
  ])
  pom = circle(10.5).move(right: 64, down: -84 + droop)

  Studio.compose(
    fill_ink(cone_base, fill: HAT_RED),
    cone_shade.colored(HAT_RED_DK).opacity(0.65),
    fill_ink(brim, fill: HAT_CREAM),
    brim_shade.colored(HAT_CREAM_DK),
    fill_ink(pom, fill: HAT_CREAM)
  ).rotate(3.5).move(right: 2, down: -1)
end

Studio.sketch(preset: :square, on: BG_BONE, seed: SEED) do
  static_body = Studio.compose(draw_bust, draw_ears, draw_head)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    blink = Studio::Ease.window(sec, start_s: 2.2, in_s: 0.14, hold_s: 0.18, out_s: 0.22)
    droop = 1.4 * Math.sin(Studio::Ease::TAU * t)

    Studio.compose(
      static_body,
      draw_eyes(blink),
      draw_hat(droop)
    )
  end
end
