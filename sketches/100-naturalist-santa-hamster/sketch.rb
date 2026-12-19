# frozen_string_literal: true

require_relative "../../lib/studio"

# 100 Naturalist Santa Hamster — 1800s Explorer Field Sketch (3 of 4)
# Dip-pen sepia ink, crosshatching & loose hand-tinted watercolor wash on aged parchment.

SEED         = 10_001
LOOP_SECONDS = 4.5

BG_PARCHMENT = "#e8dec6"
INK          = "#2f241c"
INK_SOFT     = "#5b4838"
HAT_RED      = "#994139"
HAT_RED_DK   = "#702b27"
HAT_CREAM    = "#efe6d0"

# Hamster honey-ochre wash palette
FUR_MAIN     = "#c79964"
FUR_SHADOW   = "#966b41"
FUR_CREAM    = "#efe4cd"
NOSE_ROSE    = "#b58278"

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

def stipple_dots(cx, cy, rx, ry, rng:, count: 16, r: 0.78, op: 0.42)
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
    [-64, 134], [-72, 110], [-58, 86], [-28, 76],
    [28, 76], [58, 86], [72, 110], [64, 134]
  ]
  chest = [[-36, 136], [-38, 112], [-22, 88], [22, 88], [38, 112], [36, 136]]

  fade_ticks = Array.new(17) do |i|
    fx = -56.0 + (i * 7.0) + rng.rand(-1.4..1.4)
    wpath([[fx, 122.0 + rng.rand(-4..4)], [fx + rng.rand(-2..2), 140.0 + rng.rand(-4..10)]],
          smooth: false, closed: false).outlined(INK_SOFT, width: 0.6).opacity(rng.rand(0.32..0.56))
  end

  Studio.compose(
    wash_layers(shoulders, color: FUR_MAIN, rng:, passes: 3, amp: 2.8, base_op: 0.32),
    wash_layers(chest, color: FUR_CREAM, rng:, passes: 2, amp: 2.4, base_op: 0.56),
    hatch_lines(-52, 84, -26, 118, rng:, spacing: 6.0, angle_deg: 40.0, len: 9.5, op: 0.32),
    hatch_lines(26, 84, 52, 118, rng:, spacing: 6.0, angle_deg: -40.0, len: 9.5, op: 0.36, cross: true),
    sketch_ink(shoulders, rng:, closed: false, width: 1.2),
    *fade_ticks
  )
end

def draw_ears(rng)
  [-58, 58].map do |ex|
    outer = Studio::Geometry.ellipse_points(19, 19, center: [ex, -46], steps: 12)
    inner = Studio::Geometry.ellipse_points(11, 11, center: [ex, -45], steps: 10)
    Studio.compose(
      wash_layers(outer, color: FUR_MAIN, rng:, passes: 2, amp: 1.8, base_op: 0.38),
      wash_layers(inner, color: NOSE_ROSE, rng:, passes: 2, amp: 1.2, base_op: 0.38),
      sketch_ink(outer, rng:, width: 1.15)
    )
  end.reduce(:+)
end

def draw_head(rng)
  hw = 88.0
  head = [
    [-54, -44], [0, -52], [54, -44],
    [76, -8], [hw, 34], [74, 72], [38, 88],
    [0, 91], [-38, 88], [-74, 72], [-hw, 34], [-76, -8]
  ]
  cheek_cream = [
    [-(hw - 6), 34], [-42, 14], [0, 8], [42, 14], [hw - 6, 34],
    [70, 68], [36, 84], [0, 87], [-36, 84], [-70, 68]
  ]
  nose = Studio::Geometry.ellipse_points(7.2, 4.8, center: [0, 18], steps: 8)

  cheek_ticks = (-1..1).step(2).flat_map do |side|
    Array.new(6) do |i|
      cy = 18.0 + (i * 9.5)
      cx = side * 84.0
      wpath([[cx, cy], [cx + (side * rng.rand(3.5..7.0)), cy + rng.rand(1.0..4.0)]], smooth: false, closed: false)
        .outlined(INK_SOFT, width: 0.58).opacity(0.54)
    end
  end

  Studio.compose(
    wash_layers(head, color: FUR_MAIN, rng:, passes: 3, amp: 2.8, base_op: 0.32),
    wash_layers(cheek_cream, color: FUR_CREAM, rng:, passes: 2, amp: 2.2, base_op: 0.58),
    hatch_lines(-72, 34, -46, 68, rng:, spacing: 5.5, angle_deg: 46.0, len: 8.5, op: 0.3),
    hatch_lines(46, 34, 72, 68, rng:, spacing: 5.5, angle_deg: -46.0, len: 8.5, op: 0.34, cross: true),
    hatch_lines(-28, 70, 28, 84, rng:, spacing: 5.0, angle_deg: 28.0, len: 7.5, op: 0.34),
    stipple_dots(-52, 42, 18, 18, rng:, count: 16, r: 0.68, op: 0.34),
    stipple_dots(52, 42, 18, 18, rng:, count: 16, r: 0.68, op: 0.38),
    sketch_ink(head, rng:, width: 1.28),
    *cheek_ticks,
    wash_layers(nose, color: NOSE_ROSE, rng:, passes: 2, amp: 0.8, base_op: 0.62),
    sketch_ink(nose, rng:, width: 0.95, double: false),
    sketch_ink([[0, 23], [0, 34]], rng:, closed: false, smooth: false, width: 1.1, double: false),
    sketch_ink([[-13, 35], [0, 34], [13, 35]], rng:, closed: false, smooth: false, width: 1.15)
  )
