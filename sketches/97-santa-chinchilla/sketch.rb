# frozen_string_literal: true

require_relative "../../lib/studio"

# 97 Santa Chinchilla — Deadpan Santa Rodents Quartet (4 of 4)
# Ultra-clean geometric vector portrait with uniform charcoal hairline ink on warm bone white.

SEED         = 9701
LOOP_SECONDS = 5.5

# Shared Deadpan Santa Rodents suite tokens
BG_BONE      = "#f6f2e9"
INK          = "#24211e"
STROKE_W     = 1.35
HAT_RED      = "#a62c2b"
HAT_RED_DK   = "#8e2221"
HAT_CREAM    = "#efe9da"
HAT_CREAM_DK = "#e2dac7"

# Chinchilla naturalistic fur palette
FUR_MAIN     = "#939598"
FUR_SHADOW   = "#727579"
FUR_CREAM    = "#cfd1d3"
EAR_INNER    = "#c9aba6"

def fill_ink(shape, fill:, stroke: INK, width: STROKE_W)
  shape.colored(fill) + shape.outlined(stroke, width:)
end

def wpath(points, smooth: true, closed: true)
  Studio::Geometry.world_path(points, smooth:, closed:)
end

def draw_bust
  shoulders = wpath([
    [-58, 146], [-64, 114], [-50, 82], [-26, 70],
    [26, 70], [50, 82], [64, 114], [58, 146]
  ])
  chest = wpath([
    [-32, 145], [-34, 116], [-20, 86],
    [20, 86], [34, 116], [32, 145]
  ])

  Studio.compose(
    fill_ink(shoulders, fill: FUR_MAIN),
    chest.colored(FUR_CREAM),
    wpath([[-58, 146], [58, 146]], smooth: false, closed: false).outlined(INK, width: STROKE_W)
  )
end

def draw_ears(flick_deg)
  left_ear = Studio.compose(
    fill_ink(ellipse(68, 74).move(right: -66, down: -64), fill: FUR_MAIN),
    ellipse(48, 54).move(right: -64, down: -62).colored(EAR_INNER),
    wpath([[-78, -56], [-60, -76]], smooth: false, closed: false).outlined(FUR_SHADOW, width: 1.0)
  ).rotate(-16)

  right_ear_base = Studio.compose(
    fill_ink(ellipse(68, 74).move(right: 66, down: -64), fill: FUR_MAIN),
    ellipse(48, 54).move(right: 64, down: -62).colored(EAR_INNER),
    wpath([[78, -56], [60, -76]], smooth: false, closed: false).outlined(FUR_SHADOW, width: 1.0)
  ).rotate(16)

  right_ear = right_ear_base.move(right: -46, down: 42).rotate(flick_deg).move(right: 46, down: -42)

  Studio.compose(left_ear, right_ear)
end

def draw_head
  head = wpath([
    [-42, -48], [0, -56], [42, -48],
    [58, -10], [64, 28], [52, 62], [26, 78],
    [0, 82], [-26, 78], [-52, 62], [-64, 28], [-58, -10]
  ])
  lower_face = wpath([
    [-58, 28], [-28, 16], [0, 10], [28, 16], [58, 28],
    [48, 60], [24, 75], [0, 79], [-24, 75], [-48, 60]
  ])
  nose = ellipse(11, 7.5).move(right: 0, down: 20)
  philtrum = wpath([[0, 24], [0, 38]], smooth: false, closed: false).outlined(INK, width: STROKE_W)
  mouth = wpath([[-16, 39], [0, 38], [16, 39]], smooth: false, closed: false).outlined(INK, width: STROKE_W)

  Studio.compose(
    fill_ink(head, fill: FUR_MAIN),
    lower_face.colored(FUR_CREAM),
    fill_ink(nose, fill: INK, width: 0.9),
    philtrum,
    mouth
  )
end

def draw_whiskers
  # Dramatic long horizontal chinchilla whiskers fanning into the bare bone-white canvas
  lines = [
    [[-30, 26], [-116, 16]],
    [[-32, 33], [-122, 33]],
    [[-30, 40], [-112, 52]],
    [[30, 26], [116, 16]],
    [[32, 33], [122, 33]],
    [[30, 40], [112, 52]]
  ]
  lines.map { |pts| wpath(pts, smooth: false, closed: false).outlined(INK, width: 1.0) }.reduce(:+)
end

def draw_eyes(blink)
  [-25, 25].map do |ex|
    ey = -12.0
    eye_h = Studio::Ease.lerp(11.0, 1.4, blink)
    eye = ellipse(12.5, eye_h).move(right: ex, down: ey).colored(INK)

    lid_y = Studio::Ease.lerp(ey - 5.0, ey + 0.5, blink)
    lid_cover = rect(18.0, 10.0).move(right: ex, down: lid_y - 5.0).colored(FUR_MAIN)
    lid_line = wpath([[ex - 8.5, lid_y], [ex + 8.5, lid_y]], smooth: false, closed: false)
                 .outlined(INK, width: STROKE_W)

    Studio.compose(eye, lid_cover, lid_line)
  end.reduce(:+)
end

def draw_hat
  # Snug ceremonial Santa hat wedged tightly between the oversized satellite ears
  cone = wpath([
    [-40, -54], [-22, -112], [6, -138], [38, -118], [48, -86],
    [28, -94], [40, -54]
  ])
  cone_shade = wpath([
    [6, -138], [38, -118], [48, -86], [28, -94], [24, -58], [4, -98]
  ])
  brim = wpath([
    [-43, -58], [0, -65], [43, -58],
    [45, -43], [0, -49], [-45, -43]
  ])
  brim_shade = wpath([
    [-43, -47], [0, -53], [43, -47], [45, -43], [0, -49], [-45, -43]
  ])
  pom = circle(10.5).move(right: 52, down: -78)

  Studio.compose(
    fill_ink(cone, fill: HAT_RED),
    cone_shade.colored(HAT_RED_DK).opacity(0.65),
    fill_ink(brim, fill: HAT_CREAM),
    brim_shade.colored(HAT_CREAM_DK),
    fill_ink(pom, fill: HAT_CREAM)
  ).move(right: 0, down: -2)
end

Studio.sketch(preset: :square, on: BG_BONE, seed: SEED) do
  static_bust = draw_bust
  static_head = draw_head
  static_whiskers = draw_whiskers
  static_hat = draw_hat

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    ear_flick = Studio::Ease.window(sec, start_s: 2.0, in_s: 0.08, hold_s: 0.05, out_s: 0.14)
    blink = Studio::Ease.window(sec, start_s: 3.6, in_s: 0.14, hold_s: 0.16, out_s: 0.2)

    Studio.compose(
      draw_ears(ear_flick * 4.5),
      static_bust,
      static_head,
      static_whiskers,
      draw_eyes(blink),
      static_hat
    )
  end
end
