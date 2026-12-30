# frozen_string_literal: true

require_relative "../../lib/studio"

# 123 Hydroponic Dome Colony — Print 4 of 4 (Bright Turquoise Morning)
# Sunken sandstone desert terrace housing translucent stepped geodesic glass domes,
# cream concrete walkways, pastel-sage crop rows, and rippling aqua irrigation channels.

SEED         = 12_301
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

WIN_SIZE     = 260.0
FRAME_INK    = "#235356"
SEAL_TURQ    = "#2dbab5"
SHADE_TARGET = "#264952"

SKY_BANDS = [
  "#2ea8a8",
  "#47beba",
  "#6fd1cb",
  "#96ded6",
  "#bce9e1",
  "#dceee5",
  "#f7efe0"
].freeze

SAND_RIM    = { top: "#f0d9bc", lit: "#e8cca8", shade: "#a88d74" }.freeze
CLAY_WALL   = { top: "#df9e78", lit: "#d48f68", shade: "#8c5b48" }.freeze
EARTH_FLOOR = { top: "#d9b998", lit: "#c49f7d", shade: "#846755" }.freeze
WALK_CREAM  = { top: "#fcf9f2", lit: "#f0e9db", shade: "#b3a99a" }.freeze
CROP_SAGE   = { top: "#97b869", lit: "#7b9c4e", shade: "#4d6b38" }.freeze
CROP_MINT   = { top: "#b5d694", lit: "#9cc27c", shade: "#628655" }.freeze
PLANTER_COR = { top: "#f28e70", lit: "#e87a5b", shade: "#9e4b3d" }.freeze
DOME_FRAME  = { top: "#fffdf8", lit: "#efeae0", shade: "#a5b5b5" }.freeze
SOLAR_GOLD  = { top: "#ffe896", lit: "#f4ca4d", shade: "#b58d2e" }.freeze

CAMERA = Studio::Voxel.camera(
  pitch:  27.0,
  yaw:    36.0,
  scale:  18.8,
  origin: [0.0, 62.0],
  light:  [-0.58, 0.56, 0.68]
)

def build_sky_backdrop
  band_h = WIN_SIZE / SKY_BANDS.length + 1.0
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -WIN_SIZE * 0.5 + (idx + 0.5) * (WIN_SIZE / SKY_BANDS.length)
    rect(WIN_SIZE + 2.0, band_h).colored(hex).move(down: y)
  end

  sun_glow = circle(56.0).colored("#fff7e2").opacity(0.45).move(right: -76.0, down: -76.0)
  sun = circle(24.0).colored("#fff4cf").opacity(0.90).move(right: -76.0, down: -76.0)
  Studio.compose(*bands, sun_glow, sun)
end

def build_dome_seal(cx, cy, color)
  dome = Studio::Geometry.arch(14.0, 10.0).colored(color).move(down: 1.5)
  cut_a = Studio::Geometry.world_path([[-6.5, 2.0], [6.5, 2.0]]).outlined("#f5efe4", width: 1.1)
  cut_b = Studio::Geometry.world_path([[0.0, -3.5], [0.0, 5.5]]).outlined("#f5efe4", width: 0.9)
  Studio.compose(dome, cut_a, cut_b).move(right: cx, down: cy)
end

def build_mat_frame
  border = square(WIN_SIZE).outlined(FRAME_INK, width: 1.05).opacity(0.78)
  seal = build_dome_seal(118.0, 152.0, SEAL_TURQ)
  Studio.compose(border, seal)
end