end

def draw_whiskers(rng, whisker_tick)
  left = [
    [[-38, 28], [-92, 22]],
    [[-40, 34], [-96, 34]],
    [[-38, 40], [-90, 46]]
  ].each_with_index.map do |pts, idx|
    art = sketch_ink(pts, rng:, closed: false, smooth: false, width: 0.78, double: false)
    idx.zero? ? art.move(right: 38, down: -28).rotate(-whisker_tick).move(right: -38, down: 28) : art
  end

  right = [
    [[38, 28], [92, 22]],
    [[40, 34], [96, 34]],
    [[38, 40], [90, 46]]
  ].map { |pts| sketch_ink(pts, rng:, closed: false, smooth: false, width: 0.78, double: false) }

  Studio.compose(*left, *right)
end

def draw_eyes(blink)
  [-30, 30].map do |ex|
    ey = -8.0
    eye_h = Studio::Ease.lerp(7.5, 1.3, blink)
    eye = ellipse(8.5, eye_h).move(right: ex, down: ey).colored(INK)

    lid_y = Studio::Ease.lerp(ey - 3.6, ey + 0.4, blink)
    lid_cover = rect(14.0, 8.0).move(right: ex, down: lid_y - 4.0).colored(FUR_MAIN).opacity(0.88)
    lid_line = wpath([[ex - 6.8, lid_y], [ex + 6.8, lid_y]], smooth: false, closed: false)
                 .outlined(INK, width: 1.35)

    Studio.compose(eye, lid_cover, lid_line)
  end.reduce(:+)
end

def draw_hat(rng)
  cone_main = [[-66, -34], [-46, -98], [-12, -124], [38, -106], [66, -34]]
  cone_flop = [[-12, -124], [-72, -102], [-96, -50], [-88, -10], [-66, -24], [-64, -64], [-40, -90]]
  brim = [[-70, -40], [0, -48], [70, -40], [72, -20], [0, -28], [-72, -20]]
  pom = Studio::Geometry.ellipse_points(15, 15, center: [-90, -6], steps: 12)

  Studio.compose(
    wash_layers(cone_main, color: HAT_RED, rng:, passes: 3, amp: 2.4, base_op: 0.34),
    wash_layers(cone_flop, color: HAT_RED_DK, rng:, passes: 2, amp: 2.0, base_op: 0.36),
    hatch_lines(-82, -98, -42, -36, rng:, spacing: 5.5, angle_deg: 38.0, len: 9.0, op: 0.36, cross: true),
    sketch_ink(cone_main, rng:, width: 1.2),
    sketch_ink(cone_flop, rng:, width: 1.15),
    wash_layers(brim, color: HAT_CREAM, rng:, passes: 2, amp: 1.8, base_op: 0.66),
    hatch_lines(-56, -36, 56, -24, rng:, spacing: 6.0, angle_deg: 24.0, len: 7.0, op: 0.32),
    sketch_ink(brim, rng:, width: 1.15),
    wash_layers(pom, color: HAT_CREAM, rng:, passes: 2, amp: 1.4, base_op: 0.7),
    stipple_dots(-90, -6, 11, 11, rng:, count: 16, r: 0.72, op: 0.36),
    sketch_ink(pom, rng:, width: 1.12)
  )
end

Studio.sketch(
  preset:        :square,
  on:            BG_PARCHMENT,
  seed:          SEED,
  canvas_effect: Studio::Effects.paper(stock: :parchment, grain: 0.4, discoloration: 0.28, crumple: 0.14)
) do
  rng = ::Random.new(SEED)
  static_bust = draw_bust(rng)
  static_ears = draw_ears(rng)
  static_head = draw_head(rng)
  static_hat = draw_hat(rng)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    blink = Studio::Ease.window(sec, start_s: 1.9, in_s: 0.13, hold_s: 0.15, out_s: 0.2)
    inhale = Studio::Ease.window(sec, start_s: 2.6, in_s: 0.55, hold_s: 0.2, out_s: 0.6)
    whisker_tick = Studio::Ease.window(sec, start_s: 2.8, in_s: 0.08, hold_s: 0.06, out_s: 0.14)
    head_art = inhale > 0.001 ? static_head.scale(1.0 + (0.016 * inhale)) : static_head

    Studio.compose(
      static_bust,
      static_ears,
      head_art,
      draw_whiskers(rng, whisker_tick * 5.0),
      draw_eyes(blink),
      static_hat
    )
  end
end
