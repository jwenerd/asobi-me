# frozen_string_literal: true

require_relative "../../lib/studio"

# 147 Azulejo Tile Tide — Full-bleed 16x16 Portuguese white-and-blue ceramic mosaic
# 8x8 repeating 2x2 modular rosette panels stay locked in alignment as a sunlit courtyard
# wave lifts tiles, brightens their white glaze, and deepens delft blue into royal cobalt.

CANVAS_W     = 360
CANVAS_H     = 360
LOOP_SECONDS = 12.0
TAU          = Studio::Ease::TAU

GRID_SIZE = 16
HALF_GRID = (GRID_SIZE - 1) * 0.5 # 7.5
CELL_SIZE = 0.91
HALF_CELL = CELL_SIZE * 0.5
MOTIF_R   = CELL_SIZE * 0.49
MIN_H     = 0.55
MAX_H     = 2.35

# High near-overhead camera keeps every 2x2 rosette crisp and tightly packed
CAM_PITCH  = 70.0
CAM_YAW    = 0.0
CAM_SCALE  = 20.6
CAM_ORIGIN = [0.0, 9.5].freeze
CAM_LIGHT  = [-0.25, 0.92, 0.28].freeze

# White & Cobalt Portuguese Azulejo palette
BG_MORTAR    = "#dce3ec"
TILE_LOW     = "#f0f4f9"
TILE_HIGH    = "#ffffff"
WALL_SHADE   = "#556f96"
EDGE_HAIR    = "#c6d1e0"
RIM_GLAZE    = "#e8eff8"

DELFT_SKY    = "#6f97cf"
AZULEJO_BLUE = "#2b62b8"
ROYAL_COBALT = "#173f8f"

ARC_STEPS = 7

