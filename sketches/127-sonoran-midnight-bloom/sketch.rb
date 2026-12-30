# frozen_string_literal: true

require_relative "../../lib/studio"

# 127 Sonoran Midnight Bloom — Hour 4 of 4 (Borderless Full-Bleed 3D Risograph)
# Moonlit indigo desert peaks and deep teal voxel saguaros crowned with pale cream
# night blossoms rotating beneath twinkling pixel stars and a soft cream moon.

SEED         = 12_701
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#0e1226"
SKY_BANDS = [
  "#10152e",
  "#161b3a",
  "#1e2349",
  "#292850",
  "#352f56",
  "#413358",
  "#4e395d"
].freeze

BASE_DEEP   = { top: "#383554", lit: "#2a2742", shade: "#161429" }.freeze
SAND_FLOOR  = { top: "#6f698a", lit: "#565070", shade: "#2d2a42" }.freeze
PEAK_SLATE  = { top: "#7f7b9e", lit: "#5c577a", shade: "#2e2c4a" }.freeze
PEAK_MOON   = { top: "#9c98bc", lit: "#716d91", shade: "#3a3858" }.freeze
SAGUARO_A   = { top: "#6fa6a0", lit: "#3f7476", shade: "#1e3d47" }.freeze
SAGUARO_B   = { top: "#7db5ad", lit: "#4b8282", shade: "#24474f" }.freeze
BOULDER     = { top: "#6a6484", lit: "#4e4966", shade: "#26243a" }.freeze
BLOOM_CREAM = { top: "#fffdf4", lit: "#f5ebd2", shade: "#b8a994" }.freeze
BLOOM_GOLD  = { top: "#fff2a8", lit: "#f0d068", shade: "#9c8236" }.freeze

def build_star_field
  rng = ::Random.new(SEED)
  Array.new(30) do
    {
      x:     rng.rand(-168.0..168.0),
      y:     rng.rand(-168.0..48.0),
      size:  rng.rand(1.4..2.5),
      phase: rng.rand(0.0..1.0),
      gold:  rng.rand < 0.30
    }
  end.freeze
end

STARS = build_star_field

def build_sky_backdrop
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  moon_halo_a = circle(74.0).colored("#7d78a6").opacity(0.22).move(right: -76.0, down: -96.0)
  moon_halo_b = circle(52.0).colored("#c2bdd8").opacity(0.26).move(right: -76.0, down: -96.0)
  moon_disc = circle(34.0).colored("#f6efd8").opacity(0.95).move(right: -76.0, down: -96.0)
  Studio.compose(*bands, moon_halo_a, moon_halo_b, moon_disc)
end

def build_stars(t)
  items = STARS.map do |star|
    twinkle = 0.40 + 0.60 * (0.5 + 0.5 * Math.sin(TAU * (t * 2.0 + star[:phase])))
    hex = star[:gold] ? "#f4d574" : "#f5edd6"
    square(star[:size]).colored(hex).opacity(twinkle * 0.88).move(right: star[:x], down: star[:y])
  end
  Studio.compose(*items)
end

def add_saguaro(scene, base_x, base_y, base_z, height:, color:, left_arm: nil, right_arm: nil, bloom_scale: 0.0)
  trunk_w = 0.56
  scene.box(base_x, base_y, base_z, width: trunk_w, height:, depth: trunk_w, color:, anchor: :bottom)

  if bloom_scale.positive?
    b_sz = 0.34 * bloom_scale
    scene.box(base_x, base_y + height + 0.02, base_z,
              width: b_sz, height: 0.24 * bloom_scale, depth: b_sz, color: BLOOM_CREAM, anchor: :bottom)
    scene.box(base_x, base_y + height + 0.28 * bloom_scale, base_z,
              width: b_sz * 0.45, height: 0.14 * bloom_scale, depth: b_sz * 0.45, color: BLOOM_GOLD, anchor: :bottom)
  end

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

def build_midnight_scene(t)
  theta = TAU * t
  yaw = 32.0 + 360.0 * t
  pitch = 21.0 + 3.0 * Math.sin(theta)
  camera = Studio::Voxel.camera(
    pitch:,
    yaw:,
    scale:  18.2,
    origin: [0.0, 58.0],
    light:  [-0.58, 0.58, 0.56]
  )

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.25,
    tint_amount:  0.16,
    tint_target:  SHADE_TARGET
  )

  scene.prism(0.0, -1.10, 0.0, radius: 5.55, height: 0.72, sides: 8, rotation_deg: 22.5,
                               color: BASE_DEEP, anchor: :bottom)
  scene.prism(0.0, -0.36, 0.0, radius: 5.05, height: 0.40, sides: 8, rotation_deg: 22.5,
                               color: SAND_FLOOR, anchor: :bottom)

  # Curved moonlit crescent ridge cradling the blooming saguaro grove.
  scene.box(-1.85, 0.06, -1.95, width: 2.65, height: 1.75, depth: 2.05, color: PEAK_SLATE, anchor: :bottom)
  scene.wedge(-1.85, 1.83, -1.95, width: 2.10, height: 1.85, depth: 1.55, facing: :pos_z,
                                  color: PEAK_MOON, anchor: :bottom)

  scene.box(0.45, 0.06, -2.55, width: 2.25, height: 2.85, depth: 1.75, color: PEAK_MOON, anchor: :bottom)
  scene.wedge(0.45, 2.93, -2.55, width: 1.75, height: 2.15, depth: 1.35, facing: :neg_x,
                                 color: PEAK_SLATE, anchor: :bottom)

  scene.box(2.40, 0.06, -1.55, width: 1.80, height: 1.55, depth: 1.95, color: PEAK_SLATE, anchor: :bottom)
  scene.wedge(2.40, 1.63, -1.55, width: 1.40, height: 1.25, depth: 1.55, facing: :pos_x,
                                 color: PEAK_MOON, anchor: :bottom)

  # Moonlit desert boulders.
  scene.box(-2.35, 0.06, 1.55, width: 1.10, height: 0.56, depth: 0.90, color: BOULDER, anchor: :bottom)
  scene.box(2.55, 0.06, 1.15, width: 1.00, height: 0.52, depth: 0.90, color: BOULDER, anchor: :bottom)

  # Gently opening pale cream night blossoms on the crown of the hero saguaro.
  bloom = 0.72 + 0.48 * (0.5 + 0.5 * Math.sin(theta * 2.0))
  add_saguaro(scene, 0.25, 0.06, 1.45, height: 4.55, color: SAGUARO_A,
                                       left_arm: [1.60, 1.65, 0.48], right_arm: [2.30, 1.80, 0.48], bloom_scale: bloom)
  add_saguaro(scene, -1.65, 0.06, 1.90, height: 3.10, color: SAGUARO_B,
                                        left_arm: [1.15, 1.25, 0.36], bloom_scale: bloom * 0.78)
  add_saguaro(scene, 2.10, 0.06, 0.25, height: 3.45, color: SAGUARO_B,
                                       right_arm: [1.45, 1.30, 0.38], bloom_scale: bloom * 0.85)

  scene.render(camera, sort: :aabb)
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
    glow = circle(82.0 * pulse).colored("#dfd9f0").opacity(0.10).move(right: -76.0, down: -96.0)
    Studio.compose(SKY_BACKDROP, glow, build_stars(t), build_midnight_scene(t))
  end
end
