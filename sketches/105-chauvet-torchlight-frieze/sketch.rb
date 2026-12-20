# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 32_000
LOOP_SECONDS = 8.0
FPS          = 30
TOTAL_FRAMES = 240
HOLD_FRAMES  = 3

# Chauvet charcoal & warm weathered limestone with smoky umber depth and firelight warmth
CAVERN_DARK     = "#0D0A08"
CAVERN_EDGE     = "#1C130C"
CALCITE_BASE    = "#C6B292"
CALCITE_LIT     = "#D2C0A2"
CALCITE_MID     = "#A68F71"
CALCITE_CREVICE = "#6B5642"
CHARCOAL_DEEP   = "#1A1715"
CHARCOAL_SMUDGE = "#3A322C"
CHARCOAL_GHOST  = "#5C5046"
UMBER_SHADE     = "#5E3826"
OCHRE_ACCENT    = "#A84125"
TORCH_CORE      = "#FFD07A"
TORCH_WASH      = "#E88A38"
EMBER_DEEP      = "#C44D1E"

# Single full-canvas seamless matte plaster sheet (past [480, 270]) eliminates pattern tiling
MAT_CALCITE = Studio::Materials.texture(
  :plaster_matte,
  color:     CALCITE_BASE,
  blend:     :multiply,
  tile_size: 540.0,
  angle:     -7.0,
  intensity: 0.78,
  seed:      SEED
)

LEDGE_PATHS = [
  [[-245, -72], [-155, -86], [-62, -64], [38, -78], [136, -54], [245, -68]],
  [[-245, 58],  [-142, 46],  [-34, 66],  [78, 52],  [168, 70],  [245, 56]],
  [[-245, -8],  [-168, 4],   [-92, -16], [12, 8],   [118, -14], [245, 6]]
].freeze

# 8-pose gallop cycle for Chauvet wild horses (80 stepped frames % 8 == 0 -> 10 exact strides/loop)
HORSE_GAIT = [
  { bob: -3.2, pitch: -4.0, fl: [32, 14],   fr: [58, 40],   hl: [146, 166], hr: [122, 144], tail: -14 },
  { bob: -1.4, pitch: -2.0, fl: [54, 44],   fr: [82, 74],   hl: [128, 158], hr: [104, 134], tail: -10 },
  { bob: 1.4,  pitch: 2.2,  fl: [84, 78],   fr: [108, 118], hl: [110, 140], hr: [86, 124],  tail: -6 },
  { bob: 2.8,  pitch: 4.0,  fl: [112, 130], fr: [126, 150], hl: [82, 112],  hr: [64, 96],   tail: -4 },
  { bob: 1.0,  pitch: 1.5,  fl: [124, 156], fr: [98, 136],  hl: [58, 92],   hr: [88, 126],  tail: -8 },
  { bob: -1.8, pitch: -2.4, fl: [72, 108],  fr: [42, 68],   hl: [112, 146], hr: [140, 164], tail: -15 },
  { bob: -4.0, pitch: -4.8, fl: [36, 48],   fr: [24, 10],   hl: [150, 172], hr: [160, 180], tail: -20 },
  { bob: -3.6, pitch: -4.2, fl: [26, 18],   fr: [44, 26],   hl: [156, 176], hr: [134, 156], tail: -18 }
].freeze

# 10-pose heavy thundering charge for the hero steppe bison (80 % 10 == 0 -> 8 exact strides/loop)
BISON_GAIT = [
  { bob: -2.6, pitch: -2.4, head: -3.0, fl: [40, 24],   fr: [66, 54],   hl: [140, 162], hr: [116, 142] },
  { bob: -1.0, pitch: -1.0, head: -1.0, fl: [58, 48],   fr: [88, 84],   hl: [126, 152], hr: [100, 130] },
  { bob: 1.5,  pitch: 1.5,  head: 1.8,  fl: [84, 82],   fr: [106, 118], hl: [108, 136], hr: [88, 120] },
  { bob: 3.0,  pitch: 3.0,  head: 4.0,  fl: [108, 124], fr: [120, 142], hl: [90, 118],  hr: [72, 104] },
  { bob: 2.0,  pitch: 1.8,  head: 2.8,  fl: [120, 146], fr: [102, 132], hl: [74, 104],  hr: [92, 124] },
  { bob: 0.4,  pitch: 0.2,  head: 0.8,  fl: [104, 140], fr: [74, 104],  hl: [96, 128],  hr: [118, 146] },
  { bob: -1.6, pitch: -1.6, head: -1.8, fl: [76, 106],  fr: [48, 64],   hl: [122, 150], hr: [138, 164] },
  { bob: -3.2, pitch: -3.0, head: -3.8, fl: [50, 62],   fr: [32, 20],   hl: [144, 168], hr: [152, 174] },
  { bob: -3.4, pitch: -3.2, head: -4.2, fl: [34, 28],   fr: [42, 28],   hl: [152, 172], hr: [140, 164] },
  { bob: -3.0, pitch: -2.8, head: -3.6, fl: [32, 18],   fr: [56, 40],   hl: [146, 168], hr: [126, 152] }
].freeze

# 8-pose dynamic bounding leap for the upper-right antlered stag (no stiff parallel stick-trot poses)
STAG_GAIT = [
  { bob: -5.5, pitch: -14.5, fl: [16, 44],  fr: [34, 82],  hl: [158, 178], hr: [142, 166] },
  { bob: -4.2, pitch: -11.0, fl: [26, 78],  fr: [48, 114], hl: [146, 172], hr: [126, 156] },
  { bob: -1.2, pitch: -5.5,  fl: [44, 118], fr: [66, 138], hl: [124, 158], hr: [102, 138] },
  { bob: 2.0,  pitch: 1.5,   fl: [76, 136], fr: [102, 152], hl: [94, 126],  hr: [68, 108] },
  { bob: 1.6,  pitch: -1.5,  fl: [110, 152], fr: [62, 122], hl: [66, 106],  hr: [108, 140] },
  { bob: -1.8, pitch: -7.5,  fl: [54, 116], fr: [32, 74],  hl: [116, 148], hr: [140, 166] },
  { bob: -4.8, pitch: -13.0, fl: [26, 66],  fr: [16, 34],  hl: [146, 172], hr: [162, 184] },
  { bob: -6.0, pitch: -15.5, fl: [12, 30],  fr: [24, 56],  hl: [160, 180], hr: [148, 174] }
].freeze

