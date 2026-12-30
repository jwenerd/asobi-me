# frozen_string_literal: true

require_relative "../../lib/studio"

# 135 Blucifer & DIA at Night — Denver, CO (4 of 4)
# Heroic locked 3/4 voxel tribute to Denver's rearing cobalt-blue Mustang ("Blucifer")
# with glowing crimson-red eyes before DIA's luminous white peaked tensile tent roof.

SEED         = 13_501
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#0b0e24"
SKY_BANDS = [
  "#0e122b",
  "#131736",
  "#161c3d",
  "#1c2046",
  "#22254e",
  "#2c2a54",
  "#342f59"
].freeze

TARMAC_DK   = { top: "#373c52", lit: "#282c3e", shade: "#171926" }.freeze
PEDESTAL    = { top: "#5c6278", lit: "#464b60", shade: "#262a3a" }.freeze
DIA_TENT    = { top: "#ffffff", lit: "#edece6", shade: "#b3b8cf" }.freeze
DIA_BASE    = { top: "#f7d57e", lit: "#e6b45a", shade: "#8c6b3a" }.freeze
BLUCIFER    = { top: "#5ca0ff", lit: "#1e5cd6", shade: "#112f70" }.freeze
BLUCIFER_DK = { top: "#4385f0", lit: "#184bb5", shade: "#0e2458" }.freeze
EYE_RED     = "#ff2e3b"

CAMERA = Studio::Voxel.camera(
  pitch:  15.0,
  yaw:    24.0,
  scale:  18.8,
  origin: [0.0, 68.0],
  light:  [-0.50, 0.52, 0.72]
)

