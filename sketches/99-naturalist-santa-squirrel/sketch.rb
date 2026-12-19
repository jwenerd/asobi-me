# frozen_string_literal: true

require_relative "../../lib/studio"

# 99 Naturalist Santa Squirrel — 1800s Explorer Field Sketch (2 of 4)
# Dip-pen sepia ink, crosshatching & loose hand-tinted watercolor wash on aged parchment.

SEED         = 9901
LOOP_SECONDS = 5.0

BG_PARCHMENT = "#e8dec6"
INK          = "#2f241c"
INK_SOFT     = "#5b4838"
HAT_RED      = "#994139"
HAT_RED_DK   = "#702b27"
HAT_CREAM    = "#efe6d0"

# Squirrel burnt-sienna wash palette
FUR_MAIN     = "#a6633d"
FUR_OCHRE    = "#cfa06c"
FUR_SHADOW   = "#6d3f26"
FUR_CREAM    = "#eae0c9"

def wpath(points, smooth: true, closed: true)
  Studio::Geometry.world_path(points, smooth:, closed:)
end

def jitter_pts(points, rng, amp: 1.4)
  points.map { |x, y| [x + rng.rand(-amp..amp), y + rng.rand(-amp..amp)] }
end

def wash_layers(points, color:, rng:, closed: true, passes: 3, amp: 2.8, base_op: 0.34)
  Array.new(passes) do |i|
    shift_x = rng.rand(-1.8..1.8)
    shift_y = rng.rand(-1.6..1.6)
    pts = jitter_pts(points, rng, amp: amp - (i * 0.4)).map { |x, y| [x + shift_x, y + shift_y] }
    wpath(pts, smooth: true, closed:).colored(color).opacity(base_op + (i * 0.08))
  end.reduce(:+)
end

def sketch_ink(points, rng:, closed: true, smooth: true, width: 1.15, double: true, stroke: INK)
  primary = wpath(jitter_pts(points, rng, amp: 0.9), smooth:, closed:).outlined(stroke, width:)
  return primary unless double

  secondary = wpath(jitter_pts(points, rng, amp: 1.6), smooth:, closed:)
                .outlined(INK_SOFT, width: width * 0.58)
                .opacity(0.48)
  Studio.compose(secondary, primary)
end

def hatch_lines(x0, y0, x1, y1, rng:, spacing: 4.5, angle_deg: 38.0, len: 10.0, width: 0.58, op: 0.42, cross: false)
  rad = Studio::Geometry.deg_to_rad(angle_deg)
  dx = Math.cos(rad) * len * 0.5
  dy = Math.sin(rad) * len * 0.5
  strokes = []
  y = y0.to_f
  while y <= y1
    x = x0.to_f
    while x <= x1
      jx = rng.rand(-1.4..1.4)
      jy = rng.rand(-1.2..1.2)
      strokes << wpath([[x + jx - dx, y + jy - dy], [x + jx + dx, y + jy + dy]], smooth: false, closed: false)
                   .outlined(INK_SOFT, width: width + rng.rand(-0.08..0.1))
                   .opacity(op * rng.rand(0.75..1.1))
      if cross
        strokes << wpath([[x + jx - dy, y + jy + dx], [x + jx + dy, y + jy - dx]], smooth: false, closed: false)
                     .outlined(INK_SOFT, width: width * 0.85)
                     .opacity(op * 0.65)
      end
      x += spacing * rng.rand(0.9..1.18)
    end
    y += spacing * rng.rand(0.9..1.18)
  end
  Studio.compose(*strokes)
end

def draw_tail(rng)
  outer = [
    [32, 134], [82, 118], [116, 62], [118, -6], [96, -54],
    [68, -62], [58, -32], [74, 8], [72, 62], [44, 108]
  ]
  inner = [
    [54, 106], [84, 72], [92, 14], [80, -34], [70, -40],
    [68, -14], [78, 22], [72, 72]
  ]

  fur_flicks = Array.new(16) do |i|
    ty = -44.0 + (i * 10.2)
    tx = 114.0 - ((ty - 20.0).abs * 0.25)
    wpath([[tx - 3.0, ty], [tx + rng.rand(7.0..13.5), ty - rng.rand(2.0..6.0)]], smooth: false, closed: false)
      .outlined(INK_SOFT, width: 0.65).opacity(rng.rand(0.45..0.72))
  end

  Studio.compose(
    wash_layers(outer, color: FUR_SHADOW, rng:, passes: 3, amp: 3.4, base_op: 0.3),
    wash_layers(inner, color: FUR_OCHRE, rng:, passes: 2, amp: 2.2, base_op: 0.28),
    hatch_lines(76, -34, 106, 86, rng:, spacing: 6.2, angle_deg: -28.0, len: 11.5, op: 0.36, cross: false),
    sketch_ink(outer, rng:, width: 1.2),
    *fur_flicks
  )
