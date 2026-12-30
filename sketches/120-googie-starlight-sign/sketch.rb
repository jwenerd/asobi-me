# frozen_string_literal: true

require_relative "../../lib/studio"

# 120 Googie Starlight Sign — Print 1 of 4 (Dusty Sunset Coral)
# Cantilevered 1962 Space-Age motel sign towering over a speckled terrazzo hover-pad,
# stepped terracotta planter, and sage cacti inside an extra-wide cream risograph mat.

SEED         = 12_001
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

WIN_SIZE     = 260.0
FRAME_INK    = "#3a2634"
SEAL_CORAL   = "#df644d"
SHADE_TARGET = "#251624"

SKY_BANDS = [
  "#3c2440",
  "#5a3048",
  "#7a3c50",
  "#a64d52",
  "#c45d50",
  "#dc785b",
  "#e69168"
].freeze

PAD_TOP     = { top: "#efe5d3", lit: "#e0d2ba", shade: "#a89782" }.freeze
PAD_BASE    = { top: "#9e8e7b", lit: "#827263", shade: "#5a4b44" }.freeze
CURB_CLAY   = { top: "#d47353", lit: "#c46244", shade: "#843d2f" }.freeze
SOIL_SAND   = { top: "#a67152", lit: "#8c5c42", shade: "#5c3b2e" }.freeze
CACTUS_SAGE = { top: "#849b66", lit: "#687e52", shade: "#445736" }.freeze
TURQ_SIGN   = { top: "#48c9c2", lit: "#2aa8a3", shade: "#1b6a6c" }.freeze
CREAM_FIN   = { top: "#fbf6eb", lit: "#f0e7d5", shade: "#b8a894" }.freeze
CORAL_ARROW = { top: "#f67d62", lit: "#ee6348", shade: "#a13a2d" }.freeze
CHROME_POLE = { top: "#c7c4ca", lit: "#9d9ba8", shade: "#5e5c6b" }.freeze
GOLD_BULB   = { top: "#fff0a8", lit: "#f6cf55", shade: "#c2922a" }.freeze
CRUISER_WHT = { top: "#fbf6eb", lit: "#e8dfd0", shade: "#a69888" }.freeze
CRUISER_GLS = { top: "#6ce0d8", lit: "#34b8b2", shade: "#1d6f70" }.freeze

CAMERA = Studio::Voxel.camera(
  pitch:  23.0,
  yaw:    34.0,
  scale:  18.6,
  origin: [2.0, 74.0],
  light:  [-0.52, 0.50, 0.78]
)

def build_flecks
  rng = ::Random.new(SEED)
  colors = ["#df644d", "#2aa8a3", "#46313d", "#e8b44c"]
  Array.new(18) do
    {
      u:     rng.rand(-0.44..0.44),
      v:     rng.rand(-0.44..0.44),
      sz:    rng.rand(0.032..0.058),
      color: colors[rng.rand(colors.length)]
    }
  end.freeze
end

FLECKS = build_flecks

def build_sky_backdrop
  band_h = WIN_SIZE / SKY_BANDS.length + 1.0
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -WIN_SIZE * 0.5 + (idx + 0.5) * (WIN_SIZE / SKY_BANDS.length)
    rect(WIN_SIZE + 2.0, band_h).colored(hex).move(down: y)
  end

  sun_halo = circle(74.0).colored("#f29d76").opacity(0.28).move(right: -36.0, down: 46.0)
  sun_disc = circle(48.0).colored("#f7c67e").opacity(0.78).move(right: -36.0, down: 46.0)
  Studio.compose(*bands, sun_halo, sun_disc)
end

def build_starburst_seal(cx, cy, color)
  pts = [
    [0.0, -7.5], [1.9, -1.9], [7.5, 0.0], [1.9, 1.9],
    [0.0, 7.5], [-1.9, 1.9], [-7.5, 0.0], [-1.9, -1.9]
  ]
  burst = Studio::Geometry.world_path(pts, closed: true).colored(color)
  dot = circle(1.6).colored("#f5efe4")
  Studio.compose(burst, dot).move(right: cx, down: cy)
end

def build_mat_frame
  border = square(WIN_SIZE).outlined(FRAME_INK, width: 1.05).opacity(0.78)
  seal = build_starburst_seal(118.0, 152.0, SEAL_CORAL)
  Studio.compose(border, seal)
end

def add_base_and_planter(scene)
  scene.slab(0.0, -0.78, 0.0, width: 7.4, depth: 6.2, height: 0.48, color: PAD_BASE, anchor: :bottom)
  scene.slab(0.0, -0.28, 0.0, width: 7.0, depth: 5.8, height: 0.30, color: PAD_TOP, anchor: :bottom)

  # Subtle terrazzo flecks on top surface of hover-pad.
  FLECKS.each do |fl|
    scene.box_decal(
      0.0, -0.13, 0.0,
      width: 7.0, depth: 5.8, height: 0.30,
      face: :top, center_u: fl[:u], center_v: fl[:v],
      span_u: fl[:sz], span_v: fl[:sz] * 0.8,
      color: fl[:color], offset: 0.014, sort_bias: 0.03
    )
  end

  # Terracotta desert planter tucked on right-rear quadrant.
  scene.slab(2.05, 0.04, -1.25, width: 2.35, depth: 2.25, height: 0.42, color: CURB_CLAY, anchor: :bottom)
  scene.slab(2.05, 0.47, -1.25, width: 1.95, depth: 1.85, height: 0.14, color: SOIL_SAND, anchor: :bottom)

  # Chunky voxel prickly-pear / desert cactus cluster.
  scene.box(1.90, 0.62, -1.35, width: 0.56, height: 0.92, depth: 0.46, color: CACTUS_SAGE, anchor: :bottom)
  scene.box(1.42, 0.88, -1.35, width: 0.36, height: 0.58, depth: 0.36, color: CACTUS_SAGE, anchor: :bottom)
  scene.box(2.40, 0.78, -1.10, width: 0.38, height: 0.52, depth: 0.36, color: CACTUS_SAGE, anchor: :bottom)

  # Tiny cream finned hover-cruiser parked low on front-right pad.
  scene.box(1.35, 0.16, 1.55, width: 1.75, height: 0.34, depth: 0.86, color: CRUISER_WHT, anchor: :bottom)
  scene.box(1.18, 0.51, 1.55, width: 0.88, height: 0.28, depth: 0.62, color: CRUISER_GLS, anchor: :bottom)
  scene.box(2.02, 0.51, 1.24, width: 0.42, height: 0.22, depth: 0.14, color: CORAL_ARROW, anchor: :bottom)
  scene.box(2.02, 0.51, 1.86, width: 0.42, height: 0.22, depth: 0.14, color: CORAL_ARROW, anchor: :bottom)
