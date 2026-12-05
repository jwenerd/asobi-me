# frozen_string_literal: true

require_relative "../../lib/studio"

# --- Tunable Parameters (edit live & save to hot-reload) -------------------
# Exact 9:16 vertical aspect ratio (270x480 -> 4x = 1080x1920 for Instagram Reel).
PAPER          = [270, 480].freeze
HALF_W         = PAPER[0] / 2.0
HALF_H         = PAPER[1] / 2.0
BACKGROUND     = "#07060f" # Deep lofi midnight space
GRAIN          = true
SEED           = 42

# Brisk infinite-highway loop (36 planks passed / 9.6s = 3.75 planks/sec, 288 frames @ 30fps).
# TRACK_LINES is an exact multiple of STEPS_PER_LOOP (and both multiples of 3) so 72 planks
# stretch deep toward the vanishing horizon while looping seamlessly every 36 planks.
LOOP_SECONDS   = 9.6
STEPS_PER_LOOP = 36
TRACK_LINES    = 72

# 1-point perspective camera & trapezoid highway geometry (9:16 balanced sky + steep highway)
HORIZON_Y      = -48.0     # ~40% from top of 480px canvas; generous sky + 288px road span
PERSP_Y        = 720.0     # Steep vertical perspective scale (exits bottom edge cleanly)
PERSP_W        = 260.0     # Road half-width scale (leaves crisp ~31px starry flanks at bottom)
Z_NEAR         = 2.30      # Depth just past bottom edge where planks exit camera view
DZ             = 1.0       # Depth spacing between consecutive planks
Z_SPAN         = TRACK_LINES * DZ
Z_FAR          = Z_NEAR + Z_SPAN
PLANK_DEPTH    = 0.28      # 28% solid plank, 72% open starry space gap between planks
MIN_PLANK_H    = 0.30      # Fine minimum thickness so distant planks stay distinct before fading
FAR_FADE_SPAN  = 38.0      # Long atmospheric dissolve so the vanishing point melts into infinity

# Alternating 3-color roadway palette (deep lofi darks -> dramatic luminous lighter shades)
ROAD_PALETTE = [
  { name: :maroon, base: "#6c1831", light: "#ff88aa" },
  { name: :purple, base: "#472173", light: "#d6abff" },
  { name: :green,  base: "#155c40", light: "#7cf5c4" }
].freeze

