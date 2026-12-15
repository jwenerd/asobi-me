# frozen_string_literal: true

require_relative "../../lib/studio"

# --- Canvas & Aesthetic Constants ------------------------------------------
SEED       = 5401
BACKGROUND = Studio::Palettes.bg(:void)

LINE_COUNT   = 11
FIELD_WIDTH  = 200.0 # Strands span [-100, +100] inside [-135, +135]
Y_BLEED      = 256.0 # Extends 16 units past +/-240 so caps stay off-canvas
SAMPLE_STEPS = 36    # 37 sample points per curved vertical strand

STROKE_WIDTH = 1.25
GLOW_AMOUNT  = 0.30

LOOP_SECONDS = 18.0  # 540 frames @ 30 fps (3 standing-wave cycles x 6.0s)

# --- Harmonic Standing-Wave & Chromatic Tuning -----------------------------
REST_RGB_SPLIT    = 1.75  # 38% horizontal R/G/B split so color ribbons stay readable at nodes
BREATH_DRIFT      = 0.60  # Subtle periodic horizontal breath
SINE_AMP          = 13.0  # Bold wave amplitude with light graceful overlap across 20.0 lanes
SINE_CYCLES       = 2.5   # Base 2.5 vertical S-curves across full 480px height
SINE_DETUNE       = 0.22  # Per-channel spatial frequency detune (R: 2.28, G: 2.50, B: 2.72)
SINE_Y_STAGGER    = 0.28  # Gentle diagonal vertical-phase cascade across columns
SINE_T_STAGGER    = 0.56  # Sideways ripple phase lag between adjacent strands
SINE_SWING_CYCLES = 3.0   # 3 standing-wave oscillations per 18s loop (6.0s period)
RIPPLE_CYCLES     = 2.0   # 2 sideways amplitude ripple passes per 18s loop (9.0s period)
FRINGE_PHASE      = 0.45  # Bold R/G/B swing-timing separation

CHANNELS = [
  { color: "#ff2a3c", fringe: -1.0, phase_bias: 0.00 },
  { color: "#1aff5c", fringe:  0.0, phase_bias: 2.15 },
  { color: "#2b6bff", fringe:  1.0, phase_bias: 4.30 }
].freeze

BASE_XS = Studio::Layout.positions(LINE_COUNT, FIELD_WIDTH)
YS      = Studio::Layout.positions(SAMPLE_STEPS + 1, Y_BLEED * 2.0)

# Perpetual standing-wave S-curves with sideways ripple, per-channel spatial detuning,
# and bold prismatic R/G/B swing-timing separation.
def harmonic_offset(idx, channel, t, y)
  tau = Studio::Ease::TAU
  center_offset = idx - (LINE_COUNT - 1) / 2.0
  y_span = y / 480.0
  cycles = SINE_CYCLES + channel[:fringe] * SINE_DETUNE

  spatial = Math.sin(tau * cycles * y_span + center_offset * SINE_Y_STAGGER)
  swing   = Math.sin(tau * SINE_SWING_CYCLES * t - center_offset * SINE_T_STAGGER + channel[:fringe] * FRINGE_PHASE)
  ripple  = 0.62 + 0.38 * Math.sin(tau * RIPPLE_CYCLES * t - center_offset * 0.48)

  SINE_AMP * ripple * spatial * swing
end

# Builds one additive RGB harmonic ripple layer across all 11 full-bleed strands at time `t`.
def build_channel_layer(channel, t)
  tau = Studio::Ease::TAU
  breath_x = BREATH_DRIFT * Math.sin(tau * 1.0 * t + channel[:phase_bias])
  rgb_offset = channel[:fringe] * REST_RGB_SPLIT + breath_x

  strands = BASE_XS.each_with_index.map do |base_x, idx|
    anchor_x = base_x + rgb_offset
    points = YS.map do |y|
      dx = harmonic_offset(idx, channel, t, y)
      [anchor_x + dx, y]
    end

    Studio::Geometry.world_path(points, smooth: true).outlined(channel[:color], width: STROKE_WIDTH)
  end

  Studio.compose(*strands).glowing(GLOW_AMOUNT).blended(:screen)
end

Studio.sketch(
  preset:        :reel,
  on:            BACKGROUND,
  seed:          SEED,
  controls:      false,
  canvas_effect: :crt_pvm
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_picture, t|
    Studio.compose(*CHANNELS.map { |channel| build_channel_layer(channel, t) })
  end
end