end

def draw_bust(rng)
  shoulders = [
    [-58, 134], [-62, 108], [-48, 80], [-24, 68],
    [24, 68], [48, 80], [62, 108], [58, 134]
  ]
  chest = [[-28, 136], [-30, 110], [-18, 80], [18, 80], [30, 110], [28, 136]]

  fade_ticks = Array.new(15) do |i|
    fx = -48.0 + (i * 6.8) + rng.rand(-1.2..1.2)
    wpath([[fx, 122.0 + rng.rand(-4..4)], [fx + rng.rand(-2..2), 140.0 + rng.rand(-4..10)]],
          smooth: false, closed: false).outlined(INK_SOFT, width: 0.6).opacity(rng.rand(0.32..0.56))
  end

  Studio.compose(
    wash_layers(shoulders, color: FUR_MAIN, rng:, passes: 3, amp: 2.8, base_op: 0.32),
    wash_layers(chest, color: FUR_CREAM, rng:, passes: 2, amp: 2.2, base_op: 0.55),
    hatch_lines(-46, 78, -22, 116, rng:, spacing: 5.8, angle_deg: 40.0, len: 9.5, op: 0.34),
    hatch_lines(22, 78, 46, 116, rng:, spacing: 5.8, angle_deg: -40.0, len: 9.5, op: 0.36, cross: true),
    sketch_ink(shoulders, rng:, closed: false, width: 1.2),
    *fade_ticks
  )
end

def draw_ear(rng, side:)
  outer = [[side * 34, -42], [side * 57, -98], [side * 18, -68]]
  inner = [[side * 34, -48], [side * 49, -84], [side * 24, -66]]
  tuft = [[side * 57, -98], [side * 62, -112], [side * 51, -99]]

  Studio.compose(
    wash_layers(outer, color: FUR_MAIN, rng:, passes: 2, amp: 1.8, base_op: 0.38),
    wash_layers(inner, color: FUR_SHADOW, rng:, passes: 2, amp: 1.3, base_op: 0.34),
    wash_layers(tuft, color: FUR_SHADOW, rng:, passes: 2, amp: 1.1, base_op: 0.45),
    sketch_ink(outer, rng:, smooth: false, width: 1.15),
    sketch_ink(tuft, rng:, smooth: false, width: 0.95, double: false)
  )
end

def draw_head(rng)
  head = [
    [-46, -52], [0, -60], [46, -52],
    [60, -14], [68, 22], [56, 56], [28, 74],
    [0, 78], [-28, 74], [-56, 56], [-68, 22], [-60, -14]
  ]
  cheek_cream = [
    [-58, 26], [-24, 16], [0, 8], [24, 16], [58, 26],
    [50, 56], [24, 72], [0, 75], [-24, 72], [-50, 56]
  ]
  cheek_ticks = (-1..1).step(2).flat_map do |side|
    Array.new(5) do |i|
      cy = 6.0 + (i * 9.5)
      cx = side * 62.0
      wpath([[cx, cy], [cx + (side * rng.rand(4.0..8.0)), cy + rng.rand(0.5..3.5)]], smooth: false, closed: false)
        .outlined(INK_SOFT, width: 0.62).opacity(0.58)
    end
  end
  nose = [[-9, 18], [9, 18], [0, 29]]

  Studio.compose(
    wash_layers(head, color: FUR_MAIN, rng:, passes: 3, amp: 2.5, base_op: 0.34),
    wash_layers(cheek_cream, color: FUR_CREAM, rng:, passes: 2, amp: 2.0, base_op: 0.56),
    hatch_lines(-52, 34, -28, 62, rng:, spacing: 5.2, angle_deg: 44.0, len: 8.0, op: 0.3),
    hatch_lines(28, 34, 52, 62, rng:, spacing: 5.2, angle_deg: -44.0, len: 8.0, op: 0.34, cross: true),
    hatch_lines(-22, 58, 22, 72, rng:, spacing: 4.8, angle_deg: 30.0, len: 7.5, op: 0.34),
    sketch_ink(head, rng:, width: 1.28),
    *cheek_ticks,
    wpath(nose, smooth: true, closed: true).colored(INK).opacity(0.92),
    sketch_ink([[0, 29], [0, 42]], rng:, closed: false, smooth: false, width: 1.1, double: false),
    sketch_ink([[-16, 43], [0, 42], [16, 43]], rng:, closed: false, smooth: false, width: 1.15)
  )
