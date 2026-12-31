# frozen_string_literal: true

require_relative "../../lib/studio"

# 146 Greenhouse Specimen Tide — Sunlit paper-craft 12x12 botanical voxel tray (v2)
# Warm linen-cream cubes rise and fall in a calm diagonal sun-wave while monochrome
# forest-green, moss, and sage specimens bloom open on crests and fold into quiet buds.

SEED         = 146_001
CANVAS_W     = 360
CANVAS_H     = 360
LOOP_SECONDS = 12.0
TAU          = Studio::Ease::TAU

GRID_SIZE = 12
HALF_GRID = (GRID_SIZE - 1) * 0.5 # 5.5
CELL_SIZE = 0.88
HALF_CELL = CELL_SIZE * 0.5
MOTIF_R   = CELL_SIZE * 0.39
MIN_H     = 0.55
MAX_H     = 2.70

# Framed high near-overhead camera with generous balanced margins on all 4 sides
CAM_PITCH  = 66.0
CAM_YAW    = 0.0
CAM_SCALE  = 23.8
CAM_ORIGIN = [0.0, 12.5].freeze
CAM_LIGHT  = [-0.25, 0.92, 0.28].freeze

# Botanical greenhouse monochrome palette
BG_PAPER   = "#f4f2eb"
SHADOW_HEX = "#d7ddd0"
CUBE_LOW   = "#ece9e0"
CUBE_HIGH  = "#faf8f2"
WALL_SHADE = "#7e8b72"
EDGE_LINE  = "#c4cbb9"
RIM_LIGHT  = "#b7c0ab"

FOREST   = "#2f4f3f"
MOSS     = "#588157"
SAGE_LOW = "#869878"
CELADON  = "#a3b18a"
CREAM    = "#faf8f2"

