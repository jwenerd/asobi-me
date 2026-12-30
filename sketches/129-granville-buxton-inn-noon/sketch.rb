# frozen_string_literal: true

require_relative "../../lib/studio"

# 129 Buxton Inn Midday Porch — Granville, OH (2 of 4)
# Locked 3/4 voxel Federal inn diorama inspired by The Buxton Inn (1812) with
# iconic red clapboard, white two-story columned porch, shutters, and flower boxes.

SEED         = 12_901
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#2b3847"
SKY_BANDS = [
  "#3c95c9",
  "#58a9d6",
  "#76bce0",
  "#98cfe8",
  "#bce0ee",
  "#d9ecec",
  "#eef4e8"
].freeze

BRICK_WALK  = { top: "#cf785c", lit: "#c26a52", shade: "#854539" }.freeze
GRASS_LAWN  = { top: "#7cb264", lit: "#5c944c", shade: "#3b633a" }.freeze
HEDGE_GREEN = { top: "#6ba35a", lit: "#4d8848", shade: "#305736" }.freeze
BUXTON_RED  = { top: "#cc564a", lit: "#b6443a", shade: "#732c2c" }.freeze
PORCH_WHITE = { top: "#fffdf8", lit: "#f4efe4", shade: "#bdb6aa" }.freeze
SLATE_ROOF  = { top: "#566370", lit: "#3b4652", shade: "#222933" }.freeze
FLOWER_GOLD = { top: "#ffe078", lit: "#f0b844", shade: "#b38028" }.freeze
FLOWER_COR  = { top: "#fa896e", lit: "#ee6d52", shade: "#9e4032" }.freeze
CHIMNEY_BRK = { top: "#ab483e", lit: "#8f3832", shade: "#572222" }.freeze
WIN_DARK    = "#2e3d4c"

