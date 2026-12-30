# frozen_string_literal: true

require_relative "../../lib/studio"

# 119 Psych Dunes Turntable — Full-bleed vertical velvet plum screenprint
# Sculpted octagonal voxel column ocean rotating slowly through a full 360° orbit
# with counter-rotating spiraling blacklight elevation waves.

SEED         = 11_901
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

BG_VELVET    = "#1d0c24"
HALO_PLUM    = "#32143d"
RING_GOLD    = "#e8a329"
RING_MAGENTA = "#c92a76"
SHADE_TARGET = "#16071c"
BASIN_COLOR  = { top: "#381b41", lit: "#28122f", shade: "#150819" }.freeze

CONTOUR_STOPS = [
  "#281031",
  "#4c2246",
  "#566b2e",
  "#d95a26",
  "#d1297a",
  "#eba626",
  "#f7d64e"
].freeze

GRID_SIZE = 10
CELL_STEP = 1.0
COL_WIDTH = 0.995
BASE_Y    = -0.1
MIN_H     = 1.0
MAX_H     = 5.25

def build_column_coords
  half = (GRID_SIZE - 1) * 0.5
  coords = []
  GRID_SIZE.times do |ix|
    GRID_SIZE.times do |iz|
      gx = (ix - half) * CELL_STEP
      gz = (iz - half) * CELL_STEP
      # Carve outer corners into a plush rounded octagonal medallion.
      next if gx.abs + gz.abs > 7.1

      coords << [gx, gz]
    end
  end
  coords.freeze
end

def build_velvet_backdrop(t)
  theta = TAU * t
  bg = rect(296.0, 506.0).colored(BG_VELVET)
  halo = circle(116.0 + 5.0 * Math.sin(theta)).colored(HALO_PLUM).opacity(0.68).move(down: -6.0)

  outer_ring = ring(118.0, 1.15).colored(RING_GOLD).opacity(0.46).move(down: -6.0)
  mid_ring = ring(103.0, 0.85).colored(RING_MAGENTA).opacity(0.48).move(down: -6.0)
  inner_ring = ring(88.0, 0.65).colored("#d95a26").opacity(0.32).move(down: -6.0)

  top_tick = Studio::Geometry.world_path([[-32.0, -168.0], [32.0, -168.0]])
               .outlined(RING_GOLD, width: 1.0).opacity(0.55)
  bot_tick = Studio::Geometry.world_path([[-32.0, 148.0], [32.0, 148.0]])
               .outlined(RING_GOLD, width: 1.0).opacity(0.55)

  Studio.compose(bg, halo, outer_ring, mid_ring, inner_ring, top_tick, bot_tick)
end

def spiral_wave_height(gx, gz, theta)
  dist = Math.sqrt(gx * gx + gz * gz)
  angle = Math.atan2(gz, gx)
  spiral = Math.sin(angle * 2.0 - dist * 0.85 + theta * 2.0)
  pulse = Math.cos(dist * 0.92 - theta) * 0.62
  tilt = Math.sin(gx * 0.45 + gz * 0.45 + theta) * 0.35
  raw = (spiral + pulse + tilt) / 1.97
  shaped = Math.tanh(raw * 1.45) / Math.tanh(1.45)
  Studio::Ease.clamp((shaped + 1.0) * 0.5, 0.0, 1.0)
end

def contour_palette(level)
  banded = Studio::Ease.clamp(level + 0.036 * Math.sin(level * TAU * 4.0), 0.0, 1.0)
  hex = Studio::Color.sample(CONTOUR_STOPS, banded, space: :oklab)
  Studio::Voxel.tones(hex, top_tint: 0.16, lit_tint: 0.02, shade_amount: 0.40, shade_target: SHADE_TARGET)
end

def build_turntable_scene(t)
  theta = TAU * t
  yaw = 35.0 + 360.0 * t
  pitch = 29.0 + 4.5 * Math.sin(theta)
  camera = Studio::Voxel.camera(
    pitch:,
    yaw:,
    scale:  15.6,
    origin: [0.0, 34.0],
    light:  [-0.58, 0.52, 0.80]
  )

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.28,
    tint_amount:  0.18,
    tint_target:  SHADE_TARGET
  )

  scene.prism(
    0.0, -0.82, 0.0,
    radius:       5.45,
    height:       0.80,
    sides:        8,
    rotation_deg: 22.5,
    color:        BASIN_COLOR,
    anchor:       :bottom,
    sort_bias:    -100.0
  )

  COLUMN_COORDS.each do |gx, gz|
    level = spiral_wave_height(gx, gz, theta)
    col_h = Studio::Ease.lerp(MIN_H, MAX_H, level)
    center_y = BASE_Y + col_h * 0.5

    scene.pillar(
      gx, BASE_Y, gz,
      height:    col_h,
      size:      COL_WIDTH,
      color:     contour_palette(level),
      anchor:    :bottom,
      sort_bias: -(center_y * camera.sin_p)
    )
  end

  scene.render(camera, sort: :depth)
end

COLUMN_COORDS = build_column_coords

Studio.sketch(
  preset:        :reel,
  seed:          SEED,
  controls:      false,
  canvas_effect: Studio::Effects.risograph(
    misregistration: 0.24,
    grain:           0.18,
    ink_bleed:       0.14,
    stock:           :cream,
    paper_aging:     0.20,
    seed:            SEED
  )
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(build_velvet_backdrop(t), build_turntable_scene(t))
  end
end
