# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 6301
LOOP_SECONDS = 6.0

POND_DEEP    = "#3E8496"
POND_MID     = "#68AEBD"
POND_PALE    = "#98CCD4"
RIPPLE_INK   = "#4B93A3"
KOI_RED      = "#D9593D"
KOI_CORAL    = "#A83A28"
KOI_GOLD     = "#E8B23A"
KOI_AMBER    = "#C77A28"
KOI_CREAM    = "#F2DFB4"
PAD_DARK     = "#3D7A4E"
PAD_LIGHT    = "#68A46B"
LOTUS_DEEP   = "#D85C75"
LOTUS_SOFT   = "#EE98A8"
LOTUS_GOLD   = "#E5B238"

def koi_spine_frame(cx, cy, heading, wag_phase, length: 82.0, steps: 14)
  fwd_x = Math.cos(heading)
  fwd_y = Math.sin(heading)
  nrm_x = -fwd_y
  nrm_y = fwd_x

  (0..steps).map do |idx|
    s = Float(idx) / steps
    dist = (0.35 - s) * length
    sway = Math.sin(wag_phase - s * 4.4) * (1.8 + 11.5 * s * s)
    [cx + fwd_x * dist + nrm_x * sway, cy + fwd_y * dist + nrm_y * sway]
  end
end

def build_koi(cx, cy, heading, wag_phase, body_color:, spot_color:, fin_color:, scale: 1.0)
  pts = koi_spine_frame(cx, cy, heading, wag_phase, length: 84.0 * scale)
  last = pts.size - 1
  left = []
  right = []
  normals = []

  pts.each_with_index do |(px, py), idx|
    s = Float(idx) / last
    prev = pts[[idx - 1, 0].max]
    nxt = pts[[idx + 1, last].min]
    dx = nxt[0] - prev[0]
    dy = nxt[1] - prev[1]
    len = Math.hypot(dx, dy)
    nx, ny = len > 1e-6 ? [-dy / len, dx / len] : [0.0, -1.0]
    normals << [nx, ny]

    # Plump head/shoulder tapering smoothly to narrow peduncle and flared tail
    hw = if s < 0.72
           u = s / 0.72
           (4.0 + 11.5 * Math.sin(u * Math::PI * 0.88)) * scale
         else
           u = (s - 0.72) / 0.28
           (3.8 + 10.2 * u * u) * scale
         end
    left << [px + nx * hw, py + ny * hw]
    right << [px - nx * hw, py - ny * hw]
  end

  body_poly = left + right.reverse
  body = Studio::Geometry.world_path(body_poly, smooth: true, closed: true).colored(body_color).opacity(0.90)

  # Flowing translucent pectoral fins at shoulder (idx 3)
  sx, sy = pts[3]
  snx, sny = normals[3]
  fin_spread = 17.0 * scale
  fin_back = 7.0 * scale
  tx = -sny
  ty = snx
  fin_l = Studio::Geometry.world_path(
    [
      [sx + snx * 5 * scale, sy + sny * 5 * scale],
      [sx + snx * fin_spread + tx * fin_back, sy + sny * fin_spread + ty * fin_back],
      [sx + snx * (fin_spread * 0.6) - tx * fin_back, sy + sny * (fin_spread * 0.6) - ty * fin_back]
    ],
    smooth: true,
    closed: true
  ).colored(fin_color).opacity(0.55)
  fin_r = Studio::Geometry.world_path(
    [
      [sx - snx * 5 * scale, sy - sny * 5 * scale],
      [sx - snx * fin_spread + tx * fin_back, sy - sny * fin_spread + ty * fin_back],
      [sx - snx * (fin_spread * 0.6) - tx * fin_back, sy - sny * (fin_spread * 0.6) - ty * fin_back]
    ],
    smooth: true,
    closed: true
  ).colored(fin_color).opacity(0.55)

  # Organic watercolor dorsal spots
  spot_a = circle(7.0 * scale).colored(spot_color).opacity(0.76).move(right: pts[2][0], down: pts[2][1])
  spot_b = circle(5.2 * scale).colored(spot_color).opacity(0.72).move(right: pts[6][0], down: pts[6][1])
  eyes = [-1, 1].map do |side|
    ex = pts[1][0] + normals[1][0] * 6.2 * scale * side
    ey = pts[1][1] + normals[1][1] * 6.2 * scale * side
    circle(1.9 * scale).colored("#243038").opacity(0.85).move(right: ex, down: ey)
  end

  Studio.compose(fin_l, fin_r, body, spot_a, spot_b, *eyes)
end

