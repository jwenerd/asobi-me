# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 6501
LOOP_SECONDS = 6.0

BARK_UMBER   = "#5B523B"
LEAF_SAGE    = "#7CA46A"
LEAF_DEEP    = "#3D6E48"
LEAF_OLIVE   = "#94A852"
CITRUS_TANG  = "#EA8C2A"
CITRUS_GOLD  = "#F2B438"
CITRUS_SHADE = "#D26924"
BLOSSOM_PINK = "#EEB8B0"
BLOSSOM_WASH = "#F7DDD7"
STAMEN_GOLD  = "#E5A928"

def build_leaf(cx, cy, length, width, angle_deg, color, opacity: 0.80)
  rad = Studio::Geometry.deg_to_rad(angle_deg)
  tx = Math.cos(rad)
  ty = Math.sin(rad)
  nx = -ty
  ny = tx

  pts = [
    [cx, cy],
    [cx + tx * length * 0.34 + nx * width * 0.56, cy + ty * length * 0.34 + ny * width * 0.56],
    [cx + tx * length * 0.72 + nx * width * 0.36, cy + ty * length * 0.72 + ny * width * 0.36],
    [cx + tx * length, cy + ty * length],
    [cx + tx * length * 0.72 - nx * width * 0.36, cy + ty * length * 0.72 - ny * width * 0.36],
    [cx + tx * length * 0.34 - nx * width * 0.56, cy + ty * length * 0.34 - ny * width * 0.56]
  ]
  blade = Studio::Geometry.world_path(pts, smooth: true, closed: true).colored(color).opacity(opacity)
  vein = Studio::Geometry.world_path(
    [[cx + tx * 4.0, cy + ty * 4.0], [cx + tx * length * 0.86, cy + ty * length * 0.86]]
  ).outlined(BARK_UMBER, width: 1.1).opacity(0.36)
  Studio.compose(blade, vein)
end

def build_citrus(cx, cy, radius, base_color)
  body = circle(radius).colored(base_color).opacity(0.92).move(right: cx, down: cy)
  shade = ellipse(radius * 0.72, radius * 0.42).colored(CITRUS_SHADE).opacity(0.34)
            .rotate(-22).move(right: cx + radius * 0.16, down: cy + radius * 0.24)
  calyx = circle(3.2).colored(LEAF_DEEP).opacity(0.88).move(right: cx, down: cy - radius * 0.82)
  Studio.compose(body, shade, calyx)
end

def build_blossom(cx, cy, radius, angle_offset, breath)
  petals = (0...5).map do |idx|
    ang = idx * 72.0 + angle_offset + 3.0 * breath
    pt = Studio::Geometry.polar_point(radius * 0.24, ang)
    petal(radius * 0.78, radius * 0.46).colored(idx.even? ? BLOSSOM_PINK : BLOSSOM_WASH)
      .opacity(0.86)
      .rotate(ang + 90.0)
      .move(right: cx + pt[0], down: cy + pt[1])
  end
  stamens = (0...6).map do |idx|
    pt = Studio::Geometry.polar_point(radius * 0.22, idx * 60.0 + angle_offset, origin: [cx, cy])
    circle(1.9).colored(STAMEN_GOLD).opacity(0.90).move(right: pt[0], down: pt[1])
  end
  core = circle(3.5).colored(STAMEN_GOLD).opacity(0.95).move(right: cx, down: cy)
  Studio.compose(*petals, *stamens, core)
end

