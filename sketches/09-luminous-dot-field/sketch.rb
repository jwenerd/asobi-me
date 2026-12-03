# frozen_string_literal: true

require_relative "../../lib/studio"

# ============================================================================
# Luminous Dot Field (4:3, 400 x 300 — High-Performance Reactive Architecture)
# ----------------------------------------------------------------------------
# Pure white paper + 300 minimalist slate dots at rest (1 static top-level
# frame so the browser only updates the audio layers that change — smooth 60fps).
# Click or press any key in the browser to activate the microphone:
#   - Background:   White at rest -> bold saturated pitch gradients +
#                   Dramatic Beat Dip (deep twilight/plum snap on beat)
#   - Dot Grid:     Monochrome slate -> Temperature / Mood Gradient by Pitch
#                   with soft optical halos (flat, zero nested parts)
#   - Shimmer:      Row / Diagonal chromatic silk shimmer driven by :mid
#   - Beat Pools:   Localized "Ember" Neighborhoods radiating around Super-Dots
#   - Accents:      4 staggered Firefly Echo waves (~78 intersections) with
#                   Size & Halo Hierarchy (Hero Super-Dots -> Echoes -> Sparks)
# ============================================================================

# --- Audio & Canvas Parameters (edit live & save to hot-reload) -------------
AUDIO_SOURCE   = :mic           # :mic (live microphone) or :music (with `play "track.mp3"`)
PAPER          = [400, 300].freeze
BASE_BG        = "#ffffff"
GRAIN          = true
SEED           = 42

# --- Dense 4:3 Dot Grid Parameters ------------------------------------------
COLS           = 20             # 20 x 15 = 300 dots filling the 4:3 frame
ROWS           = 15
MARGIN_X       = 24.0
MARGIN_Y       = 22.0
DOT_RADIUS     = 2.1            # Crisp resting dot radius (400 x 300 units)
REST_DOT_COLOR = "#3e4752"      # Minimalist matte slate at rest

# --- Color, Glow & Shimmer Parameters ---------------------------------------
PITCH_BANDS    = 8              # Spatial diagonal bands for smooth temperature gradient
SHIMMER_MAX_X  = 3.4            # Horizontal silk-shimmer slide on :mid
SHIMMER_MAX_Y  = 1.2            # Subtle diagonal vertical shimmer on :mid

# --- Dramatic Beat Dip (background punch on beat) ---------------------------
BEAT_DIP_DURATION = 0.60        # Seconds for deep beat color dip + recovery
BEAT_DIP_OPACITY  = 0.84        # Bold contrast dip so super-dots & glows leap off the page

# --- Localized "Ember" Neighborhoods (on_beat, around Hero Super-Dots) ------
EMBER_DURATION  = 0.72          # Warm pool radiating from each Hero Super-Dot
EMBER_RADIUS_SQ = 2.1           # Grid-step radius^2 (covers 4 cardinal + 4 diagonal neighbors)
EMBER_GLOW      = 3.2           # Crisp, fast layer-level glow on 400 x 300

# --- Staggered "Firefly" Echoes with Size & Halo Hierarchy (on_beat) --------
# ~78 grid intersections across 4 staggered waves:
#   Wave 1: Hero Super-Dots (large luminous cores + double halo + crisp ring + white spark)
#   Wave 2: Mid Echoes      (vivid medium pops + soft halo + subtle ring)
#   Wave 3: Crisp Sparks    (tight bright pops + halo)
#   Wave 4: Afterglow       (delicate trailing fireflies fading out softly)
FIREFLY_DURATION = 0.96
FIREFLY_GLOW     = 4.8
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

# --- Pitch Temperature Palettes (low -> mid -> high) ------------------------
# Smooth adjacent hues so RGB interpolation stays luminous at every pitch.
DOT_SPECTRUM = [
  "#e63946", # Low:  vermilion
  "#f46b45", # Low:  warm coral
  "#f59e0b", # Low+: luminous amber
  "#84cc16", # Mid-: sunlit chartreuse
  "#10b981", # Mid:  emerald jade
  "#06b6d4", # Mid+: bright cyan
  "#2563eb", # High: electric cobalt
  "#8b5cf6"  # High: glowing violet
].freeze

