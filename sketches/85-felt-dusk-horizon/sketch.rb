# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 8501
LOOP_SECONDS = 6.0

CREAM_BACKING = "#FFF9EC"
SHADOW_INK    = "#1B1033"

SKY_INDIGO    = "#2E3BFF"
SKY_PLUM      = "#A838C8"
SKY_CORAL     = "#FF4D6D"
SKY_APRICOT   = "#FFB703"
MOON_HALO     = "#FFE066"
MOON_BUTTER   = "#FFF7A8"
CLOUD_PLUM    = "#FF85B3"
CLOUD_ROSE    = "#FFF0C2"
CLOUD_APRICOT = "#FFE66D"
RIDGE_FAR     = "#7B2CBF"
RIDGE_NEAR    = "#1D2D6E"
LAKE_TEAL     = "#00B4C8"
LAKE_DEEP     = "#0077B6"
REFLECT_GOLD  = "#FFF275"
REFLECT_CORAL = "#FF5E7E"

def felt_mat(color, seed:, angle: 0.0, lighting: 0.0, edge_roughness: 0.34, tile_size: 92.0, intensity: 0.80)
  Studio::Materials.texture(
    :wool_felt,
    color:,
    blend:          :soft_light,
    tile_size:,
    angle:,
    lighting:,
    edge_roughness:,
    intensity:,
    seed:
  )
end

MAT_SKY_INDIGO    = felt_mat(SKY_INDIGO,    seed: 851, angle: -6.0,  edge_roughness: 0.34)
MAT_SKY_PLUM      = felt_mat(SKY_PLUM,      seed: 852, angle: 4.0,   edge_roughness: 0.36)
MAT_SKY_CORAL     = felt_mat(SKY_CORAL,     seed: 853, angle: -3.0,  edge_roughness: 0.36)
MAT_SKY_APRICOT   = felt_mat(SKY_APRICOT,   seed: 854, angle: 7.0,   edge_roughness: 0.34)
MAT_MOON_HALO     = felt_mat(MOON_HALO,     seed: 855, angle: 14.0,  edge_roughness: 0.40, intensity: 0.72)
MAT_MOON_BUTTER   = felt_mat(MOON_BUTTER,   seed: 856, angle: -11.0, lighting: 0.08, edge_roughness: 0.30,
                                            tile_size: 84.0)
MAT_CLOUD_PLUM    = felt_mat(CLOUD_PLUM,    seed: 857, angle: 12.0,  edge_roughness: 0.38, tile_size: 86.0)
MAT_CLOUD_ROSE    = felt_mat(CLOUD_ROSE,    seed: 858, angle: -10.0, edge_roughness: 0.38, tile_size: 86.0)
MAT_CLOUD_APRICOT = felt_mat(CLOUD_APRICOT, seed: 859, angle: 8.0,   edge_roughness: 0.36, tile_size: 86.0)
MAT_RIDGE_FAR     = felt_mat(RIDGE_FAR,     seed: 860, angle: -5.0,  edge_roughness: 0.34)
MAT_RIDGE_NEAR    = felt_mat(RIDGE_NEAR,    seed: 861, angle: 6.0,   edge_roughness: 0.34)
MAT_LAKE_TEAL     = felt_mat(LAKE_TEAL,     seed: 862, angle: -4.0,  edge_roughness: 0.34)
MAT_LAKE_DEEP     = felt_mat(LAKE_DEEP,     seed: 863, angle: 5.0,   edge_roughness: 0.34)
MAT_REFLECT_GOLD  = felt_mat(REFLECT_GOLD,  seed: 864, angle: -7.0,  edge_roughness: 0.26, tile_size: 76.0,
                                            intensity: 0.74)
MAT_REFLECT_CORAL = felt_mat(REFLECT_CORAL, seed: 865, angle: 9.0, edge_roughness: 0.26, tile_size: 76.0,
                                            intensity: 0.76)

FAR_RIDGE_POINTS = [
  [-200, 60], [-200, 14], [-145, -14], [-86, 12], [-22, -24],
  [44, 6], [108, -18], [168, 8], [200, 0], [200, 60]
].freeze

NEAR_RIDGE_POINTS = [
  [-200, 66], [-200, 30], [-132, 6], [-58, 32], [12, 2],
  [88, 28], [156, 8], [200, 26], [200, 66]
].freeze

CLOUD_SPECS = [
  { x0: -90.0,  y: -106.0, w: 72.0, h: 19.0, mat: MAT_CLOUD_PLUM,    op: 0.94, dir: 1.0 },
  { x0: 150.0,  y: -56.0,  w: 84.0, h: 22.0, mat: MAT_CLOUD_ROSE,    op: 0.96, dir: 1.0 },
  { x0: -190.0, y: -38.0,  w: 66.0, h: 18.0, mat: MAT_CLOUD_APRICOT, op: 0.92, dir: 1.0 }
].freeze

def build_sky_layer(stage)
  {
    indigo:  stage.ellipse(rx: 450, ry: 132, fill: MAT_SKY_INDIGO, opacity: 0.98),
    plum:    layered_ellipse(stage, rx: 460, ry: 120, mat: MAT_SKY_PLUM,    op: 0.98, shadow_dy: -2.0).move(right: 12,
                                                                                                            down: -72),
    coral:   layered_ellipse(stage, rx: 450, ry: 112, mat: MAT_SKY_CORAL,   op: 0.98, shadow_dy: -2.0),
    apricot: layered_ellipse(stage, rx: 440, ry: 98,  mat: MAT_SKY_APRICOT, op: 0.98, shadow_dy: -2.0).move(right: 6,
                                                                                                            down: 24)
  }