def build_star_field
  rng = ::Random.new(SEED)
  Array.new(32) do
    {
      x:     rng.rand(-168.0..168.0),
      y:     rng.rand(-168.0..18.0),
      size:  rng.rand(1.3..2.3),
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

  glow = circle(108.0).colored("#46507d").opacity(0.26).move(down: 18.0)
  Studio.compose(*bands, glow)
end

def build_stars_and_plane(t)
  stars = STARS.map do |star|
    twinkle = 0.40 + 0.60 * (0.5 + 0.5 * Math.sin(TAU * (t * 2.0 + star[:phase])))
    hex = star[:gold] ? "#f8da82" : "#f5edd6"
    square(star[:size]).colored(hex).opacity(twinkle * 0.88).move(right: star[:x], down: star[:y])
  end

  # Tiny distant airplane beacon drifting slowly across the high plains sky.
  px = -195.0 + t * 390.0
  py = -108.0 + t * 22.0
  blink = Math.sin(TAU * t * 12.0) > 0.1 ? 0.92 : 0.25
  plane = Studio.compose(
    circle(2.4).colored("#ff5e5e").opacity(blink),
    circle(1.8).colored("#ffffff").opacity(0.75).move(right: -5.0, down: 1.0)
  ).move(right: px, down: py)

  Studio.compose(*stars, plane)
end

def add_dia_terminal(scene, tent_glow)
  # Grounded tarmac slab.
  scene.slab(0.0, -0.78, 0.0, width: 9.0, depth: 7.4, height: 0.44, color: TARMAC_DK, anchor: :bottom)

  # Illuminated DIA terminal base band along rear with dark window piers.
  scene.box(0.0, -0.32, -2.35, width: 8.6, height: 1.15, depth: 2.2, color: tent_glow, anchor: :bottom)
  [-3.2, -1.6, 0.0, 1.6, 3.2].each do |wx|
    scene.box_decal(0.0, 0.255, -2.35, width: 8.6, height: 1.15, depth: 2.2, face: :front,
                                       center_u: wx / 8.6, center_v: 0.0, span_u: 0.05, span_v: 0.92,
                                       color: "#333952", offset: 0.02, sort_bias: 0.05)
  end

  # Iconic peaked white tensile fabric tent roof (4 soaring peaks).
  [-3.10, -1.05, 1.05, 3.10].each do |tx|
    scene.wedge(tx - 0.50, 0.85, -2.35, width: 1.00, height: 2.15, depth: 2.25, facing: :neg_x,
                                        color: DIA_TENT, anchor: :bottom)
    scene.wedge(tx + 0.50, 0.85, -2.35, width: 1.00, height: 2.15, depth: 2.25, facing: :pos_x,
                                        color: DIA_TENT, anchor: :bottom)
  end
end

def add_blucifer(scene, eye_pulse)
  # Elevated concrete pedestal sitting forward on Pena Blvd median.
  scene.slab(0.0, -0.32, 1.45, width: 3.10, depth: 2.00, height: 0.68, color: PEDESTAL, anchor: :bottom)

  # Planted powerful hind legs.
  base_y = 0.38
  scene.box(-0.78, base_y, 1.15, width: 0.42, height: 1.45, depth: 0.42, color: BLUCIFER_DK, anchor: :bottom)
  scene.box(-0.78, base_y, 1.75, width: 0.42, height: 1.45, depth: 0.42, color: BLUCIFER, anchor: :bottom)

  # Flowing spiked cobalt tail sweeping down toward pedestal.
  scene.box(-1.24, base_y + 0.72, 1.45, width: 0.44, height: 0.96, depth: 0.36, color: BLUCIFER_DK, anchor: :bottom)
  scene.box(-1.54, base_y + 0.38, 1.45, width: 0.32, height: 0.56, depth: 0.30, color: BLUCIFER, anchor: :bottom)

  # Rearing sculpted muscular torso climbing dynamically rightward.
  scene.box(-0.38, base_y + 1.47, 1.45, width: 1.18, height: 0.92, depth: 0.96, color: BLUCIFER, anchor: :bottom)
  scene.box(0.28, base_y + 2.02, 1.45, width: 1.08, height: 1.05, depth: 0.96, color: BLUCIFER, anchor: :bottom)

  # Lifted dramatic forelegs tucked mid-rear.
  scene.box(0.86, base_y + 1.62, 1.12, width: 0.66, height: 0.36, depth: 0.30, color: BLUCIFER_DK, anchor: :bottom)
  scene.box(1.18, base_y + 1.24, 1.12, width: 0.32, height: 0.56, depth: 0.28, color: BLUCIFER_DK, anchor: :bottom)
  scene.box(0.86, base_y + 1.78, 1.78, width: 0.72, height: 0.36, depth: 0.30, color: BLUCIFER, anchor: :bottom)
  scene.box(1.24, base_y + 1.38, 1.78, width: 0.32, height: 0.56, depth: 0.28, color: BLUCIFER, anchor: :bottom)

  # Proud arched neck, cobalt mane ridge, sculpted head, snout & ears.
  scene.box(0.45, base_y + 3.09, 1.45, width: 0.76, height: 1.08, depth: 0.76, color: BLUCIFER, anchor: :bottom)
  scene.box(0.05, base_y + 3.22, 1.45, width: 0.26, height: 0.92, depth: 0.34, color: BLUCIFER_DK, anchor: :bottom)
  scene.box(0.88, base_y + 3.78, 1.45, width: 0.98, height: 0.62, depth: 0.66, color: BLUCIFER, anchor: :bottom)
  scene.box(1.42, base_y + 3.74, 1.45, width: 0.44, height: 0.42, depth: 0.48, color: BLUCIFER, anchor: :bottom)
  scene.box(0.56, base_y + 4.42, 1.20, width: 0.22, height: 0.36, depth: 0.18, color: BLUCIFER_DK, anchor: :bottom)
  scene.box(0.56, base_y + 4.42, 1.70, width: 0.22, height: 0.36, depth: 0.18, color: BLUCIFER, anchor: :bottom)

  # Fiercely glowing crimson-red eyes + crisp tight pulsing red halos!
  eye_hex = Studio::Color.lerp("#d91e2b", "#ff7066", eye_pulse, space: :oklab)
  scene.box_decal(0.88, base_y + 4.09, 1.45, width: 0.98, height: 0.62, depth: 0.66, face: :front,
                                             center_u: 0.24, center_v: 0.14, span_u: 0.18, span_v: 0.22,
                                             color: eye_hex, offset: 0.02, sort_bias: 0.08)
  scene.box_decal(1.42, base_y + 3.95, 1.45, width: 0.44, height: 0.42, depth: 0.48, face: :right,
                                             center_u: 0.0, center_v: 0.26, span_u: 0.28, span_v: 0.22,
                                             color: eye_hex, offset: 0.02, sort_bias: 0.08)

  scene.billboard(1.14, base_y + 4.18, 1.80, sort_bias: 3.0) do |sx, sy|
    halo = circle(5.5 + 3.5 * eye_pulse).colored(EYE_RED).opacity(0.32 + 0.26 * eye_pulse)
    core = circle(1.8).colored("#ffc4be").opacity(0.96)
    Studio.compose(halo, core).move(right: sx, down: sy)
  end
end

def build_scene_art(t)
  eye_pulse = 0.5 + 0.5 * Math.sin(TAU * t * 2.0)
  tent_shimmer = 0.5 + 0.5 * Math.sin(TAU * t)
  tent_hex = Studio::Color.lerp("#bf8e3e", "#e8c06a", tent_shimmer * 0.55, space: :oklab)
  tent_glow = Studio::Voxel.tones(tent_hex, top_tint: 0.12, shade_amount: 0.32, shade_target: "#4f3f38")

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.16,
    tint_target:  SHADE_TARGET
  )

  add_dia_terminal(scene, tent_glow)
  add_blucifer(scene, eye_pulse)
  scene.render(CAMERA, sort: :aabb)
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
    Studio.compose(SKY_BACKDROP, build_stars_and_plane(t), build_scene_art(t))
  end
end