# 4-state hand-drawn charcoal boil lookup (80 stepped frames % 4 == 0)
def build_boil_table(rng)
  Array.new(4) do
    [
      (rng.rand - 0.5) * 1.8,
      (rng.rand - 0.5) * 1.6
    ]
  end
end

def transform_points(points, origin:, scale: 1.0, rot_deg: 0.0)
  ox, oy = origin
  scaled = points.map { |px, py| [px * scale, py * scale] }
  rotated = rot_deg.abs > 1e-4 ? Studio::Geometry.rotate_points(scaled, rot_deg) : scaled
  rotated.map { |px, py| [px + ox, py + oy] }
end

def charcoal_stroke(points, width:, color: CHARCOAL_DEEP, opacity: 0.92, smooth: true, closed: false,
                    boil: [0.0, 0.0], smudge: true)
  base_path = Studio::Geometry.world_path(points, smooth:, closed:)
  crisp = base_path.outlined(color, width:).opacity(opacity)
  return crisp unless smudge

  bx, by = boil
  soft_under = base_path.outlined(CHARCOAL_SMUDGE, width: width * 1.95)
                 .opacity(opacity * 0.22)
                 .move(right: -0.45, down: 0.4)
  dry_twin = base_path.outlined(color, width: width * 0.6)
               .opacity(opacity * 0.30)
               .move(right: bx * 0.55, down: by * 0.55)
  Studio.compose(soft_under, crisp, dry_twin)
end

# Variable-width filled charcoal ribbon simulating real pressure variation on rough limestone
def charcoal_ribbon(points, start_hw:, end_hw:, root_hw: nil, root_span: 0.16, color: CHARCOAL_DEEP,
                    opacity: 0.92, boil: [0.0, 0.0], smudge: true)
  poly = Studio::Geometry.tapered_ribbon(points, start_hw:, end_hw:, root_hw:, root_span:, caps: :both)
  crisp = Studio::Geometry.world_path(poly, smooth: true, closed: true).colored(color).opacity(opacity)
  return crisp unless smudge

  bx, by = boil
  soft_under = Studio::Geometry.world_path(poly, smooth: true, closed: true)
                 .colored(CHARCOAL_SMUDGE)
                 .opacity(opacity * 0.22)
                 .move(right: -0.5, down: 0.45)
  dry_twin = Studio::Geometry.world_path(poly, smooth: true, closed: true)
               .colored(color)
               .opacity(opacity * 0.28)
               .move(right: bx * 0.55, down: by * 0.55)
  Studio.compose(soft_under, crisp, dry_twin)
end

# Muscular haunch/shoulder tapering into delicate Chauvet ankles & pointed hooves (no blunt pinned caps)
def articulated_limb(hip_pt, upper_len:, lower_len:, hip_deg:, knee_deg:, width:, color:, opacity:,
                     boil: [0.0, 0.0], hoof: true, smudge: true)
  knee = Studio::Geometry.polar_point(upper_len, hip_deg, origin: hip_pt)
  foot = Studio::Geometry.polar_point(lower_len, knee_deg, origin: knee)

  poly = Studio::Geometry.tapered_ribbon(
    [hip_pt, knee, foot],
    start_hw:  width * 1.15,
    end_hw:    width * 0.24,
    root_hw:   width * 1.48,
    root_span: 0.24,
    caps:      :end
  )
  leg = Studio::Geometry.world_path(poly, smooth: true, closed: true).colored(color).opacity(opacity)
  parts = []
  if smudge
    bx, by = boil
    parts << Studio::Geometry.world_path(poly, smooth: true, closed: true)
               .colored(CHARCOAL_SMUDGE)
               .opacity(opacity * 0.22)
               .move(right: bx * 0.45 - 0.3, down: by * 0.45 + 0.3)
  end
  parts << leg

  if hoof
    hoof_end = Studio::Geometry.polar_point(width * 1.55, knee_deg - 46.0, origin: foot)
    hoof_poly = Studio::Geometry.tapered_ribbon([foot, hoof_end], start_hw: width * 0.42, end_hw: width * 0.14,
                                                                  caps: :end)
    parts << Studio::Geometry.world_path(hoof_poly, smooth: false, closed: true).colored(color).opacity(opacity)
  end
  Studio.compose(*parts)
end

def build_calcite_wall(stage, rng)
  ground = rect(486, 276).colored(CAVERN_DARK)
  stone_slab = stage.rect(width: 486, height: 276, cx: 0, cy: 0, fill: MAT_CALCITE)

  mottles = Studio.compose(
    *[
      [-115, -54, 240, 128, CALCITE_MID,     0.18],
      [78,   -38, 260, 142, CALCITE_CREVICE, 0.16],
      [-38,  48,  280, 138, UMBER_SHADE,     0.14],
      [142,  48,  210, 122, CALCITE_CREVICE, 0.20],
      [-182, 34,  175, 144, CALCITE_CREVICE, 0.20],
      [20,   -18, 250, 146, CALCITE_LIT,     0.16]
    ].map { |cx, cy, w, h, col, op| ellipse(w, h).colored(col).opacity(op).move(right: cx, down: cy) }
  ).blurred(18)

  ledge_shadows = Studio.compose(
    *LEDGE_PATHS.map do |pts|
      Studio::Geometry.world_path(pts, smooth: true)
        .outlined(CALCITE_CREVICE, width: 2.8)
        .opacity(0.24)
    end
  ).blurred(1.8)
  ledge_crests = LEDGE_PATHS.map do |pts|
    Studio::Geometry.world_path(pts, smooth: true)
      .outlined(CALCITE_LIT, width: 1.2)
      .opacity(0.20)
      .move(down: 2.2)
  end

  fissures = Array.new(8) do
    x0 = -205.0 + rng.rand * 410.0
    y0 = -108.0 + rng.rand * 198.0
    pts = [[x0, y0]]
    cur = [x0, y0]
    (3 + rng.rand(3)).times do
      cur = [cur[0] + (rng.rand - 0.35) * 42.0, cur[1] + (rng.rand - 0.5) * 28.0]
      pts << cur
    end
    w = 0.65 + rng.rand * 0.65
    op = 0.18 + rng.rand * 0.16
    crack = Studio::Geometry.world_path(pts, smooth: true).outlined(CHARCOAL_SMUDGE, width: w).opacity(op)
    branch_origin = pts[1]
    branch_tip = [branch_origin[0] + (rng.rand - 0.5) * 32.0, branch_origin[1] + (rng.rand - 0.5) * 22.0]
    branch = Studio::Geometry.world_path([branch_origin, branch_tip], smooth: false)
               .outlined(CALCITE_CREVICE, width: w * 0.72)
               .opacity(op * 0.78)
    Studio.compose(crack, branch)
  end

  speckles = Array.new(46) do
    sx = -225.0 + rng.rand * 450.0
    sy = -118.0 + rng.rand * 236.0
    r = 0.55 + rng.rand * 1.15
    col = rng.rand < 0.65 ? CALCITE_CREVICE : CHARCOAL_SMUDGE
    op = 0.14 + rng.rand * 0.22
    circle(r).colored(col).opacity(op).move(right: sx, down: sy)
  end

  Studio.compose(ground, stone_slab, mottles, ledge_shadows, *ledge_crests, *fissures, *speckles)
