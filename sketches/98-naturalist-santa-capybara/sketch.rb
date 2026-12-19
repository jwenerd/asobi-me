# frozen_string_literal: true

require_relative "../../lib/studio"

# 98 Naturalist Santa Capybara — 1800s Explorer Field Sketch (1 of 4)
# Dip-pen sepia ink, crosshatching & loose hand-tinted watercolor wash on aged parchment.

SEED         = 9801
LOOP_SECONDS = 5.0

BG_PARCHMENT = "#e8dec6"
INK          = "#2f241c"
INK_SOFT     = "#5b4838"
HAT_RED      = "#994139"
HAT_RED_DK   = "#702b27"
HAT_CREAM    = "#efe6d0"
HAT_CREAM_SH = "#9b8e78"

# Capybara sepia-umber wash palette
FUR_MAIN     = "#9f815f"
FUR_OCHRE    = "#c4aa82"
FUR_SHADOW   = "#6e543b"
FUR_MUZZLE   = "#ad9272"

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

def hatch_lines(x0, y0, x1, y1, rng:, spacing: 4.5, angle_deg: 38.0, len: 11.0, width: 0.58, op: 0.42, cross: false)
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
    [-68, 134], [-72, 108], [-58, 80], [-34, 68],
    [34, 68], [58, 80], [72, 108], [68, 134], [32, 146], [-32, 146]
  ]
  chest = [[-32, 138], [-34, 110], [-20, 88], [20, 88], [34, 110], [32, 138]]

  # Fade out bust bottom with delicate vertical/angled dip-pen strokes instead of a hard cut
  fade_ticks = Array.new(17) do |i|
    fx = -56.0 + (i * 7.0) + rng.rand(-1.5..1.5)
    top_y = 122.0 + rng.rand(-4.0..5.0)
    bot_y = 140.0 + rng.rand(-5.0..10.0)
    wpath([[fx, top_y], [fx + rng.rand(-2.0..2.0), bot_y]], smooth: false, closed: false)
      .outlined(INK_SOFT, width: 0.62)
      .opacity(rng.rand(0.32..0.55))
  end

  Studio.compose(
    wash_layers(shoulders, color: FUR_MAIN, rng:, passes: 3, amp: 3.2, base_op: 0.28),
    wash_layers(chest, color: FUR_OCHRE, rng:, passes: 2, amp: 2.6, base_op: 0.26),
    hatch_lines(-52, 78, -22, 118, rng:, spacing: 6.2, angle_deg: 42.0, len: 10.0, op: 0.32, cross: true),
    hatch_lines(22, 78, 52, 118, rng:, spacing: 6.2, angle_deg: -42.0, len: 10.0, op: 0.34, cross: true),
    hatch_lines(-26, 74, 26, 88, rng:, spacing: 4.8, angle_deg: 32.0, len: 9.0, op: 0.42),
    sketch_ink(shoulders[0..7], rng:, closed: false, width: 1.2),
    *fade_ticks
  )
end

def draw_ears(rng)
  [-50, 50].map do |ex|
    outer = Studio::Geometry.ellipse_points(16, 15, center: [ex, -52], steps: 10)
    inner = Studio::Geometry.ellipse_points(8.5, 8.5, center: [ex, -51], steps: 8)
    tufts = Array.new(4) do |i|
      ang = Studio::Geometry.deg_to_rad((ex.negative? ? 190 : -10) + (i * 18))
      sx = ex + (Math.cos(ang) * 14)
      sy = -52 + (Math.sin(ang) * 13)
      wpath([[sx, sy], [sx + (Math.cos(ang) * 4.5), sy + (Math.sin(ang) * 4.5)]], smooth: false, closed: false)
        .outlined(INK_SOFT, width: 0.65).opacity(0.6)
    end
    Studio.compose(
      wash_layers(outer, color: FUR_MAIN, rng:, passes: 2, amp: 1.8, base_op: 0.38),
      wash_layers(inner, color: FUR_SHADOW, rng:, passes: 2, amp: 1.2, base_op: 0.35),
      sketch_ink(outer, rng:, width: 1.1),
      *tufts
    )
  end.reduce(:+)
end