# Precomputed modular 2x2 Azulejo quadrant curves and grid coordinates.
module AzulejoWall
  module_function

  def build_templates
    # Canonical curves for the top-left tile of a 2x2 rosette (inner corner at [+1, +1]).
    # Mirroring (u, v) -> (u * sx, v * sy) locks all 4 quadrants into seamless grand rosettes.
    inner_ring = Studio::Geometry.arc_points(0.96, 0.96, center: [1.0, 1.0],
                                                         start_deg: 180.0, end_deg: 270.0, steps: ARC_STEPS)
    inner_petal_arc = Studio::Geometry.arc_points(0.56, 0.56, center: [1.0, 1.0],
                                                              start_deg: 180.0, end_deg: 270.0, steps: ARC_STEPS)
    inner_petal = [[1.0, 1.0]] + inner_petal_arc
    inner_core_arc = Studio::Geometry.arc_points(0.28, 0.28, center: [1.0, 1.0],
                                                             start_deg: 180.0, end_deg: 270.0, steps: ARC_STEPS - 2)
    inner_core = [[1.0, 1.0]] + inner_core_arc

    outer_fan_arc = Studio::Geometry.arc_points(0.54, 0.54, center: [-1.0, -1.0],
                                                            start_deg: 0.0, end_deg: 90.0, steps: ARC_STEPS - 1)
    outer_fan = [[-1.0, -1.0]] + outer_fan_arc
    outer_rim = Studio::Geometry.arc_points(0.72, 0.72, center: [-1.0, -1.0],
                                                        start_deg: 0.0, end_deg: 90.0, steps: ARC_STEPS - 1)

    # Diagonal diamond leaf bridging inner rosette and outer corner fan
    diamond_leaf = [
      [-0.36, -0.36],
      [-0.10, -0.34],
      [0.24, 0.0],
      [0.34, 0.34],
      [0.0, 0.24],
      [-0.34, -0.10]
    ]

    {
      inner_ring: inner_ring.freeze,
      inner_petal: inner_petal.freeze,
      inner_core: inner_core.freeze,
      outer_fan: outer_fan.freeze,
      outer_rim: outer_rim.freeze,
      diamond_leaf: diamond_leaf.freeze
    }.freeze
  end

  def build_cells
    cells = []

    GRID_SIZE.times do |row|
      GRID_SIZE.times do |col|
        gx = col - HALF_GRID
        gz = row - HALF_GRID
        nx = gx / HALF_GRID
        ny = gz / HALF_GRID

        cells << {
          gx:,
          gz:,
          nx:,
          ny:,
          radius: Math.hypot(nx, ny),
          sx: col.even? ? 1.0 : -1.0,
          sy: row.even? ? 1.0 : -1.0
        }.freeze
      end
    end

    cells.freeze
  end

  def sample_cell(cell, theta)
    nx = cell[:nx]
    ny = cell[:ny]

    # Sunlit courtyard wave: smooth coherent diagonal swells with integer cycles (1x, 2x).
    w1 = Math.sin(nx * 1.9 + ny * 1.5 - theta)
    w2 = Math.cos(nx * 1.3 - ny * 1.9 + theta * 2.0 + 0.8)
    w3 = Math.sin(cell[:radius] * 2.4 - theta + 1.0)

    raw_e = 0.48 * w1 + 0.32 * w2 + 0.20 * w3
    elev  = Studio::Ease.apply(:in_out_sine, (0.5 + 0.46 * raw_e).clamp(0.0, 1.0))

    height    = MIN_H + elev * (MAX_H - MIN_H)
    primary   = Studio::Color.lerp(AZULEJO_BLUE, ROYAL_COBALT, elev, space: :oklab)
    secondary = Studio::Color.lerp(DELFT_SKY, AZULEJO_BLUE, elev, space: :oklab)
    [elev, height, primary, secondary]
  end

  def project_tile_pts(camera, cell, height, local_pts)
    gx = cell[:gx]
    gz = cell[:gz]
    sx = cell[:sx]
    sy = cell[:sy]
    local_pts.map { |pu, pv| camera.project(gx + pu * sx * MOTIF_R, height, gz + pv * sy * MOTIF_R) }
  end

  def tile_faces(camera, cell, height, elev)
    gx = cell[:gx]
    gz = cell[:gz]
    x0 = gx - HALF_CELL
    x1 = gx + HALF_CELL
    z0 = gz - HALF_CELL
    z1 = gz + HALF_CELL

    top_hex   = Studio::Color.lerp(TILE_LOW, TILE_HIGH, elev, space: :oklab)
    front_hex = Studio::Color.shade(top_hex, 0.44 - elev * 0.10, target: WALL_SHADE)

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
            .outlined(RIM_GLAZE, width: 0.6)
            .opacity(0.45 + elev * 0.40)

    [
      Studio::Geometry.world_path(front_pts, smooth: false, closed: true).colored(front_hex),
      Studio::Geometry.world_path(top_pts, smooth: false, closed: true)
        .colored(top_hex)
        .stroke(EDGE_HAIR, width: 0.45),
      rim
    ]
  end

  def azulejo_art(camera, cell, templates, height, elev, primary, secondary)
    line_w = 0.65 + elev * 0.40
    thin_w = 0.42 + elev * 0.28

    inner_ring = project_tile_pts(camera, cell, height, templates[:inner_ring])
    inner_petal = project_tile_pts(camera, cell, height, templates[:inner_petal])
    inner_core = project_tile_pts(camera, cell, height, templates[:inner_core])
    outer_fan = project_tile_pts(camera, cell, height, templates[:outer_fan])
    outer_rim = project_tile_pts(camera, cell, height, templates[:outer_rim])
    diamond = project_tile_pts(camera, cell, height, templates[:diamond_leaf])

    dot_a = camera.project(cell[:gx] + 0.02 * cell[:sx] * MOTIF_R, height,
                           cell[:gz] + 0.72 * cell[:sy] * MOTIF_R)
    dot_b = camera.project(cell[:gx] + 0.72 * cell[:sx] * MOTIF_R, height,
                           cell[:gz] + 0.02 * cell[:sy] * MOTIF_R)
    dot_r = 0.72 + elev * 0.34

    [
      Studio::Geometry.world_path(outer_fan, smooth: false, closed: true).colored(secondary),
      Studio::Geometry.world_path(outer_rim, smooth: true, closed: false).outlined(primary, width: thin_w),
      Studio::Geometry.world_path(inner_petal, smooth: false, closed: true).colored(primary),
      Studio::Geometry.world_path(inner_core, smooth: false, closed: true).colored(TILE_HIGH),
      Studio::Geometry.world_path(inner_ring, smooth: true, closed: false).outlined(primary, width: line_w),
      Studio::Geometry.world_path(diamond, smooth: false, closed: true).colored(secondary)
        .stroke(primary, width: thin_w),
      circle(dot_r).colored(primary).move(right: dot_a[0], down: dot_a[1]),
      circle(dot_r).colored(primary).move(right: dot_b[0], down: dot_b[1])
    ]
  end

  def render_frame(cells, templates, camera, t)
    theta = t * TAU
    items = []

    # Row-by-row back-to-front interleaving ensures raised foreground tiles cleanly occlude
    # both the ceramic body and cobalt brushwork of tiles behind them.
    cells.each do |cell|
      elev, height, primary, secondary = sample_cell(cell, theta)
      items.concat(tile_faces(camera, cell, height, elev))
      items.concat(azulejo_art(camera, cell, templates, height, elev, primary, secondary))
    end

    Studio.compose(items)
  end
end

templates = AzulejoWall.build_templates
cells     = AzulejoWall.build_cells
camera    = Studio::Voxel.camera(
  pitch: CAM_PITCH,
  yaw: CAM_YAW,
  scale: CAM_SCALE,
  origin: CAM_ORIGIN,
  light: CAM_LIGHT
)

motion = nothing.animate(every: LOOP_SECONDS) do |_pic, t|
  AzulejoWall.render_frame(cells, templates, camera, t)
end

show motion, on: BG_MORTAR, paper: [CANVAS_W, CANVAS_H]