end

def build_hand_stencil(origin:, rot_deg:, rng:)
  halo = Studio.compose(
    circle(17.5).colored(OCHRE_ACCENT).opacity(0.46),
    ellipse(34.0, 26.0).colored(OCHRE_ACCENT).opacity(0.36).move(up: 5.5),
    ellipse(26.0, 18.0).colored(UMBER_SHADE).opacity(0.30).move(down: 9.0)
  ).blurred(5.5)

  stipples = Array.new(36) do
    ang = rng.rand * Studio::Ease::TAU
    rad = 8.0 + rng.rand * 15.0
    sx = Math.cos(ang) * rad * 1.05
    sy = Math.sin(ang) * rad * 1.25 - 2.0
    circle(0.55 + rng.rand * 0.95).colored(OCHRE_ACCENT).opacity(0.28 + rng.rand * 0.42).move(right: sx, down: sy)
  end

  palm = ellipse(14.5, 16.5).colored(CALCITE_LIT).opacity(0.86).move(down: 3.5)
  wrist = rect(10.5, 11.0).colored(CALCITE_MID).opacity(0.76).move(down: 12.5)
  fingers = [
    [[-6.0, 2.0],  [-12.5, -5.5], 2.5, 1.9], # thumb
    [[-4.2, -3.0], [-7.2, -16.5], 2.1, 1.5], # index
    [[-0.4, -4.0], [-0.8, -19.2], 2.2, 1.5], # middle
    [[3.3,  -3.2], [5.4,  -16.8], 2.0, 1.4], # ring
    [[6.2,  -1.0], [10.4, -11.4], 1.7, 1.2]  # pinky
  ].map do |p0, p1, r0, r1|
    Studio::Geometry.tapered_capsule(p0, p1, r0, r1).colored(CALCITE_LIT).opacity(0.84)
  end

  hand = Studio.compose(halo, *stipples, palm, wrist, *fingers)
  hand.rotate(rot_deg).move(right: origin[0], down: origin[1])
end

def build_ochre_dot_clusters(rng)
  clusters = [
    { cx: -186.0, cy: -80.0, count: 9, rx: 19.0, ry: 11.0 },
    { cx: 184.0,  cy: 72.0,  count: 8, rx: 17.0, ry: 10.0 }
  ]

  dots = clusters.flat_map do |spec|
    Array.new(spec[:count]) do |idx|
      ang = (idx.to_f / spec[:count]) * Studio::Ease::TAU + rng.rand * 0.65
      dist = 0.25 + rng.rand * 0.85
      dx = Math.cos(ang) * spec[:rx] * dist
      dy = Math.sin(ang) * spec[:ry] * dist
      r = 1.65 + rng.rand * 1.0
      op = 0.50 + rng.rand * 0.28
      circle(r).colored(OCHRE_ACCENT).opacity(op).move(right: spec[:cx] + dx, down: spec[:cy] + dy)
    end
  end

  Studio.compose(*dots).blurred(0.45)
end

# Recognizable Paleolithic palimpsest echoes: faint Chauvet horse alcove + upper-center woolly rhinoceros
def build_shadow_echoes
  echo_horse_neck = [
    [-226, -2], [-212, -28], [-196, -46], [-180, -49], [-168, -36],
    [-168, -28], [-180, -24], [-188, -16], [-196, 6]
  ]
  echo_horse_mane = [[-216, -22], [-200, -45], [-184, -48]]

  # Ancient Chauvet woolly rhinoceros (domed hump, sloped brow, iconic double forward-sweeping horns)
  rhino_back = [[-86, -68], [-64, -84], [-34, -92], [-4, -84], [14, -76], [24, -68]]
  rhino_head = [[24, -68], [32, -60], [28, -54], [14, -56], [4, -60]]
  rhino_anterior_horn = [[26, -63], [42, -74], [46, -98]]
  rhino_rear_horn = [[19, -68], [28, -80], [27, -92]]
  rhino_ear = [[8, -80], [11, -88], [14, -78]]

  Studio.compose(
    charcoal_stroke(echo_horse_neck, width: 1.4, color: CHARCOAL_GHOST, opacity: 0.68, smudge: false),
    charcoal_ribbon(echo_horse_mane, start_hw: 0.9, end_hw: 1.6, color: CHARCOAL_SMUDGE, opacity: 0.42, smudge: false),
    charcoal_stroke(rhino_back, width: 1.6, color: CHARCOAL_GHOST, opacity: 0.66, smudge: false),
    charcoal_stroke(rhino_head, width: 1.35, color: CHARCOAL_GHOST, opacity: 0.62, smudge: false),
    charcoal_ribbon(rhino_anterior_horn, start_hw: 1.5, end_hw: 0.25, color: CHARCOAL_GHOST, opacity: 0.66,
                                         smudge: false),
    charcoal_ribbon(rhino_rear_horn, start_hw: 1.1, end_hw: 0.22, color: CHARCOAL_GHOST, opacity: 0.56,
                                     smudge: false),
    charcoal_stroke(rhino_ear, width: 1.0, color: CHARCOAL_GHOST, opacity: 0.58, smooth: false, smudge: false)
  )
end

