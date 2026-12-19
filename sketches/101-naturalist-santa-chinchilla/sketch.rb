# frozen_string_literal: true

require_relative "../../lib/studio"

# 101 Naturalist Santa Chinchilla — 1800s Explorer Field Sketch (4 of 4)
# Dip-pen sepia ink, crosshatching & loose hand-tinted watercolor wash on aged parchment.

SEED         = 10_101
LOOP_SECONDS = 5.5

BG_PARCHMENT = "#e8dec6"
INK          = "#2f241c"
INK_SOFT     = "#5b4838"
HAT_RED      = "#994139"
HAT_RED_DK   = "#702b27"
HAT_CREAM    = "#efe6d0"

# Chinchilla dove-slate wash palette
FUR_MAIN     = "#959490"
FUR_SHADOW   = "#69655f"
FUR_CREAM    = "#d5d1c6"
EAR_INNER    = "#c2a39b"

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

def stipple_dots(cx, cy, rx, ry, rng:, count: 14, r: 0.72, op: 0.36)
  Array.new(count) do
    ang = rng.rand(0.0..Studio::Ease::TAU)
    dist = Math.sqrt(rng.rand(0.0..1.0))
    px = cx + (Math.cos(ang) * rx * dist)
    py = cy + (Math.sin(ang) * ry * dist)
    circle(r * rng.rand(0.75..1.25)).move(right: px, down: py).colored(INK).opacity(op * rng.rand(0.7..1.1))
  end.reduce(:+)
end

def draw_bust(rng)
  shoulders = [
    [-58, 134], [-64, 110], [-50, 82], [-26, 70],
    [26, 70], [50, 82], [64, 110], [58, 134]
  ]
  chest = [[-32, 136], [-34, 112], [-20, 86], [20, 86], [34, 112], [32, 136]]

  fade_ticks = Array.new(15) do |i|
    fx = -48.0 + (i * 6.8) + rng.rand(-1.2..1.2)
    wpath([[fx, 122.0 + rng.rand(-4..4)], [fx + rng.rand(-2..2), 140.0 + rng.rand(-4..10)]],
          smooth: false, closed: false).outlined(INK_SOFT, width: 0.6).opacity(rng.rand(0.32..0.56))
  end

  Studio.compose(
    wash_layers(shoulders, color: FUR_MAIN, rng:, passes: 3, amp: 2.8, base_op: 0.32),
    wash_layers(chest, color: FUR_CREAM, rng:, passes: 2, amp: 2.2, base_op: 0.54),
    hatch_lines(-46, 80, -24, 118, rng:, spacing: 5.8, angle_deg: 40.0, len: 9.0, op: 0.32),
    hatch_lines(24, 80, 46, 118, rng:, spacing: 5.8, angle_deg: -40.0, len: 9.0, op: 0.36, cross: true),
    sketch_ink(shoulders, rng:, closed: false, width: 1.2),
    *fade_ticks
  )
end

def draw_ear(rng, side:)
  outer = Studio::Geometry.ellipse_points(34, 37, center: [side * 66, -64], steps: 14)
  inner = Studio::Geometry.ellipse_points(24, 27, center: [side * 64, -62], steps: 12)
  veins = [
    [[side * 54, -46], [side * 64, -76]],
    [[side * 58, -42], [side * 76, -66]],
    [[side * 50, -54], [side * 56, -80]]
  ].map { |pts| sketch_ink(pts, rng:, closed: false, smooth: false, width: 0.62, double: false, stroke: INK_SOFT) }

  Studio.compose(
    wash_layers(outer, color: FUR_MAIN, rng:, passes: 2, amp: 2.0, base_op: 0.36),
    wash_layers(inner, color: EAR_INNER, rng:, passes: 2, amp: 1.6, base_op: 0.38),
    sketch_ink(outer, rng:, width: 1.18),
    *veins
  ).rotate(side * 16)
end

def draw_head(rng)
  head = [
    [-42, -48], [0, -56], [42, -48],
    [58, -10], [64, 28], [52, 62], [26, 78],
    [0, 82], [-26, 78], [-52, 62], [-64, 28], [-58, -10]
  ]
  lower_face = [
    [-58, 28], [-28, 16], [0, 10], [28, 16], [58, 28],
    [48, 60], [24, 75], [0, 79], [-24, 75], [-48, 60]
  ]

  cheek_ticks = (-1..1).step(2).flat_map do |side|
    Array.new(5) do |i|
      cy = 10.0 + (i * 10.0)
      cx = side * 60.0
      wpath([[cx, cy], [cx + (side * rng.rand(4.0..7.5)), cy + rng.rand(1.0..4.0)]], smooth: false, closed: false)
        .outlined(INK_SOFT, width: 0.58).opacity(0.54)
    end
  end
  nose = Studio::Geometry.ellipse_points(5.6, 3.8, center: [0, 20], steps: 8)

  Studio.compose(
    wash_layers(head, color: FUR_MAIN, rng:, passes: 3, amp: 2.6, base_op: 0.34),
    wash_layers(lower_face, color: FUR_CREAM, rng:, passes: 2, amp: 2.0, base_op: 0.56),
    hatch_lines(-52, 34, -28, 64, rng:, spacing: 5.5, angle_deg: 44.0, len: 8.0, op: 0.3),
    hatch_lines(28, 34, 52, 64, rng:, spacing: 5.5, angle_deg: -44.0, len: 8.0, op: 0.34, cross: true),
    hatch_lines(-22, 60, 22, 74, rng:, spacing: 5.0, angle_deg: 28.0, len: 7.5, op: 0.34),
    sketch_ink(head, rng:, width: 1.25),
    *cheek_ticks,
    wpath(nose, smooth: true, closed: true).colored(INK).opacity(0.9),
    sketch_ink([[0, 24], [0, 38]], rng:, closed: false, smooth: false, width: 1.1, double: false),
    sketch_ink([[-16, 39], [0, 38], [16, 39]], rng:, closed: false, smooth: false, width: 1.15)
  )
