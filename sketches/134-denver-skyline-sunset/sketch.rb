# frozen_string_literal: true

require_relative "../../lib/studio"

# 134 Cash Register Alpenglow — Denver, CO (3 of 4)
# Locked 3/4 voxel skyline featuring Denver's Wells Fargo Center ("Cash Register
# Building") and downtown towers against purple-coral Front Range alpenglow.

SEED         = 13_401
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

SHADE_TARGET = "#22162b"
SKY_BANDS = [
  "#35234a",
  "#532d56",
  "#6d385c",
  "#964758",
  "#bf5456",
  "#eb8546",
  "#f7c55e"
].freeze

BASE_CITY  = { top: "#5c4a5e", lit: "#46374b", shade: "#251c2e" }.freeze
PARK_GRASS = { top: "#6f8758", lit: "#546b48", shade: "#324234" }.freeze
CASH_WHITE = { top: "#fffcf5", lit: "#ede5d8", shade: "#9e97a8" }.freeze
GLASS_DARK = { top: "#68899c", lit: "#466378", shade: "#26374a" }.freeze
GLASS_MID  = { top: "#7ba0b0", lit: "#5a7c8c", shade: "#334859" }.freeze
BRICK_TWR  = { top: "#c46b5a", lit: "#9e4e46", shade: "#572a30" }.freeze
AMBER_WIN  = "#f9d66e"
BEACON_RED = "#f04848"

CAMERA = Studio::Voxel.camera(
  pitch:  18.0,
  yaw:    28.0,
  scale:  17.8,
  origin: [0.0, 68.0],
  light:  [-0.64, 0.44, 0.62]
)

def build_sky_and_mountains
  span = 396.0
  band_h = span / SKY_BANDS.length + 1.5
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -span * 0.5 + (idx + 0.5) * (span / SKY_BANDS.length)
    rect(span, band_h).colored(hex).move(down: y)
  end

  halo = circle(92.0).colored("#f79f4d").opacity(0.28).move(right: -68.0, down: 24.0)
  sun = circle(52.0).colored("#ffe385").opacity(0.90).move(right: -68.0, down: 24.0)

  # Distant purple-coral Front Range Rocky Mountain silhouette.
  peaks_pts = [
    [-198, 72], [-152, 26], [-116, 48], [-74, 10], [-28, 42],
    [16, 18], [58, 38], [104, 6], [148, 36], [198, 16],
    [198, 198], [-198, 198]
  ]
  mountains = Studio::Geometry.world_path(peaks_pts, closed: true).colored("#613f63").opacity(0.86)
  Studio.compose(*bands, halo, sun, mountains)
end