CAMERA = Studio::Voxel.camera(
  pitch:  23.0,
  yaw:    34.0,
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

  sun = circle(28.0).colored("#fff5cc").opacity(0.92).move(right: 84.0, down: -102.0)
  halo = circle(52.0).colored("#fff7dc").opacity(0.30).move(right: 84.0, down: -102.0)
  Studio.compose(*bands, halo, sun)
end

def add_buxton_inn(scene)
  # Base, lawn courtyard & brick East Broadway sidewalk.
  scene.slab(0.0, -0.78, 0.0, width: 8.6, depth: 7.4, height: 0.44, color: PORCH_WHITE, anchor: :bottom)
  scene.slab(0.0, -0.32, -0.60, width: 8.2, depth: 5.8, height: 0.32, color: GRASS_LAWN, anchor: :bottom)
  scene.slab(0.0, -0.32, 2.90, width: 8.2, depth: 1.25, height: 0.32, color: BRICK_WALK, anchor: :bottom)

  # Main red-timbered Federal building + L-wing with pitched slate roof cap.
  scene.box(-0.65, 0.02, -0.85, width: 5.6, height: 3.65, depth: 3.1, color: BUXTON_RED, anchor: :bottom)
  scene.box(2.35, 0.02, -1.65, width: 2.2, height: 2.95, depth: 2.1, color: BUXTON_RED, anchor: :bottom)
  scene.wedge(2.35, 2.99, -2.18, width: 2.30, height: 0.92, depth: 1.12, facing: :neg_z,
                                 color: SLATE_ROOF, anchor: :bottom)
  scene.wedge(2.35, 2.99, -1.04, width: 2.30, height: 0.92, depth: 1.12, facing: :pos_z,
                                 color: SLATE_ROOF, anchor: :bottom)

  # Shuttered dark windows across both stories of front facade.
  [-0.36, -0.12, 0.12, 0.36].each do |u_pos|
    scene.box_decal(-0.65, 1.845, -0.85, width: 5.6, height: 3.65, depth: 3.1, face: :front,
                                         center_u: u_pos, center_v: 0.24, span_u: 0.11, span_v: 0.24,
                                         color: WIN_DARK, offset: 0.02, sort_bias: 0.05)
    next if u_pos.abs < 0.2

    scene.box_decal(-0.65, 1.845, -0.85, width: 5.6, height: 3.65, depth: 3.1, face: :front,
                                         center_u: u_pos, center_v: -0.22, span_u: 0.11, span_v: 0.24,
                                         color: WIN_DARK, offset: 0.02, sort_bias: 0.05)
  end

  # Crisp white two-story columned front porch.
  scene.slab(-0.65, 0.02, 1.25, width: 5.6, depth: 1.05, height: 0.30, color: PORCH_WHITE, anchor: :bottom)
  scene.slab(-0.65, 1.88, 1.25, width: 5.6, depth: 1.05, height: 0.18, color: PORCH_WHITE, anchor: :bottom)
  scene.slab(-0.65, 3.55, 1.25, width: 5.7, depth: 1.15, height: 0.22, color: PORCH_WHITE, anchor: :bottom)

  [-3.15, -1.50, 0.20, 1.85].each do |px|
    scene.pillar(px, 0.34, 1.62, height: 1.52, width: 0.22, depth: 0.22, color: PORCH_WHITE, anchor: :bottom)
    scene.pillar(px, 2.08, 1.62, height: 1.45, width: 0.22, depth: 0.22, color: PORCH_WHITE, anchor: :bottom)
  end

  # Upper porch balustrade rail.
  scene.box(-0.65, 2.08, 1.66, width: 5.2, height: 0.38, depth: 0.12, color: PORCH_WHITE, anchor: :bottom)

  # Pitched slate roofs + twin historic brick chimneys.
  scene.wedge(-0.65, 3.69, -1.62, width: 5.85, height: 1.25, depth: 1.62, facing: :neg_z,
                                  color: SLATE_ROOF, anchor: :bottom)
  scene.wedge(-0.65, 3.69, 0.02, width: 5.85, height: 1.25, depth: 1.62, facing: :pos_z,
                                 color: SLATE_ROOF, anchor: :bottom)
  scene.box(-2.95, 4.96, -0.85, width: 0.52, height: 0.85, depth: 0.52, color: CHIMNEY_BRK, anchor: :bottom)
  scene.box(1.65, 4.96, -0.85, width: 0.52, height: 0.85, depth: 0.52, color: CHIMNEY_BRK, anchor: :bottom)

  # Sunny courtyard hedges & marigold/coral flower boxes along sidewalk edge.
  scene.box(2.75, 0.02, 0.85, width: 1.75, height: 0.68, depth: 1.05, color: HEDGE_GREEN, anchor: :bottom)
  scene.box(-2.25, 0.02, 2.02, width: 1.35, height: 0.36, depth: 0.36, color: FLOWER_GOLD, anchor: :bottom)
  scene.box(0.95, 0.02, 2.02, width: 1.35, height: 0.36, depth: 0.36, color: FLOWER_COR, anchor: :bottom)
end

def build_static_scene
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.14,
    tint_target:  SHADE_TARGET
  )
  add_buxton_inn(scene)
  scene.render(CAMERA, sort: :aabb)
end

def build_midday_motion(t)
  drift = 32.0 * Math.sin(TAU * t)
  c1 = Studio::Geometry.pill(94.0, 16.0).colored("#ffffff").opacity(0.76).move(right: -76.0 + drift, down: -108.0)
  c2 = Studio::Geometry.pill(66.0, 12.0).colored("#ffffff").opacity(0.60).move(right: 42.0 - drift * 0.7, down: -82.0)

  # Cheerful hanging Buxton sign grounded neatly at front-right corner of the lawn.
  sway = 5.0 * Math.sin(TAU * t * 2.0)
  post = Studio::Geometry.world_path([[88.0, 62.0], [88.0, 14.0], [70.0, 14.0]]).outlined("#3b4652", width: 2.2)
  sign = rect(22.0, 14.0).colored("#f8f4ec").outlined("#3b4652", width: 1.1)
           .rotate(sway).move(right: 70.0, down: 23.0)
  badge = rect(14.0, 6.0).colored("#b6443a").rotate(sway).move(right: 70.0, down: 23.0)

  Studio.compose(c1, c2, post, sign, badge)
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
    Studio.compose(SKY_BACKDROP, STATIC_SCENE, build_midday_motion(t))
  end
end
