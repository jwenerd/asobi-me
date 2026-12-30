# frozen_string_literal: true

require_relative "../../lib/studio"

# 121 Monorail Canyon Horizon — Print 2 of 4 (Baked Noon Peach)
# Low-perspective desert canyon of stepped terracotta voxel mesas spanned by a
# sleek chrome-and-white Space-Age monorail gliding leisurely beneath a flat pale sun.

SEED         = 12_101
LOOP_SECONDS = 16.0
TAU          = Studio::Ease::TAU

WIN_SIZE     = 260.0
FRAME_INK    = "#513128"
SEAL_PEACH   = "#df7f55"
SHADE_TARGET = "#4a251c"
HAZE_PEACH   = "#f2c6a6"

SKY_BANDS = [
  "#98cbd0",
  "#b0d6d4",
  "#cadfd7",
  "#e2dcc8",
  "#efd1b3",
  "#f4c9a8",
  "#f7dfc4"
].freeze

MESA_TERR  = "#df7b4d"
MESA_SIENN = "#bc5736"
MESA_PEACH = "#f0b082"
MESA_OCHRE = "#e7be6d"
FLOOR_SAND = "#ebc29c"

BEAM_WHITE  = { top: "#fcf8f0", lit: "#ede5d7", shade: "#a8988a" }.freeze
PYLON_CONC  = { top: "#ebe2d4", lit: "#d9ccb8", shade: "#928174" }.freeze
TRAIN_WHITE = { top: "#fffcf6", lit: "#f4ede1", shade: "#b3a294" }.freeze
TRAIN_CORAL = { top: "#f57c60", lit: "#ee6348", shade: "#a43d2d" }.freeze
TRAIN_GLASS = { top: "#6ce0da", lit: "#35b2ab", shade: "#1f6c6c" }.freeze
CHROME_TRIM = { top: "#8ba3aa", lit: "#6c838a", shade: "#425058" }.freeze

CAMERA = Studio::Voxel.camera(
  pitch:       10.5,
  yaw:         0.0,
  scale:       18.2,
  perspective: 28.0,
  origin:      [0.0, 62.0],
  light:       [-0.45, 0.72, 0.52]
)

TRACK_Y = 2.05
TRACK_Z = -1.2

def hazed_tones(hex, amount)
  blended = Studio::Color.lerp(hex, HAZE_PEACH, amount, space: :oklab)
  Studio::Voxel.tones(blended, top_tint: 0.14, lit_tint: 0.02, shade_amount: 0.34, shade_target: SHADE_TARGET)
end

def build_sky_backdrop
  band_h = WIN_SIZE / SKY_BANDS.length + 1.0
  bands = SKY_BANDS.each_with_index.map do |hex, idx|
    y = -WIN_SIZE * 0.5 + (idx + 0.5) * (WIN_SIZE / SKY_BANDS.length)
    rect(WIN_SIZE + 2.0, band_h).colored(hex).move(down: y)
  end

  sun_halo = circle(52.0).colored("#f9e6b2").opacity(0.32).move(right: 26.0, down: -48.0)
  sun = circle(34.0).colored("#f8df83").move(right: 26.0, down: -48.0)

  # Distant flat mesa silhouette layer behind the voxel canyon.
  ridge_pts = [
    [-132, 46], [-108, 46], [-102, 22], [-66, 22], [-58, 36],
    [-18, 36], [-10, 28], [26, 28], [34, 42], [72, 42],
    [82, 18], [132, 18], [132, 132], [-132, 132]
  ]
  far_ridge = Studio::Geometry.world_path(ridge_pts, closed: true).colored("#e6b38f").opacity(0.72)
  Studio.compose(*bands, sun_halo, sun, far_ridge)
end

def build_arch_seal(cx, cy, color)
  arch = Studio::Geometry.arch(14.0, 12.0).colored(color).move(down: 1.0)
  bar = rect(14.0, 1.5).colored("#f5efe4").move(down: 3.5)
  Studio.compose(arch, bar).move(right: cx, down: cy)
end

def build_mat_frame
  border = square(WIN_SIZE).outlined(FRAME_INK, width: 1.05).opacity(0.78)
  seal = build_arch_seal(118.0, 152.0, SEAL_PEACH)
  Studio.compose(border, seal)
end

