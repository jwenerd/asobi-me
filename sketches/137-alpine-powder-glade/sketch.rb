# frozen_string_literal: true

require_relative "../../lib/studio"

# 137 Powder Glade Turntable — Alpine Lift Press (2 of 4)
# Rotating 3D octagonal snow knoll dotted with frosted evergreens, slate outcrops,
# carved ice-blue S-turn ski tracks, and drifting pixel snowfall.

SEED         = 13_701
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#364b63"
SKY_BANDS = [
  "#4e89ba",
  "#6ba0cb",
  "#85b6d8",
  "#a6cae2",
  "#c4dce8",
  "#dfe8e4",
  "#f4ecd8"
].freeze

SNOW_TOP   = { top: "#ffffff", lit: "#edf5fc", shade: "#a8c0d9" }.freeze
ROCK_SLATE = { top: "#7b8c9c", lit: "#627282", shade: "#394654" }.freeze
PINE_DARK  = { top: "#487c65", lit: "#2f614f", shade: "#1b3a36" }.freeze
PINE_MID   = { top: "#63967c", lit: "#497d65", shade: "#294d42" }.freeze
PINE_FROST = { top: "#eef6fc", lit: "#bfd8e3", shade: "#7696a8" }.freeze
TRUNK_BARK = { top: "#75543e", lit: "#573d2e", shade: "#33241e" }.freeze
TRACK_ICE  = "#7cb6d9"

def build_sky_backdrop
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  halo = circle(74.0).colored("#fff5d8").opacity(0.32).move(right: 76.0, down: -84.0)
  sun = circle(34.0).colored("#fff0be").opacity(0.92).move(right: 76.0, down: -84.0)
  Studio.compose(*bands, halo, sun)
end

def add_pine(scene, tx, ty, tz, scale: 1.0, dark: true)
  foliage = dark ? PINE_DARK : PINE_MID
  scene.pillar(tx, ty, tz, height: 0.65 * scale, width: 0.24 * scale, depth: 0.24 * scale,
                           color: TRUNK_BARK, anchor: :bottom)
  scene.box(tx, ty + 0.67 * scale, tz, width: 1.15 * scale, height: 0.85 * scale, depth: 1.15 * scale,
                                       color: foliage, anchor: :bottom)
  scene.box(tx, ty + 1.54 * scale, tz, width: 0.80 * scale, height: 0.68 * scale, depth: 0.80 * scale,
                                       color: foliage, anchor: :bottom)
  scene.box(tx, ty + 2.24 * scale, tz, width: 0.46 * scale, height: 0.36 * scale, depth: 0.46 * scale,
                                       color: PINE_FROST, anchor: :bottom)
end

def build_glade_scene(t)
  theta = TAU * t
  yaw = 32.0 + 360.0 * t
  pitch = 23.0 + 3.0 * Math.sin(theta)
  camera = Studio::Voxel.camera(
    pitch:,
    yaw:,
    scale:  18.2,
    origin: [0.0, 56.0],
    light:  [0.52, 0.72, 0.46]
  )

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.14,
    tint_target:  SHADE_TARGET
  )

  # Sculpted octagonal snow knoll.
  scene.prism(0.0, -1.05, 0.0, radius: 5.55, height: 0.68, sides: 8, rotation_deg: 22.5,
                               color: ROCK_SLATE, anchor: :bottom)
  scene.prism(0.0, -0.35, 0.0, radius: 5.10, height: 0.42, sides: 8, rotation_deg: 22.5,
                               color: SNOW_TOP, anchor: :bottom)

  # Gentle terraced powder drift mound across center-back.
  scene.prism(-0.65, 0.09, -0.95, radius: 3.15, height: 0.48, sides: 8, rotation_deg: 15.0,
                                  color: SNOW_TOP, anchor: :bottom)

  # Carved ice-blue S-turn ski tracks winding diagonally down the knoll!
  track_pts = [
    [-1.4, -2.0], [-0.8, -1.2], [-1.1, -0.4], [-0.3, 0.4],
    [0.5, 1.0], [0.2, 1.8], [0.9, 2.5], [1.4, 3.1]
  ]
  track_pts.each_with_index do |(tx, tz), idx|
    ty = idx < 3 ? 0.59 : 0.09
    scene.slab(tx - 0.14, ty, tz, width: 0.14, depth: 0.44, height: 0.04, color: TRACK_ICE, anchor: :bottom)
    scene.slab(tx + 0.14, ty, tz, width: 0.14, depth: 0.44, height: 0.04, color: TRACK_ICE, anchor: :bottom)
  end

  # Frosted spruce grove around the ski line.
  add_pine(scene, -2.45, 0.09, 0.45, scale: 1.15, dark: true)
  add_pine(scene, 2.15, 0.09, -0.85, scale: 1.25, dark: true)
  add_pine(scene, -1.55, 0.59, -1.45, scale: 1.00, dark: false)
  add_pine(scene, 2.55, 0.09, 1.25, scale: 0.85, dark: false)
  add_pine(scene, -1.65, 0.09, 2.35, scale: 0.90, dark: true)

  # Slate boulders peeking through snow.
  scene.box(0.55, 0.59, -1.85, width: 0.95, height: 0.55, depth: 0.80, color: ROCK_SLATE, anchor: :bottom)
  scene.box(-2.95, 0.09, -0.85, width: 0.85, height: 0.46, depth: 0.72, color: ROCK_SLATE, anchor: :bottom)

  scene.render(camera, sort: :aabb)
end

def build_snowfall(t)
  flakes = Array.new(14) do |idx|
    u = (t * 2.0 + idx / 14.0) % 1.0
    fx = -165.0 + idx * 25.0 + Math.sin(u * TAU * 2.0 + idx) * 16.0
    fy = -170.0 + u * 340.0
    sz = idx.even? ? 2.8 : 2.0
    square(sz).colored("#ffffff").opacity(idx.even? ? 0.82 : 0.58).move(right: fx, down: fy)
  end
  Studio.compose(*flakes)
end

SKY_BACKDROP = build_sky_backdrop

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
    Studio.compose(SKY_BACKDROP, build_glade_scene(t), build_snowfall(t))
  end
end