end

def draw_whiskers(rng)
  lines = [
    [[-30, 26], [-116, 16]],
    [[-32, 33], [-122, 33]],
    [[-30, 40], [-112, 52]],
    [[30, 26], [116, 16]],
    [[32, 33], [122, 33]],
    [[30, 40], [112, 52]]
  ]
  lines.map { |pts| sketch_ink(pts, rng:, closed: false, smooth: false, width: 0.72, double: false) }.reduce(:+)
end

def draw_eyes(blink)
  [-25, 25].map do |ex|
    ey = -12.0
    eye_h = Studio::Ease.lerp(11.0, 1.4, blink)
    eye = ellipse(12.2, eye_h).move(right: ex, down: ey).colored(INK)

    lid_y = Studio::Ease.lerp(ey - 5.0, ey + 0.5, blink)
    lid_cover = rect(18.0, 10.0).move(right: ex, down: lid_y - 5.0).colored(FUR_MAIN).opacity(0.88)
    lid_line = wpath([[ex - 8.5, lid_y], [ex + 8.5, lid_y]], smooth: false, closed: false)
                 .outlined(INK, width: 1.35)
    brow_hash = wpath([[ex - 7.0, ey - 8.5], [ex + 7.0, ey - 9.0]], smooth: false, closed: false)
                  .outlined(INK_SOFT, width: 0.7).opacity(0.55)

    Studio.compose(eye, lid_cover, lid_line, brow_hash)
  end.reduce(:+)
end

def draw_hat(rng)
  cone = [
    [-40, -54], [-22, -112], [6, -138], [38, -118], [48, -86],
    [28, -94], [40, -54]
  ]
  cone_fold = [
    [6, -138], [38, -118], [48, -86], [28, -94], [24, -58], [4, -98]
  ]
  brim = [
    [-43, -58], [0, -65], [43, -58],
    [45, -43], [0, -49], [-45, -43]
  ]
  pom = Studio::Geometry.ellipse_points(10.5, 10.5, center: [52, -78], steps: 10)

  Studio.compose(
    wash_layers(cone, color: HAT_RED, rng:, passes: 3, amp: 2.0, base_op: 0.34),
    wash_layers(cone_fold, color: HAT_RED_DK, rng:, passes: 2, amp: 1.6, base_op: 0.35),
    hatch_lines(10, -124, 38, -68, rng:, spacing: 4.8, angle_deg: -42.0, len: 8.5, op: 0.36, cross: true),
    sketch_ink(cone, rng:, width: 1.2),
    wash_layers(brim, color: HAT_CREAM, rng:, passes: 2, amp: 1.6, base_op: 0.65),
    hatch_lines(-34, -55, 34, -46, rng:, spacing: 5.5, angle_deg: 24.0, len: 6.5, op: 0.32),
    sketch_ink(brim, rng:, width: 1.15),
    wash_layers(pom, color: HAT_CREAM, rng:, passes: 2, amp: 1.2, base_op: 0.68),
    stipple_dots(52, -78, 8, 8, rng:, count: 12, r: 0.68, op: 0.36),
    sketch_ink(pom, rng:, width: 1.1)
  ).move(right: 0, down: -2)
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
  static_bust = draw_bust(rng)
  static_head = draw_head(rng)
  static_whiskers = draw_whiskers(rng)
  static_hat = draw_hat(rng)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    ear_flick = Studio::Ease.window(sec, start_s: 2.0, in_s: 0.08, hold_s: 0.05, out_s: 0.14)
    blink = Studio::Ease.window(sec, start_s: 3.6, in_s: 0.14, hold_s: 0.16, out_s: 0.2)
    right_ear = right_ear_base.move(right: -46, down: 42).rotate(ear_flick * 4.5).move(right: 46, down: -42)

    Studio.compose(
      left_ear,
      right_ear,
      static_bust,
      static_head,
      static_whiskers,
      draw_eyes(blink),
      static_hat
    )
  end
end