def add_skyline(scene, win_hex)
  # Downtown block base with green Civic Center edge.
  scene.slab(0.0, -0.78, 0.0, width: 8.6, depth: 6.4, height: 0.44, color: BASE_CITY, anchor: :bottom)
  scene.slab(0.0, -0.32, 0.0, width: 8.2, depth: 6.0, height: 0.32, color: PARK_GRASS, anchor: :bottom)

  # Left brick/granite midrise.
  scene.box(-2.55, 0.02, -0.25, width: 1.85, height: 3.65, depth: 1.85, color: BRICK_TWR, anchor: :bottom)
  left_vs = [0.24, 0.0, -0.24]
  [-0.22, 0.22].each do |u_pos|
    left_vs.each do |v_pos|
      scene.box_decal(-2.55, 1.845, -0.25, width: 1.85, height: 3.65, depth: 1.85, face: :front,
                                           center_u: u_pos, center_v: v_pos, span_u: 0.22, span_v: 0.14,
                                           color: win_hex, offset: 0.02, sort_bias: 0.05)
    end
  end

  # Hero CENTER: Wells Fargo Center ("Cash Register Building") with curved handle crown!
  scene.box(-0.20, 0.02, -0.85, width: 2.35, height: 5.55, depth: 1.75, color: CASH_WHITE, anchor: :bottom)
  scene.wedge(-0.20, 5.59, -0.85, width: 2.35, height: 1.05, depth: 1.75, facing: :pos_x,
                                  color: CASH_WHITE, anchor: :bottom)
  scene.box(-1.12, 6.66, -0.85, width: 0.50, height: 0.52, depth: 1.75, color: CASH_WHITE, anchor: :bottom)
  cash_vs = [0.34, 0.12, -0.10, -0.32]
  [-0.24, 0.0, 0.24].each do |u_pos|
    cash_vs.each do |v_pos|
      scene.box_decal(-0.20, 2.795, -0.85, width: 2.35, height: 5.55, depth: 1.75, face: :front,
                                           center_u: u_pos, center_v: v_pos, span_u: 0.16, span_v: 0.12,
                                           color: win_hex, offset: 0.02, sort_bias: 0.05)
    end
  end

  # Right stepped slate-glass towers.
  scene.box(2.35, 0.02, -0.95, width: 2.05, height: 4.95, depth: 1.85, color: GLASS_DARK, anchor: :bottom)
  scene.box(2.35, 4.99, -0.95, width: 1.35, height: 0.85, depth: 1.25, color: GLASS_MID, anchor: :bottom)
  scene.box(1.55, 0.02, 1.35, width: 1.75, height: 2.75, depth: 1.65, color: GLASS_MID, anchor: :bottom)
  front_vs = [0.22, -0.18]
  [-0.22, 0.22].each do |u_pos|
    front_vs.each do |v_pos|
      scene.box_decal(1.55, 1.395, 1.35, width: 1.75, height: 2.75, depth: 1.65, face: :front,
                                         center_u: u_pos, center_v: v_pos, span_u: 0.22, span_v: 0.16,
                                         color: win_hex, offset: 0.02, sort_bias: 0.05)
    end
  end

  right_vs = [0.30, 0.08, -0.14]
  [-0.24, 0.24].each do |u_pos|
    right_vs.each do |v_pos|
      scene.box_decal(2.35, 2.495, -0.95, width: 2.05, height: 4.95, depth: 1.85, face: :front,
                                          center_u: u_pos, center_v: v_pos, span_u: 0.20, span_v: 0.11,
                                          color: win_hex, offset: 0.02, sort_bias: 0.05)
    end
  end

  # Spire antenna on glass tower.
  scene.pillar(2.35, 5.86, -0.95, height: 1.35, width: 0.12, depth: 0.12, color: CASH_WHITE, anchor: :bottom)
end

def build_scene_art(t)
  pulse = 0.5 + 0.5 * Math.sin(TAU * t * 2.0)
  win_hex = Studio::Color.lerp("#f0bd4d", "#fff19c", pulse * 0.4, space: :oklab)
  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.24,
    tint_amount:  0.16,
    tint_target:  SHADE_TARGET
  )
  add_skyline(scene, win_hex)

  # Crimson aviation beacon pulsing atop the glass spire.
  beacon_p = 0.5 + 0.5 * Math.sin(TAU * t * 4.0)
  scene.billboard(2.35, 7.25, -0.95, sort_bias: 3.0) do |sx, sy|
    glow = circle(8.0 + 4.0 * beacon_p).colored(BEACON_RED).opacity(0.28 + 0.28 * beacon_p)
    core = circle(2.4).colored("#ffb0a8").opacity(0.95)
    Studio.compose(glow, core).move(right: sx, down: sy)
  end

  scene.render(CAMERA, sort: :aabb)
end

def build_clouds(t)
  drift = 28.0 * Math.sin(TAU * t)
  c1 = Studio::Geometry.pill(110.0, 9.0).colored("#f7b278").opacity(0.40).move(right: 68.0 - drift, down: -84.0)
  c2 = Studio::Geometry.pill(74.0, 7.0).colored("#a8586e").opacity(0.48).move(right: -76.0 + drift * 0.7, down: -108.0)
  Studio.compose(c1, c2)
end

SKY_BACKDROP = build_sky_and_mountains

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
    Studio.compose(SKY_BACKDROP, build_clouds(t), build_scene_art(t))
  end
end
