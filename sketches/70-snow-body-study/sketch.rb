# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 7001
LOOP_SECONDS = 4.0

ARCTIC_SKY   = "#16263B"
MOON_COLOR   = "#F5EEDB"
STAR_COLOR   = "#D8ECFF"
PINE_DARK    = "#1F3C54"
PINE_MID     = "#2A4F6B"
STROKE_ICE   = "#8AB2D8"

ICE_PEAKS = Studio::Materials.texture(
  :ice_crystal,
  color:     "#5A88B4",
  blend:     :overlay,
  tile_size: 115.0,
  intensity: 0.85,
  seed:      705
)

FROST_MID_DRIFT = Studio::Materials.texture(
  :frost_snow_ice,
  color:     "#B6D4EE",
  blend:     :soft_light,
  tile_size: 130.0,
  intensity: 0.82,
  seed:      703
)

POWDER_FORE_DRIFT = Studio::Materials.texture(
  :snow_powder,
  color:     "#E3F0FA",
  blend:     :multiply,
  tile_size: 145.0,
  intensity: 0.82,
  seed:      704
)

POWDER_CAP = Studio::Materials.texture(
  :snow_powder,
  color:     "#F1F7FD",
  blend:     :multiply,
  tile_size: 110.0,
  intensity: 0.72,
  seed:      706
)

SNOW_MOUND = Studio::Materials.snow(
  color:           "#F3F8FC",
  tint:            "#95BBE2",
  sparkle_density: 0.70,
  edge_roughness:  0.22,
  boil_fps:        4,
  intensity:       0.88,
  seed:            701
)

SNOW_FLAKES = Studio::Materials.snow(
  color:           "#F8FBFF",
  tint:            "#9CC4EA",
  sparkle_density: 0.25,
  edge_roughness:  0.10,
  quality:         :light,
  seed:            702
)

def build_stars(stage)
  rng = stage.rng(:arctic_stars)
  Array.new(18) do
    sx = -165.0 + rng.rand * 330.0
    sy = -168.0 + rng.rand * 150.0
    sr = 0.9 + rng.rand * 1.4
    op = 0.35 + rng.rand * 0.55
    circle(sr).colored(STAR_COLOR).opacity(op).move(right: sx, down: sy)
  end
end

def build_pine(stage, cx, cy, scale_f, color, tilt_deg)
  tiers = [
    { top: -64.0, base: -22.0, half_w: 22.0 },
    { top: -38.0, base: 14.0,  half_w: 32.0 },
    { top: -8.0,  base: 46.0,  half_w: 42.0 }
  ]
  tree_parts = tiers.map do |tier|
    pts = [
      [0.0, tier[:top] * scale_f],
      [tier[:half_w] * scale_f, tier[:base] * scale_f],
      [-tier[:half_w] * scale_f, tier[:base] * scale_f]
    ]
    Studio::Geometry.world_path(pts, closed: true).colored(color)
  end

  cap_pts = [
    [0.0, -64.0 * scale_f],
    [13.0 * scale_f, -39.0 * scale_f],
    [4.0 * scale_f, -43.0 * scale_f],
    [-2.0 * scale_f, -37.0 * scale_f],
    [-12.0 * scale_f, -40.0 * scale_f]
  ]
  cap = stage.path(points: cap_pts, closed: true, fill: POWDER_CAP)
  trunk = rect(9.0 * scale_f, 20.0 * scale_f).colored("#162838").move(down: 54.0 * scale_f)

  Studio.compose(trunk, *tree_parts, cap).rotate(tilt_deg).move(right: cx, down: cy)
end

def build_flakes(stage, t, sec)
  rng = stage.rng(:snowflakes)
  Array.new(16) do |idx|
    x0 = -165.0 + rng.rand * 330.0
    y0 = -170.0 + rng.rand * 340.0
    r = 2.8 + rng.rand * 3.4
    speed_mult = 1 + (idx % 2)
    y = ((y0 + 180.0 + t * 360.0 * speed_mult) % 360.0) - 180.0
    x = x0 + Math.sin(Studio::Ease::TAU * (t + idx * 0.13)) * 12.0
    stage.circle(cx: x, cy: y, r:, fill: SNOW_FLAKES, time: sec, opacity: 0.78)
  end
end

Studio.sketch(
  preset:   :square,
  on:       ARCTIC_SKY,
  seed:     SEED,
  controls: false
) do |stage|
  stars = build_stars(stage)
  moon = circle(22.0).colored(MOON_COLOR).move(left: 112.0, up: 118.0)
  moon_cut = circle(19.0).colored(ARCTIC_SKY).move(left: 103.0, up: 122.0)

  mountain_left = stage.polygon(
    points: [[-190.0, 76.0], [-74.0, -78.0], [52.0, 76.0]],
    fill:   ICE_PEAKS
  )
  mountain_right = stage.polygon(
    points: [[-24.0, 78.0], [88.0, -94.0], [198.0, 78.0]],
    fill:   ICE_PEAKS
  )

  cap_left = stage.path(
    points: [[-74.0, -78.0], [-30.0, -20.0], [-56.0, -28.0], [-76.0, -16.0], [-116.0, -22.0]],
    closed: true,
    fill:   POWDER_CAP
  )
  cap_right = stage.path(
    points: [[88.0, -94.0], [134.0, -26.0], [108.0, -36.0], [84.0, -20.0], [44.0, -28.0]],
    closed: true,
    fill:   POWDER_CAP
  )

  drift_mid = stage.path(
    points: [[-190.0, 68.0], [-65.0, 32.0], [65.0, 56.0], [190.0, 38.0], [190.0, 190.0], [-190.0, 190.0]],
    smooth: true,
    closed: true,
    fill:   FROST_MID_DRIFT
  )

  drift_fore = stage.path(
    points: [[-190.0, 102.0], [-40.0, 76.0], [95.0, 96.0], [190.0, 82.0], [190.0, 190.0], [-190.0, 190.0]],
    smooth: true,
    closed: true,
    fill:   POWDER_FORE_DRIFT
  )

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    theta = Studio::Ease::TAU * t

    pine_a = build_pine(stage, -110.0, 58.0, 0.92, PINE_MID, Math.sin(theta) * 2.4)
    pine_b = build_pine(stage, 114.0,  64.0, 0.80, PINE_DARK, Math.sin(theta + 1.4) * 2.6)

    # Compound foreground snowbank merging overlapping snow mounds seamlessly
    snow_bank = stage.with_material(SNOW_MOUND, stroke_mode: :separate, time: sec) do |g|
      g.ellipse(cx: -95.0, cy: 158.0, rx: 118.0, ry: 44.0, stroke: STROKE_ICE, stroke_width: 1.6)
      g.ellipse(cx: 10.0,  cy: 164.0, rx: 106.0, ry: 38.0, stroke: STROKE_ICE, stroke_width: 1.6)
      g.ellipse(cx: 115.0, cy: 156.0, rx: 112.0, ry: 46.0, stroke: STROKE_ICE, stroke_width: 1.6)
    end

    flakes = build_flakes(stage, t, sec)
    Studio.compose(
      *stars, moon, moon_cut,
      mountain_left, mountain_right, cap_left, cap_right,
      drift_mid, pine_a, pine_b, drift_fore, snow_bank, *flakes
    )
  end
end
