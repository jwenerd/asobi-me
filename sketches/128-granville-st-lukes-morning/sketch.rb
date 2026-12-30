# frozen_string_literal: true

require_relative "../../lib/studio"

# 128 Broadway Morning & St. Luke's — Granville, OH (1 of 4)
# Locked 3/4 voxel Greek Revival diorama inspired by St. Luke's Episcopal Church (1837)
# with Doric columns, sandstone base, brick sidewalk, and morning shade trees.

SEED         = 12_801
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#2e3c4c"
SKY_BANDS = [
  "#6ca6d4",
  "#84b7de",
  "#9ec9e6",
  "#bad9ea",
  "#dbe9ec",
  "#eeeede",
  "#f7ecd4"
].freeze

GRASS_LAWN  = { top: "#8ab872", lit: "#6e9e5b", shade: "#456b42" }.freeze
BRICK_WALK  = { top: "#c97458", lit: "#b8634a", shade: "#7d4036" }.freeze
SANDSTONE   = { top: "#e3c9a8", lit: "#d8b896", shade: "#997d68" }.freeze
CLAPBOARD   = { top: "#fffdf8", lit: "#f4ede0", shade: "#beb5a8" }.freeze
ROOF_SLATE  = { top: "#6f8290", lit: "#526470", shade: "#323d4a" }.freeze
DOOR_DARK   = "#2c464a"
WIN_BLUE    = "#98c2cf"
TREE_DARK   = { top: "#73a665", lit: "#558550", shade: "#33543b" }.freeze
TREE_BRIGHT = { top: "#92c278", lit: "#72a660", shade: "#466942" }.freeze
TRUNK_BARK  = { top: "#856248", lit: "#6b4c38", shade: "#422f26" }.freeze

CAMERA = Studio::Voxel.camera(
  pitch:  22.0,
  yaw:    33.0,
  scale:  17.6,
  origin: [0.0, 62.0],
  light:  [-0.60, 0.56, 0.58]
)

def build_sky_backdrop
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  sun_halo = circle(68.0).colored("#fff5d8").opacity(0.36).move(right: -86.0, down: -84.0)
  sun = circle(34.0).colored("#fff2c2").opacity(0.92).move(right: -86.0, down: -84.0)
  Studio.compose(*bands, sun_halo, sun)
end

def add_temple_body(scene)
  # Ground lawn base & front brick East Broadway sidewalk.
  scene.slab(0.0, -0.78, 0.0, width: 8.6, depth: 7.4, height: 0.44, color: SANDSTONE, anchor: :bottom)
  scene.slab(0.0, -0.32, -0.65, width: 8.2, depth: 5.7, height: 0.32, color: GRASS_LAWN, anchor: :bottom)
  scene.slab(0.0, -0.32, 2.85, width: 8.2, depth: 1.30, height: 0.32, color: BRICK_WALK, anchor: :bottom)

  # Sandstone temple foundation + front steps.
  scene.slab(0.0, 0.02, -0.55, width: 4.9, depth: 5.3, height: 0.58, color: SANDSTONE, anchor: :bottom)
  scene.slab(0.0, 0.02, 2.25, width: 2.9, depth: 0.46, height: 0.28, color: SANDSTONE, anchor: :bottom)

  # Main Greek Revival white clapboard nave (recessed behind portico).
  scene.box(0.0, 0.62, -1.05, width: 4.5, height: 3.15, depth: 3.9, color: CLAPBOARD, anchor: :bottom)

  # Recessed dark-teal front entry door & tall arched/tall sanctuary windows on side wall.
  scene.box_decal(0.0, 2.195, -1.05, width: 4.5, height: 3.15, depth: 3.9, face: :front,
                                     center_u: 0.0, center_v: -0.22, span_u: 0.20, span_v: 0.48,
                                     color: DOOR_DARK, offset: 0.02, sort_bias: 0.05)
  [-0.28, 0.0, 0.28].each do |u_pos|
    scene.box_decal(0.0, 2.195, -1.05, width: 4.5, height: 3.15, depth: 3.9, face: :right,
                                       center_u: u_pos, center_v: 0.06, span_u: 0.14, span_v: 0.46,
                                       color: WIN_BLUE, offset: 0.02, sort_bias: 0.05)
  end

  # Four monumental white Doric columns framing the front portico.
  [-1.78, -0.60, 0.60, 1.78].each do |cx|
    scene.pillar(cx, 0.62, 1.62, height: 2.82, width: 0.36, depth: 0.36, color: CLAPBOARD, anchor: :bottom)
  end

  # Entablature & crisp pitched Greek Revival slate roof pediment.
  scene.box(0.0, 3.46, -0.45, width: 4.95, height: 0.42, depth: 5.15, color: CLAPBOARD, anchor: :bottom)
  scene.wedge(-1.24, 3.90, -0.45, width: 2.46, height: 1.38, depth: 5.20, facing: :neg_x,
                                  color: ROOF_SLATE, anchor: :bottom)
  scene.wedge(1.24, 3.90, -0.45, width: 2.46, height: 1.38, depth: 5.20, facing: :pos_x,
                                 color: ROOF_SLATE, anchor: :bottom)
end

def add_tree(scene, tx, tz, crown_h:, crown_w:, palette:)
  scene.pillar(tx, 0.02, tz, height: 1.35, width: 0.34, depth: 0.34, color: TRUNK_BARK, anchor: :bottom)
  scene.box(tx, 1.39, tz, width: crown_w, height: crown_h, depth: crown_w, color: palette, anchor: :bottom)
  scene.box(tx, 1.41 + crown_h, tz, width: crown_w * 0.66, height: crown_h * 0.56, depth: crown_w * 0.66,
                                    color: TREE_BRIGHT, anchor: :bottom)
end

def build_static_scene
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.14,
    tint_target:  SHADE_TARGET
  )

  add_temple_body(scene)
  add_tree(scene, -3.25, 0.65, crown_h: 1.65, crown_w: 1.55, palette: TREE_DARK)
  add_tree(scene, 3.20, -1.65, crown_h: 1.85, crown_w: 1.65, palette: TREE_DARK)
  add_tree(scene, 3.30, 1.35, crown_h: 1.15, crown_w: 1.15, palette: TREE_BRIGHT)

  scene.render(CAMERA, sort: :aabb)
end

def build_leaves_and_clouds(t)
  drift = 28.0 * Math.sin(TAU * t)
  c1 = Studio::Geometry.pill(86.0, 13.0).colored("#ffffff").opacity(0.65).move(right: 68.0 - drift, down: -108.0)
  c2 = Studio::Geometry.pill(58.0, 10.0).colored("#ffffff").opacity(0.52).move(right: -52.0 + drift * 0.7, down: -124.0)

  leaves = Array.new(5) do |idx|
    u = (t + idx * 0.2) % 1.0
    lx = -110.0 + idx * 54.0 + Math.sin(u * TAU * 2.0 + idx) * 14.0
    ly = -42.0 + u * 155.0
    op = Math.sin(u * Math::PI) * 0.78
    square(3.2).colored(idx.even? ? "#92c278" : "#f0d068").opacity(op).rotate(u * 180.0)
      .move(right: lx, down: ly)
  end

  Studio.compose(c1, c2, *leaves)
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
    glow = circle(78.0 * pulse).colored("#fff7de").opacity(0.14).move(right: -86.0, down: -84.0)
    Studio.compose(SKY_BACKDROP, glow, STATIC_SCENE, build_leaves_and_clouds(t))
  end
end
