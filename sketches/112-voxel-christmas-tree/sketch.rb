# frozen_string_literal: true

require_relative "../../lib/studio"

# 112 Voxel Christmas Tree — Chunky 25-degree orthographic rotating voxel diorama
# Framed for 9:16 vertical Reels against a cozy midnight sky with a 4-step pixel-light chase.

SEED         = 11_201
CANVAS_W     = 270
CANVAS_H     = 480
LOOP_SECONDS = 12.0
FPS          = 30
TOTAL_FRAMES = Integer(LOOP_SECONDS * FPS)
TAU          = Studio::Ease::TAU

# Elevated 25-degree orthographic camera
PITCH_DEG = 25.0
PITCH_RAD = Studio::Geometry.deg_to_rad(PITCH_DEG)
SIN_P     = Math.sin(PITCH_RAD)
COS_P     = Math.cos(PITCH_RAD)
SCALE     = 13.0
CENTER_X  = 0.0
CENTER_Y  = 66.0

# Camera-relative horizontal key light (upper-front-left)
LIGHT_X = -0.55
LIGHT_Z = 0.835

# Cozy midnight voxel palette
BG_MIDNIGHT = "#0c1020"
HALO_INDIGO = "#1a284b"

FACE_PALETTES = {
  slate:   { top: "#38475e", lit: "#253347", shade: "#141d2e" }.freeze,
  snow:    { top: "#f2f7fc", lit: "#d2dfed", shade: "#99aec7" }.freeze,
  trunk:   { top: "#825432", lit: "#613c21", shade: "#3e2413" }.freeze,
  pine_a:  { top: "#439964", lit: "#2c7049", shade: "#194830" }.freeze,
  pine_b:  { top: "#368556", lit: "#245f3f", shade: "#153d29" }.freeze,
  pine_c:  { top: "#4ea86f", lit: "#347c52", shade: "#1d5236" }.freeze,
  gift_r:  { top: "#e34f5e", lit: "#c43545", shade: "#871f2c" }.freeze,
  gift_t:  { top: "#3fd1c3", lit: "#25a397", shade: "#166b64" }.freeze,
  gift_a:  { top: "#fbbf24", lit: "#d98e0b", shade: "#925706" }.freeze,
  rib_g:   { top: "#ffe27a", lit: "#f5c23b", shade: "#b88612" }.freeze,
  rib_c:   { top: "#faf6ee", lit: "#ded6c5", shade: "#a89f8e" }.freeze,
  rib_r:   { top: "#d94352", lit: "#a62936", shade: "#6e1720" }.freeze,
  star:    { top: "#fff3b0", lit: "#ffd166", shade: "#d99214" }.freeze,
  star_hi: { top: "#fffbe6", lit: "#ffe27a", shade: "#f5b82e" }.freeze
}.freeze

LIGHT_PALETTES = {
  gold:    {
    dim: { top: "#9e7c2f", lit: "#7a5e22", shade: "#523e15" }.freeze,
    on:  { top: "#fff5b8", lit: "#ffd95e", shade: "#e09f1f" }.freeze
  }.freeze,
  crimson: {
    dim: { top: "#993244", lit: "#732331", shade: "#4d1520" }.freeze,
    on:  { top: "#ff99aa", lit: "#ff4d6d", shade: "#d42646" }.freeze
  }.freeze,
  cyan:    {
    dim: { top: "#297496", lit: "#1f5770", shade: "#143a4c" }.freeze,
    on:  { top: "#b8ecff", lit: "#48c9ff", shade: "#1d94d1" }.freeze
  }.freeze,
  mint:    {
    dim: { top: "#2e7a62", lit: "#225c49", shade: "#163d31" }.freeze,
    on:  { top: "#c4ffea", lit: "#5cecb9", shade: "#25b585" }.freeze
  }.freeze
}.freeze

