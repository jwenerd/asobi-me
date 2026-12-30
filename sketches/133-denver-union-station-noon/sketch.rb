# frozen_string_literal: true

require_relative "../../lib/studio"

# 133 Union Station Midday Plaza — Denver, CO (2 of 4)
# Locked 3/4 voxel Beaux-Arts landmark with cream limestone central pavilion,
# grand arched windows, flanking LoDo red-brick wings, and pulsing aqua fountain.

SEED         = 13_301
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#263647"
SKY_BANDS = [
  "#2f83c4",
  "#4c99d0",
  "#64addb",
  "#8cc7e6",
  "#b2ddf0",
  "#d5e9ee",
  "#eef4ed"
].freeze

GRANITE_PLZ = { top: "#f5efe2", lit: "#e6dcc8", shade: "#a89d90" }.freeze
LIMESTONE   = { top: "#fcf8ef", lit: "#f0e8d8", shade: "#b3a89a" }.freeze
LODO_BRICK  = { top: "#c45f50", lit: "#a84b3e", shade: "#692d2e" }.freeze
SLATE_TRIM  = { top: "#53606e", lit: "#3c4754", shade: "#222936" }.freeze
TREE_EMER   = { top: "#6db068", lit: "#519152", shade: "#2f5a3c" }.freeze
TRUNK_BARK  = { top: "#7c5c46", lit: "#5f4434", shade: "#3b2922" }.freeze
ARCH_GLASS  = "#2c5368"
CLOCK_GOLD  = "#f2c852"

CAMERA = Studio::Voxel.camera(
  pitch:  20.0,
  yaw:    22.0,
  scale:  17.6,
  origin: [0.0, 62.0],
  light:  [-0.50, 0.72, 0.48]
)

def build_sky_backdrop
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  halo = circle(54.0).colored("#fff8de").opacity(0.32).move(right: -92.0, down: -102.0)
  sun = circle(28.0).colored("#fff5cc").opacity(0.95).move(right: -92.0, down: -102.0)
  Studio.compose(*bands, halo, sun)
end

def add_station_and_plaza(scene)
  # Wide sunny granite LoDo plaza slab.
  scene.slab(0.0, -0.78, 0.0, width: 9.0, depth: 7.4, height: 0.44, color: SLATE_TRIM, anchor: :bottom)
  scene.slab(0.0, -0.32, 0.0, width: 8.6, depth: 7.0, height: 0.32, color: GRANITE_PLZ, anchor: :bottom)

  # Flanking historic red-brick wings with slate caps.
  wing_us = [-0.25, 0.25]
  [-2.85, 2.85].each do |wx|
    scene.box(wx, 0.02, -1.25, width: 2.35, height: 2.55, depth: 2.8, color: LODO_BRICK, anchor: :bottom)
    scene.box(wx, 2.59, -1.25, width: 2.45, height: 0.28, depth: 2.9, color: LIMESTONE, anchor: :bottom)
    scene.box(wx, 2.89, -1.25, width: 2.25, height: 0.32, depth: 2.7, color: SLATE_TRIM, anchor: :bottom)
    wing_us.each do |u_pos|
      scene.box_decal(wx, 1.295, -1.25, width: 2.35, height: 2.55, depth: 2.8, face: :front,
                                        center_u: u_pos, center_v: 0.16, span_u: 0.20, span_v: 0.28,
                                        color: ARCH_GLASS, offset: 0.02, sort_bias: 0.05)
      scene.box_decal(wx, 1.295, -1.25, width: 2.35, height: 2.55, depth: 2.8, face: :front,
                                        center_u: u_pos, center_v: -0.24, span_u: 0.20, span_v: 0.26,
                                        color: ARCH_GLASS, offset: 0.02, sort_bias: 0.05)
    end
  end

  # Iconic central Beaux-Arts cream limestone pavilion.
  scene.box(0.0, 0.02, -1.15, width: 3.30, height: 3.75, depth: 3.1, color: LIMESTONE, anchor: :bottom)
  scene.box(0.0, 3.79, -1.15, width: 3.50, height: 0.34, depth: 3.3, color: LIMESTONE, anchor: :bottom)
  scene.box(0.0, 4.15, -1.15, width: 3.25, height: 0.44, depth: 3.0, color: SLATE_TRIM, anchor: :bottom)

  # Trio of grand arched Beaux-Arts windows + golden clock badge.
  [-0.28, 0.0, 0.28].each do |u_pos|
    scene.box_decal(0.0, 1.895, -1.15, width: 3.30, height: 3.75, depth: 3.1, face: :front,
                                       center_u: u_pos, center_v: -0.04, span_u: 0.19, span_v: 0.56,
                                       color: ARCH_GLASS, offset: 0.02, sort_bias: 0.05)
  end
  scene.box_decal(0.0, 1.895, -1.15, width: 3.30, height: 3.75, depth: 3.1, face: :front,
                                     center_u: 0.0, center_v: 0.36, span_u: 0.14, span_v: 0.12,
                                     color: CLOCK_GOLD, offset: 0.03, sort_bias: 0.06)

  # Crisp plaza shade trees flanking front fountain courtyard.
  [-3.25, 3.25].each do |tx|
    scene.pillar(tx, 0.02, 1.75, height: 1.05, width: 0.28, depth: 0.28, color: TRUNK_BARK, anchor: :bottom)
    scene.box(tx, 1.09, 1.75, width: 1.15, height: 1.15, depth: 1.15, color: TREE_EMER, anchor: :bottom)
  end
end

def build_static_scene
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.14,
    tint_target:  SHADE_TARGET
  )
  add_station_and_plaza(scene)
  scene.render(CAMERA, sort: :aabb)
end

def build_fountains_and_clouds(t)
  drift = 32.0 * Math.sin(TAU * t)
  c1 = Studio::Geometry.pill(94.0, 15.0).colored("#ffffff").opacity(0.76).move(right: 64.0 - drift, down: -108.0)
  c2 = Studio::Geometry.pill(66.0, 11.0).colored("#ffffff").opacity(0.58).move(right: -34.0 + drift * 0.7, down: -80.0)

  # Rhythmic aqua splash-pad fountain jets in center plaza.
  scene = Studio::Voxel.scene(stroke: :self, stroke_width: 0.22)
  [-1.35, -0.45, 0.45, 1.35].each_with_index do |fx, idx|
    jet = 0.5 + 0.5 * Math.sin(TAU * (t * 2.0) - idx * 0.9)
    water_hex = Studio::Color.lerp("#2da8a8", "#8ef2ea", jet, space: :oklab)
    scene.slab(fx, 0.02, 1.75, width: 0.58, depth: 0.58, height: 0.08, color: "#3bbab5", anchor: :bottom)
    scene.pillar(fx, 0.12, 1.75, height: 0.22 + 0.65 * jet, width: 0.18, depth: 0.18,
                                 color: water_hex, anchor: :bottom)
  end

  Studio.compose(c1, c2, scene.render(CAMERA, sort: :aabb))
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
    Studio.compose(SKY_BACKDROP, STATIC_SCENE, build_fountains_and_clouds(t))
  end
end