def build_branch_system(t)
  theta = Studio::Ease::TAU * t
  sway = Math.sin(theta)
  flutter = Math.sin(theta * 2.0 + 0.6)

  spine = [
    [-168.0, 96.0],
    [-92.0, 48.0 + 1.8 * sway],
    [-10.0, 12.0 + 3.2 * sway],
    [68.0, -28.0 + 4.8 * sway],
    [136.0, -76.0 + 6.5 * sway]
  ]
  branch_pts = Studio::Geometry.tapered_ribbon(spine, start_hw: 4.8, end_hw: 1.6, caps: :both)
  main_branch = Studio::Geometry.world_path(branch_pts, smooth: true, closed: true)
                  .colored(BARK_UMBER).opacity(0.88)

  twig_a = Studio::Geometry.world_path(
    [[-64.0, 34.0 + 2.0 * sway], [-94.0, -18.0 + 3.2 * sway], [-116.0, -64.0 + 4.5 * sway]],
    smooth: true
  ).outlined(BARK_UMBER, width: 3.6).opacity(0.85)

  twig_b = Studio::Geometry.world_path(
    [[14.0, 2.0 + 3.5 * sway], [36.0, 44.0 + 4.2 * sway], [64.0, 82.0 + 5.0 * sway]],
    smooth: true
  ).outlined(BARK_UMBER, width: 3.2).opacity(0.85)

  leaves = [
    build_leaf(-112, -56 + 4.2 * sway, 68, 28, -126 + 3.2 * flutter, LEAF_SAGE, opacity: 0.78),
    build_leaf(-102, -40 + 3.8 * sway, 60, 24, -158 + 2.5 * sway, LEAF_OLIVE, opacity: 0.76),
    build_leaf(-78, -4 + 2.8 * sway, 66, 26, -64 + 2.4 * flutter, LEAF_DEEP, opacity: 0.82),
    build_leaf(-32, 18 + 3.0 * sway, 72, 29, -112 + 2.0 * sway, LEAF_SAGE, opacity: 0.78),
    build_leaf(12, 0 + 3.6 * sway, 68, 27, -42 + 3.0 * flutter, LEAF_OLIVE, opacity: 0.80),
    build_leaf(56, -24 + 4.6 * sway, 74, 30, -96 + 2.4 * sway, LEAF_DEEP, opacity: 0.82),
    build_leaf(86, -42 + 5.2 * sway, 62, 24, 16 + 3.5 * flutter, LEAF_SAGE, opacity: 0.78),
    build_leaf(124, -70 + 6.2 * sway, 58, 23, -34 + 3.8 * sway, LEAF_OLIVE, opacity: 0.80),
    build_leaf(56, 68 + 4.8 * sway, 64, 25, 22 + 2.8 * flutter, LEAF_DEEP, opacity: 0.80),
    build_leaf(32, 42 + 4.2 * sway, 58, 24, 138 + 2.6 * sway, LEAF_SAGE, opacity: 0.76)
  ]

  fruits = [
    build_citrus(-52, 62 + 2.8 * sway, 27.0, CITRUS_TANG),
    build_citrus(24, -46 + 4.2 * sway, 23.0, CITRUS_GOLD),
    build_citrus(82, 44 + 4.6 * sway, 25.0, CITRUS_TANG)
  ]

  blossoms = [
    build_blossom(-118, 22 + 2.2 * sway, 20.0, 12.0, sway),
    build_blossom(-16, -54 + 3.6 * sway, 18.0, 38.0, flutter),
    build_blossom(116, -22 + 5.6 * sway, 19.0, 24.0, sway)
  ]

  # Two drifting petals falling and looping cleanly outside frame
  petal_drifts = [
    { x0: -52.0, y0: -140.0, phase: 0.0, rot: 28.0 },
    { x0: 64.0, y0: -160.0, phase: 0.52, rot: -35.0 }
  ].map do |pd|
    u = (t + pd[:phase]) % 1.0
    px = pd[:x0] + 18.0 * Math.sin(u * Studio::Ease::TAU)
    py = -205.0 + 410.0 * u
    alpha = 0.84 * Math.sin(u * Math::PI)
    petal(12.5, 7.0).colored(BLOSSOM_PINK).opacity(alpha)
      .rotate(pd[:rot] + 35.0 * Math.cos(u * Studio::Ease::TAU))
      .move(right: px, down: py)
  end

  Studio.compose(main_branch, twig_a, twig_b, *leaves, *fruits, *blossoms, *petal_drifts)
end

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :hot_press_wash
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    build_branch_system(t)
  end
end
