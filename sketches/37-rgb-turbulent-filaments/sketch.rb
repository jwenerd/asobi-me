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

STROKE_WIDTH = 1.25
GLOW_AMOUNT  = 0.85

LOOP_SECONDS = 30.0  # 900 frames @ 30 fps (seamless polyrhythmic cycle)
SEED         = 3709

# --- Turbulence & Chromatic Tuning -----------------------------------------
BASE_RGB_SPLIT = 4.6  # Resting horizontal R/G/B offset
BREATH_DRIFT   = 1.6  # Subtle periodic horizontal breath per channel
TURB_AMP       = 33.0 # Wide lateral excursion so RGB squiggles cross & braid safely inside +/-135

CHANNELS = [
  { color: "#ff2a3c", fringe: -1.0, freq_mul: 1.00, phase_bias: 0.00 },
  { color: "#1aff5c", fringe:  0.0, freq_mul: 1.09, phase_bias: 2.15 },
  { color: "#2b6bff", fringe:  1.0, freq_mul: 0.92, phase_bias: 4.30 }
].freeze

BASE_XS = Studio::Layout.positions(LINE_COUNT, FIELD_WIDTH)
YS      = Studio::Layout.positions(SAMPLE_STEPS + 1, Y_BLEED * 2.0)

rng = ::Random.new(SEED)
STRAND_SEEDS = Array.new(LINE_COUNT) do
  {
    p1: rng.rand * Studio::Ease::TAU,
    p2: rng.rand * Studio::Ease::TAU,
    p3: rng.rand * Studio::Ease::TAU,
    p4: rng.rand * Studio::Ease::TAU,
    pm: rng.rand * Studio::Ease::TAU
  }.freeze
end.freeze

# Perpetual multi-frequency fluid turbulence using integer-periodic temporal harmonics
# so `t = 0.0` and `t = 1.0` match identically with zero seam.
def turbulent_offset(idx, channel, t, y_norm)
  s = STRAND_SEEDS[idx]
  fm = channel[:freq_mul]
  pb = channel[:phase_bias]
  tau = Studio::Ease::TAU

  warp  = 0.42 * Math.sin(tau * 4.0 * t + pb + s[:pm] * 0.5)
  wt    = t + warp * 0.08
  burst = 0.5 + 0.5 * (0.60 * Math.sin(tau * 2.0 * t + pb) + 0.40 * Math.sin(tau * 3.0 * t + s[:pm]))
  high_w = 0.48 + 0.72 * burst

  w1 = Math.sin(tau * (2.1 * fm * y_norm + 4.0 * wt) + s[:p1] + pb)
  w2 = 0.60 * Math.sin(tau * (4.4 * fm * y_norm - 6.0 * wt) + s[:p2] - pb * 0.7)
  w3 = 0.36 * high_w * Math.sin(tau * (7.8 * fm * y_norm + 9.0 * wt) + s[:p3] + pb * 1.3)
  w4 = 0.22 * high_w * Math.sin(tau * (11.5 * fm * y_norm - 12.0 * wt) + s[:p4] - pb * 0.4)

  pocket  = 0.64 + 0.36 * Math.sin(tau * (1.3 * y_norm + 3.0 * t) + s[:pm] + pb * 0.5)
  amp_mod = 0.78 + 0.22 * Math.sin(tau * 5.0 * t + s[:pm] + pb)
  TURB_AMP * amp_mod * pocket * (w1 + w2 + w3 + w4) / 1.95
end

# Builds one additive RGB turbulent layer across all 11 full-bleed strands at time `t`.
def build_channel_layer(channel, t)
  tau = Studio::Ease::TAU
  breath_x = BREATH_DRIFT * Math.sin(tau * 2.0 * t + channel[:phase_bias])
  rgb_offset = channel[:fringe] * BASE_RGB_SPLIT + breath_x

  strands = BASE_XS.each_with_index.map do |base_x, idx|
    anchor_x = base_x + rgb_offset
    points = YS.map do |y|
      dx = turbulent_offset(idx, channel, t, y / 240.0)
      [anchor_x + dx, y]
    end

    Studio::Geometry.world_path(points, smooth: true).outlined(channel[:color], width: STROKE_WIDTH)
  end

  strands.reduce(:+).glowing(GLOW_AMOUNT).blended(:screen)
end

turbulence = nothing.animate(every: LOOP_SECONDS) do |_picture, t|
  CHANNELS.map { |channel| build_channel_layer(channel, t) }.reduce(:+)
end

show turbulence, on: BACKGROUND, paper: PAPER, grain: GRAIN