# Wild Chauvet horse facing left-to-right (tapered ribbon anatomy, arched mane, Roman nose)
def render_cave_horse(origin:, scale:, pose_idx:, boil:, alpha: 1.0)
  pose = HORSE_GAIT[pose_idx % HORSE_GAIT.length]
  prev = HORSE_GAIT[(pose_idx - 1) % HORSE_GAIT.length]
  center = [origin[0], origin[1] + pose[:bob] * scale]
  rot = pose[:pitch]

  xform = ->(pts) { transform_points(pts, origin: center, scale:, rot_deg: rot) }

  # Soft charcoal/umber body fill + smudged mane wash (estompe)
  body_pts = [
    [-34, -4], [-22, -13], [-5, -11], [10, -14], [21, -26], [29, -33],
    [38, -28], [43, -20], [39, -15], [30, -16], [24, -4], [17, 8],
    [2, 10], [-16, 8], [-30, 5]
  ]
  smudge_body = Studio::Geometry.world_path(xform.call(body_pts), smooth: true, closed: true)
                  .colored(CHARCOAL_SMUDGE)
                  .opacity(0.28 * alpha)
  umber_belly = Studio::Geometry.world_path(
    xform.call([[-24, -3], [-4, -1], [14, -6], [22, -14], [17, 7], [-14, 7]]),
    smooth: true, closed: true
  ).colored(UMBER_SHADE).opacity(0.20 * alpha)
  mane_wash = Studio::Geometry.world_path(
    xform.call([[4, -13], [16, -24], [27, -36], [21, -40], [10, -29], [0, -16]]),
    smooth: true, closed: true
  ).colored(CHARCOAL_SMUDGE).opacity(0.26 * alpha)
  muzzle_shade = Studio::Geometry.world_path(
    xform.call([[33, -25], [43, -20], [39, -15], [31, -18]]),
    smooth: true, closed: true
  ).colored(CHARCOAL_DEEP).opacity(0.46 * alpha)
  horse_shading = Studio.compose(smudge_body, umber_belly, mane_wash, muzzle_shade).blurred(2.8)

  # Leg pivots tucked cleanly along the lower belly/haunch margin
  fl_hip = xform.call([[18, 6]]).first
  fr_hip = xform.call([[12, 7]]).first
  hl_hip = xform.call([[-24, 3]]).first
  hr_hip = xform.call([[-18, 5]]).first
  u_f = 15.0 * scale
  l_f = 15.5 * scale
  u_h = 16.0 * scale
  l_h = 16.5 * scale

  ghost_legs = Studio.compose(
    articulated_limb(fl_hip, upper_len: u_f, lower_len: l_f, hip_deg: prev[:fl][0], knee_deg: prev[:fl][1],
                             width: 1.5 * scale, color: CHARCOAL_GHOST, opacity: 0.22 * alpha, hoof: false,
                             smudge: false),
    articulated_limb(fr_hip, upper_len: u_f, lower_len: l_f, hip_deg: prev[:fr][0], knee_deg: prev[:fr][1],
                             width: 1.4 * scale, color: CHARCOAL_GHOST, opacity: 0.18 * alpha, hoof: false,
                             smudge: false),
    articulated_limb(hl_hip, upper_len: u_h, lower_len: l_h, hip_deg: prev[:hl][0], knee_deg: prev[:hl][1],
                             width: 1.6 * scale, color: CHARCOAL_GHOST, opacity: 0.22 * alpha, hoof: false,
                             smudge: false),
    articulated_limb(hr_hip, upper_len: u_h, lower_len: l_h, hip_deg: prev[:hr][0], knee_deg: prev[:hr][1],
                             width: 1.5 * scale, color: CHARCOAL_GHOST, opacity: 0.18 * alpha, hoof: false,
                             smudge: false)
  )

  rear_legs = Studio.compose(
    articulated_limb(fr_hip, upper_len: u_f, lower_len: l_f, hip_deg: pose[:fr][0], knee_deg: pose[:fr][1],
                             width: 1.85 * scale, color: CHARCOAL_SMUDGE, opacity: 0.72 * alpha, boil:, smudge: false),
    articulated_limb(hr_hip, upper_len: u_h, lower_len: l_h, hip_deg: pose[:hr][0], knee_deg: pose[:hr][1],
                             width: 2.0 * scale, color: CHARCOAL_SMUDGE, opacity: 0.74 * alpha, boil:, smudge: false)
  )
  front_legs = Studio.compose(
    articulated_limb(fl_hip, upper_len: u_f, lower_len: l_f, hip_deg: pose[:fl][0], knee_deg: pose[:fl][1],
                             width: 2.0 * scale, color: CHARCOAL_DEEP, opacity: 0.94 * alpha, boil:),
    articulated_limb(hl_hip, upper_len: u_h, lower_len: l_h, hip_deg: pose[:hl][0], knee_deg: pose[:hl][1],
                             width: 2.2 * scale, color: CHARCOAL_DEEP, opacity: 0.95 * alpha, boil:)
  )

  dorsal_pts = [[-33, -4], [-22, -14], [-5, -11], [10, -14], [21, -26], [29, -33]]
  mane_crest = [[6, -15], [14, -22], [21, -30], [27, -36]]
  head_pts = [[29, -33], [35, -31], [41, -23], [43, -19], [39, -15], [32, -16], [25, -4]]
  belly_pts = [[-26, 6], [-6, 10], [15, 7], [24, -2]]
  tail_pts = [
    [-33, -4], [-42, -7 + pose[:tail] * 0.25], [-52, -1 + pose[:tail] * 0.45],
    [-60, 6 + pose[:tail] * 0.55]
  ]
  ear_front = [[28, -32], [29, -40], [31, -32]]
  ear_back = [[25, -31], [25, -38], [28, -32]]

  # Four irregular dry-brush mane tufts (instead of uniform comb ticks)
  mane_tufts = [
    [[8, -15],  [5, -20]],
    [[14, -21], [10, -28]],
    [[20, -28], [16, -35]],
    [[25, -33], [22, -39]]
  ].map do |seg|
    charcoal_stroke(xform.call(seg), width: 1.25 * scale, color: CHARCOAL_DEEP,
                                     opacity: 0.72 * alpha, smooth: false, smudge: false)
  end

  eye_pos = xform.call([[33, -25]]).first
  nostril_pos = xform.call([[40, -19]]).first
  eye_mark = ellipse(2.3 * scale, 1.35 * scale).colored(CHARCOAL_DEEP).opacity(0.92 * alpha)
               .rotate(rot - 14.0).move(right: eye_pos[0], down: eye_pos[1])
  nostril = circle(0.72 * scale).colored(CHARCOAL_DEEP).opacity(0.86 * alpha)
              .move(right: nostril_pos[0], down: nostril_pos[1])

  Studio.compose(
    ghost_legs,
    rear_legs,
    horse_shading,
    charcoal_ribbon(xform.call(tail_pts),   start_hw: 1.55 * scale, end_hw: 0.32 * scale,
                                            opacity: 0.84 * alpha, boil:),
    charcoal_ribbon(xform.call(dorsal_pts), start_hw: 1.05 * scale, end_hw: 1.85 * scale,
                                            opacity: 0.94 * alpha, boil:),
    charcoal_ribbon(xform.call(mane_crest), start_hw: 1.35 * scale, end_hw: 2.1 * scale,
                                            color: CHARCOAL_DEEP, opacity: 0.88 * alpha, boil:),
    charcoal_stroke(xform.call(head_pts),   width: 1.9 * scale, opacity: 0.95 * alpha, boil:),
    charcoal_stroke(xform.call(belly_pts),  width: 1.85 * scale, opacity: 0.88 * alpha, boil:),
    charcoal_stroke(xform.call(ear_back),   width: 1.15 * scale, color: CHARCOAL_SMUDGE,
                                            opacity: 0.72 * alpha, smooth: false, smudge: false),
    charcoal_stroke(xform.call(ear_front),  width: 1.35 * scale, opacity: 0.90 * alpha, smooth: false, smudge: false),
    *mane_tufts,
    front_legs,
    eye_mark,
    nostril
  )
