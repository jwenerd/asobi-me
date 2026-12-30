# frozen_string_literal: true

require_relative "../../lib/studio"

# 130 Granville Inn Golden Dusk — Granville, OH (3 of 4)
# Locked 3/4 voxel Tudor Revival manor inspired by The Granville Inn (1924) in
# local Bryn Du sandstone with half-timbered gables, amber windows, and autumn maples.

SEED         = 13_001
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#2b1c26"
SKY_BANDS = [
  "#4b345c",
  "#6c4160",
  "#8d4e62",
  "#b5615c",
  "#d47458",
  "#f0a45e",
  "#f7ce7a"
].freeze

SANDSTONE   = { top: "#e5c89e", lit: "#d6b286", shade: "#8c6e56" }.freeze
WALNUT_TRIM = { top: "#694a3c", lit: "#4d362c", shade: "#2c1f1e" }.freeze
MOSS_SLATE  = { top: "#5f6e78", lit: "#43515c", shade: "#27303b" }.freeze
BRICK_WALK  = { top: "#c26c52", lit: "#a85642", shade: "#6b332e" }.freeze
LAWN_DUSK   = { top: "#7d9658", lit: "#617848", shade: "#3c4d35" }.freeze
CHIMNEY_STN = { top: "#c99f77", lit: "#a87d5e", shade: "#61453a" }.freeze
MAPLE_ORNG  = { top: "#f08242", lit: "#db6334", shade: "#8c3526" }.freeze
MAPLE_GOLD  = { top: "#f7c44c", lit: "#e8a836", shade: "#9c6626" }.freeze
AMBER_WIN   = "#f9d66e"

CAMERA = Studio::Voxel.camera(
  pitch:  22.0,
  yaw:    32.0,
  scale:  17.6,
  origin: [0.0, 62.0],
  light:  [-0.64, 0.44, 0.62]
)

def build_sky_backdrop
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  halo = circle(86.0).colored("#f5b668").opacity(0.32).move(right: 68.0, down: 18.0)
  sun = circle(48.0).colored("#ffe38e").opacity(0.88).move(right: 68.0, down: 18.0)
  Studio.compose(*bands, halo, sun)
end

