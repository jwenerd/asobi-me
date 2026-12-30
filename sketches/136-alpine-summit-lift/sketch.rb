# frozen_string_literal: true

require_relative "../../lib/studio"

# 136 Summit Express Gondola — Alpine Lift Press (1 of 4)
# Steep voxel snowy peak, steel lift towers, diagonal cable carrying vintage
# red and mustard gondola cabins past frosted pines to a summit patrol hut.

SEED         = 13_601
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#2e4461"
SKY_BANDS = [
  "#2b7ec4",
  "#4493d1",
  "#5ca3dc",
  "#7dbbe5",
  "#9cd0ee",
  "#cce5f4",
  "#eef5f9"
].freeze

SNOW_TOP    = { top: "#ffffff", lit: "#eef6fc", shade: "#a8c1db" }.freeze
ROCK_CLIFF  = { top: "#6e7f91", lit: "#526273", shade: "#2f3a4a" }.freeze
PINE_DARK   = { top: "#487c65", lit: "#2f614f", shade: "#1b3a36" }.freeze
PINE_FROST  = { top: "#eef6fc", lit: "#b9d4df", shade: "#6f8fa0" }.freeze
HUT_TIMBER  = { top: "#9e6b48", lit: "#7d5138", shade: "#4a2e26" }.freeze
ROOF_RED    = { top: "#ee5a52", lit: "#d9433d", shade: "#8c282a" }.freeze
STEEL_TOWER = { top: "#8291a0", lit: "#5c6b7a", shade: "#333d4a" }.freeze
CABIN_RED   = { top: "#f26157", lit: "#d9433d", shade: "#8a282b" }.freeze
CABIN_GOLD  = { top: "#ffdc6b", lit: "#f0bc3c", shade: "#a67920" }.freeze
TRUNK_BARK  = { top: "#73523c", lit: "#543b2e", shade: "#33231e" }.freeze

CAMERA = Studio::Voxel.camera(
  pitch:  20.0,
  yaw:    24.0,
  scale:  17.8,
  origin: [0.0, 62.0],
  light:  [-0.55, 0.68, 0.48]
)

CABLE_A = [-3.35, 1.85, 2.05].freeze
CABLE_B = [1.85, 6.25, -1.55].freeze

def build_sky_backdrop
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  halo = circle(52.0).colored("#fff9e6").opacity(0.32).move(right: -92.0, down: -102.0)
  sun = circle(26.0).colored("#fff4cc").opacity(0.95).move(right: -92.0, down: -102.0)
  Studio.compose(*bands, halo, sun)
end

def add_pine(scene, tx, ty, tz, scale: 1.0)
  scene.pillar(tx, ty, tz, height: 0.65 * scale, width: 0.24 * scale, depth: 0.24 * scale,
                           color: TRUNK_BARK, anchor: :bottom)
  scene.box(tx, ty + 0.67 * scale, tz, width: 1.10 * scale, height: 0.85 * scale, depth: 1.10 * scale,
                                       color: PINE_DARK, anchor: :bottom)
  scene.box(tx, ty + 1.54 * scale, tz, width: 0.78 * scale, height: 0.65 * scale, depth: 0.78 * scale,
                                       color: PINE_DARK, anchor: :bottom)
  scene.box(tx, ty + 2.21 * scale, tz, width: 0.48 * scale, height: 0.34 * scale, depth: 0.48 * scale,
                                       color: PINE_FROST, anchor: :bottom)
end