end

# Hero charging steppe bison facing left-to-right (angular brow, tapered horns, estompe shading)
def render_cave_bison(origin:, scale:, pose_idx:, boil:)
  pose = BISON_GAIT[pose_idx % BISON_GAIT.length]
  prev = BISON_GAIT[(pose_idx - 1) % BISON_GAIT.length]
  center = [origin[0], origin[1] + pose[:bob] * scale]
  rot = pose[:pitch]

  xform = ->(pts) { transform_points(pts, origin: center, scale:, rot_deg: rot) }
  h_xform = lambda do |pts|
    shifted = pts.map { |px, py| [px, py + pose[:head]] }
    xform.call(shifted)
  end
  prev_h_xform = lambda do |pts|
    shifted = pts.map { |px, py| [px, py + prev[:head]] }
    transform_points(shifted, origin: [origin[0], origin[1] + prev[:bob] * scale], scale:, rot_deg: prev[:pitch])
  end

  # Layered estompe charcoal & burnt-umber shading inside hump, shoulder, dewlap & angular head
  torso_pts = [
    [-46, -3], [-34, -15], [-16, -18], [-1, -31], [18, -38], [35, -31],
    [45, -22], [56, -13], [59, -1], [54, 11], [42, 16], [20, 21],
    [-4, 15], [-26, 12], [-41, 8]
  ]
  torso_smudge = Studio::Geometry.world_path(xform.call(torso_pts), smooth: true, closed: true)
                   .colored(CHARCOAL_SMUDGE)
                   .opacity(0.32)
  hump_umber = Studio::Geometry.world_path(
    xform.call([[-8, -16], [5, -34], [25, -36], [42, -23], [36, 9], [8, 17]]),
    smooth: true, closed: true
  ).colored(UMBER_SHADE).opacity(0.28)
  shoulder_mass = Studio::Geometry.world_path(
    xform.call([[10, -28], [28, -32], [41, -18], [38, 10], [20, 18], [8, 2]]),
    smooth: true, closed: true
  ).colored(CHARCOAL_DEEP).opacity(0.22)
  head_shade = Studio::Geometry.world_path(
    h_xform.call([[40, -22], [58, -16], [62, -2], [55, 11], [43, 12], [36, -3]]),
    smooth: true, closed: true
  ).colored(CHARCOAL_DEEP).opacity(0.42)
  bison_shading = Studio.compose(torso_smudge, hump_umber, shoulder_mass, head_shade).blurred(3.2)

  # Leg pivots tucked along the lower belly/chest edge
  fl_hip = xform.call([[28, 17]]).first
  fr_hip = xform.call([[19, 19]]).first
  hl_hip = xform.call([[-35, 9]]).first
  hr_hip = xform.call([[-26, 12]]).first
  u_f = 16.5 * scale
  l_f = 15.5 * scale
  u_h = 17.5 * scale
  l_h = 16.5 * scale

  ghost_horn_pts = [[45, -24], [60, -34], [65, -45]]
  ghost_echo = Studio.compose(
    articulated_limb(fl_hip, upper_len: u_f, lower_len: l_f, hip_deg: prev[:fl][0], knee_deg: prev[:fl][1],
                             width: 1.9 * scale, color: CHARCOAL_GHOST, opacity: 0.22, hoof: false, smudge: false),
    articulated_limb(fr_hip, upper_len: u_f, lower_len: l_f, hip_deg: prev[:fr][0], knee_deg: prev[:fr][1],
                             width: 1.8 * scale, color: CHARCOAL_GHOST, opacity: 0.18, hoof: false, smudge: false),
    articulated_limb(hl_hip, upper_len: u_h, lower_len: l_h, hip_deg: prev[:hl][0], knee_deg: prev[:hl][1],
                             width: 2.0 * scale, color: CHARCOAL_GHOST, opacity: 0.22, hoof: false, smudge: false),
    articulated_limb(hr_hip, upper_len: u_h, lower_len: l_h, hip_deg: prev[:hr][0], knee_deg: prev[:hr][1],
                             width: 1.8 * scale, color: CHARCOAL_GHOST, opacity: 0.18, hoof: false, smudge: false),
    charcoal_ribbon(prev_h_xform.call(ghost_horn_pts), start_hw: 1.5 * scale, end_hw: 0.25 * scale,
                                                       color: CHARCOAL_GHOST, opacity: 0.28, smudge: false)
  )

  rear_legs = Studio.compose(
    articulated_limb(fr_hip, upper_len: u_f, lower_len: l_f, hip_deg: pose[:fr][0], knee_deg: pose[:fr][1],
                             width: 2.2 * scale, color: CHARCOAL_SMUDGE, opacity: 0.78, boil:, smudge: false),
    articulated_limb(hr_hip, upper_len: u_h, lower_len: l_h, hip_deg: pose[:hr][0], knee_deg: pose[:hr][1],
                             width: 2.4 * scale, color: CHARCOAL_SMUDGE, opacity: 0.80, boil:, smudge: false)
  )
  front_legs = Studio.compose(
    articulated_limb(fl_hip, upper_len: u_f, lower_len: l_f, hip_deg: pose[:fl][0], knee_deg: pose[:fl][1],
                             width: 2.4 * scale, color: CHARCOAL_DEEP, opacity: 0.96, boil:),
    articulated_limb(hl_hip, upper_len: u_h, lower_len: l_h, hip_deg: pose[:hl][0], knee_deg: pose[:hl][1],
                             width: 2.6 * scale, color: CHARCOAL_DEEP, opacity: 0.96, boil:)
  )

  # Fierce angular steppe-bison brow, concave nasal bridge, blunt snout, and lyre-shaped tapered horns
  dorsal_pts = [[-46, -3], [-34, -15], [-16, -18], [-1, -31], [18, -38], [35, -31], [44, -23]]
  brow_pts = [[43, -24], [55, -20], [60, -13], [59, -5], [62, 1], [57, 9], [49, 13], [41, 10]]
  belly_pts = [[-40, 8], [-22, 13], [2, 17], [22, 22], [41, 16]]
  horn_front = [[44, -24], [58, -32], [65, -45]]
  horn_back = [[39, -27], [52, -37], [56, -47]]
  tail_pts = [[-46, -3], [-55, -9], [-64, -5], [-70, 3]]

  # Four irregular swept beard locks tucked forward of the legs
  beard_sweeps = [
    [[52, 11], [50, 19], [48, 25]],
    [[47, 12], [44, 21], [40, 27]],
    [[42, 14], [38, 22]],
    [[37, 16], [33, 21]]
  ].map do |seg|
    charcoal_ribbon(h_xform.call(seg), start_hw: 1.15 * scale, end_hw: 0.25 * scale,
                                       color: CHARCOAL_DEEP, opacity: 0.78, smudge: false)
  end

  # Three sweeping curved shoulder contour lines suggesting muscular fleece volume
  shoulder_curves = [
    [[8, -28],  [10, -12], [14, 0]],
    [[21, -30], [26, -14], [24, -1]],
    [[32, -25], [35, -10], [31, 3]]
  ].map do |seg|
    charcoal_stroke(xform.call(seg), width: 1.25 * scale, color: CHARCOAL_DEEP, opacity: 0.44, smudge: false)
  end

  # Intense small dark eye tucked beneath the projecting brow boss (no cartoon glint)
  eye_pos = h_xform.call([[50, -12]]).first
  eye_dot = ellipse(2.5 * scale, 1.5 * scale).colored(CHARCOAL_DEEP)
              .rotate(rot + 12.0).move(right: eye_pos[0], down: eye_pos[1])

  Studio.compose(
    ghost_echo,
    rear_legs,
    bison_shading,
    charcoal_ribbon(xform.call(tail_pts),     start_hw: 1.4 * scale, end_hw: 0.35 * scale, opacity: 0.88, boil:),
    charcoal_ribbon(xform.call(dorsal_pts),   start_hw: 1.25 * scale, end_hw: 2.55 * scale, opacity: 0.96, boil:),
    charcoal_stroke(h_xform.call(brow_pts),   width: 2.35 * scale, opacity: 0.96, boil:),
    charcoal_stroke(xform.call(belly_pts),    width: 2.25 * scale, opacity: 0.92, boil:),
    charcoal_ribbon(h_xform.call(horn_back),  start_hw: 1.65 * scale, end_hw: 0.25 * scale,
                                              color: CHARCOAL_SMUDGE, opacity: 0.72, boil:),
    charcoal_ribbon(h_xform.call(horn_front), start_hw: 2.1 * scale, end_hw: 0.3 * scale,
                                              color: CHARCOAL_DEEP, opacity: 0.96, boil:),
    *beard_sweeps,
    *shoulder_curves,
    front_legs,
    eye_dot
  )
