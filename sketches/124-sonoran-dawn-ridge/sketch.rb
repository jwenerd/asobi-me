# frozen_string_literal: true

require_relative "../../lib/studio"

# 124 Sonoran Dawn Ridge — Hour 1 of 4 (Borderless Full-Bleed 3D Risograph)
# Rotating 3D voxel desert island with stepped mauve-lavender peaks, multi-armed
# saguaro cacti, and drifting dawn mist bands under a pale apricot sunrise.

SEED         = 12_401
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#2b223e"
SKY_BANDS = [
  "#3f355c",
  "#574169",
  "#735076",
  "#966078",
  "#be7577",
  "#df937a",
  "#f4cfa0"
].freeze

BASE_DEEP   = { top: "#6f4e63", lit: "#5a3d52", shade: "#33253b" }.freeze
SAND_FLOOR  = { top: "#e5ab90", lit: "#cf8f78", shade: "#7c5252" }.freeze
PEAK_MAUVE  = { top: "#b58599", lit: "#8d627d", shade: "#4d3857" }.freeze
PEAK_ROSE   = { top: "#d49894", lit: "#b3737c", shade: "#674359" }.freeze
SAGUARO_A   = { top: "#8fb098", lit: "#618678", shade: "#31484d" }.freeze
SAGUARO_B   = { top: "#9cbba2", lit: "#6e9482", shade: "#395254" }.freeze
BOULDER     = { top: "#a6767a", lit: "#825a64", shade: "#493246" }.freeze
SUN_COLOR   = "#ffe5b4"

def build_sky_backdrop
  # Oversized bounds push CMY misregistration fringes completely outside the viewport clip.
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  sun_halo_a = circle(108.0).colored("#f4a488").opacity(0.24).move(right: -52.0, down: 42.0)
  sun_halo_b = circle(82.0).colored("#f9c99b").opacity(0.32).move(right: -52.0, down: 42.0)
  sun_disc = circle(56.0).colored(SUN_COLOR).opacity(0.92).move(right: -52.0, down: 42.0)
  Studio.compose(*bands, sun_halo_a, sun_halo_b, sun_disc)
end

def add_saguaro(scene, base_x, base_y, base_z, height:, color:, left_arm: nil, right_arm: nil)
  trunk_w = 0.54
  scene.box(base_x, base_y, base_z, width: trunk_w, height:, depth: trunk_w, color:, anchor: :bottom)

  if left_arm
    arm_y, arm_h, reach = left_arm
    scene.box(base_x - trunk_w * 0.5 - reach * 0.5 - 0.01, arm_y, base_z,
              width: reach, height: 0.36, depth: 0.38, color:, anchor: :bottom)
    scene.box(base_x - trunk_w * 0.5 - reach - 0.19, arm_y, base_z,
              width: 0.36, height: arm_h, depth: 0.38, color:, anchor: :bottom)
  end

  return unless right_arm

  arm_y, arm_h, reach = right_arm
  scene.box(base_x + trunk_w * 0.5 + reach * 0.5 + 0.01, arm_y, base_z,
            width: reach, height: 0.36, depth: 0.38, color:, anchor: :bottom)
  scene.box(base_x + trunk_w * 0.5 + reach + 0.19, arm_y, base_z,
            width: 0.36, height: arm_h, depth: 0.38, color:, anchor: :bottom)
end

def build_dawn_scene(t)
  theta = TAU * t
  yaw = 25.0 + 360.0 * t
  pitch = 20.0 + 3.5 * Math.sin(theta)
  camera = Studio::Voxel.camera(
    pitch:,
    yaw:,
    scale:  18.2,
    origin: [0.0, 58.0],
    light:  [-0.70, 0.42, 0.58]
  )

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.25,
    tint_amount:  0.16,
    tint_target:  SHADE_TARGET
  )

  # Sculpted octagonal desert island base.
  scene.prism(0.0, -1.10, 0.0, radius: 5.55, height: 0.72, sides: 8, rotation_deg: 22.5,
                               color: BASE_DEEP, anchor: :bottom)
  scene.prism(0.0, -0.36, 0.0, radius: 5.05, height: 0.40, sides: 8, rotation_deg: 22.5,
                               color: SAND_FLOOR, anchor: :bottom)

  # Sweeping triple-peak eastern saddle with sloped wedge shoulders catching sunrise.
  scene.box(-1.85, 0.06, -1.85, width: 3.15, height: 1.95, depth: 2.35, color: PEAK_MAUVE, anchor: :bottom)
  scene.box(-2.25, 2.03, -1.95, width: 2.05, height: 1.55, depth: 1.75, color: PEAK_ROSE, anchor: :bottom)
  scene.wedge(-0.62, 2.03, -1.95, width: 1.18, height: 1.55, depth: 1.75, facing: :pos_x,
                                  color: PEAK_ROSE, anchor: :bottom)
  scene.box(-2.40, 3.60, -1.95, width: 1.15, height: 1.25, depth: 1.20, color: PEAK_ROSE, anchor: :bottom)

  # Lower eastern ridge foothill + flanking spire.
  scene.box(1.95, 0.06, -2.10, width: 2.55, height: 1.55, depth: 2.05, color: PEAK_ROSE, anchor: :bottom)
  scene.wedge(2.05, 1.63, -2.10, width: 2.15, height: 1.35, depth: 1.45, facing: :neg_x,
                                 color: PEAK_MAUVE, anchor: :bottom)
  scene.box(-0.15, 0.06, -2.45, width: 1.35, height: 1.15, depth: 1.45, color: PEAK_MAUVE, anchor: :bottom)

  # Low sandstone outcrop & boulders.
  scene.box(-2.45, 0.06, 1.45, width: 1.15, height: 0.62, depth: 0.95, color: BOULDER, anchor: :bottom)
  scene.box(2.65, 0.06, 0.95, width: 0.90, height: 0.50, depth: 0.85, color: BOULDER, anchor: :bottom)

  # Three proud multi-armed voxel saguaros across the ridge.
  add_saguaro(scene, 0.45, 0.06, 1.55, height: 4.55, color: SAGUARO_A,
                                       left_arm: [1.65, 1.65, 0.48], right_arm: [2.25, 1.75, 0.48])
  add_saguaro(scene, -1.75, 0.06, 1.95, height: 3.15, color: SAGUARO_B,
                                        left_arm: [1.20, 1.25, 0.36])
  add_saguaro(scene, 2.15, 0.06, 0.15, height: 3.55, color: SAGUARO_B,
                                       right_arm: [1.45, 1.35, 0.38])

  scene.render(camera, sort: :aabb)
end

def build_dawn_mist(t)
  drift = 28.0 * Math.sin(TAU * t)
  m1 = Studio::Geometry.pill(116.0, 10.0).colored("#f7d4b8").opacity(0.28).move(right: -72.0 + drift, down: -68.0)
  m2 = Studio::Geometry.pill(88.0, 8.0).colored("#f2b6a4").opacity(0.24).move(right: 84.0 - drift * 0.8, down: -46.0)
  Studio.compose(m1, m2)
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
    pulse = 1.0 + 0.05 * Math.sin(TAU * t)
    glow = circle(116.0 * pulse).colored("#fce0b8").opacity(0.10).move(right: -52.0, down: 42.0)
    Studio.compose(SKY_BACKDROP, glow, build_dawn_mist(t), build_dawn_scene(t))
  end
end