# Face normal definitions: [nx, ny, nz] and 4 corner offsets in CCW order
CUBE_FACES = [
  { normal: [0, 1, 0],  corners: [[-0.5, 0.5, -0.5], [0.5, 0.5, -0.5], [0.5, 0.5, 0.5], [-0.5, 0.5, 0.5]] },
  { normal: [1, 0, 0],  corners: [[0.5, -0.5, -0.5], [0.5, 0.5, -0.5], [0.5, 0.5, 0.5], [0.5, -0.5, 0.5]] },
  { normal: [-1, 0, 0], corners: [[-0.5, -0.5, 0.5], [-0.5, 0.5, 0.5], [-0.5, 0.5, -0.5], [-0.5, -0.5, -0.5]] },
  { normal: [0, 0, 1],  corners: [[-0.5, -0.5, 0.5], [0.5, -0.5, 0.5], [0.5, 0.5, 0.5], [-0.5, 0.5, 0.5]] },
  { normal: [0, 0, -1], corners: [[0.5, -0.5, -0.5], [-0.5, -0.5, -0.5], [-0.5, 0.5, -0.5], [0.5, 0.5, -0.5]] }
].freeze

# Deterministic builder for the chunky voxel Christmas tree, gifts, plinth, and star.
module TreeModel
  module_function

  def build(seed:)
    rng = ::Random.new(seed)
    voxels = {}

    add_plinth(voxels)
    add_trunk_and_gifts(voxels)
    add_foliage(voxels, rng)
    add_ornaments(voxels)
    add_star(voxels)

    voxels
  end

  def add_plinth(voxels)
    (-4..4).each do |x|
      (-4..4).each do |z|
        # Softened octagonal corner chamfer for a floating tabletop island look
        next if (x.abs + z.abs) > 7

        voxels[[x, -1, z]] = { role: :slate }
        voxels[[x, 0, z]]  = { role: :snow }
      end
    end

    # Tiny snow drift cubes resting near outer edges
    [[3, 1, -2], [-3, 1, 2], [-1, 1, -3], [2, 1, 3]].each do |pos|
      voxels[pos] = { role: :snow }
    end
  end

  def add_trunk_and_gifts(voxels)
    voxels[[0, 1, 0]] = { role: :trunk }
    voxels[[0, 2, 0]] = { role: :trunk }

    # Four small wrapped-gift cubes around the base, visible under the tree skirt from 45 degrees
    gifts = [
      { pos: [3, 1, 1],   body: :gift_r, ribbon: :rib_g },
      { pos: [-1, 1, 3],  body: :gift_t, ribbon: :rib_c },
      { pos: [-3, 1, -1], body: :gift_a, ribbon: :rib_r },
      { pos: [1, 1, -3],  body: :gift_r, ribbon: :rib_g }
    ]

    gifts.each do |g|
      voxels[g[:pos]] = { role: g[:body], ribbon: g[:ribbon] }
    end
  end

  def add_foliage(voxels, rng)
    pine_roles = %i[pine_a pine_b pine_c]

    tiers = [
      [3, ->(x, z) { x.abs <= 3 && z.abs <= 3 && (x.abs + z.abs) <= 5 }],
      [4, ->(x, z) { x.abs <= 2 && z.abs <= 2 }],
      [5, ->(x, z) { x.abs <= 3 && z.abs <= 3 && (x.abs + z.abs) <= 4 }],
      [6, ->(x, z) { x.abs <= 2 && z.abs <= 2 && (x.abs + z.abs) <= 3 }],
      [7, ->(x, z) { x.abs <= 2 && z.abs <= 2 && (x.abs + z.abs) <= 3 }],
      [8, ->(x, z) { (x.abs <= 1 && z.abs <= 1) || ((x.abs + z.abs) == 2 && (x.zero? || z.zero?)) }],
      [9, ->(x, z) { x.abs <= 1 && z.abs <= 1 }],
      [10, ->(x, z) { (x.abs + z.abs) <= 1 }],
      [11, ->(x, z) { x.zero? && z.zero? }]
    ]

    tiers.each do |y, predicate|
      (-3..3).each do |x|
        (-3..3).each do |z|
          next unless predicate.call(x, z)

          # Subtle checkered/seeded green variation keeps adjacent voxel steps crisp
          pick = ((x + y + z).even? ? 0 : 1) + (rng.rand < 0.25 ? 1 : 0)
          voxels[[x, y, z]] = { role: pine_roles[pick % pine_roles.length] }
        end
      end
    end
  end

  def add_ornaments(voxels)
    # Ordered ascending spiral so the 4-step quantized light chase climbs smoothly around the tree
    spiral_lights = [
      { pos: [3, 3, 1],   color: :crimson, step: 0 },
      { pos: [2, 3, 3],   color: :gold,    step: 1 },
      { pos: [-1, 3, 3],  color: :cyan,    step: 2 },
      { pos: [-3, 3, 2],  color: :mint,    step: 3 },
      { pos: [-3, 3, -1], color: :crimson, step: 0 },
      { pos: [-2, 3, -3], color: :gold,    step: 1 },
      { pos: [1, 3, -3],  color: :cyan,    step: 2 },
      { pos: [3, 3, -2],  color: :mint,    step: 3 },
      { pos: [2, 4, 2],   color: :gold,    step: 0 },
      { pos: [-2, 4, 2],  color: :crimson, step: 1 },
      { pos: [-2, 4, -2], color: :mint,    step: 2 },
      { pos: [2, 4, -2],  color: :cyan,    step: 3 },
      { pos: [3, 5, 0],   color: :cyan,    step: 0 },
      { pos: [1, 5, 3],   color: :crimson, step: 1 },
      { pos: [-3, 5, 0],  color: :gold,    step: 2 },
      { pos: [-1, 5, -3], color: :mint,    step: 3 },
      { pos: [2, 6, 1],   color: :mint,    step: 0 },
      { pos: [-1, 6, 2],  color: :gold,    step: 1 },
      { pos: [-2, 6, -1], color: :crimson, step: 2 },
      { pos: [1, 6, -2],  color: :cyan,    step: 3 },
      { pos: [1, 7, 2],   color: :gold,    step: 0 },
      { pos: [-2, 7, 1],  color: :cyan,    step: 1 },
      { pos: [-1, 7, -2], color: :mint,    step: 2 },
      { pos: [2, 7, -1],  color: :crimson, step: 3 },
      { pos: [2, 8, 0],   color: :crimson, step: 0 },
      { pos: [0, 8, 2],   color: :gold,    step: 1 },
      { pos: [-2, 8, 0],  color: :cyan,    step: 2 },
      { pos: [0, 8, -2],  color: :mint,    step: 3 },
      { pos: [1, 9, 1],   color: :gold,    step: 0 },
      { pos: [-1, 9, 1],  color: :crimson, step: 1 },
      { pos: [-1, 9, -1], color: :cyan,    step: 2 },
      { pos: [1, 9, -1],  color: :mint,    step: 3 },
      { pos: [1, 10, 0],  color: :cyan,    step: 0 },
      { pos: [0, 10, 1],  color: :gold,    step: 1 },
      { pos: [-1, 10, 0], color: :crimson, step: 2 },
      { pos: [0, 10, -1], color: :mint,    step: 3 }
    ]

    spiral_lights.each do |l|
      voxels[l[:pos]] = { role: :light, color: l[:color], step: l[:step] }
    end
  end

  def add_star(voxels)
    # 3D chunky voxel cross-star crystal sitting cleanly atop the crown spire
    voxels[[0, 12, 0]]  = { role: :star }
    voxels[[0, 13, 0]]  = { role: :star_hi }
    voxels[[0, 14, 0]]  = { role: :star }
    voxels[[1, 13, 0]]  = { role: :star }
    voxels[[-1, 13, 0]] = { role: :star }
    voxels[[0, 13, 1]]  = { role: :star }
    voxels[[0, 13, -1]] = { role: :star }
  end
