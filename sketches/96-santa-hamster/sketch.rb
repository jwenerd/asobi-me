# frozen_string_literal: true

require_relative "../../lib/studio"

# 96 Santa Hamster — Deadpan Santa Rodents Quartet (3 of 4)
# Ultra-clean geometric vector portrait with uniform charcoal hairline ink on warm bone white.

SEED         = 9601
LOOP_SECONDS = 4.5

# Shared Deadpan Santa Rodents suite tokens
BG_BONE      = "#f6f2e9"
INK          = "#24211e"
STROKE_W     = 1.35
HAT_RED      = "#a62c2b"
HAT_RED_DK   = "#8e2221"
HAT_CREAM    = "#efe9da"
HAT_CREAM_DK = "#e2dac7"

# Hamster naturalistic fur palette
FUR_MAIN     = "#c99c6b"
FUR_SHADOW   = "#a87c4f"
FUR_CREAM    = "#ece1cd"
NOSE_TONE    = "#b8847e"

def fill_ink(shape, fill:, stroke: INK, width: STROKE_W)
  shape.colored(fill) + shape.outlined(stroke, width:)
end

def wpath(points, smooth: true, closed: true)
  Studio::Geometry.world_path(points, smooth:, closed:)
end

def draw_bust
  shoulders = wpath([
    [-64, 146], [-72, 114], [-58, 86], [-28, 76],
    [28, 76], [58, 86], [72, 114], [64, 146]
  ])
  chest = wpath([
    [-36, 145], [-38, 118], [-22, 88],
    [22, 88], [38, 118], [36, 145]
  ])

  Studio.compose(
    fill_ink(shoulders, fill: FUR_MAIN),
    chest.colored(FUR_CREAM),
    wpath([[-64, 146], [64, 146]], smooth: false, closed: false).outlined(INK, width: STROKE_W)
  )
end

def draw_ears
  left_outer = circle(19).move(right: -58, down: -46)
  right_outer = circle(19).move(right: 58, down: -46)
  left_inner = circle(11).move(right: -58, down: -45)
  right_inner = circle(11).move(right: 58, down: -45)

  Studio.compose(
    fill_ink(left_outer, fill: FUR_MAIN),
    left_inner.colored(NOSE_TONE).opacity(0.65),
    fill_ink(right_outer, fill: FUR_MAIN),
    right_inner.colored(NOSE_TONE).opacity(0.65)
  )
end

def draw_head(cheek_puff)
  hw = 88.0 * cheek_puff
  head = wpath([
    [-54, -44], [0, -52], [54, -44],
    [76, -8], [hw, 34], [74, 72], [38, 88],
    [0, 91], [-38, 88], [-74, 72], [-hw, 34], [-76, -8]
  ])
  cheek_cream = wpath([
    [-(hw - 6), 34], [-42, 14], [0, 8], [42, 14], [hw - 6, 34],
    [70, 68], [36, 84], [0, 87], [-36, 84], [-70, 68]
  ])
  nose = ellipse(14, 9.5).move(right: 0, down: 18)
  philtrum = wpath([[0, 23], [0, 34]], smooth: false, closed: false).outlined(INK, width: STROKE_W)
  mouth = wpath([[-13, 35], [0, 34], [13, 35]], smooth: false, closed: false).outlined(INK, width: STROKE_W)

  Studio.compose(
    fill_ink(head, fill: FUR_MAIN),
    cheek_cream.colored(FUR_CREAM),
    fill_ink(nose, fill: NOSE_TONE, width: 1.05),
    philtrum,
    mouth
  )
end

def draw_whiskers(whisker_tick)
  left = [
    [[-38, 28], [-92, 22]],
    [[-40, 34], [-96, 34]],
    [[-38, 40], [-90, 46]]
  ].each_with_index.map do |pts, idx|
    art = wpath(pts, smooth: false, closed: false).outlined(INK, width: 1.05)
    idx.zero? ? art.move(right: 38, down: -28).rotate(-whisker_tick).move(right: -38, down: 28) : art
  end

  right = [
    [[38, 28], [92, 22]],
    [[40, 34], [96, 34]],
    [[38, 40], [90, 46]]
  ].map { |pts| wpath(pts, smooth: false, closed: false).outlined(INK, width: 1.05) }

  Studio.compose(*left, *right)
end

def draw_eyes(blink)
  [-30, 30].map do |ex|
    ey = -8.0
    # Tiny bead eyes emphasize the absurdly wide stuffed cheeks
    eye_h = Studio::Ease.lerp(7.5, 1.3, blink)
    eye = ellipse(8.5, eye_h).move(right: ex, down: ey).colored(INK)

    lid_y = Studio::Ease.lerp(ey - 3.6, ey + 0.4, blink)
    lid_cover = rect(14.0, 8.0).move(right: ex, down: lid_y - 4.0).colored(FUR_MAIN)
    lid_line = wpath([[ex - 6.5, lid_y], [ex + 6.5, lid_y]], smooth: false, closed: false)
                 .outlined(INK, width: STROKE_W)

    Studio.compose(eye, lid_cover, lid_line)
  end.reduce(:+)
end

def draw_hat
  # Oversized Santa hat sitting low & heavy, cone slumping deeply left
  cone_main = wpath([
    [-66, -34], [-46, -98], [-12, -124], [38, -106], [66, -34]
  ])
  cone_flop = wpath([
    [-12, -124], [-72, -102], [-96, -50], [-88, -10], [-66, -24],
    [-64, -64], [-40, -90]
  ])
  brim = wpath([
    [-70, -40], [0, -48], [70, -40],
    [72, -20], [0, -28], [-72, -20]
  ])
  brim_shade = wpath([
    [-70, -26], [0, -34], [70, -26], [72, -20], [0, -28], [-72, -20]
  ])
  pom = circle(15).move(right: -90, down: -6)

  Studio.compose(
    fill_ink(cone_main, fill: HAT_RED),
    fill_ink(cone_flop, fill: HAT_RED_DK),
    fill_ink(brim, fill: HAT_CREAM),
    brim_shade.colored(HAT_CREAM_DK),
    fill_ink(pom, fill: HAT_CREAM)
  )
end

Studio.sketch(preset: :square, on: BG_BONE, seed: SEED) do
  static_bust = draw_bust
  static_ears = draw_ears
  static_hat = draw_hat

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    blink = Studio::Ease.window(sec, start_s: 1.9, in_s: 0.13, hold_s: 0.15, out_s: 0.2)
    inhale = Studio::Ease.window(sec, start_s: 2.6, in_s: 0.55, hold_s: 0.2, out_s: 0.6)
    whisker_tick = Studio::Ease.window(sec, start_s: 2.8, in_s: 0.08, hold_s: 0.06, out_s: 0.14)

    Studio.compose(
      static_bust,
      static_ears,
      draw_head(1.0 + (0.022 * inhale)),
      draw_whiskers(whisker_tick * 5.0),
      draw_eyes(blink),
      static_hat
    )
  end
end
