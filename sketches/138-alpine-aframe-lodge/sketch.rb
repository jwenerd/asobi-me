# frozen_string_literal: true

require_relative "../../lib/studio"

# 138 A-Frame Base Lodge — Alpine Lift Press (3 of 4)
# Cozy locked 3/4 timber A-frame ski chalet nestled in snowdrifts with glowing
# loft windows, stone outdoor firepit, leaning skis, and alpenglow chimney smoke.

SEED         = 13_801
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#26253b"
SKY_BANDS = [
  "#272d4e",
  "#383459",
  "#4a3c63",
  "#6e4967",
  "#8a546a",
  "#d47a66",
  "#f5be8e"
].freeze

SNOW_DUSK  = { top: "#faf5f7", lit: "#e6e4ee", shade: "#8c96b0" }.freeze
ROCK_BASE  = { top: "#697187", lit: "#50566b", shade: "#2c3040" }.freeze
TIMBER_WARM = { top: "#bd8152", lit: "#9c663e", shade: "#5c392b" }.freeze
DECK_WOOD  = { top: "#ab724a", lit: "#8a5638", shade: "#523226" }.freeze
ROOF_SNOW  = { top: "#ffffff", lit: "#e8eef5", shade: "#93a3bd" }.freeze
FIRE_STONE = { top: "#8a8896", lit: "#6b6978", shade: "#3b3947" }.freeze
PINE_DARK  = { top: "#447864", lit: "#2f5e4e", shade: "#1b3632" }.freeze
PINE_FROST = { top: "#f2f5fa", lit: "#c7d3e3", shade: "#73829c" }.freeze
SKI_RED    = { top: "#f25d52", lit: "#d9433d", shade: "#8a272a" }.freeze
SKI_TEAL   = { top: "#5cd1cc", lit: "#34b0ab", shade: "#1f6a6c" }.freeze

CAMERA = Studio::Voxel.camera(
  pitch:  22.0,
  yaw:    30.0,
  scale:  17.8,
  origin: [0.0, 62.0],
  light:  [-0.58, 0.46, 0.66]
)

def build_sky_backdrop
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  halo = circle(84.0).colored("#f29d76").opacity(0.28).move(right: -76.0, down: 24.0)
  sun = circle(42.0).colored("#ffd89b").opacity(0.84).move(right: -76.0, down: 24.0)
  Studio.compose(*bands, halo, sun)
end

def add_pine(scene, tx, ty, tz, scale: 1.0)
  scene.pillar(tx, ty, tz, height: 0.65 * scale, width: 0.24 * scale, depth: 0.24 * scale,
                           color: TIMBER_WARM, anchor: :bottom)
  scene.box(tx, ty + 0.67 * scale, tz, width: 1.15 * scale, height: 0.85 * scale, depth: 1.15 * scale,
                                       color: PINE_DARK, anchor: :bottom)
  scene.box(tx, ty + 1.54 * scale, tz, width: 0.80 * scale, height: 0.68 * scale, depth: 0.80 * scale,
                                       color: PINE_DARK, anchor: :bottom)
  scene.box(tx, ty + 2.24 * scale, tz, width: 0.46 * scale, height: 0.34 * scale, depth: 0.46 * scale,
                                       color: PINE_FROST, anchor: :bottom)
end