# Full-canvas lofi starfield (9x16 cells of 30x30 to match the 4:3 density)
STAR_COLS      = 9
STAR_ROWS      = 16
STAR_FILL_PROB = 0.80
TWINKLE_PROB   = 0.38
STAR_COLORS    = %w[#eee9f7 #c4d4f4 #d9c7ed #efe2cc].freeze

# Single hero star in the upper-left Instagram safe zone (below top UI bar, clear of left edge)
HERO_STAR_X      = -68.0
HERO_STAR_Y      = -138.0
HERO_STAR_CENTER = 0.54    # Peak flare moment in [0, 1) (~5.2s into the 9.6s loop)
HERO_STAR_RISE   = 0.048   # Dramatic shimmer surge (~0.46s)
HERO_STAR_FALL   = 0.105   # Lingering shimmering decay (~1.01s)
TAU              = 2.0 * Math::PI

# --- Helpers ---------------------------------------------------------------
def hex_to_rgb(hex)
  hex.delete("#").scan(/../).map { |c| c.to_i(16) }
end

def rgb_to_hex(r, g, b)
  format("#%02x%02x%02x", r.round.clamp(0, 255), g.round.clamp(0, 255), b.round.clamp(0, 255))
end

def lerp_rgb(rgb_a, rgb_b, mix)
  m = mix.clamp(0.0, 1.0)
  rgb_to_hex(
    rgb_a[0] + (rgb_b[0] - rgb_a[0]) * m,
    rgb_a[1] + (rgb_b[1] - rgb_a[1]) * m,
    rgb_a[2] + (rgb_b[2] - rgb_a[2]) * m
  )
end

def smoothstep(x)
  c = x.clamp(0.0, 1.0)
  c * c * (3.0 - 2.0 * c)
end

# Signed shortest wrapped offset from +center+ to +t+ on the unit loop [0, 1).
def wrapped_delta(t, center)
  d = (t - center) % 1.0
  d -= 1.0 if d > 0.5
  d
end

# Asymmetric raised-cosine pulse on [0, 1) so sporadic fades/twinkles feel organic
# yet wrap across t = 0 / 1 with zero discontinuity.
def periodic_pulse(t, center, rise, fall)
  d = wrapped_delta(t, center)
  u = if d < 0.0
        1.0 + d / rise
      else
        1.0 - d / fall
      end
  return 0.0 if u <= 0.0

  0.5 - 0.5 * Math.cos(Math::PI * u)
end

PALETTE_RGB = ROAD_PALETTE.map do |entry|
  {
    base_hex:  entry[:base],
    base_rgb:  hex_to_rgb(entry[:base]).freeze,
    light_rgb: hex_to_rgb(entry[:light]).freeze
  }.freeze
end.freeze

# --- Precomputed Deterministic Roadway Fade Profiles -----------------------
# Each logical plank in the 36-plank repeating loop carries 2-4 irregular,
# snappy glow pops so planks continuously pop bright and fade back to deep
# matte color all along the highway with zero dead lulls or uniform rhythm.
rng = ::Random.new(SEED)

PLANK_PROFILES = Array.new(STEPS_PER_LOOP) do |idx|
  color_idx = idx % 3
  exit_t = idx.to_f / STEPS_PER_LOOP
  pulses = []

  roll = rng.rand
  pulse_count = if roll < 0.30
                  2
                elsif roll < 0.78
                  3
                else
                  4
                end

  pulse_count.times do |p_i|
    # Spread irregular pops across foreground, mid-road, and full loop so
    # multiple planks are continuously popping in and out of glow at every moment.
    lead = case p_i
           when 0
             0.005 + (rng.rand**1.6) * 0.24
           when 1
             0.06 + (rng.rand**1.3) * 0.42
           else
             rng.rand
           end

    pulses << {
      center: (exit_t - lead) % 1.0,
      rise:   0.018 + rng.rand * 0.032, # Snappy pop-in (~0.17s - 0.48s)
      fall:   0.032 + rng.rand * 0.062, # Crisp irregular fade-out (~0.31s - 0.90s)
      peak:   0.72  + rng.rand * 0.28
    }.freeze
  end

  {
    idx:,
    color_idx:,
    pulses:    pulses.freeze
  }.freeze
end.freeze

# --- Precomputed Deterministic Full-Canvas Lofi Starfield ------------------
# Stratified jittered points give a balanced "period-point" lofi night sky across
# the entire 9:16 frame, including stars visible in the gaps between road planks.
star_rng = ::Random.new(SEED + 101)
cell_w = PAPER[0].to_f / STAR_COLS
cell_h = PAPER[1].to_f / STAR_ROWS

static_star_shapes = []
twinkle_stars = []

STAR_ROWS.times do |row|
  STAR_COLS.times do |col|
    next if star_rng.rand > STAR_FILL_PROB

    x = -HALF_W + (col + 0.14 + star_rng.rand * 0.72) * cell_w
    y = -HALF_H + (row + 0.14 + star_rng.rand * 0.72) * cell_h

    # Leave breathing room around the upper-left hero star
    next if Math.hypot(x - HERO_STAR_X, y - HERO_STAR_Y) < 18.0

    # Keep stars crisp and period-sized (most ultra-tiny, a few slightly brighter)
    size_roll = star_rng.rand
    radius = if size_roll < 0.68
               0.48 + star_rng.rand * 0.28
             elsif size_roll < 0.92
               0.78 + star_rng.rand * 0.24
             else
               1.05 + star_rng.rand * 0.20
             end

    color = STAR_COLORS[star_rng.rand(STAR_COLORS.length)]
    base_opacity = 0.28 + star_rng.rand * 0.44

    if star_rng.rand < TWINKLE_PROB
      count = star_rng.rand < 0.55 ? 2 : 3
      twinkles = Array.new(count) do
        {
          center: star_rng.rand,
          rise:   0.020 + star_rng.rand * 0.032,
          fall:   0.030 + star_rng.rand * 0.048,
          boost:  0.50  + star_rng.rand * 0.50
        }.freeze
      end

      twinkle_stars << {
        x:,
        y:,
        r:            radius,
        color:,
        base_opacity:,
        cross:        radius >= 0.82 && star_rng.rand < 0.65,
        twinkles:     twinkles.freeze
      }.freeze
    else
      static_star_shapes << circle(radius).colored(color).opacity(base_opacity).move(right: x, down: y)
    end
  end
end

STATIC_STARS  = static_star_shapes.empty? ? nothing : static_star_shapes.reduce(:+)
TWINKLE_STARS = twinkle_stars.freeze

# --- Frame Builders --------------------------------------------------------
def build_twinkling_stars(t)
  return nothing if TWINKLE_STARS.empty?

  TWINKLE_STARS.map do |s|
    glow = 0.0
    s[:twinkles].each do |tw|
      v = periodic_pulse(t, tw[:center], tw[:rise], tw[:fall]) * tw[:boost]
      glow = v if v > glow
    end

    op = (s[:base_opacity] + (1.0 - s[:base_opacity]) * glow).clamp(0.0, 1.0)
    r  = s[:r] * (1.0 + 0.36 * glow)
    dot = circle(r).colored(s[:color]).opacity(op)

    if s[:cross] && glow > 0.22
      flare = smoothstep((glow - 0.22) / 0.78)
      arm   = s[:r] * (3.6 + 2.4 * flare)
      glint = (rect(arm, 0.38) + rect(0.38, arm)).colored(s[:color]).opacity(0.68 * flare)
      (dot + glint).move(right: s[:x], down: s[:y])
    else
      dot.move(right: s[:x], down: s[:y])
    end
  end.reduce(:+)
end

# Tapered 4-point diffraction needle spike centered at [0, 0]
def star_spike(length, thickness)
  path([-length, 0.0], [0.0, -thickness], [length, 0.0], [0.0, thickness], closed: true)
end

# Single upper-left hero star: rests as a quiet pinpoint, then once per loop
# flickers/shimmers and erupts into a very big luminous starburst glow.
def build_hero_star(t)
  env = periodic_pulse(t, HERO_STAR_CENTER, HERO_STAR_RISE, HERO_STAR_FALL)
  base_r = 1.15
  base_dot = circle(base_r).colored("#f7f3ff").opacity(0.60)
  return base_dot.move(right: HERO_STAR_X, down: HERO_STAR_Y) if env <= 0.005

  # Organic flicker/shimmer modulation layered onto the main once-per-loop swell
  flicker = 0.80 +
            0.12 * Math.sin(TAU * 29.0 * t + 0.4) +
            0.08 * Math.sin(TAU * 47.0 * t + 1.9)
  flare = (env * flicker).clamp(0.0, 1.0)
  big   = flare**0.85

  # Wide feather-soft cosmic glow clouds (pure .blurred so there is no hard disc edge)
  outer_halo = circle(8.0 + 20.0 * big)
                 .colored("#d9c8ff")
                 .opacity(0.32 * big)
                 .blurred(16.0 * big)

  mid_halo = circle(3.5 + 9.5 * big)
               .colored("#fff0fa")
               .opacity(0.62 * big)
               .blurred(7.5 * big)

  # Long tapered horizontal & vertical starburst diffraction rays (capped to stay inside left margin)
  arm   = 6.0 + 34.0 * big
  thick = 0.65 + 1.55 * big
  main_cross = (star_spike(arm, thick) + star_spike(arm, thick).rotate(90))
                 .colored("#ffffff")
                 .opacity(0.92 * big)
                 .glowing(3.8 * big)

  # Secondary diagonal shimmer rays near the peak
  diag_cross = if big > 0.25
                 d_amp   = smoothstep((big - 0.25) / 0.75)
                 d_arm   = 4.0 + 18.0 * d_amp
                 d_thick = 0.45 + 0.85 * d_amp
                 (star_spike(d_arm, d_thick).rotate(45) + star_spike(d_arm, d_thick).rotate(135))
                   .colored("#e9dcff")
                   .opacity(0.72 * d_amp)
                   .glowing(2.5 * d_amp)
               else
                 nothing
               end

  # Incandescent hot white core
  core = circle(base_r + 3.4 * big)
           .colored("#ffffff")
           .opacity((0.60 + 0.40 * big).clamp(0.0, 1.0))
           .glowing(5.5 * big)

  (outer_halo + mid_halo + diag_cross + main_cross + core).move(right: HERO_STAR_X, down: HERO_STAR_Y)
end

def plank_fade_mix(profile, t)
  mix = 0.0
  profile[:pulses].each do |p|
    v = periodic_pulse(t, p[:center], p[:rise], p[:fall]) * p[:peak]
    mix = v if v > mix
  end
  mix
end

def build_roadway(t)
  # Camera advances smoothly by STEPS_PER_LOOP planks per loop across the 72-plank
  # visible depth span, so t = 0 and t = 1 match identically in position, color, and fade.
  travel = t * (STEPS_PER_LOOP * DZ)
  half_depth = PLANK_DEPTH / 2.0

  visible = []

  TRACK_LINES.times do |slot|
    profile = PLANK_PROFILES[slot % STEPS_PER_LOOP]

    # Depth z decreases smoothly from Z_FAR toward Z_NEAR (moving toward camera)
    offset = (slot * DZ - travel) % Z_SPAN
    z = Z_NEAR + offset

    z_front = z - half_depth
    z_back  = z + half_depth
    next if z_front <= 0.1

    y_front = HORIZON_Y + PERSP_Y / z_front
    y_back  = HORIZON_Y + PERSP_Y / z_back

    # Skip planks that have completely passed below the bottom of the 9:16 frame
    next if y_back > HALF_H + 4.0

    # Enforce crisp minimum thickness near the horizon while keeping true center y
    mid_y  = (y_front + y_back) / 2.0
    half_h = [(y_front - y_back) / 2.0, MIN_PLANK_H / 2.0].max

    hw_front = PERSP_W / z_front
    hw_back  = PERSP_W / z_back

    # Smooth atmospheric emergence from the deep starry horizon
    horizon_alpha = smoothstep((Z_FAR - z) / FAR_FADE_SPAN)**1.7
    next if horizon_alpha <= 0.01

    palette = PALETTE_RGB[profile[:color_idx]]
    raw_mix = plank_fade_mix(profile, t)
    # Punchier response curve so sporadic flares feel bold and unmistakable
    mix = raw_mix <= 0.005 ? 0.0 : (raw_mix**0.78)
    color_hex = mix <= 0.005 ? palette[:base_hex] : lerp_rgb(palette[:base_rgb], palette[:light_rgb], mix)

    # Perspective trapezoid plank aligned to the diagonal vanishing edges
    plank = path(
      [-hw_back, -half_h],
      [hw_back, -half_h],
      [hw_front,  half_h],
      [-hw_front, half_h],
      closed: true
    ).colored(color_hex)

    # Silky luminous glow scaled by perspective on foreground/mid-road popping planks
    # (thin distant planks stay un-filtered so sub-pixel bars stay razor-crisp in all renderers)
    if mix > 0.16 && half_h >= 0.55 && horizon_alpha > 0.22
      flare = smoothstep((mix - 0.16) / 0.84)
      depth_scale = (5.0 / z).clamp(0.42, 1.65)
      glow_radius = (2.0 + 7.2 * flare) * depth_scale
      plank = plank.glowing(glow_radius)
    end

    plank = plank.opacity(horizon_alpha) if horizon_alpha < 0.995
    visible << [z, plank.move(down: mid_y)]
  end

  # Painter's order: draw farthest planks first, nearest planks on top
  visible.sort_by! { |z, _| -z }
  visible.empty? ? nothing : visible.map(&:last).reduce(:+)
end

lofi_space_roadway_reel = nothing.animate(every: LOOP_SECONDS) do |_picture, t|
  STATIC_STARS + build_twinkling_stars(t) + build_hero_star(t) + build_roadway(t)
end

show lofi_space_roadway_reel, on: BACKGROUND, paper: PAPER, grain: GRAIN