def add_granville_inn(scene, window_hex)
  # Ground lawn & brick sidewalk.
  scene.slab(0.0, -0.78, 0.0, width: 8.6, depth: 7.4, height: 0.44, color: SANDSTONE, anchor: :bottom)
  scene.slab(0.0, -0.32, -0.60, width: 8.2, depth: 5.8, height: 0.32, color: LAWN_DUSK, anchor: :bottom)
  scene.slab(0.0, -0.32, 2.90, width: 8.2, depth: 1.25, height: 0.32, color: BRICK_WALK, anchor: :bottom)

  # Main Tudor sandstone manor + projecting front gable wing.
  scene.box(-0.20, 0.02, -0.85, width: 5.4, height: 3.10, depth: 3.2, color: SANDSTONE, anchor: :bottom)
  scene.box(-1.55, 0.02, 1.05, width: 2.1, height: 3.10, depth: 1.4, color: SANDSTONE, anchor: :bottom)

  # Dark walnut half-timbering bands on facade.
  scene.box(-1.55, 1.65, 1.77, width: 2.14, height: 0.16, depth: 0.06, color: WALNUT_TRIM, anchor: :bottom)
  scene.box(-1.55, 3.00, 1.77, width: 2.14, height: 0.16, depth: 0.06, color: WALNUT_TRIM, anchor: :bottom)

  # Warm glowing amber casement windows.
  [-0.25, 0.25].each do |u_pos|
    scene.box_decal(-1.55, 1.57, 1.05, width: 2.1, height: 3.10, depth: 1.4, face: :front,
                                       center_u: u_pos, center_v: 0.24, span_u: 0.24, span_v: 0.22,
                                       color: window_hex, offset: 0.02, sort_bias: 0.06)
  end
  [0.05, 0.30].each do |u_pos|
    scene.box_decal(-0.20, 1.57, -0.85, width: 5.4, height: 3.10, depth: 3.2, face: :front,
                                        center_u: u_pos, center_v: 0.20, span_u: 0.14, span_v: 0.22,
                                        color: window_hex, offset: 0.02, sort_bias: 0.06)
    scene.box_decal(-0.20, 1.57, -0.85, width: 5.4, height: 3.10, depth: 3.2, face: :front,
                                        center_u: u_pos, center_v: -0.22, span_u: 0.14, span_v: 0.24,
                                        color: window_hex, offset: 0.02, sort_bias: 0.06)
  end

  # Steep mossy slate Tudor pitched roofs + front gable.
  scene.wedge(-0.20, 3.14, -1.66, width: 5.65, height: 1.85, depth: 1.66, facing: :neg_z,
                                  color: MOSS_SLATE, anchor: :bottom)
  scene.wedge(-0.20, 3.14, 0.02, width: 5.65, height: 1.85, depth: 1.66, facing: :pos_z,
                                 color: MOSS_SLATE, anchor: :bottom)
  scene.wedge(-2.08, 3.14, 1.05, width: 1.06, height: 1.35, depth: 1.50, facing: :neg_x,
                                 color: MOSS_SLATE, anchor: :bottom)
  scene.wedge(-1.02, 3.14, 1.05, width: 1.06, height: 1.35, depth: 1.50, facing: :pos_x,
                                 color: MOSS_SLATE, anchor: :bottom)

  # Tall sandstone English manor chimney.
  scene.box(1.90, 5.01, -0.85, width: 0.68, height: 1.25, depth: 0.68, color: CHIMNEY_STN, anchor: :bottom)

  # Fiery autumn maples flanking the manor.
  scene.pillar(-3.25, 0.02, 1.45, height: 1.15, width: 0.34, depth: 0.34, color: WALNUT_TRIM, anchor: :bottom)
  scene.box(-3.25, 1.19, 1.45, width: 1.45, height: 1.55, depth: 1.45, color: MAPLE_ORNG, anchor: :bottom)
  scene.box(-3.25, 2.76, 1.45, width: 0.95, height: 0.72, depth: 0.95, color: MAPLE_GOLD, anchor: :bottom)

  scene.pillar(3.15, 0.02, 0.45, height: 1.25, width: 0.34, depth: 0.34, color: WALNUT_TRIM, anchor: :bottom)
  scene.box(3.15, 1.29, 0.45, width: 1.55, height: 1.65, depth: 1.55, color: MAPLE_GOLD, anchor: :bottom)
  scene.box(3.15, 2.96, 0.45, width: 1.00, height: 0.78, depth: 1.00, color: MAPLE_ORNG, anchor: :bottom)
end

def build_inn_scene(t)
  warmth = 0.5 + 0.5 * Math.sin(TAU * t * 2.0)
  win_hex = Studio::Color.lerp("#f2be4c", "#fff09c", warmth * 0.5, space: :oklab)
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.16,
    tint_target:  SHADE_TARGET
  )
  add_granville_inn(scene, win_hex)
  scene.render(CAMERA, sort: :aabb)
end

def build_smoke_and_leaves(t)
  sx, sy = CAMERA.project(1.90, 6.45, -0.85)
  puffs = Array.new(4) do |idx|
    u = (t + idx * 0.25) % 1.0
    rise = u * 48.0
    drift = Math.sin(u * TAU) * 8.0 + u * 14.0
    op = Math.sin(u * Math::PI) * 0.46
    circle(3.8 + u * 6.2).colored("#f7ecdc").opacity(op).move(right: sx + drift, down: sy - rise)
  end

  leaves = Array.new(6) do |idx|
    u = (t + idx / 6.0) % 1.0
    lx = -115.0 + idx * 44.0 + Math.sin(u * TAU * 2.0 + idx) * 16.0
    ly = -38.0 + u * 162.0
    op = Math.sin(u * Math::PI) * 0.85
    square(3.4).colored(idx.even? ? "#db6334" : "#f7c44c").opacity(op).rotate(u * 210.0)
      .move(right: lx, down: ly)
  end

  Studio.compose(*puffs, *leaves)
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
    Studio.compose(SKY_BACKDROP, build_inn_scene(t), build_smoke_and_leaves(t))
  end
end