def build_basin_and_crops(t)
  theta = TAU * t
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.25,
    tint_amount:  0.15,
    tint_target:  SHADE_TARGET
  )

  # Outer sandstone base and recessed earth floor.
  scene.slab(0.0, -0.92, 0.0, width: 7.8, depth: 7.8, height: 0.54, color: CLAY_WALL, anchor: :bottom)
  scene.slab(0.0, -0.36, 0.0, width: 7.4, depth: 7.4, height: 0.36, color: EARTH_FLOOR, anchor: :bottom)

  # Low sandstone perimeter retaining walls (framing sunken terrace).
  scene.box(0.0, 0.02, -3.45, width: 7.4, height: 0.56, depth: 0.48, color: SAND_RIM, anchor: :bottom)
  scene.box(-3.45, 0.02, 0.0, width: 0.48, height: 0.56, depth: 6.42, color: SAND_RIM, anchor: :bottom)
  scene.box(3.45, 0.02, 0.0, width: 0.48, height: 0.42, depth: 6.42, color: SAND_RIM, anchor: :bottom)
  scene.box(0.0, 0.02, 3.45, width: 7.4, height: 0.34, depth: 0.48, color: SAND_RIM, anchor: :bottom)

  # Cream concrete cross walkway.
  scene.slab(0.0, 0.02, 0.0, width: 6.4, depth: 0.88, height: 0.22, color: WALK_CREAM, anchor: :bottom)
  scene.slab(0.0, 0.02, 0.0, width: 0.88, depth: 6.4, height: 0.22, color: WALK_CREAM, anchor: :bottom)

  # Terraced hydroponic crop rows nestled in front-left & front-right quadrants.
  [-2.25, -1.45].each_with_index do |cz, idx|
    pal = idx.even? ? CROP_SAGE : CROP_MINT
    scene.box(-1.82, 0.02, -cz, width: 2.05, height: 0.36, depth: 0.52, color: pal, anchor: :bottom)
    scene.box(1.82, 0.02, -cz, width: 2.05, height: 0.36, depth: 0.52, color: idx.even? ? CROP_MINT : CROP_SAGE,
                               anchor: :bottom)
  end

  # Coral planter box on right-back terrace + primary dome garden base.
  scene.box(1.90, 0.02, -1.85, width: 1.95, height: 0.32, depth: 1.95, color: PLANTER_COR, anchor: :bottom)
  scene.box(1.90, 0.36, -1.85, width: 1.55, height: 0.28, depth: 1.55, color: CROP_MINT, anchor: :bottom)
  scene.box(-1.15, 0.02, -1.45, width: 2.85, height: 0.28, depth: 2.45, color: CROP_SAGE, anchor: :bottom)

  # Animated aqua irrigation tiles rippling slowly along the central channel.
  6.times do |idx|
    gx = -2.65 + idx * 1.06
    ripple = 0.5 + 0.5 * Math.sin(theta * 2.0 - idx * 0.85)
    water_hex = Studio::Color.lerp("#2ca9aa", "#8df2ea", ripple, space: :oklab)
    scene.slab(gx, 0.25, 0.0, width: 0.86, depth: 0.34, height: 0.08, color: water_hex, anchor: :bottom)
  end

  # Slender Googie solar dish tower tucked back-right.
  scene.pillar(2.65, 0.02, -2.55, height: 3.15, width: 0.16, depth: 0.16, color: DOME_FRAME, anchor: :bottom)
  dish_bob = 0.08 * Math.sin(theta)
  scene.box(2.65, 3.19 + dish_bob, -2.55, width: 0.72, height: 0.18, depth: 0.72, color: SOLAR_GOLD, anchor: :bottom)

  scene.render(CAMERA, sort: :aabb)
end

def build_translucent_domes(t)
  theta = TAU * t
  shimmer = 0.05 * Math.sin(theta * 2.0)
  scene = Studio::Voxel.scene(
    stroke:       "#eefcf9",
    stroke_width: 0.60,
    tint_amount:  0.08,
    tint_target:  SHADE_TARGET
  )

  # Primary stepped translucent turquoise geodesic dome (rendered atop crops so green shows through!).
  glass_a = { top: "#9cf2ed", lit: "#5fd8d3", shade: "#359fa3" }.freeze
  glass_b = { top: "#c2f7f3", lit: "#7ae3dd", shade: "#45b2b5" }.freeze

  scene.prism(-1.15, 0.32, -1.45, radius: 1.88, height: 0.76, sides: 8, color: glass_a,
                                  anchor: :bottom, opacity: 0.48 + shimmer)
  scene.prism(-1.15, 1.10, -1.45, radius: 1.40, height: 0.68, sides: 8, color: glass_b,
                                  anchor: :bottom, opacity: 0.44 + shimmer)
  scene.prism(-1.15, 1.80, -1.45, radius: 0.84, height: 0.48, sides: 8, color: glass_b,
                                  anchor: :bottom, opacity: 0.46 + shimmer)
  scene.prism(-1.15, 2.30, -1.45, radius: 0.42, height: 0.22, sides: 8, color: DOME_FRAME,
                                  anchor: :bottom, opacity: 0.92)

  # Two smaller companion glass domes in the foreground crop corners.
  [[-1.82, 1.85, 0.88], [1.90, -1.85, 0.98]].each do |dx, dz, rad|
    base_y = dx.positive? ? 0.66 : 0.40
    scene.prism(dx, base_y, dz, radius: rad, height: 0.48, sides: 8, color: glass_a,
                                anchor: :bottom, opacity: 0.46 + shimmer * 0.8)
    scene.prism(dx, base_y + 0.50, dz, radius: rad * 0.62, height: 0.36, sides: 8, color: glass_b,
                                       anchor: :bottom, opacity: 0.44 + shimmer * 0.8)
    scene.prism(dx, base_y + 0.88, dz, radius: rad * 0.28, height: 0.16, sides: 8, color: DOME_FRAME,
                                       anchor: :bottom, opacity: 0.90)
  end

  # Subtle rising morning mist puffs from main dome vent.
  sx, sy = CAMERA.project(-1.15, 2.65, -1.45)
  puffs = Array.new(3) do |idx|
    u = (t * 2.0 + idx / 3.0) % 1.0
    rise = u * 26.0
    drift = Math.sin(u * TAU) * 3.5
    op = Math.sin(u * Math::PI) * 0.42
    circle(3.0 + u * 4.2).colored("#f7f4eb").opacity(op).move(right: sx + drift, down: sy - rise)
  end

  Studio.compose(scene.render(CAMERA, sort: :aabb), *puffs)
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
    window_content = Studio.compose(SKY_BACKDROP, build_basin_and_crops(t), build_translucent_domes(t))
                       .clipped_by(WINDOW_CLIP)
    Studio.compose(window_content, MAT_FRAME)
  end
end