end

# Pure-Ruby 45-degree orthographic voxel renderer with exact painter's-order traversal.
module VoxelRenderer
  module_function

  def project(px, py, pz, cos_y, sin_y)
    rx = px * cos_y - pz * sin_y
    rz = px * sin_y + pz * cos_y
    [
      rx * SCALE + CENTER_X,
      (-py * COS_P + rz * SIN_P) * SCALE + CENTER_Y
    ]
  end

  def face_color(palette, nx, ny, nz, cos_y, sin_y)
    return palette[:top] if ny.positive?

    rnx = nx * cos_y - nz * sin_y
    rnz = nx * sin_y + nz * cos_y
    dot = rnx * LIGHT_X + rnz * LIGHT_Z
    u = ((dot + 1.0) * 0.5).clamp(0.0, 1.0)
    Studio::Color.lerp(palette[:shade], palette[:lit], u, space: :oklab)
  end

  def palette_for(meta, chase_step)
    if meta[:role] == :light
      active = (meta[:step] == chase_step)
      return LIGHT_PALETTES.fetch(meta[:color])[active ? :on : :dim]
    end

    FACE_PALETTES.fetch(meta[:role])
  end

  def render(voxels, yaw:, chase_step:, star_pulse:, t:)
    cos_y = Math.cos(yaw)
    sin_y = Math.sin(yaw)

    # Camera direction in model space (rotating [0, sin_p, cos_p] by -yaw)
    cam_x = SIN_P * 0.0 + COS_P * sin_y
    cam_z = COS_P * cos_y

    # Exact orthographic back-to-front ordering along all 3 grid axes
    xs = cam_x >= 0.0 ? (-4..4).to_a : (-4..4).to_a.reverse
    zs = cam_z >= 0.0 ? (-4..4).to_a : (-4..4).to_a.reverse
    ys = (-1..14).to_a

    faces = []
    glows = []

    xs.each do |vx|
      zs.each do |vz|
        ys.each do |vy|
          meta = voxels[[vx, vy, vz]]
          next unless meta

          pal = palette_for(meta, chase_step)
          active_light = (meta[:role] == :light && meta[:step] == chase_step)
          star_voxel = (meta[:role] == :star || meta[:role] == :star_hi)
          light_visible = false

          CUBE_FACES.each do |face|
            nx, ny, nz = face[:normal]
            # Occlusion culling: skip hidden interior faces shared with occupied neighbors
            next if voxels.key?([vx + nx, vy + ny, vz + nz])

            # Backface culling against camera-facing vector in model space
            next unless (nx * cam_x + ny * SIN_P + nz * cam_z) > 1e-4

            pts = face[:corners].map do |cx, cy, cz|
              project(vx + cx, vy + cy, vz + cz, cos_y, sin_y)
            end
            fill = face_color(pal, nx, ny, nz, cos_y, sin_y)
            # Subtle cool ambient occlusion tint beneath the tree skirt and gifts
            fill = Studio::Color.lerp(fill, "#7f99bd", meta[:ao], space: :oklab) if ny.positive? && meta[:ao]

            poly = Studio::Geometry.world_path(pts, smooth: false, closed: true)
            # Same-color hairline stroke prevents subpixel anti-aliasing cracks between voxels
            faces << (poly.colored(fill) + poly.outlined(fill, width: 0.4))

            # Render crisp ribbon bands across top and vertical side faces of wrapped gifts
            if meta[:ribbon]
              r_pal = FACE_PALETTES.fetch(meta[:ribbon])
              if ny.positive?
                faces << ribbon_cap(vx, vy, vz, cos_y, sin_y, r_pal[:top])
              else
                r_fill = face_color(r_pal, nx, ny, nz, cos_y, sin_y)
                faces << ribbon_side(vx, vy, vz, nx, nz, cos_y, sin_y, r_fill)
              end
            end

            light_visible = true if active_light
          end

          if light_visible
            gx, gy = project(vx, vy + 0.15, vz, cos_y, sin_y)
            glows << Asobi.circle(8.5).colored(pal[:lit]).opacity(0.42).glowing(0.9).move(right: gx, down: gy)
          end

          next unless star_voxel && meta[:role] == :star_hi

          sx, sy = project(vx, vy, vz, cos_y, sin_y)
          glow_r = 22.0 + star_pulse * 6.0
          glow_o = 0.28 + star_pulse * 0.14
          glows << Asobi.circle(glow_r).colored("#ffe27a").opacity(glow_o).glowing(1.0).move(right: sx, down: sy)
          glows << star_sparkles(sx, sy, t)
        end
      end
    end

    Studio.compose(
      faces.reduce(Asobi.nothing, :+),
      glows.reduce(Asobi.nothing, :+)
    )
  end

  def ribbon_cap(vx, vy, vz, cos_y, sin_y, color)
    strip_a = [[-0.5, 0.502, -0.14], [0.5, 0.502, -0.14], [0.5, 0.502, 0.14], [-0.5, 0.502, 0.14]]
    strip_b = [[-0.14, 0.502, -0.5], [0.14, 0.502, -0.5], [0.14, 0.502, 0.5], [-0.14, 0.502, 0.5]]
    bow     = [[-0.18, 0.508, -0.18], [0.18, 0.508, -0.18], [0.18, 0.508, 0.18], [-0.18, 0.508, 0.18]]
    pts_a = strip_a.map { |cx, cy, cz| project(vx + cx, vy + cy, vz + cz, cos_y, sin_y) }
    pts_b = strip_b.map { |cx, cy, cz| project(vx + cx, vy + cy, vz + cz, cos_y, sin_y) }
    pts_bow = bow.map { |cx, cy, cz| project(vx + cx, vy + cy, vz + cz, cos_y, sin_y) }
    Studio::Geometry.world_path(pts_a, closed: true).colored(color) +
      Studio::Geometry.world_path(pts_b, closed: true).colored(color) +
      Studio::Geometry.world_path(pts_bow, closed: true).colored(Studio::Color.tint(color, 0.25))
  end

  def ribbon_side(vx, vy, vz, nx, nz, cos_y, sin_y, color)
    corners = if nx.nonzero?
                ox = nx * 0.502
                [[ox, -0.5, -0.14], [ox, 0.5, -0.14], [ox, 0.5, 0.14], [ox, -0.5, 0.14]]
              else
                oz = nz * 0.502
                [[-0.14, -0.5, oz], [0.14, -0.5, oz], [0.14, 0.5, oz], [-0.14, 0.5, oz]]
              end
    pts = corners.map { |cx, cy, cz| project(vx + cx, vy + cy, vz + cz, cos_y, sin_y) }
    Studio::Geometry.world_path(pts, closed: true).colored(color)
  end

  def star_sparkles(sx, sy, t)
    specs = [
      { angle: -135, dist: 19.0, center: 0.08, size: 2.8, color: "#fff8dc" },
      { angle: -42,  dist: 21.0, center: 0.26, size: 2.6, color: "#ffe27a" },
      { angle: 162,  dist: 17.5, center: 0.44, size: 2.3, color: "#fff8dc" },
      { angle: 24,   dist: 18.0, center: 0.61, size: 2.5, color: "#ffe27a" },
      { angle: -90,  dist: 23.0, center: 0.78, size: 2.9, color: "#fffbe6" },
      { angle: 118,  dist: 20.5, center: 0.92, size: 2.2, color: "#ffe27a" }
    ]

    specs.map do |sp|
      pulse = Studio::Ease.periodic_pulse(t, sp[:center], 0.045, 0.085)
      next Asobi.nothing if pulse <= 0.02

      ox, oy = Studio::Geometry.polar_point(sp[:dist] + pulse * 3.0, sp[:angle], origin: [sx, sy])
      Asobi.square(sp[:size] * (0.65 + 0.55 * pulse))
           .colored(sp[:color])
           .opacity(0.95 * pulse)
           .move(right: ox, down: oy)
    end.reduce(Asobi.nothing, :+)
  end
