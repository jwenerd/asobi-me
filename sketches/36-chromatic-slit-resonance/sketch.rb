# frozen_string_literal: true

require_relative "../../lib/studio"

# --- Canvas & Aesthetic Constants ------------------------------------------
PAPER      = [270, 480].freeze # 9:16 portrait (scales 4x to 1080x1920)
BACKGROUND = Studio::Palettes.bg(:void)
GRAIN      = true

LINE_COUNT   = 11
FIELD_WIDTH  = 200.0 # Strands span [-100, +100] inside [-135, +135]
Y_BLEED      = 256.0 # Extends 16 units past +/-240 so caps stay off-canvas
SAMPLE_STEPS = 36    # 37 sample points per curved vertical strand

STROKE_BASE  = 1.25
STROKE_SURGE = 1.05  # Extra core thickness during 0.35s white flash
GLOW_BASE    = 0.85
GLOW_SURGE   = 1.35  # Extra halo bloom at peak white condensation

LOOP_SECONDS = 30.0  # 900 frames @ 30 fps (max standalone Asobi::Reel)
SEED         = 3609

# --- Motion, De-Sync & Harmonic Tuning -------------------------------------
BASE_RGB_SPLIT = 4.6   # Resting horizontal R/G/B separation so RGB identity is clear at rest
BREATH_DRIFT   = 1.6   # Subtle periodic vertical-line breathing drift in Act 1
COLLAPSE_START = 1.75  # Nominal start of inward collapse
HOLD_START     = 6.45  # Exact simultaneous convergence onto x = 0
HOLD_DUR       = 0.35  # Ultra-brief pure-white singularity flash (6.45s..6.80s)
WEAVE_AMP      = 9.5   # Lateral crossing arc during de-synced inward/outward travel

TURB_AMP          = 35.0  # Wide lateral excursion so RGB squiggles cross and braid across columns
SINE_AMP          = 13.0  # Bold wave amplitude with light graceful overlap across 20.0 lanes
SINE_CYCLES       = 2.5   # Base 2.5 vertical S-curves across full 480px height
SINE_DETUNE       = 0.22  # Per-channel spatial frequency detune (R: 2.28, G: 2.50, B: 2.72)
SINE_Y_STAGGER    = 0.28  # Gentle diagonal vertical-phase cascade across columns
SINE_T_STAGGER    = 0.56  # Sideways ripple phase lag between adjacent strands
SINE_SWING_CYCLES = 5.0   # Standing-wave oscillations per 30s loop (1 cycle every 6s)
FRINGE_PHASE      = 0.45  # Bold R/G/B swing-timing separation in harmonic sine finale

CHANNELS = [
  {
    color: "#ff2a3c", in_offset: -0.55, out_offset: -0.40,
    fringe: -1.0, freq_mul: 1.00, phase_bias: 0.00, weave_sign: -1.0
  },
  {
    color: "#1aff5c", in_offset: 0.00, out_offset: 0.00,
    fringe: 0.0, freq_mul: 1.09, phase_bias: 2.15, weave_sign: 0.45
  },
  {
    color: "#2b6bff", in_offset: 0.55, out_offset: 0.45,
    fringe: 1.0, freq_mul: 0.92, phase_bias: 4.30, weave_sign: 1.0
  }
].freeze

BASE_XS = Studio::Layout.positions(LINE_COUNT, FIELD_WIDTH)
YS      = Studio::Layout.positions(SAMPLE_STEPS + 1, Y_BLEED * 2.0)

rng = ::Random.new(SEED)
STRAND_SEEDS = Array.new(LINE_COUNT) do
  {
    in_offset:  (rng.rand - 0.5) * 0.90,
    out_offset: (rng.rand - 0.5) * 0.90,
    weave:      (rng.rand - 0.5) * 2.0 * WEAVE_AMP,
    p1:         rng.rand * Studio::Ease::TAU,
    p2:         rng.rand * Studio::Ease::TAU,
    p3:         rng.rand * Studio::Ease::TAU,
    p4:         rng.rand * Studio::Ease::TAU,
    pm:         rng.rand * Studio::Ease::TAU
  }.freeze
end.freeze

# Shared global envelopes across the 30.0s loop: [charge, turb, burst, sine].
def global_envelopes(sec)
  charge = Studio::Ease.window(
    sec,
    start_s:  HOLD_START - 0.12,
    in_s:     0.24,
    hold_s:   0.11,
    out_s:    0.32,
    ease_in:  :in_out_sine,
    ease_out: :out_cubic
  )
  turb = Studio::Ease.window(
    sec,
    start_s:  HOLD_START + HOLD_DUR - 0.05,
    in_s:     1.15,
    hold_s:   9.40,
    out_s:    4.00,
    ease_in:  :out_cubic,
    ease_out: :in_out_sine
  )
  burst = Studio::Ease.window(
    sec,
    start_s:  HOLD_START + HOLD_DUR - 0.05,
    in_s:     1.00,
    hold_s:   5.50,
    out_s:    6.50,
    ease_in:  :out_cubic,
    ease_out: :in_out_sine
  )
  sine = Studio::Ease.window(
    sec,
    start_s:  18.80,
    in_s:     2.80,
    hold_s:   5.60,
    out_s:    2.40,
    ease_in:  :in_out_sine,
    ease_out: :in_out_sine
  )

  [charge, turb, burst, sine]