def build_static_mountain
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.14,
    tint_target:  SHADE_TARGET
  )

  # Steep rocky alpine base slab + stepped ski slope.
  scene.slab(0.0, -0.78, 0.0, width: 8.8, depth: 7.4, height: 0.46, color: ROCK_CLIFF, anchor: :bottom)
  scene.slab(0.0, -0.30, 0.0, width: 8.4, depth: 7.0, height: 0.34, color: SNOW_TOP, anchor: :bottom)

  # Rising diagonal snow peak toward back-right.
  scene.box(1.55, 0.06, -1.35, width: 5.0, height: 2.20, depth: 4.1, color: ROCK_CLIFF, anchor: :bottom)
  scene.wedge(1.55, 2.28, -1.35, width: 4.8, height: 2.35, depth: 3.9, facing: :neg_x,
                                 color: SNOW_TOP, anchor: :bottom)
  scene.box(2.75, 2.28, -1.35, width: 2.15, height: 2.40, depth: 3.6, color: SNOW_TOP, anchor: :bottom)

  # Tiny summit ski-patrol hut perched high on the peak.
  scene.box(2.75, 4.70, -1.45, width: 1.50, height: 1.05, depth: 1.40, color: HUT_TIMBER, anchor: :bottom)
  scene.wedge(2.75, 5.77, -1.82, width: 1.68, height: 0.68, depth: 0.78, facing: :neg_z,
                                 color: ROOF_RED, anchor: :bottom)
  scene.wedge(2.75, 5.77, -1.04, width: 1.68, height: 0.68, depth: 0.78, facing: :pos_z,
                                 color: ROOF_RED, anchor: :bottom)

  # Steel lift towers anchoring cable at base and peak.
  scene.pillar(-3.35, 0.06, 2.05, height: 1.85, width: 0.24, depth: 0.24, color: STEEL_TOWER, anchor: :bottom)
  scene.pillar(1.85, 4.70, -1.55, height: 1.65, width: 0.24, depth: 0.24, color: STEEL_TOWER, anchor: :bottom)

  # Frosted spruce trees lining the ski slope.
  add_pine(scene, -2.15, 0.06, 0.85, scale: 1.05)
  add_pine(scene, -0.85, 0.06, 2.25, scale: 0.85)
  add_pine(scene, 2.65, 0.06, 2.10, scale: 0.95)
  add_pine(scene, -2.85, 0.06, -1.85, scale: 1.15)

  scene.render(CAMERA, sort: :aabb)
end

def build_cable_and_cabins(t)
  pt0 = CAMERA.project(*CABLE_A)
  pt1 = CAMERA.project(*CABLE_B)
  cable = Studio::Geometry.world_path([pt0, pt1]).outlined("#2c3847", width: 1.5)

  scene = Studio::Voxel.scene(stroke: :tinted, stroke_width: 0.22, tint_amount: 0.14, tint_target: SHADE_TARGET)
  3.times do |idx|
    u = (t + idx / 3.0) % 1.0
    # Triangle ping-pong? Better: seamless loop moving smoothly up and returning gently.
    s = 0.5 - 0.5 * Math.cos(u * TAU)
    gx = Studio::Ease.lerp(CABLE_A[0], CABLE_B[0], s)
    gy = Studio::Ease.lerp(CABLE_A[1], CABLE_B[1], s)
    gz = Studio::Ease.lerp(CABLE_A[2], CABLE_B[2], s)
    pal = idx.even? ? CABIN_RED : CABIN_GOLD
    scene.pillar(gx, gy - 0.34, gz, height: 0.32, width: 0.08, depth: 0.08, color: STEEL_TOWER, anchor: :bottom)
    scene.box(gx, gy - 1.08, gz, width: 0.72, height: 0.72, depth: 0.62, color: pal, anchor: :bottom)
  end

  drift = 28.0 * Math.sin(TAU * t)
  c1 = Studio::Geometry.pill(84.0, 13.0).colored("#ffffff").opacity(0.68).move(right: 68.0 - drift, down: -102.0)

  flakes = Array.new(8) do |idx|
    u = (t * 2.0 + idx / 8.0) % 1.0
    fx = -150.0 + idx * 42.0 + Math.sin(u * TAU + idx) * 14.0
    fy = -165.0 + u * 330.0
    square(2.4).colored("#ffffff").opacity(0.75).move(right: fx, down: fy)
  end

  Studio.compose(c1, cable, scene.render(CAMERA, sort: :aabb), *flakes)
end

SKY_BACKDROP  = build_sky_backdrop
STATIC_MTN    = build_static_mountain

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
    Studio.compose(SKY_BACKDROP, STATIC_MTN, build_cable_and_cabins(t))
  end
end
