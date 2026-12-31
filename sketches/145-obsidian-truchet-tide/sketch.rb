# frozen_string_literal: true

require_relative "../../lib/studio"

# 145 Obsidian Truchet Tide — Inverted-polarity 16x16 Bauhaus/Truchet voxel slab (v2)
# Matte sculpted obsidian cubes rise and fall in a smooth coherent tide while glowing
# full-spectrum Truchet ribbons rotate and breathe in thickness across their top faces.

SEED         = 145_001
CANVAS_W     = 360
CANVAS_H     = 360
LOOP_SECONDS = 12.0
TAU          = Studio::Ease::TAU

GRID_SIZE = 16
HALF_GRID = (GRID_SIZE - 1) * 0.5 # 7.5
CELL_SIZE = 0.90                  # Crisp even void gap between adjacent tiles
HALF_CELL = CELL_SIZE * 0.5
MOTIF_R   = CELL_SIZE * 0.41      # Inscribed inside top face so even glow stays unclipped
MIN_H     = 0.65
MAX_H     = 2.40

# Very high near-overhead camera keeps every top square unobstructed and balanced in 1:1
CAM_PITCH  = 70.0
CAM_YAW    = 0.0
CAM_SCALE  = 20.2
CAM_ORIGIN = [0.0, 9.5].freeze
CAM_LIGHT  = [-0.25, 0.92, 0.28].freeze

BG_VOID      = Studio::Palettes.bg(:void)
SHADE_TARGET = "#07080e"
CUBE_LOW     = "#1b1f2b"
CUBE_HIGH    = "#2c3244"
RIM_HIGHLIGHT = "#5e6a87"

ARC_STEPS = 7