end

def draw_whiskers(rng, twitch_deg)
  left = [
    [[-34, 28], [-84, 21]],
    [[-36, 34], [-88, 34]],
    [[-34, 40], [-80, 47]]
  ].map { |pts| sketch_ink(pts, rng:, closed: false, smooth: false, width: 0.78, double: false) }

  right = [
    [[34, 28], [84, 21]],
    [[36, 34], [88, 34]],
    [[34, 40], [80, 47]]
  ].map do |pts|
    sketch_ink(pts, rng:, closed: false, smooth: false, width: 0.78, double: false)
      .move(right: -35, down: -34).rotate(twitch_deg * 0.7).move(right: 35, down: 34)
  end

  Studio.compose(*left, *right)
end

def draw_eyes(blink)
  [-28, 28].map do |ex|
    ey = -10.0
    eye_h = Studio::Ease.lerp(9.5, 1.3, blink)
    eye = ellipse(10.8, eye_h).move(right: ex, down: ey).colored(INK)

    lid_y = Studio::Ease.lerp(ey - 4.4, ey + 0.4, blink)
    lid_cover = rect(16.0, 9.0).move(right: ex, down: lid_y - 4.5).colored(FUR_MAIN).opacity(0.88)
    lid_line = wpath([[ex - 7.8, lid_y], [ex + 7.8, lid_y]], smooth: false, closed: false)
                 .outlined(INK, width: 1.35)
    brow_hash = wpath([[ex - 6.5, ey - 7.5], [ex + 6.5, ey - 8.2]], smooth: false, closed: false)
                  .outlined(INK_SOFT, width: 0.72).opacity(0.55)

    Studio.compose(eye, lid_cover, lid_line, brow_hash)
  end.reduce(:+)
end

def draw_hat(rng)
  cone = [
    [-44, -52], [-26, -110], [10, -138], [52, -118], [66, -78],
    [36, -90], [44, -52]
  ]
  cone_fold = [
    [10, -138], [52, -118], [66, -78], [36, -90], [28, -56], [4, -96]
  ]
  brim = [
    [-48, -56], [0, -64], [48, -56],
    [50, -41], [0, -47], [-50, -41]
  ]
  pom = Studio::Geometry.ellipse_points(11.5, 11.5, center: [68, -68], steps: 10)

  Studio.compose(
    wash_layers(cone, color: HAT_RED, rng:, passes: 3, amp: 2.2, base_op: 0.34),
    wash_layers(cone_fold, color: HAT_RED_DK, rng:, passes: 2, amp: 1.6, base_op: 0.35),
    hatch_lines(14, -124, 48, -66, rng:, spacing: 5.0, angle_deg: -42.0, len: 9.0, op: 0.36, cross: true),
    sketch_ink(cone, rng:, width: 1.2),
    wash_layers(brim, color: HAT_CREAM, rng:, passes: 2, amp: 1.6, base_op: 0.65),
    hatch_lines(-38, -53, 38, -44, rng:, spacing: 5.5, angle_deg: 24.0, len: 6.5, op: 0.32),
    sketch_ink(brim, rng:, width: 1.15),
    wash_layers(pom, color: HAT_CREAM, rng:, passes: 2, amp: 1.2, base_op: 0.68),
    sketch_ink(pom, rng:, width: 1.1)
  ).rotate(-7.5).move(right: -2, down: 2)
end

Studio.sketch(
  preset:        :square,
  on:            BG_PARCHMENT,
  seed:          SEED,
  canvas_effect: Studio::Effects.paper(stock: :parchment, grain: 0.4, discoloration: 0.28, crumple: 0.14)
) do
  rng = ::Random.new(SEED)
  left_ear = draw_ear(rng, side: -1)
  right_ear_base = draw_ear(rng, side: 1)
  static_body = Studio.compose(draw_tail(rng), draw_bust(rng), draw_head(rng))
  static_hat = draw_hat(rng)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    twitch = Studio::Ease.window(sec, start_s: 1.8, in_s: 0.08, hold_s: 0.06, out_s: 0.14)
    blink = Studio::Ease.window(sec, start_s: 3.1, in_s: 0.12, hold_s: 0.15, out_s: 0.18)
    right_ear = right_ear_base.move(right: -36, down: 54).rotate(twitch * 4.5).move(right: 36, down: -54)

    Studio.compose(
      left_ear,
      right_ear,
      static_body,
      draw_whiskers(rng, twitch * 4.0),
      draw_eyes(blink),
      static_hat
    )
  end
end