end

# Leaping antlered stag facing left-to-right (true two-antler rack + dynamic bounding poses)
def render_cave_stag(origin:, scale:, pose_idx:, boil:)
  pose = STAG_GAIT[pose_idx % STAG_GAIT.length]
  prev = STAG_GAIT[(pose_idx - 1) % STAG_GAIT.length]
  center = [origin[0], origin[1] + pose[:bob] * scale]
  rot = pose[:pitch]

  xform = ->(pts) { transform_points(pts, origin: center, scale:, rot_deg: rot) }
  prev_xform = lambda do |pts|
    transform_points(pts, origin: [origin[0], origin[1] + prev[:bob] * scale], scale:, rot_deg: prev[:pitch])
  end

  body_pts = [
    [-28, -2], [-18, -10], [4, -10], [18, -14], [26, -29],
    [35, -29], [38, -25], [30, -21], [22, -6], [10, 5], [-16, 6], [-28, 3]
  ]
  smudge = Studio::Geometry.world_path(xform.call(body_pts), smooth: true, closed: true)
             .colored(CHARCOAL_SMUDGE)
             .opacity(0.28)
             .blurred(2.2)

  # Leg pivots tucked cleanly along the lower belly/haunch margin
  fl_hip = xform.call([[15, 5]]).first
  fr_hip = xform.call([[10, 6]]).first
  hl_hip = xform.call([[-22, 4]]).first
  hr_hip = xform.call([[-16, 5]]).first
  u_f = 14.5 * scale
  l_f = 15.0 * scale
  u_h = 16.0 * scale
  l_h = 16.0 * scale

  # Two-antler branching rack (near beam + brow/trez/crown fork; far perspective antler)
  antler_near_main = [[27, -31], [22, -45], [10, -56], [-3, -60]]
  antler_near_brow = [[25, -35], [34, -41], [38, -46]]
  antler_near_trez = [[18, -48], [23, -59]]
  antler_near_crown = [[8, -56], [10, -66]]

  antler_far_main = [[30, -30], [28, -44], [19, -54], [10, -58]]
  antler_far_brow = [[29, -35], [37, -39]]
  antler_far_crown = [[19, -53], [22, -62]]

  ghost_echo = Studio.compose(
    articulated_limb(fl_hip, upper_len: u_f, lower_len: l_f, hip_deg: prev[:fl][0], knee_deg: prev[:fl][1],
                             width: 1.25 * scale, color: CHARCOAL_GHOST, opacity: 0.22, hoof: false, smudge: false),
    articulated_limb(hl_hip, upper_len: u_h, lower_len: l_h, hip_deg: prev[:hl][0], knee_deg: prev[:hl][1],
                             width: 1.35 * scale, color: CHARCOAL_GHOST, opacity: 0.22, hoof: false, smudge: false),
    charcoal_ribbon(prev_xform.call(antler_near_main), start_hw: 0.9 * scale, end_hw: 0.22 * scale,
                                                       color: CHARCOAL_GHOST, opacity: 0.24, smudge: false)
  )

  rear_legs = Studio.compose(
    articulated_limb(fr_hip, upper_len: u_f, lower_len: l_f, hip_deg: pose[:fr][0], knee_deg: pose[:fr][1],
                             width: 1.45 * scale, color: CHARCOAL_SMUDGE, opacity: 0.72, boil:, smudge: false),
    articulated_limb(hr_hip, upper_len: u_h, lower_len: l_h, hip_deg: pose[:hr][0], knee_deg: pose[:hr][1],
                             width: 1.6 * scale, color: CHARCOAL_SMUDGE, opacity: 0.74, boil:, smudge: false)
  )
  front_legs = Studio.compose(
    articulated_limb(fl_hip, upper_len: u_f, lower_len: l_f, hip_deg: pose[:fl][0], knee_deg: pose[:fl][1],
                             width: 1.55 * scale, color: CHARCOAL_DEEP, opacity: 0.94, boil:),
    articulated_limb(hl_hip, upper_len: u_h, lower_len: l_h, hip_deg: pose[:hl][0], knee_deg: pose[:hl][1],
                             width: 1.75 * scale, color: CHARCOAL_DEEP, opacity: 0.94, boil:)
  )

  dorsal_pts = [[-28, -2], [-18, -10], [4, -10], [18, -14], [25, -27], [28, -31]]
  head_pts = [[28, -31], [36, -29], [39, -25], [31, -21], [23, -8]]
  belly_pts = [[-25, 6], [-4, 7], [16, 4], [23, -8]]
  tail_pts = [[-28, -2], [-34, -8]]
  ear_pts = [[24, -30], [20, -35], [26, -32]]

  eye_pos = xform.call([[32, -26]]).first
  eye_dot = ellipse(1.8 * scale, 1.15 * scale).colored(CHARCOAL_DEEP)
              .rotate(rot).move(right: eye_pos[0], down: eye_pos[1])

  Studio.compose(
    ghost_echo,
    rear_legs,
    smudge,
    charcoal_stroke(xform.call(tail_pts),         width: 1.3 * scale, opacity: 0.85, smooth: false, smudge: false),
    charcoal_ribbon(xform.call(dorsal_pts),       start_hw: 0.95 * scale, end_hw: 1.45 * scale, opacity: 0.94, boil:),
    charcoal_stroke(xform.call(head_pts),         width: 1.7 * scale, opacity: 0.94, boil:),
    charcoal_stroke(xform.call(belly_pts),        width: 1.55 * scale, opacity: 0.88, boil:),
    charcoal_stroke(xform.call(ear_pts),          width: 1.05 * scale, opacity: 0.85, smooth: false, smudge: false),
    charcoal_ribbon(xform.call(antler_far_main),  start_hw: 0.95 * scale, end_hw: 0.22 * scale,
                                                  color: CHARCOAL_SMUDGE, opacity: 0.68, smudge: false),
    charcoal_stroke(xform.call(antler_far_brow),  width: 0.85 * scale, color: CHARCOAL_SMUDGE, opacity: 0.64,
                                                  smooth: false, smudge: false),
    charcoal_stroke(xform.call(antler_far_crown), width: 0.85 * scale, color: CHARCOAL_SMUDGE, opacity: 0.64,
                                                  smooth: false, smudge: false),
    charcoal_ribbon(xform.call(antler_near_main), start_hw: 1.2 * scale, end_hw: 0.26 * scale,
                                                  color: CHARCOAL_DEEP, opacity: 0.94, boil:),
    charcoal_stroke(xform.call(antler_near_brow), width: 1.0 * scale, color: CHARCOAL_DEEP, opacity: 0.90,
                                                  smudge: false),
    charcoal_stroke(xform.call(antler_near_trez), width: 0.95 * scale, color: CHARCOAL_DEEP, opacity: 0.90,
                                                  smooth: false, smudge: false),
    charcoal_stroke(xform.call(antler_near_crown), width: 0.95 * scale, color: CHARCOAL_DEEP, opacity: 0.88,
                                                   smooth: false, smudge: false),
    front_legs,
    eye_dot
  )