end

def add_googie_sign(scene, theta)
  # Twin angled/stepped chrome pylons + turquoise base plinth.
  scene.slab(-1.35, 0.04, -0.35, width: 2.30, depth: 1.35, height: 0.36, color: CURB_CLAY, anchor: :bottom)
  scene.pillar(-1.90, 0.42, -0.35, height: 5.55, width: 0.38, depth: 0.38, color: CHROME_POLE, anchor: :bottom)
  scene.pillar(-0.80, 0.42, -0.35, height: 4.10, width: 0.32, depth: 0.32, color: CORAL_ARROW, anchor: :bottom)

  # Main cantilevered turquoise marquee box.
  scene.box(-0.70, 3.25, -0.25, width: 3.90, height: 1.85, depth: 0.68, color: TURQ_SIGN, anchor: :bottom)

  # Cream mid-century boomerang fin capping left-top edge.
  scene.box(-1.60, 5.14, -0.25, width: 2.30, height: 0.62, depth: 0.42, color: CREAM_FIN, anchor: :bottom)
  scene.wedge(-0.08, 5.14, -0.25, width: 0.72, height: 0.62, depth: 0.42, facing: :pos_x,
                                  color: CREAM_FIN, anchor: :bottom)

  # Atomic coral arrow accent jutting out right side (cleared above cactus planter).
  scene.box(0.68, 2.58, -0.25, width: 1.72, height: 0.42, depth: 0.36, color: CORAL_ARROW, anchor: :bottom)
  scene.wedge(1.86, 2.58, -0.25, width: 0.62, height: 0.42, depth: 0.36, facing: :pos_x,
                                 color: CORAL_ARROW, anchor: :bottom)

  # Sequential warm neon bulb chase along front turquoise fascia.
  6.times do |idx|
    u_pos = -0.38 + idx * 0.152
    phase = (theta * 2.0) / TAU - idx * 0.14
    lit = 0.5 + 0.5 * Math.sin(phase * TAU)
    hex = Studio::Color.lerp("#b86b4a", "#fff2a8", lit, space: :oklab)
    scene.box_decal(
      -0.70, 4.175, -0.25,
      width: 3.90, height: 1.85, depth: 0.68,
      face: :front, center_u: u_pos, center_v: 0.08,
      span_u: 0.105, span_v: 0.30,
      color: hex, offset: 0.024, sort_bias: 0.06
    )
  end

  # Crown starburst pedestal + breathing gold core cube.
  pulse = 0.5 + 0.5 * Math.sin(theta * 4.0)
  crown_hex = Studio::Color.lerp("#f0b844", "#fff5be", pulse, space: :oklab)
  scene.pillar(-1.90, 5.99, -0.35, height: 1.25, width: 0.14, depth: 0.14, color: CHROME_POLE, anchor: :bottom)
  scene.box(-1.90, 7.26, -0.35, width: 0.56, height: 0.56, depth: 0.56, color: crown_hex, anchor: :bottom)
  scene.billboard(-1.90, 7.54, -0.35, sort_bias: 2.0) do |sx, sy|
    halo_r = 16.0 + 5.0 * pulse
    pts = [
      [0.0, -14.0], [2.8, -2.8], [14.0, 0.0], [2.8, 2.8],
      [0.0, 14.0], [-2.8, 2.8], [-14.0, 0.0], [-2.8, -2.8]
    ]
    star_art = Studio::Geometry.world_path(pts, closed: true).colored(crown_hex).opacity(0.92)
    glow = circle(halo_r).colored("#f7d66d").opacity(0.20 + 0.10 * pulse)
    Studio.compose(glow, star_art).move(right: sx, down: sy)
  end
end

def build_scene_art(t)
  theta = TAU * t
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.28,
    tint_amount:  0.18,
    tint_target:  SHADE_TARGET
  )

  add_base_and_planter(scene)
  add_googie_sign(scene, theta)
  scene.render(CAMERA, sort: :aabb)
end

SKY_BACKDROP = build_sky_backdrop
MAT_FRAME    = build_mat_frame
WINDOW_CLIP  = square(WIN_SIZE)

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: Studio::Effects.risograph(
    misregistration: 0.24,
    grain:           0.16,
    ink_bleed:       0.14,
    stock:           :cream,
    paper_aging:     0.20,
    boil:            6,
    seed:            SEED
  )
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    haze = rect(WIN_SIZE + 2.0, 26.0).colored("#f29f78")
             .opacity(0.08 + 0.05 * Math.sin(TAU * t)).move(down: 102.0)
    window_content = Studio.compose(SKY_BACKDROP, haze, build_scene_art(t)).clipped_by(WINDOW_CLIP)
    Studio.compose(window_content, MAT_FRAME)
  end
end
