# frozen_string_literal: true

require_relative "../../lib/studio"

# 118 Mustard Horizon Tide — Low-perspective widescreen psychedelic voxel ocean
# Framed inside an uncoated newsprint risograph margin with a giant retro sliced mustard sun-disc
# behind slow-heaving blacklight elevation dunes fading into dusty magenta horizon haze.

SEED         = 11_801
LOOP_SECONDS = 14.0
TAU          = Studio::Ease::TAU

WIN_W        = 428.0
WIN_H        = 216.0
SHADE_TARGET = "#18091f"
HAZE_COLOR   = "#7d2b45"
SUN_GOLD     = "#f2c33e"
SUN_HALO     = "#d65e32"
MARK_INK     = "#3b1c42"

SKY_BANDS = [
  "#210e2a",
  "#2d1234",
  "#41183f",
  "#5a1f45",
  "#742744",
  "#8e3141"
].freeze

CONTOUR_STOPS = [
  "#281131",
  "#4c2246",
  "#596c31",
  "#d65827",
  "#c92a76",
  "#e8a329",
  "#f5d24c"
].freeze

COLS      = 15
ROWS      = 8
CELL_X    = 1.24
CELL_Z    = 1.28
COL_W     = 1.24
COL_D     = 1.28
BASE_Y    = -1.4
MIN_H     = 0.85
MAX_H     = 4.6

CAMERA = Studio::Voxel.camera(
  pitch:       14.0,
  yaw:         0.0,
  scale:       22.0,
  perspective: 26.0,
  origin:      [0.0, 62.0],
  light:       [0.0, 0.58, -0.82]
)

def build_sky_backdrop
  band_h = WIN_H / SKY_BANDS.length + 1.0
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -WIN_H * 0.5 + (idx + 0.5) * (WIN_H / SKY_BANDS.length)
    rect(WIN_W + 2.0, band_h).colored(hex).move(down: y)
  end

  sun_y = -36.0
  halo_outer = circle(92.0).colored(SUN_HALO).opacity(0.20).move(down: sun_y)
  halo_inner = circle(76.0).colored(SUN_HALO).opacity(0.28).move(down: sun_y)
  sun = circle(62.0).colored(SUN_GOLD).move(down: sun_y)

  # Classic 60s/70s horizontal negative-space slices across lower sun-disc.
  slice_specs = [
    { dy: 18.0, h: 3.5, hex: "#41183f" },
    { dy: 30.0, h: 5.2, hex: "#5a1f45" },
    { dy: 43.0, h: 7.2, hex: "#742744" }
  ]
  slices = slice_specs.map do |spec|
    rect(140.0, spec[:h]).colored(spec[:hex]).move(down: sun_y + spec[:dy])
  end

  Studio.compose(*bands, halo_outer, halo_inner, sun, *slices)
end

def build_margin_marks
  border = rect(WIN_W, WIN_H).outlined(MARK_INK, width: 1.2).opacity(0.80)
  corners = [
    [-WIN_W * 0.5 - 12.0, -WIN_H * 0.5 - 12.0],
    [WIN_W * 0.5 + 12.0,  -WIN_H * 0.5 - 12.0],
    [-WIN_W * 0.5 - 12.0,  WIN_H * 0.5 + 12.0],
    [WIN_W * 0.5 + 12.0,   WIN_H * 0.5 + 12.0]
  ]
  marks = corners.map do |cx, cy|
    Studio.compose(
      Studio::Geometry.world_path([[-6.0, 0.0], [6.0, 0.0]]).outlined(MARK_INK, width: 0.7),
      Studio::Geometry.world_path([[0.0, -6.0], [0.0, 6.0]]).outlined(MARK_INK, width: 0.7)
    ).opacity(0.68).move(right: cx, down: cy)
  end
  Studio.compose(border, *marks)
end

def wave_height(gx, gz, theta)
  ridge = Math.sin(theta + gz * 0.55 + Math.sin(gx * 0.28) * 0.85)
  cross = Math.cos(theta * 2.0 - gx * 0.44 + gz * 0.24) * 0.46
  swell = Math.sin(theta + gx * 0.22 - gz * 0.36) * 0.34
  raw = (ridge + cross + swell) / 1.8
  shaped = Math.tanh(raw * 1.4) / Math.tanh(1.4)
  Studio::Ease.clamp((shaped + 1.0) * 0.5, 0.0, 1.0)
end

def horizon_palette(level, depth_ratio)
  banded = Studio::Ease.clamp(level + 0.03 * Math.sin(level * TAU * 4.0), 0.0, 1.0)
  raw_hex = Studio::Color.sample(CONTOUR_STOPS, banded, space: :oklab)
  hazed = Studio::Color.lerp(raw_hex, HAZE_COLOR, depth_ratio * 0.38, space: :oklab)
  top_hex = Studio::Color.tint(hazed, 0.20 * (1.0 - depth_ratio * 0.3))
  lit_hex = Studio::Color.lerp(hazed, SUN_GOLD, 0.14 * (1.0 - depth_ratio * 0.5), space: :oklab)
  shade_hex = Studio::Color.shade(hazed, 0.40, target: SHADE_TARGET)
  { top: top_hex, lit: lit_hex, shade: shade_hex }
end

def build_horizon_scene(t)
  theta = TAU * t
  half_x = (COLS - 1) * 0.5
  half_z = (ROWS - 1) * 0.5

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.26,
    tint_amount:  0.18,
    tint_target:  SHADE_TARGET
  )

  ROWS.times do |iz|
    # iz=0 is farthest back (-z); iz=ROWS-1 is nearest (+z).
    depth_ratio = 1.0 - iz.to_f / (ROWS - 1)
    gz = (iz - half_z) * CELL_Z - 1.2

    COLS.times do |ix|
      gx = (ix - half_x) * CELL_X
      level = wave_height(gx, gz, theta)
      col_h = Studio::Ease.lerp(MIN_H, MAX_H, level)
      center_y = BASE_Y + col_h * 0.5

      scene.box(
        gx, BASE_Y, gz,
        width:     COL_W,
        height:    col_h,
        depth:     COL_D,
        color:     horizon_palette(level, depth_ratio),
        anchor:    :bottom,
        sort_bias: -(center_y * CAMERA.sin_p)
      )
    end
  end

  scene.render(CAMERA, sort: :depth)
end

SKY_BACKDROP = build_sky_backdrop
MARGIN_MARKS = build_margin_marks
WINDOW_CLIP  = rect(WIN_W, WIN_H)

Studio.sketch(
  preset:        :widescreen,
  seed:          SEED,
  controls:      false,
  canvas_effect: Studio::Effects.risograph(
    misregistration: 0.26,
    grain:           0.18,
    ink_bleed:       0.16,
    stock:           :newsprint,
    paper_aging:     0.22,
    seed:            SEED
  )
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    pulse = 1.0 + 0.04 * Math.sin(TAU * t)
    sun_glow = circle(94.0 * pulse).colored(SUN_GOLD).opacity(0.09).move(down: -36.0)
    window_content = Studio.compose(SKY_BACKDROP, sun_glow, build_horizon_scene(t))
                       .clipped_by(WINDOW_CLIP)
    Studio.compose(window_content, MARGIN_MARKS)
  end
end