end

# Deterministic looping square-pixel snowfall split into distant backdrop and crisp foreground layers.
class PixelSnowField
  def initialize(seed:)
    rng = ::Random.new(seed + 77)
    @back = build_flakes(rng, count: 34, size_range: 1.8..2.8, cycles: [1, 2], opacity: 0.28..0.52)
    @front = build_flakes(rng, count: 14, size_range: 2.8..4.0, cycles: [2, 3], opacity: 0.58..0.85)
  end

  def back_layer(t)
    draw_layer(@back, t)
  end

  def front_layer(t)
    draw_layer(@front, t)
  end

  private

  def build_flakes(rng, count:, size_range:, cycles:, opacity:)
    Array.new(count) do
      {
        x:         rng.rand(-126.0..126.0),
        y0:        rng.rand(0.0..CANVAS_H.to_f),
        size:      rng.rand(size_range),
        cycles:    cycles.sample(random: rng),
        sway_amp:  rng.rand(2.0..7.0),
        sway_freq: [1, 2].sample(random: rng),
        phase:     rng.rand(0.0..TAU),
        opacity:   rng.rand(opacity),
        color:     rng.rand < 0.7 ? "#e2ecf7" : "#a8c1e0"
      }
    end
  end

  def draw_layer(flakes, t)
    flakes.map do |f|
      raw_y = (f[:y0] + t * f[:cycles] * CANVAS_H) % CANVAS_H
      y = raw_y - CANVAS_H * 0.5
      x = f[:x] + Math.sin(t * TAU * f[:sway_freq] + f[:phase]) * f[:sway_amp]
      square(f[:size]).colored(f[:color]).opacity(f[:opacity]).move(right: x, down: y)
    end.reduce(Asobi.nothing, :+)
  end
