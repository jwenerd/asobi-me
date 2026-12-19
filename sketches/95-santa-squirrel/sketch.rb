# frozen_string_literal: true

require_relative "../../lib/studio"

# 95 Santa Squirrel — Deadpan Santa Rodents Quartet (2 of 4)
# Ultra-clean geometric vector portrait with uniform charcoal hairline ink on warm bone white.

SEED         = 9501
LOOP_SECONDS = 5.0

# Shared Deadpan Santa Rodents suite tokens
BG_BONE      = "#f6f2e9"
INK          = "#24211e"
STROKE_W     = 1.35
HAT_RED      = "#a62c2b"
HAT_RED_DK   = "#8e2221"
HAT_CREAM    = "#efe9da"
HAT_CREAM_DK = "#e2dac7"

# Squirrel naturalistic fur palette
FUR_MAIN     = "#a86a43"
FUR_SHADOW   = "#854e2e"
FUR_CREAM    = "#e7dccb"
NOSE_INK     = "#2e2420"

def fill_ink(shape, fill:, stroke: INK, width: STROKE_W)
  shape.colored(fill) + shape.outlined(stroke, width:)
end

def wpath(points, smooth: true, closed: true)
  Studio::Geometry.world_path(points, smooth:, closed:)
end

def draw_tail
  outer = wpath([
    [32, 134], [82, 118], [116, 62], [118, -6], [96, -54],
    [68, -62], [58, -32], [74, 8], [72, 62], [44, 108]
  ])
  inner = wpath([
    [54, 106], [84, 72], [92, 14], [80, -34], [70, -40],
    [68, -14], [78, 22], [72, 72]
  ])

  Studio.compose(
    fill_ink(outer, fill: FUR_SHADOW),
    inner.colored(FUR_MAIN).opacity(0.75)
  )
end

def draw_bust
  shoulders = wpath([
    [-56, 146], [-62, 114], [-48, 80], [-24, 68],
    [24, 68], [48, 80], [62, 114], [56, 146]
  ])
  chest = wpath([
    [-28, 145], [-30, 114], [-18, 80],
    [18, 80], [30, 114], [28, 145]
  ])

  Studio.compose(
    fill_ink(shoulders, fill: FUR_MAIN),
    chest.colored(FUR_CREAM),
    wpath([[-56, 146], [56, 146]], smooth: false, closed: false).outlined(INK, width: STROKE_W)
  )
end

def draw_ears(twitch_deg)
  left_ear = wpath([[-34, -42], [-56, -98], [-18, -68]], smooth: false)
  left_inner = wpath([[-34, -48], [-48, -84], [-24, -66]], smooth: false)
  left_tuft = wpath([[-56, -98], [-60, -110], [-51, -99]], smooth: false)

  right_ear_grp = Studio.compose(
    fill_ink(wpath([[34, -42], [58, -98], [18, -68]], smooth: false), fill: FUR_MAIN),
    wpath([[34, -48], [49, -84], [24, -66]], smooth: false).colored(FUR_SHADOW),
    fill_ink(wpath([[58, -98], [62, -110], [52, -99]], smooth: false), fill: FUR_SHADOW)
  )
  # Pivot right ear twitch around its base [36, -54]
  right_ear = right_ear_grp.move(right: -36, down: 54).rotate(twitch_deg).move(right: 36, down: -54)

  Studio.compose(
    fill_ink(left_ear, fill: FUR_MAIN),
    left_inner.colored(FUR_SHADOW),
    fill_ink(left_tuft, fill: FUR_SHADOW),
    right_ear
  )
end