def build_static_canyon
  scene = Studio::Voxel.scene(
    stroke:       :self,
    stroke_width: 0.22,
    tint_amount:  0.14,
    tint_target:  SHADE_TARGET
  )

  # Stepped desert canyon floor strips receding into haze.
  scene.slab(0.0, -0.55, -8.0, width: 22.0, depth: 7.0, height: 0.50, color: hazed_tones(FLOOR_SAND, 0.42))
  scene.slab(0.0, -0.55, -1.0, width: 22.0, depth: 7.0, height: 0.50, color: hazed_tones(FLOOR_SAND, 0.14))
  scene.slab(0.0, -0.55, 5.2, width: 22.0, depth: 5.4, height: 0.50, color: hazed_tones(FLOOR_SAND, 0.0))

  # Left foreground & midground stepped mesas.
  scene.box(-6.8, -0.02, -4.6, width: 4.8, height: 3.4, depth: 3.6, color: hazed_tones(MESA_TERR, 0.28),
                               anchor: :bottom)
  scene.box(-7.2, 3.40, -4.6, width: 3.4, height: 1.5, depth: 2.8, color: hazed_tones(MESA_OCHRE, 0.26),
                              anchor: :bottom)
  scene.box(-5.6, -0.02, 2.2, width: 3.6, height: 1.9, depth: 3.2, color: hazed_tones(MESA_SIENN, 0.04),
                              anchor: :bottom)
  scene.box(-6.1, 1.90, 2.2, width: 2.4, height: 1.0, depth: 2.4, color: hazed_tones(MESA_PEACH, 0.04),
                             anchor: :bottom)

  # Right foreground & midground stepped mesas.
  scene.box(6.6, -0.02, -5.2, width: 5.0, height: 4.0, depth: 3.8, color: hazed_tones(MESA_SIENN, 0.30),
                              anchor: :bottom)
  scene.box(7.0, 4.00, -5.2, width: 3.2, height: 1.6, depth: 2.6, color: hazed_tones(MESA_PEACH, 0.28),
                             anchor: :bottom)
  scene.box(5.8, -0.02, 2.4, width: 3.8, height: 1.6, depth: 3.0, color: hazed_tones(MESA_TERR, 0.04),
                             anchor: :bottom)
  scene.box(6.3, 1.60, 2.4, width: 2.2, height: 0.9, depth: 2.2, color: hazed_tones(MESA_OCHRE, 0.04),
                            anchor: :bottom)

  # Distant background monoliths framing the center vista.
  scene.box(-2.4, -0.02, -8.8, width: 2.6, height: 2.2, depth: 2.2, color: hazed_tones(MESA_TERR, 0.55),
                               anchor: :bottom)
  scene.box(2.8, -0.02, -9.2, width: 3.0, height: 2.8, depth: 2.2, color: hazed_tones(MESA_SIENN, 0.58),
                              anchor: :bottom)

  # Slender concrete monorail pylons + elevated guideway girder.
  [-4.4, -1.4, 1.6, 4.6].each do |px|
    scene.pillar(px, -0.02, TRACK_Z, height: TRACK_Y, width: 0.44, depth: 0.56, color: PYLON_CONC, anchor: :bottom)
  end
  scene.box(0.0, TRACK_Y + 0.01, TRACK_Z, width: 20.0, height: 0.36, depth: 0.86, color: BEAM_WHITE, anchor: :bottom)
  scene.box(0.0, TRACK_Y - 0.14, TRACK_Z + 0.45, width: 20.0, height: 0.14, depth: 0.08, color: CHROME_TRIM,
                                                 anchor: :bottom)

  scene.render(CAMERA, sort: :aabb)
end

def build_monorail_train(t)
  # One unhurried meditative pass entering from left and clearing right edge completely.
  progress = Studio::Ease.clamp((t - 0.08) / 0.84, 0.0, 1.0)
  return Asobi.nothing if t < 0.08 || t > 0.92

  lead_x = Studio::Ease.lerp(-13.5, 16.5, progress)
  base_y = TRACK_Y + 0.40

  scene = Studio::Voxel.scene(
    stroke:       :self,
    stroke_width: 0.22,
    tint_amount:  0.14,
    tint_target:  SHADE_TARGET
  )

  # 4 sleek linked Space-Age monorail cars riding cleanly atop the girder.
  4.times do |idx|
    cx = lead_x - idx * 2.18
    car_w = 1.92
    scene.box(cx, base_y, TRACK_Z, width: car_w, height: 0.48, depth: 0.72, color: TRAIN_WHITE, anchor: :bottom)
    scene.box(cx, base_y + 0.49, TRACK_Z, width: car_w, height: 0.16, depth: 0.74, color: TRAIN_CORAL, anchor: :bottom)
    scene.box(cx, base_y + 0.66, TRACK_Z, width: car_w - 0.12, height: 0.26, depth: 0.68, color: TRAIN_GLASS,
                                          anchor: :bottom)
    scene.box(cx, base_y + 0.93, TRACK_Z, width: car_w - 0.26, height: 0.14, depth: 0.64, color: TRAIN_WHITE,
                                          anchor: :bottom)
  end

  # Sleek leading nose wedge.
  scene.wedge(lead_x + 1.24, base_y, TRACK_Z, width: 0.56, height: 0.65, depth: 0.72, facing: :pos_x,
                                              color: TRAIN_WHITE, anchor: :bottom)

  scene.render(CAMERA, sort: :aabb)
end

def build_clouds(t)
  drift = (t * 28.0) - 14.0
  c1 = Studio::Geometry.pill(68.0, 12.0).colored("#fbf6ec").opacity(0.62).move(right: -52.0 + drift, down: -76.0)
  c2 = Studio::Geometry.pill(46.0, 9.0).colored("#fbf6ec").opacity(0.48).move(right: 64.0 - drift * 0.7, down: -62.0)
  Studio.compose(c1, c2)
end

SKY_BACKDROP  = build_sky_backdrop
STATIC_CANYON = build_static_canyon
MAT_FRAME     = build_mat_frame
WINDOW_CLIP   = square(WIN_SIZE)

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
    pulse = 1.0 + 0.05 * Math.sin(TAU * t)
    sun_shimmer = circle(60.0 * pulse).colored("#fff2c2").opacity(0.14).move(right: 26.0, down: -48.0)
    window_content = Studio.compose(SKY_BACKDROP, sun_shimmer, build_clouds(t), STATIC_CANYON, build_monorail_train(t))
                       .clipped_by(WINDOW_CLIP)
    Studio.compose(window_content, MAT_FRAME)
  end
end
