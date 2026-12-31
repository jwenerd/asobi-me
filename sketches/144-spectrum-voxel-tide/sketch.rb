# frozen_string_literal: true

require_relative "../../lib/studio"

# 144 Spectrum Voxel Tide — Full-bleed 16x16 color-wheel voxel slab (v2)
# Very high near-overhead camera exposes crisp shaded walls without double strokes as
# smooth, coherent cellular clusters breathe and drift softly across neighboring hues.

CANVAS_W     = 360
CANVAS_H     = 360
LOOP_SECONDS = 12.0
TAU          = Studio::Ease::TAU

GRID_SIZE = 16
HALF_GRID = (GRID_SIZE - 1) * 0.5 # 7.5
CELL_SIZE = 0.89                  # Crisp even void gap between adjacent tiles
MIN_H     = 0.65                  # Keeps front walls readable even in troughs
MAX_H     = 2.40

# Very high near-overhead camera keeps every top square unobstructed and aligned to 1:1
CAM_PITCH  = 70.0
CAM_YAW    = 0.0
CAM_SCALE  = 20.8
CAM_ORIGIN = [0.0, 9.5].freeze
CAM_LIGHT  = [-0.25, 0.92, 0.28].freeze

BG_VOID      = Studio::Palettes.bg(:void)
SHADE_TARGET = "#05060b"

# Precomputed polar wheel coordinates for the 16x16 slab.
module SpectrumGrid
  module_function

  def build_cells
    cells = []

    GRID_SIZE.times do |row|
      GRID_SIZE.times do |col|
        gx = col - HALF_GRID
        gz = row - HALF_GRID
        nx = gx / HALF_GRID
        ny = gz / HALF_GRID

        # Match uploaded wheel: red top (0 deg), yellow right-top, green right-bottom,
        # cyan bottom, blue left-bottom, magenta left-top, soft feathered white center.
        angle_rad = Math.atan2(gx, -gz)
        base_hue  = (angle_rad * 180.0 / Math::PI) % 360.0
        radius    = Math.hypot(nx, ny)
        base_sat  = Studio::Ease.apply(:smoothstep, (radius / 1.05).clamp(0.0, 1.0))

        cells << {
          gx:,
          gz:,
          nx:,
          ny:,
          radius:,
          base_hue:,
          base_sat:
        }.freeze
      end
    end

    cells.freeze
  end

  def sample_cell(cell, theta)
    nx = cell[:nx]
    ny = cell[:ny]

    # Smooth coherent spatial harmonics with integer temporal cycles (1x, 2x) for an exact loop seam.
    w1 = Math.sin(nx * 2.1 + ny * 1.3 + theta)
    w2 = Math.cos(nx * 1.5 - ny * 2.2 - theta * 2.0 + 0.7)
    w3 = Math.sin(cell[:radius] * 3.1 - theta + 1.1)

    raw_e = 0.44 * w1 + 0.34 * w2 + 0.22 * w3
    elev  = Studio::Ease.apply(:in_out_sine, (0.5 + 0.46 * raw_e).clamp(0.0, 1.0))

    height     = MIN_H + elev * (MAX_H - MIN_H)
    sat_weight = (cell[:base_sat] * 1.15).clamp(0.0, 1.0)
    hue_drift  = sat_weight * (w1 * 11.0 + w2 * 7.0)
    sat_drift  = (elev - 0.5) * 0.08 * sat_weight
    hue        = (cell[:base_hue] + hue_drift) % 360.0
    sat        = (cell[:base_sat] + sat_drift).clamp(0.0, 1.0)
    val        = (0.88 + 0.12 * elev).clamp(0.82, 1.0)

    hex = Studio::Color.hsv_to_hex(hue, sat, val)
    [height, hex]
  end

  def render_frame(cells, camera, t)
    theta = t * TAU
    scene = Studio::Voxel.scene(stroke: :none)

    cells.each do |cell|
      height, hex = sample_cell(cell, theta)
      tones = {
        top: hex,
        lit: Studio::Color.shade(hex, 0.38, target: SHADE_TARGET),
        shade: Studio::Color.shade(hex, 0.62, target: SHADE_TARGET)
      }
      scene.box(
        cell[:gx], 0.0, cell[:gz],
        width: CELL_SIZE,
        height:,
        depth: CELL_SIZE,
        anchor: :bottom,
        color: tones
      )
    end

    scene.render(camera, sort: :depth)
  end
end

cells  = SpectrumGrid.build_cells
camera = Studio::Voxel.camera(
  pitch: CAM_PITCH,
  yaw: CAM_YAW,
  scale: CAM_SCALE,
  origin: CAM_ORIGIN,
  light: CAM_LIGHT
)

motion = nothing.animate(every: LOOP_SECONDS) do |_pic, t|
  SpectrumGrid.render_frame(cells, camera, t)
end

show motion, on: BG_VOID, paper: [CANVAS_W, CANVAS_H]