end

# Convective hearth spark plume originating from lower-left/center and drifting gently up-right
def build_ember_specs(rng)
  Array.new(19) do |idx|
    {
      x0:         -155.0 + rng.rand * 250.0,
      y_start:    142.0 + rng.rand * 18.0,
      y_rise:     248.0 + rng.rand * 52.0,
      drift_x:    20.0 + rng.rand * 18.0,
      cycles:     idx.even? ? 1 : 2,
      phase:      rng.rand,
      sway_amp:   7.0 + rng.rand * 13.0,
      sway_freq:  1 + rng.rand(3),
      sway_phi:   rng.rand * Studio::Ease::TAU,
      radius:     0.45 + rng.rand * 0.50,
      streak_len: 2.0 + rng.rand * 2.5,
      color:      [TORCH_CORE, TORCH_WASH, EMBER_DEEP][idx % 3]
    }
  end
end

def build_torch_pools(tx:, ty:, flicker:, flare:)
  warm_scale = 1.0 + 0.05 * flicker + 0.20 * flare
  outer = ellipse(460.0 * warm_scale, 275.0 * warm_scale)
            .colored(EMBER_DEEP)
            .opacity(Studio::Ease.clamp(0.11 + 0.025 * flicker + 0.08 * flare, 0.0, 0.28))
            .move(right: tx * 0.35, down: ty * 0.25 - 24.0 * flare)
  mid = ellipse(315.0 * warm_scale, 200.0 * warm_scale)
          .colored(TORCH_WASH)
          .opacity(Studio::Ease.clamp(0.14 + 0.03 * flicker + 0.10 * flare, 0.0, 0.32))
          .move(right: tx * 0.55, down: ty * 0.45 - 32.0 * flare)
  core = ellipse(165.0 * warm_scale, 118.0 * warm_scale)
           .colored(TORCH_CORE)
           .opacity(Studio::Ease.clamp(0.13 + 0.035 * flicker + 0.12 * flare, 0.0, 0.34))
           .move(right: tx, down: ty - 28.0 * flare)
  Studio.compose(outer, mid, core).blurred(22)
end