end

# Per-channel, per-strand collapse envelope converging simultaneously at HOLD_START
# while staggering inward pursuit and outward burst timing.
def strand_collapse(sec, channel, strand)
  in_start = COLLAPSE_START + channel[:in_offset] + strand[:in_offset]
  in_dur   = HOLD_START - in_start
  out_dur  = 3.40 + channel[:out_offset] + strand[:out_offset]

  Studio::Ease.window(
    sec,
    start_s:  in_start,
    in_s:     in_dur,
    hold_s:   HOLD_DUR,
    out_s:    out_dur,
    ease_in:  :in_out_cubic,
    ease_out: :out_cubic
  )
end

# Evolving multi-stage fluid turbulence with phase-warped speed swells and
# early high-frequency squiggle curls mellowing into rolling ribbons.
def turbulent_offset(idx, channel, t, y_norm, burst)
  s = STRAND_SEEDS[idx]
  fm = channel[:freq_mul]
  pb = channel[:phase_bias]
  tau = Studio::Ease::TAU

  warp = 0.42 * Math.sin(tau * 4.0 * t + pb + s[:pm] * 0.5)
  wt   = t + warp * 0.08
  high_w = 0.45 + 0.75 * burst

  w1 = Math.sin(tau * (2.1 * fm * y_norm + 4.0 * wt) + s[:p1] + pb)
  w2 = 0.60 * Math.sin(tau * (4.4 * fm * y_norm - 6.0 * wt) + s[:p2] - pb * 0.7)
  w3 = 0.36 * high_w * Math.sin(tau * (7.8 * fm * y_norm + 9.0 * wt) + s[:p3] + pb * 1.3)
  w4 = 0.22 * high_w * Math.sin(tau * (11.5 * fm * y_norm - 12.0 * wt) + s[:p4] - pb * 0.4)

  pocket  = 0.64 + 0.36 * Math.sin(tau * (1.3 * y_norm + 3.0 * t) + s[:pm] + pb * 0.5)
  amp_mod = 0.78 + 0.22 * Math.sin(tau * 5.0 * t + s[:pm] + pb)
  TURB_AMP * amp_mod * pocket * (w1 + w2 + w3 + w4) / 1.95
end

# Staggered standing-wave sine chorus with sideways ripple, per-channel harmonic detune,
# and bold prismatic RGB separation.
def harmonic_offset(idx, channel, t, y)
  tau = Studio::Ease::TAU
  center_offset = idx - (LINE_COUNT - 1) / 2.0
  y_span = y / 480.0
  cycles = SINE_CYCLES + channel[:fringe] * SINE_DETUNE

  spatial = Math.sin(tau * cycles * y_span + center_offset * SINE_Y_STAGGER)
  swing   = Math.sin(tau * SINE_SWING_CYCLES * t - center_offset * SINE_T_STAGGER + channel[:fringe] * FRINGE_PHASE)
  ripple  = 0.62 + 0.38 * Math.sin(tau * 3.0 * t - center_offset * 0.48)

  SINE_AMP * ripple * spatial * swing
end

# Builds one additive RGB layer across all 11 full-bleed vertical filaments at normalized time `t`.
def build_channel_layer(channel, t)
  sec = t * LOOP_SECONDS
  charge, turb, burst, sine = global_envelopes(sec)

  stroke_w = STROKE_BASE + STROKE_SURGE * charge
  glow_amt = GLOW_BASE + GLOW_SURGE * charge
  tau = Studio::Ease::TAU
  breath_x = BREATH_DRIFT * Math.sin(tau * 2.0 * t + channel[:phase_bias])

  strands = BASE_XS.each_with_index.map do |base_x, idx|
    strand = STRAND_SEEDS[idx]
    collapse = strand_collapse(sec, channel, strand)

    # Full RGB separation at rest, exact 0 at white convergence, 38% horizontal split in sine finale.
    split_env = (1.0 - collapse) * (1.0 - 0.62 * sine)
    rgb_offset = (channel[:fringe] * BASE_RGB_SPLIT + breath_x) * split_env
    weave_x = Math.sin(Math::PI * collapse) * strand[:weave] * channel[:weave_sign]
    anchor_x = base_x * (1.0 - collapse) + rgb_offset + weave_x

    if turb.zero? && sine.zero?
      next line(Y_BLEED * 2.0).rotate(90).outlined(channel[:color], width: stroke_w).move(right: anchor_x)
    end

    points = YS.map do |y|
      y_norm = y / 240.0
      dx = 0.0
      dx += turb * turbulent_offset(idx, channel, t, y_norm, burst) if turb.positive?
      dx += sine * harmonic_offset(idx, channel, t, y) if sine.positive?
      [anchor_x + dx, y]
    end

    Studio::Geometry.world_path(points, smooth: true).outlined(channel[:color], width: stroke_w)
  end

  strands.reduce(:+).glowing(glow_amt).blended(:screen)
end

resonance = nothing.animate(every: LOOP_SECONDS) do |_picture, t|
  CHANNELS.map { |channel| build_channel_layer(channel, t) }.reduce(:+)
end

show resonance, on: BACKGROUND, paper: PAPER, grain: GRAIN
