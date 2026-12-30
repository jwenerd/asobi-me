# frozen_string_literal: true

require_relative "../../lib/studio"

# 126 Sonoran Sunset Saguaros — Hour 3 of 4 (Borderless Full-Bleed 3D Risograph)
# 3D voxel evolution of 115-eight-bit-saguaro-sunset: backlit terracotta spires
# and heroic multi-armed saguaros rotating slowly against a huge low marigold sun.

SEED         = 12_601
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#241326"
SKY_BANDS = [
  "#2b1a3d",
  "#4c264a",
  "#6e3252",
  "#9e4350",
  "#c9554a",
  "#ec8842",
  "#f7c54e"
].freeze

BASE_DEEP   = { top: "#5c2632", lit: "#481c28", shade: "#26101b" }.freeze
SAND_FLOOR  = { top: "#cf6a3c", lit: "#b05130", shade: "#5c2724" }.freeze
PEAK_RUST   = { top: "#c95b3c", lit: "#963b32", shade: "#471f28" }.freeze
PEAK_AMBER  = { top: "#e67c44", lit: "#b55236", shade: "#58282b" }.freeze
SAGUARO_A   = { top: "#728c4b", lit: "#465e3a", shade: "#1f2a29" }.freeze
SAGUARO_B   = { top: "#879c52", lit: "#546b40", shade: "#24312b" }.freeze
BOULDER     = { top: "#9e4836", lit: "#78322c", shade: "#3a1921" }.freeze

def build_sky_backdrop
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  halo_a = circle(108.0).colored("#f7923a").opacity(0.28).move(right: 26.0, down: 34.0)
  halo_b = circle(84.0).colored("#fcc44a").opacity(0.38).move(right: 26.0, down: 34.0)
  sun = circle(62.0).colored("#ffe985").opacity(0.96).move(right: 26.0, down: 34.0)
  Studio.compose(*bands, halo_a, halo_b, sun)
end

def add_saguaro(scene, base_x, base_y, base_z, height:, color:, left_arm: nil, right_arm: nil)
  trunk_w = 0.58
  scene.box(base_x, base_y, base_z, width: trunk_w, height:, depth: trunk_w, color:, anchor: :bottom)

  if left_arm
    arm_y, arm_h, reach = left_arm
    scene.box(base_x - trunk_w * 0.5 - reach * 0.5 - 0.01, arm_y, base_z,
              width: reach, height: 0.38, depth: 0.40, color:, anchor: :bottom)
    scene.box(base_x - trunk_w * 0.5 - reach - 0.20, arm_y, base_z,
              width: 0.38, height: arm_h, depth: 0.40, color:, anchor: :bottom)
  end

  return unless right_arm

  arm_y, arm_h, reach = right_arm
  scene.box(base_x + trunk_w * 0.5 + reach * 0.5 + 0.01, arm_y, base_z,
            width: reach, height: 0.38, depth: 0.40, color:, anchor: :bottom)
  scene.box(base_x + trunk_w * 0.5 + reach + 0.20, arm_y, base_z,
            width: 0.38, height: arm_h, depth: 0.40, color:, anchor: :bottom)
end

def build_sunset_scene(t)
  theta = TAU * t
  yaw = 15.0 + 360.0 * t
  pitch = 19.0 + 3.5 * Math.sin(theta)
  camera = Studio::Voxel.camera(
    pitch:,
    yaw:,
    scale:  18.2,
    origin: [0.0, 58.0],
    light:  [0.62, 0.38, -0.68]
  )

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.25,
    tint_amount:  0.18,
    tint_target:  SHADE_TARGET
  )

  scene.prism(0.0, -1.10, 0.0, radius: 5.55, height: 0.72, sides: 8, rotation_deg: 22.5,
                               color: BASE_DEEP, anchor: :bottom)
  scene.prism(0.0, -0.36, 0.0, radius: 5.05, height: 0.40, sides: 8, rotation_deg: 22.5,
                               color: SAND_FLOOR, anchor: :bottom)

  # Dramatic twin-spire cathedral mountain flanking the glowing sunset saddle.
  scene.box(-2.15, 0.06, -1.65, width: 2.45, height: 2.25, depth: 2.25, color: PEAK_RUST, anchor: :bottom)
  scene.wedge(-2.15, 2.33, -1.65, width: 2.05, height: 2.85, depth: 1.75, facing: :neg_x,
                                  color: PEAK_AMBER, anchor: :bottom)

  scene.box(2.00, 0.06, -1.85, width: 2.30, height: 1.95, depth: 2.10, color: PEAK_AMBER, anchor: :bottom)
  scene.wedge(2.00, 2.03, -1.85, width: 1.85, height: 2.40, depth: 1.65, facing: :pos_x,
                                 color: PEAK_RUST, anchor: :bottom)

  # Low jagged saddle ridge linking the spires behind the saguaro pair.
  scene.box(-0.05, 0.06, -2.25, width: 1.75, height: 1.25, depth: 1.65, color: PEAK_RUST, anchor: :bottom)

  # Foreground boulders & warm stepped ledge.
  scene.box(2.45, 0.06, 1.35, width: 1.20, height: 0.58, depth: 1.00, color: BOULDER, anchor: :bottom)
  scene.box(-2.55, 0.06, 1.30, width: 0.95, height: 0.48, depth: 0.85, color: BOULDER, anchor: :bottom)

  # Hero asymmetric saguaro pair silhouetted against the low marigold sun.
  add_saguaro(scene, -0.45, 0.06, 1.40, height: 4.85, color: SAGUARO_A,
                                        left_arm: [1.65, 1.70, 0.50], right_arm: [2.45, 1.95, 0.50])
  add_saguaro(scene, 1.90, 0.06, 0.35, height: 3.35, color: SAGUARO_B,
                                       left_arm: [1.30, 1.25, 0.36])

  scene.render(camera, sort: :aabb)
end

def build_dusk_clouds(t)
  drift = 26.0 * Math.sin(TAU * t)
  c1 = Studio::Geometry.pill(110.0, 9.0).colored("#8b405a").opacity(0.55).move(right: -68.0 + drift, down: -66.0)
  c2 = Studio::Geometry.pill(84.0, 7.0).colored("#f29d62").opacity(0.45).move(right: 76.0 - drift * 0.8, down: -38.0)
  Studio.compose(c1, c2)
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
    pulse = 1.0 + 0.05 * Math.sin(TAU * t * 2.0)
    glow = circle(116.0 * pulse).colored("#fce06a").opacity(0.10).move(right: 26.0, down: 34.0)
    Studio.compose(SKY_BACKDROP, glow, build_dusk_clouds(t), build_sunset_scene(t))
  end
end
