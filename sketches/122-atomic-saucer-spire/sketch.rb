# frozen_string_literal: true

require_relative "../../lib/studio"

# 122 Atomic Saucer Spire — Print 3 of 4 (Deep Twilight Indigo + Warm Neon)
# Full 360° turntable around a cantilevered Space-Age saucer tower rising from a
# dark desert mesa pedestal with a circling miniature shuttle and pulsing gold beacon.

SEED         = 12_201
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

WIN_SIZE     = 260.0
FRAME_INK    = "#1f2440"
SEAL_GOLD    = "#f0c44b"
SHADE_TARGET = "#0d1024"

SKY_BANDS = [
  "#141935",
  "#181d3f",
  "#1f244c",
  "#2b2651",
  "#382854",
  "#4f3055",
  "#633753"
].freeze

MESA_DARK   = { top: "#5c3648", lit: "#4d2d3d", shade: "#261625" }.freeze
MESA_RIM    = { top: "#915154", lit: "#7d4349", shade: "#45232d" }.freeze
PORCELAIN   = { top: "#f5f1e8", lit: "#e2dcd2", shade: "#938fa4" }.freeze
CHROME_RIB  = { top: "#73829e", lit: "#4e5c78", shade: "#293045" }.freeze
TURQ_GLASS  = { top: "#78ece6", lit: "#47d7cf", shade: "#22797e" }.freeze
CORAL_TRIM  = { top: "#fb8b6d", lit: "#f46f4e", shade: "#9c392f" }.freeze
BEACON_GOLD = { top: "#fff3b0", lit: "#f8d45c", shade: "#b88826" }.freeze

def build_star_field
  rng = ::Random.new(SEED)
  Array.new(22) do
    {
      x:     rng.rand(-118.0..118.0),
      y:     rng.rand(-118.0..48.0),
      size:  rng.rand(1.2..2.2),
      phase: rng.rand(0.0..1.0),
      gold:  rng.rand < 0.35
    }
  end.freeze
end

STARS = build_star_field

def build_sky_backdrop
  band_h = WIN_SIZE / SKY_BANDS.length + 1.0
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -WIN_SIZE * 0.5 + (idx + 0.5) * (WIN_SIZE / SKY_BANDS.length)
    rect(WIN_SIZE + 2.0, band_h).colored(hex).move(down: y)
  end

  halo = circle(84.0).colored("#463160").opacity(0.45).move(down: -10.0)
  ring_a = ring(92.0, 0.75).colored("#f0c44b").opacity(0.24).move(down: -10.0)
  ring_b = ring(76.0, 0.55).colored("#47d7cf").opacity(0.22).move(down: -10.0)
  Studio.compose(*bands, halo, ring_a, ring_b)
end

def build_stars_art(t)
  items = STARS.map do |star|
    twinkle = 0.45 + 0.55 * (0.5 + 0.5 * Math.sin(TAU * (t * 2.0 + star[:phase])))
    hex = star[:gold] ? "#f8d45c" : "#f6edd7"
    square(star[:size]).colored(hex).opacity(twinkle * 0.85).move(right: star[:x], down: star[:y])
  end
  Studio.compose(*items)
end

def build_atom_seal(cx, cy, color)
  orbit_a = ellipse(14.0, 5.2).outlined(color, width: 1.0).rotate(28.0)
  orbit_b = ellipse(14.0, 5.2).outlined(color, width: 1.0).rotate(-28.0)
  core = circle(2.4).colored(color)
  Studio.compose(orbit_a, orbit_b, core).move(right: cx, down: cy)
end

def build_mat_frame
  border = square(WIN_SIZE).outlined(FRAME_INK, width: 1.05).opacity(0.82)
  seal = build_atom_seal(118.0, 152.0, SEAL_GOLD)
  Studio.compose(border, seal)
end