def draw_head(rng)
  head = [
    [-54, -56], [0, -64], [54, -56],
    [68, -28], [66, 20], [56, 60], [32, 76],
    [0, 80], [-32, 76], [-56, 60], [-66, 20], [-68, -28]
  ]
  muzzle = [
    [-36, 4], [0, -4], [36, 4],
    [40, 44], [26, 66], [0, 72], [-26, 66], [-40, 44]
  ]
  snout_tip = [[-22, 18], [0, 12], [22, 18], [20, 38], [0, 44], [-20, 38]]

  # Sketchy dip-pen fur ticks along cheeks
  cheek_ticks = (-1..1).step(2).flat_map do |side|
    Array.new(7) do |i|
      cy = -20.0 + (i * 11.5)
      cx = side * (62.0 - ((i - 3).abs * 2.4))
      wpath([[cx, cy], [cx + (side * rng.rand(4.0..7.5)), cy + rng.rand(1.5..4.5)]], smooth: false, closed: false)
        .outlined(INK_SOFT, width: 0.6).opacity(0.55)
    end
  end

  nostril_l = sketch_ink([[-13, 24], [-6, 30], [-9, 34]], rng:, closed: false, smooth: false, width: 1.35)
  nostril_r = sketch_ink([[13, 24], [6, 30], [9, 34]], rng:, closed: false, smooth: false, width: 1.35)
  philtrum = sketch_ink([[0, 36], [0, 49]], rng:, closed: false, smooth: false, width: 1.15, double: false)
  mouth = sketch_ink([[-22, 50], [0, 49], [22, 50]], rng:, closed: false, smooth: false, width: 1.2)

  Studio.compose(
    wash_layers(head, color: FUR_MAIN, rng:, passes: 3, amp: 2.8, base_op: 0.34),
    wash_layers([[-48, -46], [0, -56], [48, -46], [52, -26], [0, -32], [-52, -26]],
                color: FUR_OCHRE, rng:, passes: 2, amp: 2.0, base_op: 0.25),
    wash_layers(muzzle, color: FUR_MUZZLE, rng:, passes: 2, amp: 2.2, base_op: 0.36),
    wash_layers(snout_tip, color: FUR_SHADOW, rng:, passes: 2, amp: 1.5, base_op: 0.22),
    hatch_lines(-56, -44, -28, -22, rng:, spacing: 5.5, angle_deg: 35.0, len: 8.5, op: 0.28),
    hatch_lines(28, -44, 56, -22, rng:, spacing: 5.5, angle_deg: -35.0, len: 8.5, op: 0.32),
    hatch_lines(-54, 24, -34, 58, rng:, spacing: 5.2, angle_deg: 46.0, len: 9.0, op: 0.32),
    hatch_lines(34, 24, 54, 58, rng:, spacing: 5.2, angle_deg: -46.0, len: 9.0, op: 0.38, cross: true),
    hatch_lines(-26, 56, 26, 70, rng:, spacing: 5.0, angle_deg: 28.0, len: 8.0, op: 0.36),
    stipple_dots(0, 28, 22, 14, rng:, count: 22, r: 0.72, op: 0.44),
    sketch_ink(head, rng:, width: 1.3),
    sketch_ink(muzzle, rng:, width: 0.78, double: false, stroke: INK_SOFT).opacity(0.65),
    *cheek_ticks,
    nostril_l, nostril_r, philtrum, mouth
  )
end

def draw_eyes(blink)
  [-34, 34].map do |ex|
    ey = -16.0
    eye_h = Studio::Ease.lerp(7.5, 1.3, blink)
    eye = ellipse(12.5, eye_h).move(right: ex, down: ey).colored(INK)

    lid_y = Studio::Ease.lerp(ey - 3.6, ey + 0.5, blink)
    lid_cover = rect(18.0, 9.0).move(right: ex, down: lid_y - 4.5).colored(BG_PARCHMENT).opacity(0.28) +
                rect(18.0, 9.0).move(right: ex, down: lid_y - 4.5).colored(FUR_MAIN).opacity(0.86)
    lid_line = wpath([[ex - 9.5, lid_y], [ex + 9.5, lid_y]], smooth: false, closed: false)
                 .outlined(INK, width: 1.35)
    brow_hash = wpath([[ex - 8.0, ey - 7.5], [ex + 7.5, ey - 8.2]], smooth: false, closed: false)
                  .outlined(INK_SOFT, width: 0.75).opacity(0.55)
    under_eye = wpath([[ex - 6.0, ey + 7.2], [ex + 6.0, ey + 7.6]], smooth: false, closed: false)
                  .outlined(INK_SOFT, width: 0.72).opacity(0.62)

    Studio.compose(eye, lid_cover, lid_line, brow_hash, under_eye)
  end.reduce(:+)
end

def draw_hat(rng, droop)
  cone = [
    [-42, -62], [-26, -112], [6, -138], [46, -124], [62, -92 + droop],
    [34, -98], [42, -62]
  ]
  cone_fold = [
    [6, -138], [46, -124], [62, -92 + droop], [34, -98], [26, -68], [2, -104]
  ]
  brim = [
    [-46, -64], [0, -72], [46, -64],
    [48, -50], [0, -56], [-48, -50]
  ]
  pom = Studio::Geometry.ellipse_points(10.5, 10.5, center: [64, -84 + droop], steps: 10)

  Studio.compose(
    wash_layers(cone, color: HAT_RED, rng:, passes: 3, amp: 2.2, base_op: 0.34),
    wash_layers(cone_fold, color: HAT_RED_DK, rng:, passes: 2, amp: 1.6, base_op: 0.34),
    hatch_lines(12, -126, 46, -78, rng:, spacing: 5.0, angle_deg: -40.0, len: 9.0, op: 0.35, cross: true),
    sketch_ink(cone, rng:, width: 1.2),
    wash_layers(brim, color: HAT_CREAM, rng:, passes: 2, amp: 1.6, base_op: 0.65),
    hatch_lines(-36, -60, 36, -53, rng:, spacing: 5.5, angle_deg: 24.0, len: 6.5, op: 0.32),
    sketch_ink(brim, rng:, width: 1.15),
    wash_layers(pom, color: HAT_CREAM, rng:, passes: 2, amp: 1.2, base_op: 0.68),
    stipple_dots(64, -84 + droop, 8, 8, rng:, count: 12, r: 0.68, op: 0.38),
    sketch_ink(pom, rng:, width: 1.1)
  ).rotate(3.5).move(right: 2, down: -1)
end

Studio.sketch(
  preset:        :square,
  on:            BG_PARCHMENT,
  seed:          SEED,
  canvas_effect: Studio::Effects.paper(stock: :parchment, grain: 0.4, discoloration: 0.28, crumple: 0.14)
) do
  rng = ::Random.new(SEED)
  static_body = Studio.compose(draw_bust(rng), draw_ears(rng), draw_head(rng))
  static_hat = draw_hat(rng, 0.0)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    blink = Studio::Ease.window(sec, start_s: 2.2, in_s: 0.14, hold_s: 0.18, out_s: 0.22)
    droop = 1.2 * Math.sin(Studio::Ease::TAU * t)

    Studio.compose(
      static_body,
      draw_eyes(blink),
      static_hat.move(down: droop * 0.45)
    )
  end
end
