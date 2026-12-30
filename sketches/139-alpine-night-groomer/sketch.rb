# frozen_string_literal: true

require_relative "../../lib/studio"

# 139 Night Skiing Groomer — Alpine Lift Press (4 of 4)
# Deep indigo night-skiing slope with ice-blue corduroy grooves, glowing steel
# floodlight towers, twinkling stars, and a red snowcat gliding across the run.

SEED         = 13_901
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#10162e"
SKY_BANDS = [
  "#101630",
  "#141b39",
  "#171f42",
  "#1c244a",
  "#212852",
  "#2a2e57",
  "#34345c"
].freeze

SNOW_NIGHT = { top: "#eaf0f7", lit: "#c4d4e8", shade: "#687d9e" }.freeze
GROOVE_ICE = { top: "#9ab5d6", lit: "#7b98bd", shade: "#465c7a" }.freeze
ROCK_NIGHT = { top: "#4f5973", lit: "#384057", shade: "#1d2233" }.freeze
PINE_NIGHT = { top: "#356159", lit: "#224542", shade: "#14292d" }.freeze
STEEL_POLE = { top: "#637087", lit: "#485469", shade: "#252c3d" }.freeze
CAT_RED    = { top: "#f55d54", lit: "#e8463e", shade: "#912628" }.freeze
CAT_CAB    = { top: "#8ce0f5", lit: "#4ab6db", shade: "#245d7a" }.freeze
TREAD_DK   = { top: "#3a3e4f", lit: "#262938", shade: "#141621" }.freeze
LAMP_GOLD  = "#ffe896"

CAMERA = Studio::Voxel.camera(
  pitch:  21.0,
  yaw:    26.0,
  scale:  18.0,
  origin: [0.0, 62.0],
  light:  [-0.45, 0.62, 0.64]
)

def build_star_field
  rng = ::Random.new(SEED)
  Array.new(30) do
    {
      x:     rng.rand(-168.0..168.0),
      y:     rng.rand(-168.0..28.0),
      size:  rng.rand(1.3..2.2),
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
  Studio.compose(*bands)
end

def build_stars_and_snow(t)
  stars = STARS.map do |star|
    twinkle = 0.40 + 0.60 * (0.5 + 0.5 * Math.sin(TAU * (t * 2.0 + star[:phase])))
    hex = star[:gold] ? "#f9da7d" : "#f5edd6"
    square(star[:size]).colored(hex).opacity(twinkle * 0.88).move(right: star[:x], down: star[:y])
  end

  flakes = Array.new(10) do |idx|
    u = (t * 2.0 + idx / 10.0) % 1.0
    fx = -160.0 + idx * 34.0 + Math.sin(u * TAU + idx) * 14.0
    fy = -165.0 + u * 330.0
    square(2.2).colored("#eef4ff").opacity(0.55).move(right: fx, down: fy)
  end

  Studio.compose(*stars, *flakes)
end

def build_slope_scene(t)
  pulse = 0.5 + 0.5 * Math.sin(TAU * t * 2.0)
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.16,
    tint_target:  SHADE_TARGET
  )

  # Steep rocky night slope base + snow deck.
  scene.slab(0.0, -0.78, 0.0, width: 8.8, depth: 7.2, height: 0.44, color: ROCK_NIGHT, anchor: :bottom)
  scene.slab(0.0, -0.32, 0.0, width: 8.4, depth: 6.8, height: 0.34, color: SNOW_NIGHT, anchor: :bottom)

  # Subtle corduroy groomer lines scoring the run.
  5.times do |idx|
    gz = -1.75 + idx * 0.90
    scene.slab(0.0, 0.04, gz, width: 7.6, depth: 0.28, height: 0.05, color: GROOVE_ICE, anchor: :bottom)
  end

  # Dark silhouetted alpine pines along the back edge.
  [[-3.25, -2.55, 1.25], [-1.35, -2.65, 0.95], [1.65, -2.55, 1.15], [3.15, -2.45, 1.35]].each do |px, pz, sc|
    scene.box(px, 0.04, pz, width: 1.05 * sc, height: 1.15 * sc, depth: 1.05 * sc, color: PINE_NIGHT, anchor: :bottom)
    scene.box(px, 1.21 * sc, pz, width: 0.65 * sc, height: 0.72 * sc, depth: 0.65 * sc,
                                 color: PINE_NIGHT, anchor: :bottom)
  end

  # Twin steel night-skiing floodlight towers casting warm pools.
  [-2.85, 2.85].each do |lx|
    scene.pillar(lx, 0.04, -1.65, height: 3.45, width: 0.18, depth: 0.18, color: STEEL_POLE, anchor: :bottom)
    scene.box(lx, 3.51, -1.65, width: 0.56, height: 0.30, depth: 0.36, color: LAMP_GOLD, anchor: :bottom)
    scene.billboard(lx, 3.66, -1.65, sort_bias: 3.0) do |sx, sy|
      outer = circle(26.0 + 4.0 * pulse).colored("#ffe285").opacity(0.14 + 0.06 * pulse)
      inner = circle(12.0 + 2.0 * pulse).colored("#ffe99a").opacity(0.28 + 0.10 * pulse)
      core = circle(4.8).colored("#fff7cc").opacity(0.95)
      Studio.compose(outer, inner, core).move(right: sx, down: sy)
    end
  end

  # Bright red snowcat groomer gliding smoothly back and forth across the lit corduroy!
  cat_x = 2.45 * Math.sin(TAU * t)
  scene.box(cat_x, 0.11, 0.45, width: 1.65, height: 0.32, depth: 1.08, color: TREAD_DK, anchor: :bottom)
  scene.box(cat_x, 0.45, 0.45, width: 1.38, height: 0.56, depth: 0.96, color: CAT_RED, anchor: :bottom)
  scene.box(cat_x + 0.18, 1.03, 0.45, width: 0.72, height: 0.42, depth: 0.80, color: CAT_CAB, anchor: :bottom)

  # Subtle headlamp cone ahead of snowcat movement direction.
  dir = Math.cos(TAU * t) >= 0.0 ? 1.0 : -1.0
  hx, hy = CAMERA.project(cat_x + dir * 0.95, 0.72, 0.45)
  headlamp = circle(10.0 + 2.0 * pulse).colored("#fff3b0").opacity(0.42).move(right: hx, down: hy)

  Studio.compose(scene.render(CAMERA, sort: :aabb), headlamp)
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
    Studio.compose(SKY_BACKDROP, build_stars_and_snow(t), build_slope_scene(t))
  end
end