def draw_head
  head = wpath([
    [-46, -52], [0, -60], [46, -52],
    [60, -14], [68, 22], [56, 56], [28, 74],
    [0, 78], [-28, 74], [-56, 56], [-68, 22], [-60, -14]
  ])
  cheek_cream = wpath([
    [-58, 26], [-24, 16], [0, 8], [24, 16], [58, 26],
    [50, 56], [24, 72], [0, 75], [-24, 72], [-50, 56]
  ])
  nose = wpath([[-10, 18], [10, 18], [0, 29]], smooth: true, closed: true)
  philtrum = wpath([[0, 29], [0, 42]], smooth: false, closed: false).outlined(INK, width: STROKE_W)
  mouth = wpath([[-16, 43], [0, 42], [16, 43]], smooth: false, closed: false).outlined(INK, width: STROKE_W)

  Studio.compose(
    fill_ink(head, fill: FUR_MAIN),
    cheek_cream.colored(FUR_CREAM),
    fill_ink(nose, fill: NOSE_INK, width: 0.9),
    philtrum,
    mouth
  )
end

def draw_whiskers(twitch_deg)
  left = [
    [[-34, 28], [-82, 22]],
    [[-36, 34], [-86, 34]],
    [[-34, 40], [-78, 46]]
  ].map { |pts| wpath(pts, smooth: false, closed: false).outlined(INK, width: 1.05) }

  right = [
    [[34, 28], [82, 22]],
    [[36, 34], [86, 34]],
    [[34, 40], [78, 46]]
  ].map do |pts|
    line_art = wpath(pts, smooth: false, closed: false).outlined(INK, width: 1.05)
    line_art.move(right: -35, down: -34).rotate(twitch_deg * 0.7).move(right: 35, down: 34)
  end

  Studio.compose(*left, *right)
end

def draw_eyes(blink)
  [-28, 28].map do |ex|
    ey = -10.0
    eye_h = Studio::Ease.lerp(9.5, 1.4, blink)
    eye = ellipse(11.0, eye_h).move(right: ex, down: ey).colored(INK)

    lid_y = Studio::Ease.lerp(ey - 4.4, ey + 0.4, blink)
    lid_cover = rect(16.0, 9.0).move(right: ex, down: lid_y - 4.5).colored(FUR_MAIN)
    lid_line = wpath([[ex - 7.5, lid_y], [ex + 7.5, lid_y]], smooth: false, closed: false)
                 .outlined(INK, width: STROKE_W)

    Studio.compose(eye, lid_cover, lid_line)
  end.reduce(:+)
end

def draw_hat
  # Jaunty tilted Santa hat tucked between the upright tufted ears
  cone = wpath([
    [-44, -52], [-26, -110], [10, -138], [52, -118], [66, -78],
    [36, -90], [44, -52]
  ])
  cone_shade = wpath([
    [10, -138], [52, -118], [66, -78], [36, -90], [28, -56], [4, -96]
  ])
  brim = wpath([
    [-48, -56], [0, -64], [48, -56],
    [50, -41], [0, -47], [-50, -41]
  ])
  brim_shade = wpath([
    [-48, -45], [0, -51], [48, -45], [50, -41], [0, -47], [-50, -41]
  ])
  pom = circle(11.5).move(right: 68, down: -68)

  Studio.compose(
    fill_ink(cone, fill: HAT_RED),
    cone_shade.colored(HAT_RED_DK).opacity(0.65),
    fill_ink(brim, fill: HAT_CREAM),
    brim_shade.colored(HAT_CREAM_DK),
    fill_ink(pom, fill: HAT_CREAM)
  ).rotate(-7.5).move(right: -2, down: 2)
end

Studio.sketch(preset: :square, on: BG_BONE, seed: SEED) do
  static_body = Studio.compose(draw_tail, draw_bust, draw_head)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    twitch = Studio::Ease.window(sec, start_s: 1.8, in_s: 0.08, hold_s: 0.06, out_s: 0.14)
    blink = Studio::Ease.window(sec, start_s: 3.1, in_s: 0.12, hold_s: 0.15, out_s: 0.18)

    Studio.compose(
      draw_ears(twitch * 4.5),
      static_body,
      draw_whiskers(twitch * 4.0),
      draw_eyes(blink),
      draw_hat
    )
  end
end
