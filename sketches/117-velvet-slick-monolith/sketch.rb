# frozen_string_literal: true

require_relative "../../lib/studio"

# 117 Velvet Slick Monolith — Framed square risograph voxel column ocean
# Continuous 10x10 molten heightfield heaving in viscous blacklight elevation bands
# inside a deep velvet plum print window with cream paper registration margins.

SEED         = 11_701
LOOP_SECONDS = 12.0
TAU          = Studio::Ease::TAU

WINDOW_SIZE  = 292.0
WINDOW_BG    = "#221029"
MARK_INK     = "#3b1c42"
MARK_GOLD    = "#c89124"
SHADE_TARGET = "#190a1f"
PLINTH_COLOR = { top: "#371b40", lit: "#2a1430", shade: "#180a1c" }.freeze
HALO_COLOR   = "#34163e"

CONTOUR_STOPS = [
  "#2a1232",
  "#4c2246",
  "#5b6e32",
  "#d65827",
  "#c92a76",
  "#e8a329",
  "#f5d24c"
].freeze

GRID_SIZE = 10
CELL_STEP = 1.0
COL_WIDTH = 0.995
BASE_Y    = -0.15
MIN_H     = 1.05
MAX_H     = 5.45

CAMERA = Studio::Voxel.camera(
  pitch:  28.0,
  yaw:    38.0,
  scale:  19.4,
  origin: [0.0, 56.0],
  light:  [-0.58, 0.52, 0.80]
)

def build_poster_frame
  window = square(WINDOW_SIZE).colored(WINDOW_BG)
  border = square(WINDOW_SIZE).outlined(MARK_INK, width: 1.1).opacity(0.75)
  inner_hairline = square(WINDOW_SIZE - 12.0).outlined(MARK_GOLD, width: 0.65).opacity(0.45)

  offsets = [[-162.0, -162.0], [162.0, -162.0], [-162.0, 162.0], [162.0, 162.0]]
  marks = offsets.map do |cx, cy|
    Studio.compose(
      ring(4.8, 0.7).colored(MARK_INK),
      Studio::Geometry.world_path([[-8.5, 0.0], [8.5, 0.0]]).outlined(MARK_INK, width: 0.65),
      Studio::Geometry.world_path([[0.0, -8.5], [0.0, 8.5]]).outlined(MARK_INK, width: 0.65)
    ).opacity(0.72).move(right: cx, down: cy)
  end

  glow = circle(108.0).colored(HALO_COLOR).opacity(0.45).move(down: -4.0)
  Studio.compose(window, glow, border, inner_hairline, *marks)
end

def wave_height(gx, gz, theta)
  dist = Math.sqrt(gx * gx + gz * gz)
  swell_a = Math.sin(theta + gx * 0.62 + gz * 0.34)
  swell_b = Math.cos(theta * 2.0 - gx * 0.42 + gz * 0.68) * 0.52
  radial = Math.sin(theta - dist * 0.92) * 0.48
  raw = (swell_a + swell_b + radial) / 2.0
  # Slight gentle plateau shaping adds liquid lava-lamp roundness to crests & troughs.
  shaped = Math.tanh(raw * 1.45) / Math.tanh(1.45)
  Studio::Ease.clamp((shaped + 1.0) * 0.5, 0.0, 1.0)
end

def contour_palette(level)
  banded = Studio::Ease.clamp(level + 0.032 * Math.sin(level * TAU * 4.0), 0.0, 1.0)
  hex = Studio::Color.sample(CONTOUR_STOPS, banded, space: :oklab)
  Studio::Voxel.tones(hex, top_tint: 0.16, lit_tint: 0.02, shade_amount: 0.38, shade_target: SHADE_TARGET)
end

def build_monolith_scene(t)
  theta = TAU * t
  half = (GRID_SIZE - 1) * 0.5
  plinth_span = GRID_SIZE * CELL_STEP + 0.55

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.28,
    tint_amount:  0.18,
    tint_target:  SHADE_TARGET
  )

  scene.slab(
    0.0, -1.18, 0.0,
    width:     plinth_span,
    depth:     plinth_span,
    height:    1.02,
    color:     PLINTH_COLOR,
    anchor:    :bottom,
    sort_bias: -100.0
  )

  GRID_SIZE.times do |ix|
    GRID_SIZE.times do |iz|
      gx = (ix - half) * CELL_STEP
      gz = (iz - half) * CELL_STEP
      level = wave_height(gx, gz, theta)
      col_h = Studio::Ease.lerp(MIN_H, MAX_H, level)
      center_y = BASE_Y + col_h * 0.5

      scene.pillar(
        gx, BASE_Y, gz,
        height:    col_h,
        size:      COL_WIDTH,
        color:     contour_palette(level),
        anchor:    :bottom,
        sort_bias: -(center_y * CAMERA.sin_p)
      )
    end
  end

  scene.render(CAMERA, sort: :depth)
end

POSTER_FRAME = build_poster_frame

Studio.sketch(
  preset:        :square,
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
    Studio.compose(POSTER_FRAME, build_monolith_scene(t))
  end
end
