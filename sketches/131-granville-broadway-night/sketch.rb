# frozen_string_literal: true

require_relative "../../lib/studio"

# 131 East Broadway Lantern Night — Granville, OH (4 of 4)
# Locked 3/4 voxel slice of historic East Broadway brick storefronts with striped
# awnings, glowing golden shop windows, vintage globe streetlamps, and twinkling stars.

SEED         = 13_101
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#12152b"
SKY_BANDS = [
  "#131936",
  "#181f42",
  "#1e244c",
  "#272b54",
  "#31325a",
  "#3d375e",
  "#4a3c60"
].freeze

BRICK_SHOP  = { top: "#b35850", lit: "#9e4b44", shade: "#57282c" }.freeze
SAGE_SHOP   = { top: "#639485", lit: "#4d786b", shade: "#294240" }.freeze
CREAM_SHOP  = { top: "#e8dfc9", lit: "#cfc4ad", shade: "#7d7469" }.freeze
TRIM_CREAM  = { top: "#f5eee0", lit: "#e2d9c8", shade: "#8c8478" }.freeze
AWN_BURG    = { top: "#a6384a", lit: "#8a2e3e", shade: "#4d1a28" }.freeze
AWN_FOREST  = { top: "#3f7864", lit: "#2f5d4e", shade: "#1b3630" }.freeze
SIDEWALK    = { top: "#9c5e52", lit: "#824d46", shade: "#4a2b2d" }.freeze
ROAD_ASPH   = { top: "#43465e", lit: "#34374d", shade: "#1f2030" }.freeze
IRON_LAMP   = { top: "#4c5468", lit: "#33394a", shade: "#1a1d29" }.freeze
LAMP_GOLD   = "#ffe996"

CAMERA = Studio::Voxel.camera(
  pitch:  21.0,
  yaw:    24.0,
  scale:  19.8,
  origin: [0.0, 68.0],
  light:  [-0.42, 0.56, 0.72]
)

