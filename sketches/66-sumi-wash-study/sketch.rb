# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 6601
LOOP_SECONDS = 6.0

SUMI_DARK    = "#1D2024"
SUMI_MID     = "#3E4349"
SUMI_LIGHT   = "#6A7076"
SUMI_MIST    = "#8A8F94"
HANKO_RED    = "#C8372D"
WASHI_INK    = "#EFE6D4"

def build_mist_and_mountains(t)
  theta = Studio::Ease::TAU * t
  far_ridge = Studio::Geometry.world_path(
    [
      [-190, 180], [-190, 62], [-128, 12], [-56, 54],
      [18, 22], [92, 68], [190, 36], [190, 180]
    ],
    smooth: true,
    closed: true
  ).colored(SUMI_MIST).opacity(0.24)

  mist_a = ellipse(160, 26).colored(SUMI_MIST).opacity(0.18)
             .move(right: -52 + 16 * Math.sin(theta), down: 58)
  mist_b = ellipse(140, 22).colored(SUMI_MIST).opacity(0.16)
             .move(right: 48 - 14 * Math.sin(theta), down: 92)

  Studio.compose(far_ridge, mist_a, mist_b)
end

def build_bamboo_leaf(cx, cy, length, width, angle_deg, color, opacity: 0.86)
  rad = Studio::Geometry.deg_to_rad(angle_deg)
  tx = Math.cos(rad)
  ty = Math.sin(rad)
  nx = -ty
  ny = tx

  pts = [
    [cx, cy],
    [cx + tx * length * 0.25 + nx * width * 0.55, cy + ty * length * 0.25 + ny * width * 0.55],
    [cx + tx * length * 0.65 + nx * width * 0.28, cy + ty * length * 0.65 + ny * width * 0.28],
    [cx + tx * length, cy + ty * length],
    [cx + tx * length * 0.65 - nx * width * 0.28, cy + ty * length * 0.65 - ny * width * 0.28],
    [cx + tx * length * 0.25 - nx * width * 0.55, cy + ty * length * 0.25 - ny * width * 0.55]
  ]
  Studio::Geometry.world_path(pts, smooth: true, closed: true).colored(color).opacity(opacity)
end

def build_culm(base_x, lean_x, start_hw:, end_hw:, color:, sway_offset:, t:)
  theta = Studio::Ease::TAU * t
  sway = Math.sin(theta + sway_offset)

  # 5 bamboo segments climbing from bottom (+185) toward top (-152)
  heights = [185.0, 108.0, 28.0, -52.0, -124.0, -172.0]
  joints = heights.each_with_index.map do |y, idx|
    frac = Float(idx) / (heights.size - 1)
    x = base_x + lean_x * frac + (4.0 + 10.0 * frac * frac) * sway
    [x, y]
  end

  segments = joints.each_cons(2).with_index.map do |(pt0, pt1), idx|
    u0 = Float(idx) / (joints.size - 1)
    u1 = Float(idx + 1) / (joints.size - 1)
    hw0 = start_hw + (end_hw - start_hw) * u0
    hw1 = start_hw + (end_hw - start_hw) * u1
    # Leave a tiny breathing gap at each node joint like brushed sumi-e ink
    dx = pt1[0] - pt0[0]
    dy = pt1[1] - pt0[1]
    seg_a = [pt0[0] + dx * 0.03, pt0[1] + dy * 0.03]
    seg_b = [pt1[0] - dx * 0.03, pt1[1] - dy * 0.03]
    poly = Studio::Geometry.tapered_ribbon([seg_a, seg_b], start_hw: hw0, end_hw: hw1, caps: :both)
    Studio::Geometry.world_path(poly, smooth: false, closed: true).colored(color).opacity(0.88)
  end

  nodes = joints[1...-1].each_with_index.map do |(jx, jy), idx|
    hw = start_hw + (end_hw - start_hw) * (Float(idx + 1) / (joints.size - 1)) + 1.4
    Studio::Geometry.world_path([[jx - hw, jy], [jx + hw, jy]])
      .outlined(SUMI_DARK, width: 2.2).opacity(0.86)
  end

  [segments, nodes, joints]
end