def build_lily_pad(cx, cy, radius, notch_deg, color)
  pts = Studio::Geometry.arc_points(
    radius,
    radius * 0.94,
    center:    [cx, cy],
    start_deg: notch_deg + 16.0,
    end_deg:   notch_deg + 344.0,
    steps:     26
  )
  pts << [cx, cy]
  pad = Studio::Geometry.world_path(pts, smooth: true, closed: true).colored(color).opacity(0.82)
  vein_a = Studio::Geometry.world_path(
    [[cx, cy], Studio::Geometry.polar_point(radius * 0.72, notch_deg + 125.0, origin: [cx, cy])]
  ).outlined(PAD_DARK, width: 1.3).opacity(0.42)
  vein_b = Studio::Geometry.world_path(
    [[cx, cy], Studio::Geometry.polar_point(radius * 0.68, notch_deg - 115.0, origin: [cx, cy])]
  ).outlined(PAD_DARK, width: 1.3).opacity(0.42)
  Studio.compose(pad, vein_a, vein_b)
end

def build_lotus(cx, cy, breath)
  outer_petals = (0...8).map do |idx|
    ang = idx * 45.0 + 4.0 * breath
    tip = Studio::Geometry.polar_point(10.0 + 1.0 * breath, ang)
    petal(23.0, 11.5).colored(LOTUS_DEEP).opacity(0.76)
      .rotate(ang + 90.0)
      .move(right: cx + tip[0] * 0.25, down: cy + tip[1] * 0.25)
  end
  inner_petals = (0...6).map do |idx|
    ang = idx * 60.0 + 22.0 - 3.0 * breath
    tip = Studio::Geometry.polar_point(8.0 + 0.8 * breath, ang)
    petal(16.0, 9.0).colored(LOTUS_SOFT).opacity(0.84)
      .rotate(ang + 90.0)
      .move(right: cx + tip[0] * 0.22, down: cy + tip[1] * 0.22)
  end
  center = circle(6.0 + 0.5 * breath).colored(LOTUS_GOLD).opacity(0.92).move(right: cx, down: cy)
  Studio.compose(*outer_petals, *inner_petals, center)
end

def build_pond_washes(t)
  theta = Studio::Ease::TAU * t
  wash_a = ellipse(230, 184).colored(POND_PALE).opacity(0.32).rotate(-14)
             .move(right: -28 + 5 * Math.sin(theta), down: -24)
  wash_b = ellipse(206, 160).colored(POND_MID).opacity(0.28).rotate(18)
             .move(right: 42, down: 34 + 5 * Math.cos(theta))
  wash_c = circle(105).colored(POND_DEEP).opacity(0.22)
             .move(right: -54, down: 62)

  ripples = [
    { x: -34, y: -12, phase: 0.0, max_r: 72.0 },
    { x: 52, y: 46, phase: 0.5, max_r: 62.0 }
  ].map do |rp|
    u = (t + rp[:phase]) % 1.0
    r = 16.0 + rp[:max_r] * Studio::Ease.apply(:out_cubic, u)
    alpha = 0.36 * (1.0 - u) * Math.sin(u * Math::PI)
    ring(r, 1.8).colored(RIPPLE_INK).opacity(alpha).move(right: rp[:x], down: rp[:y])
  end

  Studio.compose(wash_a, wash_b, wash_c, *ripples)
end

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :watercolor
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    theta = Studio::Ease::TAU * t

    # Koi A orbiting a wide pond loop
    ang_a = theta
    ax = 86.0 * Math.cos(ang_a)
    ay = 68.0 * Math.sin(ang_a) - 6.0
    vx_a = -86.0 * Math.sin(ang_a)
    vy_a = 68.0 * Math.cos(ang_a)
    koi_a = build_koi(
      ax, ay, Math.atan2(vy_a, vx_a), theta * 3.0,
      body_color: KOI_RED, spot_color: KOI_CORAL, fin_color: KOI_CREAM, scale: 1.05
    )

    # Koi B weaving an inner counter-balanced figure loop
    ang_b = theta + Math::PI
    bx = 58.0 * Math.cos(ang_b) - 10.0
    by = 46.0 * Math.sin(ang_b * 2.0) * 0.65 + 14.0
    vx_b = -58.0 * Math.sin(ang_b)
    vy_b = 46.0 * 2.0 * Math.cos(ang_b * 2.0) * 0.65
    koi_b = build_koi(
      bx, by, Math.atan2(vy_b, vx_b), theta * 3.0 + 1.4,
      body_color: KOI_GOLD, spot_color: KOI_AMBER, fin_color: KOI_CREAM, scale: 0.86
    )

    breath = Math.sin(theta)
    pad_main = build_lily_pad(-86.0 + 3.0 * Math.sin(theta), -82.0 + 2.5 * Math.cos(theta), 46.0, 138.0, PAD_LIGHT)
    pad_two = build_lily_pad(102.0 + 2.5 * Math.cos(theta), -92.0 + 3.0 * Math.sin(theta), 30.0, 145.0, PAD_DARK)
    pad_three = build_lily_pad(-96.0 + 2.0 * Math.cos(theta), 96.0 - 2.5 * Math.sin(theta), 34.0, -55.0, PAD_LIGHT)
    lotus = build_lotus(-82.0 + 3.0 * Math.sin(theta), -86.0 + 2.5 * Math.cos(theta), breath)

    Studio.compose(build_pond_washes(t), koi_b, koi_a, pad_two, pad_three, pad_main, lotus)
  end
end