# Precomputed grid cells and crisp paper-craft botanical specimen builders.
module GreenhouseTray
  module_function

  def build_cells(seed:)
    rng = ::Random.new(seed)
    cells = []

    GRID_SIZE.times do |row|
      GRID_SIZE.times do |col|
        gx = col - HALF_GRID
        gz = row - HALF_GRID
        nx = gx / HALF_GRID
        ny = gz / HALF_GRID

        roll = rng.rand
        kind = if roll < 0.35
                 :quad_petal
               elsif roll < 0.60
                 :fern_square
               elsif roll < 0.80
                 :seed_star
               else
                 :twin_leaf
               end

        cells << {
          gx:,
          gz:,
          nx:,
          ny:,
          radius: Math.hypot(nx, ny),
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

    # Gentle diagonal sun-wave using integer temporal harmonics (1x, 2x) for exact loop closure.
    w1 = Math.sin(nx * 1.9 + ny * 1.5 - theta)
    w2 = Math.cos(nx * 1.2 - ny * 1.8 + theta * 2.0 + 0.6)
    w3 = Math.sin(cell[:radius] * 2.2 - theta + 1.1)

    raw_e = 0.50 * w1 + 0.30 * w2 + 0.20 * w3
    elev  = Studio::Ease.apply(:in_out_sine, (0.5 + 0.46 * raw_e).clamp(0.0, 1.0))

    height = MIN_H + elev * (MAX_H - MIN_H)
    ink    = Studio::Color.lerp(SAGE_LOW, FOREST, elev, space: :oklab)
    accent = Studio::Color.lerp(CELADON, MOSS, elev, space: :oklab)
    rot    = cell[:base_deg] + (elev - 0.5) * 32.0
    [elev, height, ink, accent, rot]
  end

  def tray_shadow(camera)
    extent = HALF_GRID + HALF_CELL + 0.32
    pts = [
      camera.project(-extent, 0.0, -extent - 0.35),
      camera.project(extent, 0.0, -extent - 0.35),
      camera.project(extent, 0.0, extent + 0.32),
      camera.project(-extent, 0.0, extent + 0.32)
    ]
    Studio::Geometry.world_path(pts, smooth: false, closed: true).colored(SHADOW_HEX).opacity(0.55)
  end

  def project_local(camera, gx, gz, height, local_pts, rot_deg: 0.0, scale: 1.0)
    rotated = rot_deg.zero? ? local_pts : Studio::Geometry.rotate_points(local_pts, rot_deg)
    rotated.map { |pu, pv| camera.project(gx + pu * MOTIF_R * scale, height, gz + pv * MOTIF_R * scale) }
  end

  def cube_faces(camera, gx, gz, height, elev)
    x0 = gx - HALF_CELL
    x1 = gx + HALF_CELL
    z0 = gz - HALF_CELL
    z1 = gz + HALF_CELL

    top_hex   = Studio::Color.lerp(CUBE_LOW, CUBE_HIGH, elev, space: :oklab)
    front_hex = Studio::Color.shade(top_hex, 0.46 - elev * 0.08, target: WALL_SHADE)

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
            .outlined(RIM_LIGHT, width: 0.65)
            .opacity(0.65)

    [
      Studio::Geometry.world_path(front_pts, smooth: false, closed: true).colored(front_hex),
      Studio::Geometry.world_path(top_pts, smooth: false, closed: true)
        .colored(top_hex)
        .stroke(EDGE_LINE, width: 0.55),
      rim
    ]
  end

  def nested_frame(camera, gx, gz, height, scale, color, width: 0.55, opacity: 0.55)
    corners = [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]
    pts = project_local(camera, gx, gz, height, corners, scale:)
    Studio::Geometry.world_path(pts, smooth: false, closed: true).outlined(color, width:).opacity(opacity)
  end

  def petal_poly(angle_deg, reach, width, offset)
    base = [[0.0, -offset], [width, -offset - reach * 0.48], [0.0, -offset - reach],
            [-width, -offset - reach * 0.48]]
    Studio::Geometry.rotate_points(base, angle_deg)
  end

  def draw_quad_petal(camera, gx, gz, height, elev, ink, accent, rot)
    layers = [nested_frame(camera, gx, gz, height, 0.88, accent, width: 0.45, opacity: 0.42 + elev * 0.25)]
    reach  = 0.52 + elev * 0.26
    width  = 0.21 + elev * 0.08
    offset = 0.08 + elev * 0.08

    4.times do |idx|
      poly = petal_poly(idx * 90.0 + rot, reach, width, offset)
      pts  = project_local(camera, gx, gz, height, poly)
      fill = idx.even? ? ink : accent
      layers << Studio::Geometry.world_path(pts, smooth: true, closed: true).colored(fill)
    end

    cx, cy = camera.project(gx, height, gz)
    layers << circle(1.15 + elev * 0.55).colored(CREAM).move(right: cx, down: cy)
    layers << circle(0.65 + elev * 0.25).colored(ink).move(right: cx, down: cy)
    layers
  end

  def draw_fern_square(camera, gx, gz, height, elev, ink, accent, _rot)
    outer_s = 0.66 + elev * 0.08
    inner_s = 0.28 + elev * 0.16
    layers = [
      nested_frame(camera, gx, gz, height, 0.88, CELADON, width: 0.45, opacity: 0.45 + elev * 0.20),
      nested_frame(camera, gx, gz, height, outer_s, accent, width: 0.55, opacity: 0.62 + elev * 0.25),
      nested_frame(camera, gx, gz, height, inner_s, ink, width: 0.65, opacity: 0.80 + elev * 0.20)
    ]

    [[-1, -1], [1, -1], [1, 1], [-1, 1]].each do |sx, sy|
      tip = outer_s * 0.96
      stem_pts = project_local(camera, gx, gz, height, [[sx * inner_s * 0.92, sy * inner_s * 0.92],
                                                        [sx * tip, sy * tip]])
      layers << Studio::Geometry.world_path(stem_pts, smooth: false, closed: false)
                  .outlined(accent, width: 0.50).opacity(0.68)

      bx, by = camera.project(gx + sx * tip * MOTIF_R, height, gz + sy * tip * MOTIF_R)
      layers << circle(0.65 + elev * 0.50).colored(ink).move(right: bx, down: by)
    end

    cx, cy = camera.project(gx, height, gz)
    layers << circle(0.75 + elev * 0.35).colored(accent).move(right: cx, down: cy)
    layers
  end

  def draw_seed_star(camera, gx, gz, height, elev, ink, accent, rot)
    layers = [nested_frame(camera, gx, gz, height, 0.88, CELADON, width: 0.45, opacity: 0.48)]
    outer = 0.58 + elev * 0.24
    inner = 0.18 + elev * 0.08
    star_pts = Array.new(8) do |idx|
      r = idx.even? ? outer : inner
      angle = Studio::Geometry.deg_to_rad(idx * 45.0)
      [Math.cos(angle) * r, Math.sin(angle) * r]
    end
    pts = project_local(camera, gx, gz, height, star_pts, rot_deg: rot)
    layers << Studio::Geometry.world_path(pts, smooth: false, closed: true).colored(ink)

    inner_pts = project_local(camera, gx, gz, height, star_pts, rot_deg: rot + 45.0, scale: 0.54)
    layers << Studio::Geometry.world_path(inner_pts, smooth: false, closed: true).colored(accent)

    cx, cy = camera.project(gx, height, gz)
    layers << circle(0.70 + elev * 0.35).colored(CREAM).move(right: cx, down: cy)
    layers << circle(0.42 + elev * 0.20).colored(ink).move(right: cx, down: cy)
    layers
  end

  def draw_twin_leaf(camera, gx, gz, height, elev, ink, accent, rot)
    layers = [nested_frame(camera, gx, gz, height, 0.88, CELADON, width: 0.45, opacity: 0.45 + elev * 0.20)]

    # Single lower petiole stem rising to a clean V-fork supporting two distinct pointed leaves
    stem = project_local(camera, gx, gz, height, [[0.0, 0.68], [0.0, 0.18]], rot_deg: rot)
    layers << Studio::Geometry.world_path(stem, smooth: false, closed: false)
                .outlined(ink, width: 0.72).opacity(0.90)

    splay = 22.0 + elev * 16.0
    len   = 0.62 + elev * 0.22
    wid   = 0.18 + elev * 0.06
    [-1.0, 1.0].each do |side|
      raw_leaf = [
        [0.0, 0.0],
        [side * wid, -len * 0.42],
        [side * wid * 0.12, -len],
        [-side * wid * 0.52, -len * 0.46]
      ]
      angled = Studio::Geometry.rotate_points(raw_leaf, side * splay).map { |px, py| [px, py + 0.26] }
      pts = project_local(camera, gx, gz, height, angled, rot_deg: rot)
      fill = side.positive? ? ink : accent
      layers << Studio::Geometry.world_path(pts, smooth: true, closed: true).colored(fill)
    end

    layers
  end

  def specimen_art(camera, cell, height, elev, ink, accent, rot)
    gx = cell[:gx]
    gz = cell[:gz]

    case cell[:kind]
    when :quad_petal  then draw_quad_petal(camera, gx, gz, height, elev, ink, accent, rot)
    when :fern_square then draw_fern_square(camera, gx, gz, height, elev, ink, accent, rot)
    when :seed_star   then draw_seed_star(camera, gx, gz, height, elev, ink, accent, rot)
    when :twin_leaf   then draw_twin_leaf(camera, gx, gz, height, elev, ink, accent, rot)
    end
  end

  def render_frame(cells, camera, t)
    theta = t * TAU
    items = [tray_shadow(camera)]

    # Cells are ordered row-by-row (gz ascending), interleaving each specimen right after its
    # cube top face so raised foreground cubes cleanly occlude blocks and specimens behind them.
    cells.each do |cell|
      elev, height, ink, accent, rot = sample_cell(cell, theta)
      items.concat(cube_faces(camera, cell[:gx], cell[:gz], height, elev))
      items.concat(specimen_art(camera, cell, height, elev, ink, accent, rot))
    end

    Studio.compose(items)
  end
end

cells  = GreenhouseTray.build_cells(seed: SEED)
camera = Studio::Voxel.camera(
  pitch: CAM_PITCH,
  yaw: CAM_YAW,
  scale: CAM_SCALE,
  origin: CAM_ORIGIN,
  light: CAM_LIGHT
)

motion = nothing.animate(every: LOOP_SECONDS) do |_pic, t|
  GreenhouseTray.render_frame(cells, camera, t)
end

show motion, on: BG_PAPER, paper: [CANVAS_W, CANVAS_H]
