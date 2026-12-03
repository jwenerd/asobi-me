# frozen_string_literal: true

require_relative "../../lib/studio"

# ============================================================================
# Luminous Dot Field — Autonomous Loop (4:3, 400 x 300, 30.0s @ 30fps)
# ----------------------------------------------------------------------------
# Autonomous, seamlessly looping variation of 09-luminous-dot-field with zero
# audio/beat input. Every layer is driven by continuous coprime polyrhythms
# and an irregular wrap-around pulse schedule across a 30.0s cycle (900 frames,
# the maximum 30fps loop supported by Asobi::Reel::MAX_FRAMES):
#   - Background:   Breathing white paper -> rich pitch gradients + volume veil
#                   + irregular Dramatic Beat Dips (deep twilight/plum snap)
#   - Dot Grid:     Monochrome slate <-> Temperature Gradient with soft halos
#   - Shimmer:      Irregular gusts of row / diagonal chromatic silk shimmer
#   - Ember Pools:  Localized glowing neighborhoods around Hero Super-Dots
#   - Accents:      4 rotating constellation variants of 4 staggered Firefly
#                   Echo waves (~78 intersections per pulse)
# ============================================================================

# --- Loop & Canvas Parameters (edit live & save to hot-reload) --------------
LOOP_SECONDS   = 30.0           # 900 frames @ 30fps (max 30fps loop in asobi)
PAPER          = [400, 300].freeze
BASE_BG        = "#ffffff"
GRAIN          = true
SEED           = 42
CLUSTER_COUNT  = 4              # Rotating Firefly + Ember constellation layouts

# --- Dense 4:3 Dot Grid Parameters ------------------------------------------
COLS           = 20             # 20 x 15 = 300 dots filling the 4:3 frame
ROWS           = 15
MARGIN_X       = 24.0
MARGIN_Y       = 22.0
DOT_RADIUS     = 2.1            # Crisp resting dot radius (400 x 300 units)
REST_DOT_COLOR = "#3e4752"      # Minimalist matte slate at rest

# --- Color, Glow & Shimmer Parameters ---------------------------------------
PITCH_BANDS    = 8              # Spatial diagonal bands for smooth temperature gradient
SHIMMER_MAX_X  = 3.4            # Horizontal silk-shimmer slide
SHIMMER_MAX_Y  = 1.2            # Subtle diagonal vertical shimmer

# --- Dramatic Beat Dip (background punch on scheduled pulses) ---------------
BEAT_DIP_DURATION = 0.60        # Seconds for deep beat color dip + recovery
BEAT_DIP_OPACITY  = 0.84        # Bold contrast dip so super-dots & glows leap off the page

# --- Localized "Ember" Neighborhoods (around Hero Super-Dots) ---------------
EMBER_DURATION  = 0.72          # Warm pool radiating from each Hero Super-Dot
EMBER_RADIUS_SQ = 2.1           # Grid-step radius^2 (covers 4 cardinal + 4 diagonal neighbors)
EMBER_GLOW      = 3.2           # Crisp, fast layer-level glow on 400 x 300