# Profound, rich editorial washes for the white-starting backlit backdrop
BG_SPECTRUM = [
  "#ffbfa0", # Low:  warm terracotta peach
  "#ffa8c2", # Low+: vivid coral rose
  "#ffd984", # Mid-: rich golden apricot
  "#8be0c5", # Mid:  lush seafoam jade
  "#88d4f7", # Mid+: luminous cerulean sky
  "#9db4ff", # High: vivid periwinkle cobalt
  "#c6a3ff"  # High: rich backlit violet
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

# Fast attack, smooth luminous decay envelope (0 -> 1 -> 0 over p in 0..1).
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

# --- Precompute 20 x 15 Grid Geometry ---------------------------------------
GRID_W = PAPER[0] - 2.0 * MARGIN_X
GRID_H = PAPER[1] - 2.0 * MARGIN_Y
STEP_X = COLS > 1 ? GRID_W / (COLS - 1) : 0.0
STEP_Y = ROWS > 1 ? GRID_H / (ROWS - 1) : 0.0

GRID_POINTS = []
ROWS.times do |row|
  y = -GRID_H / 2.0 + row * STEP_Y
  row_norm = ROWS > 1 ? row.to_f / (ROWS - 1) : 0.5

  COLS.times do |col|
    x = -GRID_W / 2.0 + col * STEP_X
    col_norm = COLS > 1 ? col.to_f / (COLS - 1) : 0.5

    diag = (col_norm * 0.58 + row_norm * 0.42).clamp(0.0, 1.0)
    band = [(diag * PITCH_BANDS).floor, PITCH_BANDS - 1].min

    GRID_POINTS << {
      idx: row * COLS + col,
      row: row,
      col: col,
      x: x,
      y: y,
      diag: diag,
      band: band,
      shimmer_dir: (row + (col / 5)).even? ? 1.0 : -1.0,
      shimmer_phase: ((row * 0.45 + col * 0.18) % 1.0) * TAU
    }.freeze
  end
end
GRID_POINTS.freeze

# Group grid points by diagonal pitch band so each band shares one fill group
BAND_POINTS = Array.new(PITCH_BANDS) { |b| GRID_POINTS.select { |pt| pt[:band] == b }.freeze }.freeze

# Pick non-overlapping deterministic grid intersections for the 4 Firefly waves
rng = ::Random.new(SEED)
used_ids = {}

FIREFLY_CLUSTERS = FIREFLY_WAVES.map do |wave|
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

# Build Localized "Ember" Neighborhoods around each Wave 1 Hero Super-Dot.
# Neighboring grid dots ignite slightly after their parent Super-Dot so light
# appears to bleed warmly outward into the surrounding matrix.
SUPER_DOTS = FIREFLY_CLUSTERS.first[:points]
ember_by_idx = {}

SUPER_DOTS.each do |hero|
  GRID_POINTS.each do |pt|
    next if pt[:idx] == hero[:idx]

    dr = pt[:row] - hero[:row]
    dc = pt[:col] - hero[:col]
    d2 = dr * dr + dc * dc
    next if d2 > EMBER_RADIUS_SQ

    dist = Math.sqrt(d2)
    weight = dist <= 1.05 ? 1.0 : 0.68 # Cardinal neighbors glow slightly warmer than diagonals
    delay  = 0.04 + (dist - 1.0) * 0.09 + hero[:jitter]

    existing = ember_by_idx[pt[:idx]]
    if existing.nil? || weight > existing[:weight]
      ember_by_idx[pt[:idx]] = pt.merge(
        color: hero[:color],
        weight: weight,
        delay: delay
      ).freeze
    end
  end
end
EMBER_NEIGHBORS = ember_by_idx.values.freeze

# ============================================================================
# LAYER 1: Profound Backlit Backdrop + Dramatic Beat Dip (Native SVG Gradients)
# ============================================================================
# 1a. White at rest -> bold, rich pitch-steered editorial gradient wash
bg_pitch_wash = nothing.animate(every: 1.0) do |_picture, t|
  if t <= 0.0
    nothing
  else
    wake = smoothstep(t / 0.06)
    wash_a = rgb_to_hex(*sample_palette(BG_SPEC_RGBS, (t - 0.16).clamp(0.0, 1.0)))
    wash_b = rgb_to_hex(*sample_palette(BG_SPEC_RGBS, (t + 0.16).clamp(0.0, 1.0)))
    orb_hex = rgb_to_hex(*sample_palette(DOT_SPEC_RGBS, t))

    paper_tint = rect(PAPER[0] + 16, PAPER[1] + 16)
                   .colored(from: wash_a, to: wash_b, angle: 35)
                   .opacity(0.88 * wake)

    # Rich backlit center bloom drifting with pitch (zero blur filter cost!)
    bx = (t - 0.5) * 110.0
    by = Math.sin(t * Math::PI) * -22.0
    bloom = ellipse(380, 280)
              .colored(from: orb_hex, to: wash_b, around: true)
              .opacity(0.34 * wake)
              .move(right: bx, down: by)

    stack([paper_tint, bloom])
  end
end.by(AUDIO_SOURCE, :pitch)

# 1b. Volume-driven frosted backlit depth veil (deepens atmosphere on loud passages)
bg_volume_veil = nothing.animate(every: 1.0) do |_picture, t|
  if t <= 0.0
    nothing
  else
    s = smoothstep(t)
    veil = rect(PAPER[0] + 16, PAPER[1] + 16)
             .colored(from: "#2d2a5e", to: "#5c3b7a", angle: 135)
             .opacity(0.32 * s)
    center_light = ellipse(300, 220)
                     .colored(from: "#ffffff", to: "#c4b5fd", around: true)
                     .opacity(0.24 * s)

    stack([veil, center_light])
  end
end.by(AUDIO_SOURCE)

# 1c. Dramatic Beat Dip: punches cleanly into deep saturated twilight/berry on
#     the beat, then breathes smoothly back out so glowing Super-Dots explode!
bg_beat_dip = nothing.animate(every: BEAT_DIP_DURATION) do |_picture, t|
  env = spark_envelope(t, peak_at: 0.11)
  if env <= 0.01
    nothing
  else
    dip_wash = rect(PAPER[0] + 16, PAPER[1] + 16)
                 .colored(from: "#1b1642", to: "#6e215e", angle: 42)
                 .opacity(BEAT_DIP_OPACITY * env)
    inner_glow = ellipse(350, 260)
                   .colored(from: "#ff4d8d", to: "#1b1642", around: true)
                   .opacity(0.36 * env)

    stack([dip_wash, inner_glow])
  end
end.on_beat(AUDIO_SOURCE)

# ============================================================================
# LAYER 2: Dense Monochrome-to-Temperature Dot Grid (1 Flat Reactive Part)
# ============================================================================
REST_GRID = stack(
  GRID_POINTS.map { |pt| circle(DOT_RADIUS).move(right: pt[:x], down: pt[:y]) }
).colored(REST_DOT_COLOR)

dot_grid = nothing.animate(every: 1.0) do |_picture, t|
  if t <= 0.0
    REST_GRID
  else
    wake = smoothstep(t / 0.06)
    r = DOT_RADIUS * (1.0 + 0.24 * wake)
    halo_r = r * 2.25

    band_groups = BAND_POINTS.each_with_index.map do |pts, band|
      band_norm  = PITCH_BANDS > 1 ? band.to_f / (PITCH_BANDS - 1) : 0.5
      band_shift = (band_norm - 0.5) * 0.34
      hue_pos    = (t * 0.84 + 0.08 + band_shift).clamp(0.0, 1.0)

      core_rgb = lerp_rgb(REST_DOT_RGB, sample_palette(DOT_SPEC_RGBS, hue_pos), 0.94 * wake)
      core_hex = rgb_to_hex(*core_rgb)
      halo_hex = rgb_to_hex(*sample_palette(DOT_SPEC_RGBS, (hue_pos + 0.08).clamp(0.0, 1.0)))

      halos = stack(pts.map { |pt| circle(halo_r).move(right: pt[:x], down: pt[:y]) })
                .colored(halo_hex)
                .opacity(0.22 * wake)
      cores = stack(pts.map { |pt| circle(r).move(right: pt[:x], down: pt[:y]) })
                .colored(core_hex)

      stack([halos, cores])
    end

    stack(band_groups)
  end
end.by(AUDIO_SOURCE, :pitch)

# ============================================================================
# LAYER 3: Row / Diagonal Chromatic Silk Shimmer (1 Flat Reactive Part on :mid)
# ============================================================================
shimmer_layer = nothing.animate(every: 1.0) do |_picture, t|
  if t <= 0.03
    nothing
  else
    s = smoothstep((t - 0.03) / 0.97)
    r = DOT_RADIUS * (0.95 + 0.34 * s)

    even_dots = []
    odd_dots  = []

    GRID_POINTS.each do |pt|
      dx = pt[:shimmer_dir] * SHIMMER_MAX_X * s * Math.cos(pt[:shimmer_phase] + s * 1.4)
      dy = pt[:shimmer_dir] * SHIMMER_MAX_Y * s * Math.sin(pt[:shimmer_phase] + s * 1.4)
      dot = circle(r).move(right: pt[:x] + dx, down: pt[:y] + dy)
      pt[:shimmer_dir].positive? ? even_dots << dot : odd_dots << dot
    end

    stack([
      stack(even_dots).colored("#38bdf8").opacity(0.34 * s),
      stack(odd_dots).colored("#ff5e8a").opacity(0.32 * s)
    ])
  end
end.by(AUDIO_SOURCE, :mid)

# ============================================================================
# LAYER 4: Localized "Ember" Neighborhoods (on_beat, around Hero Super-Dots)
# ============================================================================
# Replaces the full-canvas diagonal sweep with warm, intimate glowing pools
# radiating into the immediate neighboring dots around each Hero Super-Dot.
ember_neighborhoods = nothing.animate(every: EMBER_DURATION) do |_picture, t|
  if t <= 0.0 || t >= 1.0
    nothing
  else
    active = EMBER_NEIGHBORS.filter_map do |pt|
      local_t = (t - pt[:delay]) / (1.0 - pt[:delay])
      env = spark_envelope(local_t, peak_at: 0.24) * pt[:weight]
      next if env <= 0.02

      r = DOT_RADIUS * (1.05 + 0.58 * env)
      pool = circle(r * 2.2).colored(pt[:color]).opacity(0.32 * env)
      core = circle(r).colored(pt[:color]).opacity(0.92 * env)
      stack([pool, core]).move(right: pt[:x], down: pt[:y])
    end

    active.empty? ? nothing : stack(active).glowing(EMBER_GLOW)
  end
end.on_beat(AUDIO_SOURCE)

# ============================================================================
# LAYER 5: Staggered "Firefly" Echoes — Size & Halo Hierarchy (on_beat)
# ============================================================================
# 78 grid intersections firing across 4 staggered waves, anchored by Hero
# Super-Dots on the beat and cascading through mid echoes, sparks & afterglow.
firefly_echoes = nothing.animate(every: FIREFLY_DURATION) do |_picture, t|
  if t <= 0.0 || t >= 1.0
    nothing
  else
    dots = []

    FIREFLY_CLUSTERS.each do |wave|
      span = wave[:finish] - wave[:start]
      wave[:points].each do |pt|
        local_t = (t - (wave[:start] + pt[:jitter])) / span
        env = spark_envelope(local_t, peak_at: wave[:tier] == :super ? 0.18 : 0.25)
        next if env <= 0.02

        r = DOT_RADIUS * 0.85 + (wave[:radius] - DOT_RADIUS * 0.85) * env
        parts = []

        # Outer soft aura (all tiers, widest on Hero Super-Dots)
        parts << circle(r * wave[:halo_mult]).colored(pt[:color]).opacity((wave[:tier] == :super ? 0.34 : 0.24) * env)

        # Extra luminous double-halo + crisp accent ring for Super-Dots & Mid Echoes
        if wave[:tier] == :super
          parts << circle(r * 1.65).colored("#ffffff").opacity(0.22 * env)
        end
        if wave[:ring_mult]
          thickness = wave[:tier] == :super ? 0.85 : 0.55
          parts << ring(r * wave[:ring_mult], thickness: thickness).colored(pt[:color]).opacity(0.68 * env)
        end

        # Vivid core + crisp bright pinpoint center
        parts << circle(r).colored(pt[:color]).opacity(0.98 * env)
        if wave[:tier] == :super || wave[:tier] == :mid
          pin_mult = wave[:tier] == :super ? 0.48 : 0.36
          parts << circle(r * pin_mult).colored("#ffffff").opacity(0.88 * env)
        end

        dots << stack(parts).move(right: pt[:x], down: pt[:y])
      end
    end

    dots.empty? ? nothing : stack(dots).glowing(FIREFLY_GLOW)
  end
end.on_beat(AUDIO_SOURCE)

# ============================================================================
# COMPOSITION: 1 Static Top-Level Frame + 7 Flat Reactive Layers (60fps!)
# ============================================================================
composition = stack([
  bg_pitch_wash,
  bg_volume_veil,
  bg_beat_dip,
  dot_grid,
  shimmer_layer,
  ember_neighborhoods,
  firefly_echoes
])

show composition, on: BASE_BG, paper: PAPER, grain: GRAIN