def build_spire_scene(t)
  theta = TAU * t
  yaw = 30.0 + 360.0 * t
  pitch = 19.0 + 3.0 * Math.sin(theta)
  camera = Studio::Voxel.camera(
    pitch:,
    yaw:,
    scale:  15.6,
    origin: [0.0, 74.0],
    light:  [-0.55, 0.54, 0.78]
  )

  scene = Studio::Voxel.scene(
    stroke:       :tinted,
    stroke_width: 0.25,
    tint_amount:  0.16,
    tint_target:  SHADE_TARGET
  )

  # Tiered octagonal desert mesa pedestal.
  scene.prism(0.0, -0.82, 0.0, radius: 4.15, height: 0.80, sides: 8, rotation_deg: 22.5,
                               color: MESA_DARK, anchor: :bottom)
  scene.prism(0.0, 0.0, 0.0, radius: 3.15, height: 0.44, sides: 8, rotation_deg: 22.5,
                             color: MESA_RIM, anchor: :bottom)

  # Central elevator shaft & 3 solid radial Space-Age buttress fins reaching saucer underside.
  scene.prism(0.0, 0.46, 0.0, radius: 0.68, height: 4.95, sides: 8, color: PORCELAIN, anchor: :bottom)
  3.times do |idx|
    ang_deg = idx * 120.0
    fin_x, fin_z = Studio::Geometry.polar_point(1.30, ang_deg)
    scene.box(fin_x, 0.46, fin_z, width: 0.48, height: 2.30, depth: 0.48, color: CORAL_TRIM, anchor: :bottom)
    mid_x, mid_z = Studio::Geometry.polar_point(1.16, ang_deg)
    scene.box(mid_x, 2.78, mid_z, width: 0.44, height: 2.63, depth: 0.44, color: CHROME_RIB, anchor: :bottom)
  end

  # Cantilevered observation saucer deck with glowing turquoise window band.
  scene.prism(0.0, 5.43, 0.0, radius: 2.25, height: 0.36, sides: 12, color: CHROME_RIB, anchor: :bottom)
  scene.prism(0.0, 5.81, 0.0, radius: 2.95, height: 0.42, sides: 12, color: PORCELAIN, anchor: :bottom)
  scene.prism(0.0, 6.25, 0.0, radius: 2.65, height: 0.46, sides: 12, color: TURQ_GLASS, anchor: :bottom)
  scene.prism(0.0, 6.73, 0.0, radius: 3.05, height: 0.32, sides: 12, color: CORAL_TRIM, anchor: :bottom)
  scene.prism(0.0, 7.07, 0.0, radius: 2.15, height: 0.44, sides: 12, color: PORCELAIN, anchor: :bottom)
  scene.prism(0.0, 7.53, 0.0, radius: 1.15, height: 0.38, sides: 8, color: CHROME_RIB, anchor: :bottom)

  # Tapered upper antenna spire + pulsing butter-gold crown beacon.
  pulse = 0.5 + 0.5 * Math.sin(theta * 4.0)
  beacon_hex = Studio::Color.lerp("#e5aa2b", "#fff6bd", pulse, space: :oklab)
  scene.pillar(0.0, 7.93, 0.0, height: 2.05, width: 0.16, depth: 0.16, color: PORCELAIN, anchor: :bottom)
  scene.box(0.0, 10.00, 0.0, width: 0.42, height: 0.42, depth: 0.42, color: beacon_hex, anchor: :bottom)
  scene.billboard(0.0, 10.21, 0.0, sort_bias: 3.0) do |sx, sy|
    halo_r = 10.0 + 5.0 * pulse
    glow = circle(halo_r).colored("#f8d45c").opacity(0.24 + 0.16 * pulse)
    core = circle(3.0).colored("#fff8d6").opacity(0.88)
    Studio.compose(glow, core).move(right: sx, down: sy)
  end

  # Miniature orbiting ring-shuttle circling calmly around the saucer deck (2 laps per loop).
  shuttle_x, shuttle_z = Studio::Geometry.polar_point(4.35, 360.0 * t * 2.0)
  shuttle_y = 6.22 + 0.24 * Math.sin(theta * 2.0)
  scene.box(shuttle_x, shuttle_y, shuttle_z, width: 0.52, height: 0.28, depth: 0.52, color: BEACON_GOLD,
                                             anchor: :center)
  scene.billboard(shuttle_x, shuttle_y, shuttle_z, sort_bias: 0.5) do |sx, sy|
    circle(6.5).colored("#f8d45c").opacity(0.22).move(right: sx, down: sy)
  end

  scene.render(camera, sort: :aabb)
end

SKY_BACKDROP = build_sky_backdrop
MAT_FRAME    = build_mat_frame
WINDOW_CLIP  = square(WIN_SIZE)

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
    window_content = Studio.compose(SKY_BACKDROP, build_stars_art(t), build_spire_scene(t))
                       .clipped_by(WINDOW_CLIP)
    Studio.compose(window_content, MAT_FRAME)
  end
end