def build_star_field
  rng = ::Random.new(SEED)
  Array.new(28) do
    {
      x:     rng.rand(-168.0..168.0),
      y:     rng.rand(-168.0..28.0),
      size:  rng.rand(1.3..2.3),
      phase: rng.rand(0.0..1.0),
      gold:  rng.rand < 0.35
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

  moon_halo = circle(48.0).colored("#9a95bf").opacity(0.24).move(right: 98.0, down: -102.0)
  moon = circle(24.0).colored("#f7efd8").opacity(0.92).move(right: 98.0, down: -102.0)
  Studio.compose(*bands, moon_halo, moon)
end

def build_stars_and_fireflies(t)
  stars = STARS.map do |star|
    twinkle = 0.42 + 0.58 * (0.5 + 0.5 * Math.sin(TAU * (t * 2.0 + star[:phase])))
    hex = star[:gold] ? "#f9d66e" : "#f5edd6"
    square(star[:size]).colored(hex).opacity(twinkle * 0.86).move(right: star[:x], down: star[:y])
  end

  flies = Array.new(4) do |idx|
    u = (t * 2.0 + idx * 0.25) % 1.0
    fx = -68.0 + idx * 46.0 + Math.sin(u * TAU + idx) * 14.0
    fy = 44.0 + Math.cos(u * TAU * 2.0 + idx) * 12.0
    op = 0.30 + 0.55 * (0.5 + 0.5 * Math.sin(u * TAU))
    circle(1.9).colored("#ffe996").opacity(op).move(right: fx, down: fy)
  end

  Studio.compose(*stars, *flies)
end

def add_shopfronts(scene, win_hex)
  # Broadway road edge + brick sidewalk.
  scene.slab(0.0, -0.78, 2.35, width: 8.6, depth: 2.05, height: 0.42, color: ROAD_ASPH, anchor: :bottom)
  scene.slab(0.0, -0.58, -0.55, width: 8.6, depth: 3.75, height: 0.62, color: SIDEWALK, anchor: :bottom)

  # Storefront 1 (Left): Warm red brick bakery.
  scene.box(-2.65, 0.06, -1.35, width: 2.45, height: 3.75, depth: 2.2, color: BRICK_SHOP, anchor: :bottom)
  scene.box(-2.65, 3.83, -1.25, width: 2.55, height: 0.28, depth: 2.4, color: TRIM_CREAM, anchor: :bottom)
  scene.wedge(-2.65, 1.55, 0.14, width: 2.25, height: 0.48, depth: 0.74, facing: :pos_z,
                                 color: AWN_BURG, anchor: :bottom)
  scene.box_decal(-2.65, 1.935, -1.35, width: 2.45, height: 3.75, depth: 2.2, face: :front,
                                       center_u: 0.0, center_v: -0.26, span_u: 0.68, span_v: 0.28,
                                       color: win_hex, offset: 0.02, sort_bias: 0.05)
  [-0.22, 0.22].each do |u_pos|
    scene.box_decal(-2.65, 1.935, -1.35, width: 2.45, height: 3.75, depth: 2.2, face: :front,
                                         center_u: u_pos, center_v: 0.22, span_u: 0.22, span_v: 0.22,
                                         color: win_hex, offset: 0.02, sort_bias: 0.05)
  end

  # Storefront 2 (Center): Painted sage bookshop.
  scene.box(-0.05, 0.06, -1.35, width: 2.55, height: 4.15, depth: 2.2, color: SAGE_SHOP, anchor: :bottom)
  scene.box(-0.05, 4.23, -1.25, width: 2.65, height: 0.30, depth: 2.4, color: TRIM_CREAM, anchor: :bottom)
  scene.wedge(-0.05, 1.58, 0.14, width: 2.35, height: 0.48, depth: 0.74, facing: :pos_z,
                                 color: AWN_FOREST, anchor: :bottom)
  scene.box_decal(-0.05, 2.135, -1.35, width: 2.55, height: 4.15, depth: 2.2, face: :front,
                                       center_u: 0.0, center_v: -0.28, span_u: 0.70, span_v: 0.26,
                                       color: win_hex, offset: 0.02, sort_bias: 0.05)
  [-0.22, 0.22].each do |u_pos|
    scene.box_decal(-0.05, 2.135, -1.35, width: 2.55, height: 4.15, depth: 2.2, face: :front,
                                         center_u: u_pos, center_v: 0.22, span_u: 0.20, span_v: 0.22,
                                         color: win_hex, offset: 0.02, sort_bias: 0.05)
  end

  # Storefront 3 (Right): Cream-trimmed corner café.
  scene.box(2.55, 0.06, -1.35, width: 2.45, height: 3.45, depth: 2.2, color: CREAM_SHOP, anchor: :bottom)
  scene.box(2.55, 3.53, -1.25, width: 2.55, height: 0.28, depth: 2.4, color: BRICK_SHOP, anchor: :bottom)
  scene.wedge(2.55, 1.52, 0.14, width: 2.25, height: 0.48, depth: 0.74, facing: :pos_z,
                                color: AWN_BURG, anchor: :bottom)
  scene.box_decal(2.55, 1.785, -1.35, width: 2.45, height: 3.45, depth: 2.2, face: :front,
                                      center_u: 0.0, center_v: -0.24, span_u: 0.68, span_v: 0.30,
                                      color: win_hex, offset: 0.02, sort_bias: 0.05)
  [-0.22, 0.22].each do |u_pos|
    scene.box_decal(2.55, 1.785, -1.35, width: 2.45, height: 3.45, depth: 2.2, face: :front,
                                        center_u: u_pos, center_v: 0.24, span_u: 0.22, span_v: 0.22,
                                        color: "#f2c15d", offset: 0.02, sort_bias: 0.05)
  end
end

def add_lamps(scene, pulse)
  [-1.95, 1.45].each do |lx|
    scene.pillar(lx, 0.06, 0.92, height: 2.45, width: 0.16, depth: 0.16, color: IRON_LAMP, anchor: :bottom)
    scene.box(lx, 2.53, 0.92, width: 0.36, height: 0.36, depth: 0.36, color: LAMP_GOLD, anchor: :bottom)
    scene.billboard(lx, 2.71, 0.92, sort_bias: 3.0) do |sx, sy|
      halo = circle(22.0 + 5.0 * pulse).colored("#f5ba4e").opacity(0.24 + 0.10 * pulse)
      core = circle(4.5).colored("#fff6c4").opacity(0.95)
      Studio.compose(halo, core).move(right: sx, down: sy)
    end
  end
end

def build_night_scene(t)
  pulse = 0.5 + 0.5 * Math.sin(TAU * t * 2.0)
  win_hex = Studio::Color.lerp("#f2b64e", "#ffe896", pulse * 0.45, space: :oklab)
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.18,
    tint_target:  SHADE_TARGET
  )
  add_shopfronts(scene, win_hex)
  add_lamps(scene, pulse)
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
    Studio.compose(SKY_BACKDROP, build_stars_and_fireflies(t), build_night_scene(t))
  end
end