def build_lodge_scene(t)
  flicker = 0.5 + 0.5 * Math.sin(TAU * t * 3.0)
  win_hex = Studio::Color.lerp("#f2be4e", "#fff09c", flicker * 0.45, space: :oklab)
  fire_hex = Studio::Color.lerp("#e8582c", "#ffda6b", flicker, space: :oklab)

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.16,
    tint_target:  SHADE_TARGET
  )

  # Snowbase & stone rim.
  scene.slab(0.0, -0.78, 0.0, width: 8.6, depth: 7.4, height: 0.44, color: ROCK_BASE, anchor: :bottom)
  scene.slab(0.0, -0.32, 0.0, width: 8.2, depth: 7.0, height: 0.34, color: SNOW_DUSK, anchor: :bottom)

  # Front timber deck + leaning red & teal skis.
  scene.slab(-0.45, 0.04, 1.25, width: 4.1, depth: 1.45, height: 0.32, color: DECK_WOOD, anchor: :bottom)
  scene.box(1.15, 0.38, 0.72, width: 0.16, height: 1.35, depth: 0.12, color: SKI_RED, anchor: :bottom)
  scene.box(1.38, 0.38, 0.72, width: 0.16, height: 1.25, depth: 0.12, color: SKI_TEAL, anchor: :bottom)

  # Iconic steep-pitched A-frame chalet (timber core + flush snow-capped roof wedges).
  scene.box(-0.45, 0.04, -1.05, width: 2.40, height: 1.95, depth: 3.25, color: TIMBER_WARM, anchor: :bottom)
  scene.wedge(-1.29, 0.04, -1.05, width: 1.66, height: 4.65, depth: 3.55, facing: :neg_x,
                                  color: ROOF_SNOW, anchor: :bottom)
  scene.wedge(0.39, 0.04, -1.05, width: 1.66, height: 4.65, depth: 3.55, facing: :pos_x,
                                 color: ROOF_SNOW, anchor: :bottom)

  # Glowing cozy amber chalet windows on front face.
  scene.box_decal(-0.45, 1.015, -1.05, width: 2.40, height: 1.95, depth: 3.25, face: :front,
                                       center_u: 0.0, center_v: 0.08, span_u: 0.62, span_v: 0.62,
                                       color: win_hex, offset: 0.03, sort_bias: 0.08)

  # Stone chimney seated solidly through back roof slope.
  scene.box(0.35, 3.05, -2.05, width: 0.65, height: 2.15, depth: 0.65, color: FIRE_STONE, anchor: :bottom)

  # Outdoor après-ski stone firepit with crackling warm glow.
  scene.prism(2.15, 0.04, 1.85, radius: 0.78, height: 0.34, sides: 8, color: FIRE_STONE, anchor: :bottom)
  scene.box(2.15, 0.40, 1.85, width: 0.46, height: 0.44 + 0.14 * flicker, depth: 0.46,
                              color: fire_hex, anchor: :bottom)
  scene.billboard(2.15, 0.72, 1.85, sort_bias: 3.0) do |sx, sy|
    circle(18.0 + 6.0 * flicker).colored("#ff9b4a").opacity(0.24 + 0.14 * flicker).move(right: sx, down: sy)
  end

  # Flanking frosted evergreens.
  add_pine(scene, -3.15, 0.04, -0.35, scale: 1.15)
  add_pine(scene, 3.05, 0.04, -1.35, scale: 1.25)

  scene.render(CAMERA, sort: :aabb)
end

def build_smoke_and_snow(t)
  sx, sy = CAMERA.project(0.55, 5.55, -2.15)
  puffs = Array.new(4) do |idx|
    u = (t + idx * 0.25) % 1.0
    rise = u * 48.0
    drift = Math.sin(u * TAU) * 7.0 + u * 12.0
    op = Math.sin(u * Math::PI) * 0.48
    circle(3.8 + u * 5.8).colored("#f5eef0").opacity(op).move(right: sx + drift, down: sy - rise)
  end

  flakes = Array.new(8) do |idx|
    u = (t * 2.0 + idx / 8.0) % 1.0
    fx = -155.0 + idx * 44.0 + Math.sin(u * TAU + idx) * 14.0
    fy = -165.0 + u * 330.0
    square(2.2).colored("#ffffff").opacity(0.65).move(right: fx, down: fy)
  end

  Studio.compose(*puffs, *flakes)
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
    Studio.compose(SKY_BACKDROP, build_lodge_scene(t), build_smoke_and_snow(t))
  end
end