def build_cavern_shadows
  # Craggy ceiling extending past the top corners and edges
  ceiling = Studio::Geometry.world_path(
    [
      [-285, -175], [285, -175], [285, -92], [225, -104], [168, -118],
      [108, -106], [42, -124], [-28, -112], [-96, -122], [-162, -102],
      [-222, -96], [-285, -78]
    ],
    smooth: true, closed: true
  ).colored(CAVERN_EDGE).opacity(0.62)

  # Left rock alcove tapering outward near the hearth so the hand stencil breathes
  left_alcove = Studio::Geometry.world_path(
    [
      [-285, -175], [-210, -168], [-228, -102], [-216, -42],
      [-228, 12], [-214, 68], [-238, 128], [-285, 165]
    ],
    smooth: true, closed: true
  ).colored(CAVERN_EDGE).opacity(0.54)

  # Deeper right cavern shadow opposite the left-of-center torch
  right_depth = Studio::Geometry.world_path(
    [
      [285, -175], [218, -168], [212, -96], [224, -36],
      [206, 22], [216, 78], [186, 126], [116, 152], [285, 175]
    ],
    smooth: true, closed: true
  ).colored(CAVERN_DARK).opacity(0.68)

  upper_right_bulge = Studio::Geometry.world_path(
    [[285, -168], [176, -162], [202, -116], [234, -84], [285, -52]],
    smooth: true, closed: true
  ).colored(CAVERN_DARK).opacity(0.48)

  Studio.compose(ceiling, left_alcove, right_depth, upper_right_bulge).blurred(22)
end

def build_raking_ledge_shadows
  ribbons = LEDGE_PATHS.each_with_index.map do |pts, idx|
    shift_y = 5.0 + idx * 1.5
    shifted = pts.map { |px, py| [px, py - shift_y] }
    Studio::Geometry.world_path(shifted, smooth: true)
      .outlined(CAVERN_EDGE, width: 11.0)
      .opacity(0.20)
  end
  Studio.compose(*ribbons).blurred(5.5)
end

def render_embers(specs, t:, flare:)
  theta = Studio::Ease::TAU * t
  sparks = specs.map do |spec|
    u = (t * spec[:cycles] + spec[:phase]) % 1.0
    env = Math.sin(Math::PI * u)**0.75
    py = spec[:y_start] - u * spec[:y_rise] - 14.0 * flare * u
    px = spec[:x0] + spec[:drift_x] * u +
         Math.sin(theta * spec[:sway_freq] + spec[:sway_phi]) * (spec[:sway_amp] + 5.0 * flare)
    rad = spec[:radius] * (0.85 + 0.30 * env + 0.25 * flare)
    len = spec[:streak_len] * (0.8 + 0.4 * flare)
    op = Studio::Ease.clamp(env * (0.42 + 0.34 * flare), 0.0, 0.85)
    col = flare > 0.45 && spec[:color] == EMBER_DEEP ? TORCH_WASH : spec[:color]
    Studio::Geometry.tapered_capsule([px, py], [px - 1.2, py + len], rad, rad * 0.3)
      .colored(col)
      .opacity(op)
  end
  Studio.compose(*sparks).glowing(1.2 + 0.65 * flare)
end

Studio.sketch(
  preset:   :widescreen,
  on:       CAVERN_DARK,
  grain:    true,
  seed:     SEED,
  controls: true
) do |stage|
  rng = ::Random.new(SEED)
  boil_table = build_boil_table(rng)

  calcite_wall = build_calcite_wall(stage, rng)
  hand_stencil = build_hand_stencil(origin: [-194.0, 74.0], rot_deg: -16.0, rng:)
  ochre_dots = build_ochre_dot_clusters(rng)
  shadow_echoes = build_shadow_echoes
  ember_specs = build_ember_specs(rng)
  cavern_shadows = build_cavern_shadows
  raking_shadows = build_raking_ledge_shadows

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    theta = Studio::Ease::TAU * t

    step = Studio::Ease.stepped_state(t, total_frames: TOTAL_FRAMES, hold_frames: HOLD_FRAMES)
    boil = boil_table[step % boil_table.length]

    flicker = 0.55 * Math.sin(theta * 2.0 + 0.4) +
              0.30 * Math.sin(theta * 5.0 + 1.9) +
              0.15 * Math.sin(theta * 8.0 + 0.7)

    flare = Studio::Ease.window(
      sec,
      start_s:  3.4,
      in_s:     0.55,
      hold_s:   0.75,
      out_s:    1.25,
      ease_in:  :smootherstep,
      ease_out: :in_out_sine
    )

    torch_x = -26.0 + 8.0 * Math.sin(theta * 2.0 + 0.3) + 3.0 * flicker
    torch_y = 118.0 + 3.5 * Math.cos(theta * 3.0) - 14.0 * flare

    echo_reveal = shadow_echoes.opacity(Studio::Ease.clamp(0.22 + 0.24 * flare + 0.02 * flicker, 0.16, 0.52))
    stencil_reveal = hand_stencil.opacity(Studio::Ease.clamp(0.54 + 0.36 * flare + 0.03 * flicker, 0.48, 0.94))
    dots_reveal = ochre_dots.opacity(Studio::Ease.clamp(0.62 + 0.28 * flare, 0.56, 0.94))

    torch_pools = build_torch_pools(tx: torch_x, ty: torch_y, flicker:, flare:)

    # Spaced cleanly to prevent nose/tail, hoof/hoof, and horn/hoof collisions across all 80 stepped poses
    rear_horse = render_cave_horse(origin: [-166.0, -34.0], scale: 0.74, pose_idx: step + 3, boil:, alpha: 0.76)
    lead_horse = render_cave_horse(origin: [-112.0, 26.0],  scale: 0.86, pose_idx: step,     boil:, alpha: 0.96)
    stag       = render_cave_stag(origin: [168.0, -48.0],   scale: 0.82, pose_idx: step + 5, boil:)
    bison      = render_cave_bison(origin: [34.0, 14.0],    scale: 1.06, pose_idx: step,     boil:)

    front_warmth = ellipse(420.0, 220.0)
                     .colored(TORCH_WASH)
                     .opacity(Studio::Ease.clamp(0.03 + 0.05 * flare + 0.01 * flicker, 0.0, 0.11))
                     .blurred(24)
                     .move(right: torch_x * 0.3, down: 34.0 - 20.0 * flare)

    shadow_layer = cavern_shadows
                     .opacity(Studio::Ease.clamp(0.56 - 0.04 * flicker - 0.14 * flare, 0.28, 0.62))
                     .move(right: -2.0 * flicker, up: 3.5 * flare)
    ledge_shadow_layer = raking_shadows
                           .opacity(Studio::Ease.clamp(0.72 - 0.08 * flicker - 0.18 * flare, 0.36, 0.84))
                           .move(up: 1.8 * flicker + 3.5 * flare)
    embers = render_embers(ember_specs, t:, flare:)

    Studio.compose(
      calcite_wall,
      ledge_shadow_layer,
      echo_reveal,
      stencil_reveal,
      dots_reveal,
      torch_pools,
      rear_horse,
      lead_horse,
      stag,
      bison,
      front_warmth,
      shadow_layer,
      embers
    )
  end
end