end

# Deterministic distant twinkling pixel stars balancing the upper 9:16 midnight negative space.
class PixelStarField
  def initialize(seed:)
    rng = ::Random.new(seed + 199)
    @stars = []

    while @stars.length < 16
      x = rng.rand(-122.0..122.0)
      y = rng.rand(-224.0..-88.0)
      # Keep the immediate star-topper glow halo unobstructed
      next if Math.hypot(x, y + 88.0) < 38.0

      @stars << {
        x:,
        y:,
        size:  rng.rand(1.4..2.3),
        freq:  [1, 2, 3].sample(random: rng),
        phase: rng.rand(0.0..TAU),
        base:  rng.rand(0.22..0.42),
        amp:   rng.rand(0.28..0.48),
        color: rng.rand < 0.72 ? "#b8cce8" : "#ffe27a"
      }
    end
  end

  def render(t)
    @stars.map do |s|
      twinkle = s[:base] + s[:amp] * (0.5 + 0.5 * Math.sin(t * TAU * s[:freq] + s[:phase]))
      Asobi.square(s[:size]).colored(s[:color]).opacity(twinkle).move(right: s[:x], down: s[:y])
    end.reduce(Asobi.nothing, :+)
  end
end

Studio.sketch(preset: :reel, on: BG_MIDNIGHT, seed: SEED) do
  voxels = TreeModel.build(seed: SEED)
  snow = PixelSnowField.new(seed: SEED)
  stars = PixelStarField.new(seed: SEED)

  # Static soft indigo halo behind the diorama for cozy midnight separation
  backdrop_halo = circle(155).colored(HALO_INDIGO).opacity(0.32).blurred(26)
                             .move(right: 0, down: -12) +
                  circle(92).colored("#243b6b").opacity(0.24).blurred(18)
                            .move(right: 0, down: -24)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    yaw = t * TAU
    # 4-step quantized pixel-light chase: 15-frame beats -> 6 full 4-step cycles per 12s loop
    chase_step = Studio::Ease.stepped_state(t, total_frames: TOTAL_FRAMES, hold_frames: 15, states: 4)
    star_pulse = 0.5 + 0.5 * Math.sin(t * TAU * 6.0)

    tree = VoxelRenderer.render(voxels, yaw:, chase_step:, star_pulse:, t:)

    Studio.compose(
      backdrop_halo,
      stars.render(t),
      snow.back_layer(t),
      tree,
      snow.front_layer(t)
    )
  end
end
