# frozen_string_literal: true

require_relative "../../lib/studio"

# --- Tunable Parameters (edit live & save to hot-reload) -------------------
# Exact 9:16 vertical aspect ratio (270x480 -> 4x = 1080x1920 for Instagram Reel).
PAPER        = [270, 480].freeze
HALF_W       = PAPER[0] / 2.0
HALF_H       = PAPER[1] / 2.0
BACKGROUND   = Studio::Palettes.bg(:night)
GRAIN        = true
SEED         = 1307

# Seamless 8.0s loop (240 frames @ 30fps, well within 900-frame Reel cap).
LOOP_SECONDS = 8.0
TAU          = 2.0 * Math::PI

# 3D perspective camera & vanishing point (slightly above midline for 9:16 balance).
VP_X         = 0.0
VP_Y         = -18.0
MUG_FOCAL    = 3.10
Z_MUG_MAX    = 13.0
Z_MUG_MIN    = 0.28
Z_MUG_SPAN   = Z_MUG_MAX - Z_MUG_MIN

# Starfield tunnel depth bounds.
WARP_STAR_COUNT = 96
BG_STAR_COUNT   = 72
Z_STAR_MAX      = 10.5
Z_STAR_MIN      = 0.30
Z_STAR_SPAN     = Z_STAR_MAX - Z_STAR_MIN
STAR_COLORS     = %w[#f4f7ff #8ce8ff #d6c8ff #fff0c4].freeze

# Mug stream settings.
MUG_COUNT    = 26
COFFEE_HEX   = "#1c1118"
CREMA_HEX    = "#5e382e"
STEAM_HEX    = "#e6f4ff"
HERO_RIM_HEX = "#ff4d6d"

# Hero close-pass mug (peaking in the center-left Reel safe zone at t = 0.55 -> 4.4s).
HERO_PEAK_T  = 0.55
HERO_PEAK_Z  = 1.48
HERO_U0      = (((Z_MUG_MAX - HERO_PEAK_Z) / Z_MUG_SPAN) - HERO_PEAK_T) % 1.0
HERO_WX      = -46.0
HERO_WY      = 18.0

# --- Color & Math Helpers --------------------------------------------------
def hex_to_rgb(hex)
  hex.delete("#").scan(/../).map { |c| c.to_i(16) }
end

def rgb_to_hex(r, g, b)
  format("#%02x%02x%02x", r.round.clamp(0, 255), g.round.clamp(0, 255), b.round.clamp(0, 255))
end

def lerp_hex(hex_a, hex_b, mix)
  a = hex_to_rgb(hex_a)
  b = hex_to_rgb(hex_b)
  m = mix.clamp(0.0, 1.0)
  rgb_to_hex(
    a[0] + (b[0] - a[0]) * m,
    a[1] + (b[1] - a[1]) * m,
    a[2] + (b[2] - a[2]) * m
  )
end

def smoothstep(x)
  c = x.clamp(0.0, 1.0)
  c * c * (3.0 - 2.0 * c)
end

# Preserves world coordinates because Asobi#path centers its bounding box at [0, 0].
def world_path(points, closed: false, smooth: false)
  pts = points.map { |x, y| [Float(x), Float(y)] }
  cx = pts.map(&:first).minmax.sum / 2.0
  cy = pts.map(&:last).minmax.sum / 2.0
  path(pts, closed:, smooth:).move(right: cx, down: cy)
end

# Precompute glaze shades (base, shaded right side, bright rim, soft highlight)
# for each Studio::Palettes::MIDNIGHT_NEON color.
GLAZE_STYLES = Studio::Palettes::MIDNIGHT_NEON.map do |hex|
  {
    base:      hex,
    shade:     lerp_hex(hex, "#090814", 0.26),
    deep:      lerp_hex(hex, "#070812", 0.44),
    rim:       lerp_hex(hex, "#ffffff", 0.28),
    highlight: lerp_hex(hex, "#ffffff", 0.65)
  }.freeze
end.freeze

# --- Precomputed Deterministic Starfield & Mug Stream ----------------------
rng = ::Random.new(SEED)

# Subtle static deep-space pinpoint stars filling the 9:16 frame so outer corners feel rich.
BG_STARS = Array.new(BG_STAR_COUNT) do
  x = (rng.rand * 2.0 - 1.0) * (HALF_W - 6.0)
  y = (rng.rand * 2.0 - 1.0) * (HALF_H - 6.0)
  r = 0.45 + rng.rand * 0.65
  color = STAR_COLORS[rng.rand(STAR_COLORS.length)]
  op = 0.18 + rng.rand * 0.36
  circle(r).colored(color).opacity(op).move(right: x, down: y)
end.reduce(:+)

STARS = Array.new(WARP_STAR_COUNT) do |idx|
  # Stratified 360-degree radial sectors with independent golden-ratio depth phases.
  sector_angle = TAU * (idx.to_f / WARP_STAR_COUNT) + (rng.rand - 0.5) * (TAU / WARP_STAR_COUNT) * 0.85
  radius = 36.0 + (rng.rand**0.62) * 340.0
  {
    wx:     Math.cos(sector_angle) * radius * 0.78,
    wy:     Math.sin(sector_angle) * radius * 1.32,
    u0:     (idx * 0.61803398875 + rng.rand * 0.08) % 1.0,
    cycles: rng.rand < 0.45 ? 2 : 1,
    size:   0.65 + rng.rand * 0.90,
    color:  STAR_COLORS[rng.rand(STAR_COLORS.length)],
    phase:  rng.rand
  }.freeze
end.freeze

# Stratified 360-degree radial placement with shuffled/decoupled depth phases so mugs
# radiate outward in all directions simultaneously instead of forming a spiral ribbon.
mug_depth_slots = Array.new(MUG_COUNT) { |i| (i.to_f / MUG_COUNT + rng.rand * (0.55 / MUG_COUNT)) % 1.0 }
mug_depth_slots.shuffle!(random: rng)

MUGS = Array.new(MUG_COUNT) do |idx|
  base_angle = TAU * (idx.to_f / MUG_COUNT) + (rng.rand - 0.5) * 0.22
  radial = 74.0 + (rng.rand**0.78) * 190.0
  {
    wx:          Math.cos(base_angle) * radial * 0.82,
    wy:          Math.sin(base_angle) * radial * 1.32,
    u0:          mug_depth_slots[idx],
    style:       GLAZE_STYLES[idx % GLAZE_STYLES.length],
    steam_phase: rng.rand,
    hero:        false
  }.freeze
end.freeze

HERO_MUG = {
  wx:          HERO_WX,
  wy:          HERO_WY,
  u0:          HERO_U0,
  style:       GLAZE_STYLES[0].merge(rim: HERO_RIM_HEX).freeze,
  steam_phase: 0.25,
  hero:        true
}.freeze

ALL_MUGS = (MUGS + [HERO_MUG]).freeze

# Soft vanishing-point cosmic nebula halo anchored behind the starfield.
VANISHING_HAZE = (
  circle(54).colored("#24295e").opacity(0.18).blurred(26) +
  circle(24).colored("#1e5b78").opacity(0.16).blurred(12) +
  circle(6).colored("#8ce8ff").opacity(0.22).glowing(6)
).move(right: VP_X, down: VP_Y)

# --- Frame Builders --------------------------------------------------------
def build_starfield(t)
  plain_shapes = []
  glow_streaks = []

  STARS.each do |s|
    u = (s[:u0] + s[:cycles] * t) % 1.0
    z = Z_STAR_MAX - Z_STAR_SPAN * u
    sx = VP_X + s[:wx] / z
    sy = VP_Y + s[:wy] / z

    next if sx.abs > HALF_W + 24.0 || sy.abs > HALF_H + 24.0

    # Smooth fade-in from the vanishing point and gentle twinkle.
    far_fade = smoothstep(u / 0.16)
    near_fade = smoothstep((z - Z_STAR_MIN) / 0.24)
    twinkle = 0.78 + 0.22 * Math.sin(TAU * (2.0 * t + s[:phase]))
    alpha = (far_fade * near_fade * twinkle).clamp(0.0, 1.0)
    next if alpha <= 0.02

    # Perspective velocity streak pointing back toward the vanishing point.
    trail_dz = (0.36 + 0.62 * u) * s[:cycles]
    z_prev = z + trail_dz
    px = VP_X + s[:wx] / z_prev
    py = VP_Y + s[:wy] / z_prev
    streak_len = Math.hypot(sx - px, sy - py)

    head_r = (s[:size] * (0.35 + 1.55 * (1.0 / z).clamp(0.0, 1.4))).clamp(0.45, 2.2)

    if streak_len > 1.8
      stroke_w = (head_r * 0.92).clamp(0.45, 1.5)
      streak = world_path([[px, py], [sx, sy]])
                 .outlined(s[:color], width: stroke_w)
                 .opacity((alpha * 0.64).clamp(0.0, 1.0))
      if streak_len > 9.0 && alpha > 0.45
        glow_streaks << streak
      else
        plain_shapes << streak
      end
    end

    plain_shapes << circle(head_r).colored(s[:color]).opacity(alpha).move(right: sx, down: sy)
  end

  base = plain_shapes.empty? ? nothing : plain_shapes.reduce(:+)
  glow = glow_streaks.empty? ? nothing : glow_streaks.reduce(:+).glowing(2.2)
  base + glow
end

# Curling luminous steam wisps anchored above the mug's coffee rim in local unit space.
def build_steam(t, phase, scale, hero: false)
  wisp_specs = hero ? [[-6.5, 16.0, 0.0], [0.0, 21.0, 0.35], [6.0, 15.0, 0.68]] : [[-4.5, 14.0, 0.0], [4.5, 16.5, 0.48]]

  wisps = wisp_specs.map do |ox, height, offset|
    pts = (0..6).map do |step|
      s = step / 6.0
      sway = Math.sin(TAU * (2.0 * t + phase + offset) - s * 3.8) * (1.5 + 2.2 * s)
      [ox + sway, -15.5 - height * s]
    end

    world_path(pts, smooth: true)
      .outlined(STEAM_HEX, width: hero ? 1.55 : 1.25)
      .opacity(hero ? 0.62 : 0.44)
  end.reduce(:+)

  if hero || scale >= 1.45
    wisps.glowing(hero ? 3.0 : 1.8)
  else
    wisps
  end
end

# Uniform-silhouette ceramic mug in local coordinates (body centered at [0, 0]).
def build_mug_sprite(style, t, steam_phase, scale, hero: false)
  # C-shaped ceramic handle tucked neatly on the right side of the cylinder.
  handle_shadow = ellipse(14.0, 16.0)
                    .outlined(style[:deep], width: 4.4)
                    .move(right: 13.2, down: 2.2)
  handle_main   = ellipse(14.0, 16.0)
                    .outlined(style[:base], width: 3.4)
                    .move(right: 13.0, down: 1.4)
  handle_glint  = ellipse(14.0, 16.0)
                    .outlined(style[:highlight], width: 0.9)
                    .opacity(0.42)
                    .move(right: 13.3, down: 1.0)

  # Rounded cylindrical mug body: flat sides + curved base ellipse.
  body_rect = rect(28.0, 24.0).colored(style[:base])
  body_base = ellipse(28.0, 9.2).colored(style[:base]).move(down: 12.0)

  # Cylindrical shading band on the right flank for clean 3D volume.
  shade_rect = rect(9.5, 24.0).colored(style[:shade]).move(right: 9.25)
  shade_base = ellipse(12.0, 8.2).colored(style[:shade]).move(right: 7.4, down: 11.4)

  # Glossy vertical specular highlight on the sunlit left curve.
  spec_bar = (
    rect(3.2, 16.5) +
    circle(1.6).move(up: 8.25) +
    circle(1.6).move(down: 8.25)
  ).colored("#ffffff").opacity(hero ? 0.44 : 0.34).move(left: 8.2, down: 0.5)

  # Subtle rim shadow lip just beneath the top opening.
  rim_shadow = ellipse(28.0, 9.2).colored(style[:deep]).opacity(0.45).move(up: 11.2)

  # Bright ceramic top rim & deep espresso surface with subtle crema glint.
  top_rim = ellipse(28.0, 9.4).colored(style[:rim]).move(up: 12.0)
  coffee  = ellipse(22.4, 6.4).colored(COFFEE_HEX).move(up: 11.8)
  crema   = ellipse(11.0, 2.2).colored(CREMA_HEX).opacity(0.55).move(left: 2.4, up: 12.5)

  # Soft luminous steam rising above the coffee surface.
  steam = build_steam(t, steam_phase, scale, hero:)

  # Subtle hero rim aura so the once-per-loop close-pass mug pops cleanly.
  hero_aura = if hero && scale > 1.15
                circle(20.0).colored(style[:base]).opacity(0.16).blurred(10.0)
              else
                nothing
              end

  hero_aura + handle_shadow + handle_main + handle_glint +
    body_base + body_rect + shade_base + shade_rect +
    spec_bar + rim_shadow + top_rim + coffee + crema + steam
end

def build_mugs(t)
  visible = []

  ALL_MUGS.each do |m|
    u = (m[:u0] + t) % 1.0
    z = Z_MUG_MAX - Z_MUG_SPAN * u
    next if z <= 0.12

    scale = MUG_FOCAL / z
    sx = VP_X + m[:wx] / z
    sy = VP_Y + m[:wy] / z

    # Cull mugs whose scaled bounding radius has completely exited the 9:16 frame.
    bound = 38.0 * scale
    next if (sx.abs - bound) > HALF_W + 6.0 || (sy.abs - bound) > HALF_H + 6.0

    # Smooth emergence from vanishing point + tight lens pass-by dissolve right at Z_MUG_MIN.
    far_alpha  = smoothstep(u / 0.16)
    near_alpha = smoothstep((z - Z_MUG_MIN) / 0.14)
    alpha      = (far_alpha * near_alpha).clamp(0.0, 1.0)
    next if alpha <= 0.02

    mug = build_mug_sprite(m[:style], t, m[:steam_phase], scale, hero: m[:hero])
            .scale(scale)
            .move(right: sx, down: sy)
    mug = mug.opacity(alpha) if alpha < 0.995

    visible << [z, mug]
  end

  # Painter's order: draw farthest mugs first, nearest mugs cleanly on top.
  visible.sort_by! { |z, _| -z }
  visible.empty? ? nothing : visible.map(&:last).reduce(:+)
end

starfield_mugs = nothing.animate(every: LOOP_SECONDS) do |_picture, t|
  BG_STARS + VANISHING_HAZE + build_starfield(t) + build_mugs(t)
end

show starfield_mugs, on: BACKGROUND, paper: PAPER, grain: GRAIN