# Precomputed polar spectrum coordinates, tile kinds, and local normalized Truchet strokes.
module TruchetSlab
  module_function

  def build_motif_templates
    # Every point lies within radius <= 1.0 of (0, 0), so rotating by any angle
    # keeps 100% of every curve strictly inside the cube's square top face.
    arc_a = Studio::Geometry.arc_points(1.0, 1.0, center: [-1.0, -1.0], start_deg: 0.0, end_deg: 90.0,
                                                  steps: ARC_STEPS)
    arc_b = Studio::Geometry.arc_points(1.0, 1.0, center: [1.0, 1.0], start_deg: 180.0, end_deg: 270.0,
                                                  steps: ARC_STEPS)
    half_arc = Studio::Geometry.arc_points(0.72, 0.72, center: [0.0, 0.0], start_deg: 0.0, end_deg: 180.0,
                                                       steps: ARC_STEPS + 2)

    {
      arcs: [arc_a, arc_b].freeze,
      diag: [[[-1.0, 0.0], [0.0, -1.0]], [[1.0, 0.0], [0.0, 1.0]]].freeze,
      accent: [half_arc].freeze
    }.freeze
  end

  def build_cells(seed:)
    rng = ::Random.new(seed)
    cells = []

    GRID_SIZE.times do |row|
      GRID_SIZE.times do |col|
        gx = col - HALF_GRID
        gz = row - HALF_GRID
        nx = gx / HALF_GRID
        ny = gz / HALF_GRID

        # Match reference color wheel: red top (0 deg), yellow right-top, green right-bottom,
        # cyan bottom, blue left-bottom, magenta left-top, soft feathered white-pastel center.
        angle_rad = Math.atan2(gx, -gz)
        base_hue  = (angle_rad * 180.0 / Math::PI) % 360.0
        radius    = Math.hypot(nx, ny)
        base_sat  = 0.16 + 0.84 * Studio::Ease.apply(:smoothstep, (radius / 1.05).clamp(0.0, 1.0))

        roll = rng.rand
        kind = if roll < 0.75
                 :arcs
               elsif roll < 0.90
                 :diag
               else
                 :accent
               end

        cells << {
          gx:,
          gz:,
          nx:,
          ny:,
          radius:,
          base_hue:,
          base_sat:,
          kind:,
          base_deg: rng.rand(4) * 90.0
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
    sat        = (cell[:base_sat] + sat_drift).clamp(0.14, 1.0)
    val        = (0.94 + 0.06 * elev).clamp(0.92, 1.0)

    ribbon_hex = Studio::Color.hsv_to_hex(hue, sat, val)
    rot_deg    = cell[:base_deg] + (elev - 0.5) * 90.0
    [elev, height, ribbon_hex, rot_deg, sat_weight]
  end

  def cube_faces(camera, gx, gz, height, elev)
    x0 = gx - HALF_CELL
    x1 = gx + HALF_CELL
    z0 = gz - HALF_CELL
    z1 = gz + HALF_CELL

    top_hex   = Studio::Color.lerp(CUBE_LOW, CUBE_HIGH, elev, space: :oklab)
    front_hex = Studio::Color.shade(top_hex, 0.52, target: SHADE_TARGET)

    front_pts = [
      camera.project(x0, 0.0, z1),
      camera.project(x1, 0.0, z1),
      camera.project(x1, height, z1),
      camera.project(x0, height, z1)
    ]
    top_pts = [
      camera.project(x0, height, z0),
      camera.project(x1, height, z0),
      camera.project(x1, height, z1),
      camera.project(x0, height, z1)
    ]
    rim = Studio::Geometry.world_path([top_pts[3], top_pts[2]], smooth: false, closed: false)
            .outlined(RIM_HIGHLIGHT, width: 0.55)
            .opacity(0.20 + elev * 0.30)

    [
      Studio::Geometry.world_path(front_pts, smooth: false, closed: true).colored(front_hex),
      Studio::Geometry.world_path(top_pts, smooth: false, closed: true).colored(top_hex),
      rim
    ]
  end

  def motif_art(camera, cell, templates, height, elev, ribbon_hex, rot_deg, sat_weight)
    gx      = cell[:gx]
    gz      = cell[:gz]
    core_w  = 1.05 + elev * 1.10
    glow_w  = core_w * 1.85
    glow_op = 0.28 - elev * 0.04
    core_c  = Studio::Color.tint(ribbon_hex, elev * 0.09 * sat_weight)
    paths   = templates.fetch(cell[:kind])
    layers  = []

    paths.each do |local_pts|
      rotated = Studio::Geometry.rotate_points(local_pts, rot_deg)
      scr_pts = rotated.map { |pu, pv| camera.project(gx + pu * MOTIF_R, height, gz + pv * MOTIF_R) }
      stroke_path = Studio::Geometry.world_path(scr_pts, smooth: local_pts.size > 2, closed: false)

      layers << stroke_path.outlined(ribbon_hex, width: glow_w).opacity(glow_op)
      layers << stroke_path.outlined(core_c, width: core_w)
    end

    if cell[:kind] == :accent
      cx, cy = camera.project(gx, height, gz)
      dot_r  = 0.85 + elev * 0.70
      layers << circle(dot_r * 1.45).colored(ribbon_hex).opacity(0.22).move(right: cx, down: cy)
      layers << circle(dot_r).colored(core_c).move(right: cx, down: cy)
    end

    layers
  end

  def render_frame(cells, templates, camera, t)
    theta = t * TAU
    items = []

    # Cells are stored row-by-row (gz ascending), so interleaving each cube's motif right after
    # its top face guarantees exact back-to-front occlusion when foreground cubes rise higher.
    cells.each do |cell|
      elev, height, ribbon_hex, rot_deg, sat_weight = sample_cell(cell, theta)
      items.concat(cube_faces(camera, cell[:gx], cell[:gz], height, elev))
      items.concat(motif_art(camera, cell, templates, height, elev, ribbon_hex, rot_deg, sat_weight))
    end

    Studio.compose(items)
  end
end

templates = TruchetSlab.build_motif_templates
cells     = TruchetSlab.build_cells(seed: SEED)
camera    = Studio::Voxel.camera(
  pitch: CAM_PITCH,
  yaw: CAM_YAW,
  scale: CAM_SCALE,
  origin: CAM_ORIGIN,
  light: CAM_LIGHT
)

motion = nothing.animate(every: LOOP_SECONDS) do |_pic, t|
  TruchetSlab.render_frame(cells, templates, camera, t)
end

show motion, on: BG_VOID, paper: [CANVAS_W, CANVAS_H]