end

def layered_ellipse(stage, rx:, ry:, mat:, op: 0.98, shadow_dx: 0.0, shadow_dy: 2.2, shadow_op: 0.16)
  shadow = ellipse(rx, ry).colored(SHADOW_INK).opacity(shadow_op).move(right: shadow_dx, down: shadow_dy)
  cutout = stage.ellipse(rx:, ry:, fill: mat, opacity: op)
  Studio.compose(shadow, cutout)
end

def build_cloud_cutout(stage, spec)
  w = spec[:w]
  h = spec[:h]
  puffs = [
    [0.0, 0.0, w, h],
    [-w * 0.32, 4.0, w * 0.65, h * 0.85],
    [w * 0.36, 3.0, w * 0.55, h * 0.78]
  ]

  shadow = Studio.compose(
    *puffs.map do |px, py, pw, ph|
      ellipse(pw, ph).colored(SHADOW_INK).opacity(0.16).move(right: px + 1.0, down: py + 2.4)
    end
  )
  cutout = stage.with_material(spec[:mat], opacity: spec[:op]) do |g|
    puffs.each { |px, py, pw, ph| g.ellipse(rx: pw, ry: ph, cx: px, cy: py) }
  end

  Studio.compose(shadow, cutout)
end

def build_mountains(stage)
  far_shadow = Studio::Geometry.world_path(FAR_RIDGE_POINTS, smooth: true, closed: true)
                 .colored(SHADOW_INK).opacity(0.18).move(down: -2.0)
  far_felt = stage.path(points: FAR_RIDGE_POINTS, smooth: true, closed: true, fill: MAT_RIDGE_FAR, opacity: 0.98)

  near_shadow = Studio::Geometry.world_path(NEAR_RIDGE_POINTS, smooth: true, closed: true)
                  .colored(SHADOW_INK).opacity(0.22).move(down: -2.2)
  near_felt = stage.path(points: NEAR_RIDGE_POINTS, smooth: true, closed: true, fill: MAT_RIDGE_NEAR, opacity: 1.0)

  Studio.compose(far_shadow, far_felt, near_shadow, near_felt)
end

def build_lake_base(stage)
  teal = layered_ellipse(stage, rx: 470, ry: 165, mat: MAT_LAKE_TEAL, op: 0.98, shadow_dy: -2.2, shadow_op: 0.20)
           .move(down: 118)
  deep = layered_ellipse(stage, rx: 440, ry: 126, mat: MAT_LAKE_DEEP, op: 0.98, shadow_dy: -2.0, shadow_op: 0.18)
           .move(right: -12, down: 148)
  Studio.compose(teal, deep)
end

def build_reflections(stage, theta)
  (0..6).map do |idx|
    u = idx / 6.0
    y = 66.0 + idx * 14.5
    w = 56.0 - idx * 5.0 + 6.0 * Math.sin(theta * 2.0 + idx * 0.9)
    h = 6.5 - u * 1.5
    dx = 62.0 + 7.5 * Math.sin(theta + idx * 1.1)
    mat = idx.even? ? MAT_REFLECT_GOLD : MAT_REFLECT_CORAL
    op = 0.90 - u * 0.30

    pill_shape = Studio::Geometry.pill(w, h)
    shadow = pill_shape.colored(SHADOW_INK).opacity(0.16 * op).move(right: dx + 0.6, down: y + 1.4)
    felt_pill = stage.with_material(mat, opacity: op) { pill_shape }.move(right: dx, down: y)
    Studio.compose(shadow, felt_pill)
  end
end

Studio.sketch(
  preset:   :square,
  on:       CREAM_BACKING,
  seed:     SEED,
  controls: false
) do |stage|
  sky = build_sky_layer(stage)
  moon_shadow = circle(23.0).colored(SHADOW_INK).opacity(0.18).move(right: 1.0, down: 2.2)
  moon_felt = stage.circle(r: 23.0, fill: MAT_MOON_BUTTER, opacity: 0.98)
  moon_unit = Studio.compose(moon_shadow, moon_felt)

  cloud_units = CLOUD_SPECS.map { |spec| [spec, build_cloud_cutout(stage, spec)] }
  mountains = build_mountains(stage)
  lake_base = build_lake_base(stage)
  span = 520.0

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    theta = Studio::Ease::TAU * t
    breath = Math.sin(theta)

    sky_frame = Studio.compose(
      sky[:indigo].move(right: -8, down: -136 + 3 * breath),
      sky[:plum],
      sky[:coral].move(right: -10, down: -18 + 3 * Math.cos(theta)),
      sky[:apricot]
    )

    moon_y = -94.0 + 3.5 * breath
    halo = stage.circle(r: 42.0 + 4.0 * breath, cx: 62.0, cy: moon_y, fill: MAT_MOON_HALO, opacity: 0.42)
    moon = moon_unit.move(right: 62.0, down: moon_y)

    clouds = cloud_units.map do |spec, unit|
      x = ((spec[:x0] + 260.0 + t * span * spec[:dir]) % span) - 260.0
      unit.move(right: x, down: spec[:y])
    end

    reflections = build_reflections(stage, theta)

    Studio.compose(
      sky_frame,
      halo,
      moon,
      *clouds,
      mountains,
      lake_base,
      *reflections
    )
  end
end
