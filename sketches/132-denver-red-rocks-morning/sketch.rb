# frozen_string_literal: true

require_relative "../../lib/studio"

# 132 Red Rocks First Light — Denver, CO (1 of 4)
# Locked 3/4 voxel amphitheatre framed by towering angled crimson-sandstone
# monoliths, stepped seating tiers, foothills pines, and rose-apricot sunrise.

SEED         = 13_201
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#2b1c2c"
SKY_BANDS = [
  "#3e3860",
  "#5a446c",
  "#7a5376",
  "#a66872",
  "#cf7a6e",
  "#eb9e7c",
  "#f8cc9c"
].freeze

ROCK_DARK  = { top: "#c75946", lit: "#a64236", shade: "#572228" }.freeze
ROCK_LIT   = { top: "#e37e58", lit: "#cc6245", shade: "#6e2e2c" }.freeze
STEP_WOOD  = { top: "#e0c29e", lit: "#c7a484", shade: "#7d6052" }.freeze
STAGE_DK   = { top: "#6e5c5a", lit: "#544545", shade: "#2f2529" }.freeze
BASE_EARTH = { top: "#9e5340", lit: "#7e3d32", shade: "#421f22" }.freeze
PINE_DARK  = { top: "#4f7a5e", lit: "#355746", shade: "#1f3530" }.freeze
PINE_MID   = { top: "#628f6c", lit: "#446b53", shade: "#284239" }.freeze

CAMERA = Studio::Voxel.camera(
  pitch:  22.0,
  yaw:    24.0,
  scale:  17.6,
  origin: [0.0, 62.0],
  light:  [0.58, 0.48, 0.65]
)

def build_sky_backdrop
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  halo_a = circle(92.0).colored("#f7a47c").opacity(0.28).move(right: 52.0, down: 24.0)
  halo_b = circle(68.0).colored("#fcd096").opacity(0.36).move(right: 52.0, down: 24.0)
  sun = circle(42.0).colored("#fff0b8").opacity(0.92).move(right: 52.0, down: 24.0)
  Studio.compose(*bands, halo_a, halo_b, sun)
end

def build_static_scene
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.16,
    tint_target:  SHADE_TARGET
  )

  # Foothills slab base.
  scene.slab(0.0, -0.78, 0.0, width: 8.6, depth: 7.4, height: 0.44, color: BASE_EARTH, anchor: :bottom)
  scene.slab(0.0, -0.32, 0.0, width: 8.2, depth: 7.0, height: 0.34, color: ROCK_DARK, anchor: :bottom)

  # Stepped amphitheatre rows rising toward the rear.
  5.times do |idx|
    row_z = -2.35 + idx * 0.88
    row_h = 2.05 - idx * 0.36
    row_w = 4.20 + idx * 0.14
    scene.box(0.0, 0.04, row_z, width: row_w, height: row_h, depth: 0.82, color: STEP_WOOD, anchor: :bottom)
  end

  # Front stage deck.
  scene.box(0.0, 0.04, 2.25, width: 4.5, height: 0.42, depth: 1.35, color: STAGE_DK, anchor: :bottom)

  # Towering angled crimson sandstone monoliths (Creation Rock & Ship Rock).
  scene.box(-2.95, 0.04, -0.35, width: 1.85, height: 3.15, depth: 5.4, color: ROCK_DARK, anchor: :bottom)
  scene.wedge(-2.95, 3.21, -0.35, width: 1.65, height: 2.35, depth: 4.6, facing: :pos_x,
                                  color: ROCK_LIT, anchor: :bottom)

  scene.box(2.95, 0.04, -0.55, width: 1.85, height: 2.75, depth: 5.0, color: ROCK_LIT, anchor: :bottom)
  scene.wedge(2.95, 2.81, -0.55, width: 1.65, height: 2.05, depth: 4.2, facing: :neg_x,
                                 color: ROCK_DARK, anchor: :bottom)

  # Foothills evergreen pine tufts along ledges.
  [[-3.15, 2.65, 1.35], [3.10, 2.35, 1.15], [-2.15, 2.75, 0.85]].each do |px, pz, ph|
    scene.box(px, 0.04, pz, width: 0.68, height: ph, depth: 0.68, color: PINE_DARK, anchor: :bottom)
    scene.box(px, 0.06 + ph, pz, width: 0.44, height: ph * 0.55, depth: 0.44, color: PINE_MID, anchor: :bottom)
  end

  scene.render(CAMERA, sort: :aabb)
end

def build_motion(t)
  drift = 28.0 * Math.sin(TAU * t)
  c1 = Studio::Geometry.pill(88.0, 11.0).colored("#fbd7bd").opacity(0.46).move(right: -72.0 + drift, down: -96.0)
  c2 = Studio::Geometry.pill(62.0, 8.0).colored("#f5bba6").opacity(0.38).move(right: 68.0 - drift * 0.8, down: -74.0)

  # Soft warm stage-edge lights fading gently into morning.
  pulse = 0.5 + 0.5 * Math.sin(TAU * t * 2.0)
  lights = [-1.5, 0.0, 1.5].map do |lx|
    sx, sy = CAMERA.project(lx, 0.48, 2.85)
    circle(3.8 + 1.4 * pulse).colored("#ffe69c").opacity(0.36 + 0.25 * pulse).move(right: sx, down: sy)
  end

  Studio.compose(c1, c2, *lights)
end

SKY_BACKDROP = build_sky_backdrop
STATIC_SCENE = build_static_scene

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
    glow = circle(98.0 * pulse).colored("#ffe0a8").opacity(0.10).move(right: 52.0, down: 24.0)
    Studio.compose(SKY_BACKDROP, glow, STATIC_SCENE, build_motion(t))
  end
end