# --- Staggered "Firefly" Echoes with Size & Halo Hierarchy ------------------
FIREFLY_DURATION = 0.96
FIREFLY_GLOW     = 4.8
PINPOINT_TIERS   = %i[super mid].freeze
FIREFLY_WAVES = [
  {
    tier: :super, count: 10, min_gap: 2.8, start: 0.00, finish: 0.46,
    radius: 6.4, halo_mult: 2.35, ring_mult: 1.55,
    colors: %w[#ff2e63 #ff6b35 #ffbe0b #00d4ff]
  },
  {
    tier: :mid, count: 22, min_gap: 1.6, start: 0.10, finish: 0.58,
    radius: 4.3, halo_mult: 2.05, ring_mult: 1.42,
    colors: %w[#00bbf9 #3a86ff #00d9a5 #ff5d8f]
  },
  {
    tier: :spark, count: 24, min_gap: 1.3, start: 0.22, finish: 0.74,
    radius: 3.4, halo_mult: 1.80, ring_mult: nil,
    colors: %w[#9b5de5 #f15bb5 #ff9f1c #2ec4b6]
  },
  {
    tier: :afterglow, count: 22, min_gap: 1.2, start: 0.36, finish: 0.96,
    radius: 2.8, halo_mult: 1.65, ring_mult: nil,
    colors: %w[#ffd166 #72efdd #a0c4ff #ff8fab]
  }
].freeze

# --- Irregular Wrap-Around Pulse Schedule across [0, 30.0s) -----------------
# Mixes quick double-taps (~1.3-1.4s), medium phrases (~2.4-3.4s), and long
# calm breaths (~4.2-4.4s). Event at 29.45s decays smoothly past 30.0s -> 0.0s.
PULSE_EVENTS = [
  { at: 0.85,  strength: 0.92, dip: true,  variant: 0 },
  { at: 2.15,  strength: 0.76, dip: false, variant: 1 },
  { at: 5.30,  strength: 1.00, dip: true,  variant: 2 },
  { at: 6.70,  strength: 0.72, dip: false, variant: 3 },
  { at: 10.90, strength: 0.96, dip: true,  variant: 0 },
  { at: 13.45, strength: 0.84, dip: false, variant: 1 },
  { at: 14.80, strength: 0.90, dip: true,  variant: 2 },
  { at: 17.90, strength: 0.78, dip: false, variant: 3 },
  { at: 20.30, strength: 1.00, dip: true,  variant: 0 },
  { at: 24.65, strength: 0.94, dip: true,  variant: 1 },
  { at: 26.05, strength: 0.74, dip: false, variant: 2 },
  { at: 29.45, strength: 0.88, dip: true,  variant: 3 }
].freeze

# --- Pitch Temperature Palettes ---------------------------------------------
DOT_SPECTRUM = [
  "#e63946", # Vermilion
  "#f46b45", # Warm coral
  "#f59e0b", # Luminous amber
  "#84cc16", # Sunlit chartreuse
  "#10b981", # Emerald jade
  "#06b6d4", # Bright cyan
  "#2563eb", # Electric cobalt
  "#8b5cf6"  # Glowing violet
].freeze

BG_SPECTRUM = [
  "#ffbfa0", # Warm terracotta peach
  "#ffa8c2", # Vivid coral rose
  "#ffd984", # Rich golden apricot
  "#8be0c5", # Lush seafoam jade
  "#88d4f7", # Luminous cerulean sky
  "#9db4ff", # Vivid periwinkle cobalt
  "#c6a3ff"  # Rich backlit violet
].freeze

TAU = 2.0 * Math::PI

# --- Color & Math Helpers ---------------------------------------------------
def hex_to_rgb(hex)
  hex.delete("#").scan(/../).map { |c| c.to_i(16) }
end

def rgb_to_hex(r, g, b)
  format("#%02x%02x%02x", r.round.clamp(0, 255), g.round.clamp(0, 255), b.round.clamp(0, 255))
end

def lerp_rgb(a, b, mix)
  m = mix.clamp(0.0, 1.0)
  [
    a[0] + (b[0] - a[0]) * m,
    a[1] + (b[1] - a[1]) * m,
    a[2] + (b[2] - a[2]) * m
  ]
end

def sample_palette(rgbs, t)
  return rgbs.first if t <= 0.0
  return rgbs.last if t >= 1.0

  scaled = t * (rgbs.length - 1)
  idx = scaled.floor
  frac = scaled - idx
  lerp_rgb(rgbs[idx], rgbs[[idx + 1, rgbs.length - 1].min], frac)
end

def smoothstep(x)
  c = x.clamp(0.0, 1.0)
  c * c * (3.0 - 2.0 * c)
end

def stack(items)
  items.empty? ? nothing : Asobi::Many.new(items)
end

def dots_path(coords)
  Asobi::Path.build do |pen|
    coords.each do |x, y|
      rx = x.round(1)
      ry = y.round(1)
      pen.move(rx, ry)
      pen.line((rx + 0.01).round(2), ry)
    end
  end
end

def spark_envelope(p, peak_at: 0.20)
  return 0.0 if p <= 0.0 || p >= 1.0

  if p < peak_at
    smoothstep(p / peak_at)
  else
    x = (p - peak_at) / (1.0 - peak_at)
    (1.0 - smoothstep(x))**1.4
  end
end

REST_DOT_RGB  = hex_to_rgb(REST_DOT_COLOR).freeze
DOT_SPEC_RGBS = DOT_SPECTRUM.map { |h| hex_to_rgb(h).freeze }.freeze
BG_SPEC_RGBS  = BG_SPECTRUM.map { |h| hex_to_rgb(h).freeze }.freeze

# --- Continuous Irregular Polyrhythm Drivers (strictly periodic in t) -------
def pitch_signal(t)
  a = t * TAU
  raw = 0.44 * Math.sin(a + 0.35) +
        0.28 * Math.sin(a * 2 + 1.85) +
        0.18 * Math.sin(a * 3 + 0.90) +
        0.10 * Math.cos(a * 5 + 2.40)
  (0.5 + 0.54 * raw).clamp(0.0, 1.0)
end

def wake_signal(t)
  a = t * TAU
  raw = 0.50 * Math.cos(a - 0.55) +
        0.32 * Math.sin(a * 3 + 1.15) +
        0.18 * Math.cos(a * 5 + 2.20)
  # Mostly luminous across the 30s loop, briefly breathing back toward white/slate
  smoothstep((raw + 0.62) / 1.38)
end

def volume_signal(t)
  a = t * TAU
  raw = 0.45 * Math.sin(a * 2 + 0.70) +
        0.33 * Math.cos(a * 5 + 1.40) +
        0.22 * Math.sin(a * 7 + 2.80)
  smoothstep((raw + 0.65) / 1.55)
end

def shimmer_signal(t)
  a = t * TAU
  raw = 0.46 * Math.sin(a * 3 + 0.25) +
        0.34 * Math.cos(a * 7 + 1.95) +
        0.20 * Math.sin(a * 11 + 0.80)
  # Thresholded so chromatic silk shimmer arrives in irregular gusts
  smoothstep((raw - 0.08) / 0.80)
end

# --- Precompute 20 x 15 Grid Geometry ---------------------------------------
GRID_W = PAPER[0] - 2.0 * MARGIN_X
GRID_H = PAPER[1] - 2.0 * MARGIN_Y
STEP_X = COLS > 1 ? GRID_W / (COLS - 1) : 0.0
STEP_Y = ROWS > 1 ? GRID_H / (ROWS - 1) : 0.0

GRID_POINTS = ROWS.times.flat_map do |row|
  y = -GRID_H / 2.0 + row * STEP_Y
  row_norm = ROWS > 1 ? row.to_f / (ROWS - 1) : 0.5

  Array.new(COLS) do |col|
    x = -GRID_W / 2.0 + col * STEP_X
    col_norm = COLS > 1 ? col.to_f / (COLS - 1) : 0.5

    diag = (col_norm * 0.58 + row_norm * 0.42).clamp(0.0, 1.0)
    band = [(diag * PITCH_BANDS).floor, PITCH_BANDS - 1].min

    {
      idx: row * COLS + col,
      row:,
      col:,
      x:,
      y:,
      diag:,
      band:,
      shimmer_dir: (row + (col / 5)).even? ? 1.0 : -1.0,
      shimmer_phase: ((row * 0.45 + col * 0.18) % 1.0) * TAU
    }.freeze
  end
end.freeze

BAND_POINTS = Array.new(PITCH_BANDS) { |b| GRID_POINTS.select { |pt| pt[:band] == b }.freeze }.freeze
BAND_PATHS  = BAND_POINTS.map { |pts| dots_path(pts.map { |pt| [pt[:x], pt[:y]] }) }.freeze

REST_GRID = dots_path(GRID_POINTS.map { |pt| [pt[:x], pt[:y]] }).outlined(REST_DOT_COLOR, width: DOT_RADIUS * 2.0)

# --- Precompute 4 Seeded Firefly & Ember Constellation Variants -------------
def build_constellation(variant_seed)
  rng = ::Random.new(variant_seed)
  used_ids = {}

  clusters = FIREFLY_WAVES.map do |wave|
    candidates = GRID_POINTS.reject { |pt| used_ids[pt[:idx]] }.shuffle(random: rng)
    chosen = []
    min_dist_sq = (STEP_X * wave[:min_gap])**2

    candidates.each do |pt|
      break if chosen.length >= wave[:count]
      next if chosen.any? { |c| (c[:x] - pt[:x])**2 + (c[:y] - pt[:y])**2 < min_dist_sq }

      used_ids[pt[:idx]] = true
      chosen << pt.merge(
        color: wave[:colors][chosen.length % wave[:colors].length],
        jitter: rng.rand * 0.045
      ).freeze
    end

    wave.merge(points: chosen.freeze).freeze
  end.freeze

  ember_by_idx = {}
  clusters.first[:points].each do |hero|
    GRID_POINTS.each do |pt|
      next if pt[:idx] == hero[:idx]

      dr = pt[:row] - hero[:row]
      dc = pt[:col] - hero[:col]
      d2 = dr * dr + dc * dc
      next if d2 > EMBER_RADIUS_SQ

      dist = Math.sqrt(d2)
      weight = dist <= 1.05 ? 1.0 : 0.68
      delay  = 0.04 + (dist - 1.0) * 0.09 + hero[:jitter]

      existing = ember_by_idx[pt[:idx]]
      next unless existing.nil? || weight > existing[:weight]

      ember_by_idx[pt[:idx]] = pt.merge(
        color: hero[:color],
        weight:,
        delay:
      ).freeze
    end
  end

  { clusters:, embers: ember_by_idx.values.freeze }.freeze
end

CONSTELLATIONS = Array.new(CLUSTER_COUNT) { |i| build_constellation(SEED + i * 97) }.freeze

# --- Layer Builders ---------------------------------------------------------
def build_bg_pitch_wash(pitch, wake)
  return nothing if wake <= 0.01

  wash_a  = rgb_to_hex(*sample_palette(BG_SPEC_RGBS, (pitch - 0.16).clamp(0.0, 1.0)))
  wash_b  = rgb_to_hex(*sample_palette(BG_SPEC_RGBS, (pitch + 0.16).clamp(0.0, 1.0)))
  orb_hex = rgb_to_hex(*sample_palette(DOT_SPEC_RGBS, pitch))

  paper_tint = rect(PAPER[0] + 16, PAPER[1] + 16)
                 .colored(from: wash_a, to: wash_b, angle: 35)
                 .opacity(0.88 * wake)

  bx = (pitch - 0.5) * 110.0
  by = Math.sin(pitch * Math::PI) * -22.0
  bloom = ellipse(380, 280)
            .colored(from: orb_hex, to: wash_b, around: true)
            .opacity(0.34 * wake)
            .move(right: bx, down: by)

  stack([paper_tint, bloom])
end

def build_bg_volume_veil(volume, wake)
  s = volume * wake
  return nothing if s <= 0.02

  veil = rect(PAPER[0] + 16, PAPER[1] + 16)
           .colored(from: "#2d2a5e", to: "#5c3b7a", angle: 135)
           .opacity(0.32 * s)
  center_light = ellipse(300, 220)
                   .colored(from: "#ffffff", to: "#c4b5fd", around: true)
                   .opacity(0.24 * s)

  stack([veil, center_light])
end

def active_pulses(seconds, duration)
  PULSE_EVENTS.filter_map do |ev|
    dt = (seconds - ev[:at]) % LOOP_SECONDS
    next if dt <= 0.0 || dt >= duration

    ev.merge(dt:, progress: dt / duration)
  end
end

def build_bg_beat_dip(seconds)
  best_env = 0.0
  active_pulses(seconds, BEAT_DIP_DURATION).each do |ev|
    next unless ev[:dip]

    env = spark_envelope(ev[:progress], peak_at: 0.11) * ev[:strength]
    best_env = env if env > best_env
  end
  return nothing if best_env <= 0.01

  dip_wash = rect(PAPER[0] + 16, PAPER[1] + 16)
               .colored(from: "#1b1642", to: "#6e215e", angle: 42)
               .opacity(BEAT_DIP_OPACITY * best_env)
  inner_glow = ellipse(350, 260)
                 .colored(from: "#ff4d8d", to: "#1b1642", around: true)
                 .opacity(0.36 * best_env)

  stack([dip_wash, inner_glow])
end

def build_dot_grid(pitch, wake)
  return REST_GRID if wake <= 0.02

  r = DOT_RADIUS * (1.0 + 0.24 * wake)
  halo_r = r * 2.25
  show_halos = wake > 0.04

  band_groups = BAND_PATHS.each_with_index.map do |path_geom, band|
    band_norm  = PITCH_BANDS > 1 ? band.to_f / (PITCH_BANDS - 1) : 0.5
    band_shift = (band_norm - 0.5) * 0.34
    hue_pos    = (pitch * 0.84 + 0.08 + band_shift).clamp(0.0, 1.0)

    core_rgb = lerp_rgb(REST_DOT_RGB, sample_palette(DOT_SPEC_RGBS, hue_pos), 0.94 * wake)
    core_hex = rgb_to_hex(*core_rgb)
    cores = path_geom.outlined(core_hex, width: (r * 2.0).round(2))

    next cores unless show_halos

    halo_hex = rgb_to_hex(*sample_palette(DOT_SPEC_RGBS, (hue_pos + 0.08).clamp(0.0, 1.0)))
    halos = path_geom.outlined(halo_hex, width: (halo_r * 2.0).round(2)).opacity(0.22 * wake)
    stack([halos, cores])
  end

  stack(band_groups)
end

def build_shimmer_layer(shimmer, wake, t)
  s = shimmer * wake
  return nothing if s <= 0.03

  r = DOT_RADIUS * (0.95 + 0.34 * s)
  width = (r * 2.0).round(2)
  drift = t * TAU * 4.0
  even_coords = []
  odd_coords  = []

  GRID_POINTS.each do |pt|
    phase = pt[:shimmer_phase] + drift + s * 1.4
    dx = pt[:shimmer_dir] * SHIMMER_MAX_X * s * Math.cos(phase)
    dy = pt[:shimmer_dir] * SHIMMER_MAX_Y * s * Math.sin(phase)
    coord = [pt[:x] + dx, pt[:y] + dy]
    pt[:shimmer_dir].positive? ? even_coords << coord : odd_coords << coord
  end

  stack([
    dots_path(even_coords).outlined("#38bdf8", width:).opacity(0.34 * s),
    dots_path(odd_coords).outlined("#ff5e8a", width:).opacity(0.32 * s)
  ])
end

def build_ember_neighborhoods(seconds)
  events = active_pulses(seconds, EMBER_DURATION)
  return nothing if events.empty?

  active = []
  events.each do |ev|
    embers = CONSTELLATIONS[ev[:variant]][:embers]
    embers.each do |pt|
      local_t = (ev[:progress] - pt[:delay]) / (1.0 - pt[:delay])
      env = spark_envelope(local_t, peak_at: 0.24) * pt[:weight] * ev[:strength]
      next if env <= 0.02

      r = DOT_RADIUS * (1.05 + 0.58 * env)
      pool = circle(r * 2.2).colored(pt[:color]).opacity(0.32 * env)
      core = circle(r).colored(pt[:color]).opacity(0.92 * env)
      active << stack([pool, core]).move(right: pt[:x], down: pt[:y])
    end
  end

  active.empty? ? nothing : stack(active).glowing(EMBER_GLOW)
end

def build_firefly_dot(pt, wave, env)
  r = DOT_RADIUS * 0.85 + (wave[:radius] - DOT_RADIUS * 0.85) * env
  parts = []

  parts << circle(r * wave[:halo_mult]).colored(pt[:color]).opacity((wave[:tier] == :super ? 0.34 : 0.24) * env)
  parts << circle(r * 1.65).colored("#ffffff").opacity(0.22 * env) if wave[:tier] == :super

  if wave[:ring_mult]
    thickness = wave[:tier] == :super ? 0.85 : 0.55
    parts << ring(r * wave[:ring_mult], thickness:).colored(pt[:color]).opacity(0.68 * env)
  end

  parts << circle(r).colored(pt[:color]).opacity(0.98 * env)
  if PINPOINT_TIERS.include?(wave[:tier])
    pin_mult = wave[:tier] == :super ? 0.48 : 0.36
    parts << circle(r * pin_mult).colored("#ffffff").opacity(0.88 * env)
  end

  stack(parts).move(right: pt[:x], down: pt[:y])
end

def build_firefly_echoes(seconds)
  events = active_pulses(seconds, FIREFLY_DURATION)
  return nothing if events.empty?

  dots = []
  events.each do |ev|
    clusters = CONSTELLATIONS[ev[:variant]][:clusters]
    clusters.each do |wave|
      span = wave[:finish] - wave[:start]
      peak_at = wave[:tier] == :super ? 0.18 : 0.25

      wave[:points].each do |pt|
        local_t = (ev[:progress] - (wave[:start] + pt[:jitter])) / span
        env = spark_envelope(local_t, peak_at:) * ev[:strength]
        next if env <= 0.02

        dots << build_firefly_dot(pt, wave, env)
      end
    end
  end

  dots.empty? ? nothing : stack(dots).glowing(FIREFLY_GLOW)
end

# ============================================================================
# COMPOSITION: Single 30.0s Continuous Seamless Loop (900 frames @ 30fps)
# ============================================================================
composition = nothing.animate(every: LOOP_SECONDS) do |_picture, t|
  seconds = t * LOOP_SECONDS
  pitch   = pitch_signal(t)
  wake    = wake_signal(t)
  volume  = volume_signal(t)
  shimmer = shimmer_signal(t)

  stack([
    build_bg_pitch_wash(pitch, wake),
    build_bg_volume_veil(volume, wake),
    build_bg_beat_dip(seconds),
    build_dot_grid(pitch, wake),
    build_shimmer_layer(shimmer, wake, t),
    build_ember_neighborhoods(seconds),
    build_firefly_echoes(seconds)
  ])
end

show composition, on: BASE_BG, paper: PAPER, grain: GRAIN