def build_bamboo_groves(t)
  theta = Studio::Ease::TAU * t
  sway_a = Math.sin(theta)
  sway_b = Math.sin(theta + 0.9)

  seg_bg, node_bg, j_bg = build_culm(
    18.0, -24.0, start_hw: 4.0, end_hw: 2.2, color: SUMI_LIGHT, sway_offset: 0.9, t:
  )
  seg_mid, node_mid, j_mid = build_culm(
    78.0, -18.0, start_hw: 5.2, end_hw: 2.8, color: SUMI_MID, sway_offset: 0.4, t:
  )
  seg_fg, node_fg, j_fg = build_culm(
    42.0, 26.0, start_hw: 6.4, end_hw: 3.2, color: SUMI_DARK, sway_offset: 0.0, t:
  )

  # Delicate side twigs & radiating lancet bamboo leaves
  leaves = [
    # Left/background culm leaves
    build_bamboo_leaf(j_bg[2][0] - 2, j_bg[2][1], 56, 10, -148 + 4 * sway_b, SUMI_LIGHT, opacity: 0.72),
    build_bamboo_leaf(j_bg[2][0] - 2, j_bg[2][1], 48, 8.5, -172 + 5 * sway_b, SUMI_LIGHT, opacity: 0.68),
    build_bamboo_leaf(j_bg[3][0] - 2, j_bg[3][1], 60, 10.5, -135 + 4 * sway_b, SUMI_LIGHT, opacity: 0.74),
    build_bamboo_leaf(j_bg[3][0] - 2, j_bg[3][1], 46, 8.5, 166 + 4 * sway_b, SUMI_LIGHT, opacity: 0.68),
    # Mid-tone right culm leaves
    build_bamboo_leaf(j_mid[2][0] - 3, j_mid[2][1], 62, 11, -155 + 4 * sway_b, SUMI_MID, opacity: 0.80),
    build_bamboo_leaf(j_mid[2][0] - 3, j_mid[2][1], 52, 9.5, 162 + 5 * sway_b, SUMI_MID, opacity: 0.78),
    build_bamboo_leaf(j_mid[3][0] + 2, j_mid[3][1], 58, 10, -28 + 4 * sway_b, SUMI_MID, opacity: 0.80),
    build_bamboo_leaf(j_mid[3][0] + 2, j_mid[3][1], 50, 9, -8 + 5 * sway_b, SUMI_MID, opacity: 0.76),
    build_bamboo_leaf(j_mid[4][0] - 2, j_mid[4][1], 54, 9.5, -140 + 5 * sway_b, SUMI_MID, opacity: 0.78),
    # Foreground dark sumi culm leaves
    build_bamboo_leaf(j_fg[2][0] - 4, j_fg[2][1], 68, 12, -162 + 5 * sway_a, SUMI_DARK, opacity: 0.90),
    build_bamboo_leaf(j_fg[2][0] - 4, j_fg[2][1], 56, 10, 152 + 4 * sway_a, SUMI_DARK, opacity: 0.86),
    build_bamboo_leaf(j_fg[2][0] - 4, j_fg[2][1], 44, 8.5, 124 + 3 * sway_a, SUMI_DARK, opacity: 0.84),
    build_bamboo_leaf(j_fg[3][0] - 3, j_fg[3][1], 72, 12.5, -142 + 4 * sway_a, SUMI_DARK, opacity: 0.90),
    build_bamboo_leaf(j_fg[3][0] - 3, j_fg[3][1], 60, 10.5, -168 + 5 * sway_a, SUMI_DARK, opacity: 0.88),
    build_bamboo_leaf(j_fg[3][0] + 3, j_fg[3][1], 54, 10, -24 + 4 * sway_a, SUMI_DARK, opacity: 0.86),
    build_bamboo_leaf(j_fg[4][0] - 2, j_fg[4][1], 62, 11, -134 + 5 * sway_a, SUMI_DARK, opacity: 0.88),
    build_bamboo_leaf(j_fg[4][0] + 2, j_fg[4][1], 50, 9.5, -46 + 4 * sway_a, SUMI_DARK, opacity: 0.84)
  ]

  Studio.compose(*seg_bg, *node_bg, *seg_mid, *node_mid, *seg_fg, *node_fg, *leaves)
end

def build_drifting_leaves(t)
  [
    { x0: -96.0, phase: 0.0, len: 34.0, color: SUMI_MID },
    { x0: -54.0, phase: 0.5, len: 28.0, color: SUMI_DARK }
  ].map do |dl|
    u = (t + dl[:phase]) % 1.0
    lx = dl[:x0] - 48.0 * u + 12.0 * Math.sin(u * Studio::Ease::TAU)
    ly = -195.0 + 390.0 * u
    ang = 135.0 + 28.0 * Math.cos(u * Studio::Ease::TAU)
    alpha = 0.82 * Math.sin(u * Math::PI)
    build_bamboo_leaf(lx, ly, dl[:len], 7.0, ang, dl[:color], opacity: alpha)
  end
end

def build_hanko_seal
  # Vermilion shu-bun hanko seal in lower-left open composition space (-128, 118)
  cx = -128.0
  cy = 118.0
  border = square(26).outlined(HANKO_RED, width: 2.8).opacity(0.92).move(right: cx, down: cy)
  stroke_a = rect(14, 2.4).colored(HANKO_RED).opacity(0.92).move(right: cx, down: cy - 5.5)
  stroke_b = rect(2.4, 14).colored(HANKO_RED).opacity(0.92).move(right: cx - 3.5, down: cy + 1.5)
  stroke_c = rect(9, 2.4).colored(HANKO_RED).opacity(0.92).move(right: cx + 2.5, down: cy + 0.5)
  stroke_d = rect(2.4, 8).colored(HANKO_RED).opacity(0.92).move(right: cx + 4.5, down: cy + 4.5)
  Studio.compose(border, stroke_a, stroke_b, stroke_c, stroke_d)
end

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :sumi_wash
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(
      build_mist_and_mountains(t),
      build_bamboo_groves(t),
      *build_drifting_leaves(t),
      build_hanko_seal
    )
  end
end
