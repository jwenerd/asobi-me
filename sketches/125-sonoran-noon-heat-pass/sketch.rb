# frozen_string_literal: true

require_relative "../../lib/studio"

# 125 Sonoran Noon Heat Pass — Hour 2 of 4 (Borderless Full-Bleed 3D Risograph)
# Sun-bleached aqua sky, stepped ochre & sandstone peaks, and clustered voxel saguaros
# rotating slowly beneath blazing overhead light with crisp slate shadows.

SEED         = 12_501
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#354d52"
SKY_BANDS = [
  "#5db2bc",
  "#78c4cb",
  "#9fd6d6",
  "#c6e1d5",
  "#e2e4ca",
  "#eedcc2",
  "#f6dfc1"
].freeze

BASE_DEEP   = { top: "#b57a59", lit: "#9c6449", shade: "#57403e" }.freeze
SAND_FLOOR  = { top: "#f3d8ad", lit: "#e6c391", shade: "#9e7c62" }.freeze
PEAK_OCHRE  = { top: "#f1ca88", lit: "#dca562", shade: "#845b43" }.freeze
PEAK_SAND   = { top: "#ebb482", lit: "#cf8d5d", shade: "#7c4f3d" }.freeze
SAGUARO_A   = { top: "#8fb368", lit: "#668b44", shade: "#324d34" }.freeze
SAGUARO_B   = { top: "#a1c27a", lit: "#759c52", shade: "#3b593c" }.freeze
RED_ROCK    = { top: "#d97d56", lit: "#b95f3f", shade: "#663732" }.freeze

def build_sky_backdrop
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  sun_halo = circle(56.0).colored("#fff7de").opacity(0.38).move(right: 42.0, down: -108.0)
  sun_disc = circle(30.0).colored("#fff4cf").opacity(0.96).move(right: 42.0, down: -108.0)
  Studio.compose(*bands, sun_halo, sun_disc)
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

def build_noon_scene(t)
  theta = TAU * t
  yaw = 40.0 + 360.0 * t
  pitch = 23.0 + 3.0 * Math.sin(theta)
  camera = Studio::Voxel.camera(
    pitch:,
    yaw:,
    scale:  18.2,
    origin: [0.0, 56.0],
    light:  [0.24, 0.90, 0.36]
  )

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.15,
    tint_target:  SHADE_TARGET
  )

  scene.prism(0.0, -1.10, 0.0, radius: 5.55, height: 0.72, sides: 8, rotation_deg: 22.5,
                               color: BASE_DEEP, anchor: :bottom)
  scene.prism(0.0, -0.36, 0.0, radius: 5.05, height: 0.40, sides: 8, rotation_deg: 22.5,
                               color: SAND_FLOOR, anchor: :bottom)

  # Wide Monument-Valley flat-topped mesa plateau + flanking sentinel butte.
  scene.box(-1.25, 0.06, -2.00, width: 4.55, height: 1.75, depth: 2.30, color: PEAK_OCHRE, anchor: :bottom)
  scene.box(-1.40, 1.83, -2.00, width: 3.65, height: 1.55, depth: 1.80, color: PEAK_SAND, anchor: :bottom)
  scene.wedge(0.95, 1.83, -2.00, width: 1.02, height: 1.55, depth: 1.80, facing: :pos_x,
                                 color: PEAK_OCHRE, anchor: :bottom)

  # Detached flat sentinel butte right-rear.
  scene.box(2.45, 0.06, -1.55, width: 1.75, height: 2.65, depth: 1.75, color: PEAK_SAND, anchor: :bottom)
  scene.box(2.45, 2.73, -1.55, width: 1.95, height: 0.55, depth: 1.95, color: PEAK_OCHRE, anchor: :bottom)

  # Red sandstone boulders near the pass entrance.
  scene.box(-1.60, 0.06, 2.05, width: 1.15, height: 0.65, depth: 0.90, color: RED_ROCK, anchor: :bottom)
  scene.box(2.35, 0.06, 1.45, width: 1.25, height: 0.78, depth: 1.05, color: RED_ROCK, anchor: :bottom)

  # Clustered desert saguaros thriving in the pass.
  add_saguaro(scene, -0.05, 0.06, 0.65, height: 4.35, color: SAGUARO_A,
                                        left_arm: [1.55, 1.50, 0.44], right_arm: [2.15, 1.55, 0.44])
  add_saguaro(scene, 1.45, 0.06, 1.75, height: 2.95, color: SAGUARO_B,
                                       right_arm: [1.15, 1.10, 0.34])
  add_saguaro(scene, -1.95, 0.06, 0.95, height: 2.55, color: SAGUARO_B,
                                        left_arm: [1.05, 0.95, 0.32])

  scene.render(camera, sort: :aabb)
end

def build_clouds_and_shimmer(t)
  drift = 32.0 * Math.sin(TAU * t)
  c1 = Studio::Geometry.pill(86.0, 14.0).colored("#fbf8ef").opacity(0.68).move(right: -86.0 + drift, down: -92.0)
  c2 = Studio::Geometry.pill(62.0, 11.0).colored("#fbf8ef").opacity(0.55).move(right: 92.0 - drift * 0.7, down: -58.0)
  shimmer = rect(396.0, 18.0).colored("#fff5dd")
              .opacity(0.10 + 0.05 * Math.sin(TAU * t * 2.0)).move(down: 118.0)
  Studio.compose(c1, c2, shimmer)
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
    Studio.compose(SKY_BACKDROP, build_clouds_and_shimmer(t), build_noon_scene(t))
  end
end
