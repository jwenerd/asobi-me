# frozen_string_literal: true

require_relative "../../lib/studio"

# ============================================================================
# 84 — RGB Fairy Strands (9:16 Reel, 270 x 480, 20.0s @ 30fps = 600 frames)
# ----------------------------------------------------------------------------
# Five completely still, gently draped vertical strands of 16 pinpoint RGB
# fairy LEDs (80 dots total) cycling through four classic holiday controller
# patterns separated by crisp 0.25s dark breathing beats:
#   1. 0.0s – 5.0s   Waterfall Cascade (alternating up/down column chases)
#   2. 5.0s – 10.0s  RGB Channel Jump (crisp mechanical stepped_state hops)
#   3. 10.0s – 15.0s Diagonal Shimmer & Twinkle (sweeping wave + wink-offs)
#   4. 15.0s – 20.0s Center-Out Burst & Curtain Drop (chevron pulses -> peak)
# ============================================================================

LOOP_SECONDS = 20.0
FPS          = 30
TOTAL_FRAMES = (LOOP_SECONDS * FPS).to_i
PAPER        = [270, 480].freeze
BG_COLOR     = "#060913"
SEED         = 1225

STRAND_XS    = [-92.0, -46.0, 0.0, 46.0, 92.0].freeze
DOTS_PER_STRAND = 16
WIRE_TOP_Y   = -246.0
WIRE_BOT_Y   = 246.0
DOT_TOP_Y    = -222.0
DOT_BOT_Y    = 222.0

WIRE_COLOR   = "#1c2640"
WIRE_WIDTH   = 0.85
WIRE_OPACITY = 0.60

UNLIT_COLOR   = "#171f33"
UNLIT_RADIUS  = 1.4
UNLIT_OPACITY = 0.42

CORE_RADIUS     = 1.7
PINPOINT_RADIUS = 0.7
BLOOM_MIN_R     = 3.5
BLOOM_MAX_R     = 5.5
BLOOM_BLUR      = 2.2

CHANNELS = %i[red green blue].freeze

LED_PALETTE = {
  red: { core: "#ff3b4e", pinpoint: "#ffe0e3", bloom: "#ff1e38" },
  green: { core: "#24e07a", pinpoint: "#e0ffef", bloom: "#00c95e" },
  blue: { core: "#2e9aff", pinpoint: "#e0f2ff", bloom: "#147bff" }
}.freeze

# Mechanical 3-channel holiday controller sequence for Pattern 2 (5.0s..10.0s).
JUMP_STATES = [
  %i[red].freeze,
  %i[green].freeze,
  %i[blue].freeze,
  [].freeze,
  %i[red green].freeze,
  %i[green blue].freeze,
  %i[red blue].freeze,
  %i[red green blue].freeze,
  %i[red green blue].freeze,
  [].freeze
].freeze

# Lightweight value object for a single RGB fairy LED along a draped wire.
class LightDot
  attr_reader :strand_idx, :dot_idx, :x, :y, :channel, :flicker_phase, :twinkle_phase, :twinkle_freq

  def initialize(strand_idx:, dot_idx:, x:, y:, channel:, flicker_phase:, twinkle_phase:, twinkle_freq:)
    @strand_idx    = strand_idx
    @dot_idx       = dot_idx
    @x             = x
    @y             = y
    @channel       = channel
    @flicker_phase = flicker_phase
    @twinkle_phase = twinkle_phase
    @twinkle_freq  = twinkle_freq
  end

  def palette
    LED_PALETTE[@channel]
  end

  def to_art
    unlit_bead
  end

  def unlit_bead
    Asobi.circle(UNLIT_RADIUS)
         .colored(UNLIT_COLOR)
         .opacity(UNLIT_OPACITY)
         .move(right: @x, down: @y)
  end

  def bloom_art(brightness)
    radius = Studio::Ease.lerp(BLOOM_MIN_R, BLOOM_MAX_R, brightness)
    alpha  = Studio::Ease.lerp(0.08, 0.15, brightness) * brightness
    Asobi.circle(radius)
         .colored(palette[:bloom])
         .opacity(alpha)
         .move(right: @x, down: @y)
  end

  def core_art(brightness)
    Asobi.circle(CORE_RADIUS)
         .colored(palette[:core])
         .opacity(brightness)
         .move(right: @x, down: @y)
  end

  def pinpoint_art(brightness)
    return nil if brightness <= 0.6

    glint = Studio::Ease.remap(brightness, 0.6, 1.0, 0.0, 0.95)
    Asobi.circle(PINPOINT_RADIUS)
         .colored(palette[:pinpoint])
         .opacity(glint)
         .move(right: @x, down: @y)
  end
end

# Lightweight value object for a completely still, gently draped vertical strand.
class Strand
  attr_reader :index, :base_x, :dots

  def initialize(index:, base_x:, rng:)
    @index      = index
    @base_x     = base_x
    @amp_a      = rng.rand(1.6..2.6) * (index.even? ? 1.0 : -1.0)
    @amp_b      = rng.rand(0.4..0.9) * (index.odd? ? 1.0 : -1.0)
    @phase_a    = rng.rand(0.0..Studio::Ease::TAU)
    @phase_b    = rng.rand(0.0..Studio::Ease::TAU)
    @dots       = build_dots(rng)
  end

  def x_at(y)
    u = Studio::Ease.remap(y, WIRE_TOP_Y, WIRE_BOT_Y, 0.0, 1.0)
    sway = Math.sin(u * Math::PI * 1.35 + @phase_a) * @amp_a +
           Math.sin(u * Math::PI * 2.8 + @phase_b) * @amp_b
    @base_x + Studio::Ease.clamp(sway, -3.0, 3.0)
  end

  def wire_art
    pts = (0..32).map do |step|
      y = Studio::Ease.lerp(WIRE_TOP_Y, WIRE_BOT_Y, step / 32.0)
      [x_at(y), y]
    end
    Studio::Geometry.world_path(pts, smooth: true)
                    .outlined(WIRE_COLOR, width: WIRE_WIDTH)
                    .opacity(WIRE_OPACITY)
  end

  def to_art
    Studio.compose(wire_art, *@dots.map(&:to_art))
  end

  private

  def build_dots(rng)
    (0...DOTS_PER_STRAND).map do |dot_idx|
      u = dot_idx / Float(DOTS_PER_STRAND - 1)
      y = Studio::Ease.lerp(DOT_TOP_Y, DOT_BOT_Y, u)
      LightDot.new(
        strand_idx: @index,
        dot_idx:,
        x: x_at(y),
        y:,
        channel: CHANNELS[(@index + dot_idx) % CHANNELS.length],
        flicker_phase: rng.rand(0.0..Studio::Ease::TAU),
        twinkle_phase: rng.rand(0.0..1.0),
        twinkle_freq: [2, 3, 5].sample(random: rng)
      )
    end
  end
end

# --- Deterministic Static Scene Geometry ------------------------------------
RNG     = ::Random.new(SEED)
STRANDS = STRAND_XS.each_with_index.map { |bx, idx| Strand.new(index: idx, base_x: bx, rng: RNG) }.freeze
ALL_DOTS = STRANDS.flat_map(&:dots).freeze

STATIC_WIRES_AND_BEADS = Studio.compose(*STRANDS.map(&:to_art))

# --- Pattern 1: Waterfall Cascade (0.0s – 5.0s) -----------------------------
def waterfall_brightness(dot, sec)
  env = Studio::Ease.window(sec, start_s: 0.12, in_s: 0.24, hold_s: 4.18, out_s: 0.28, ease_in: :in_out_sine)
  return 0.0 if env <= 0.0

  local_u = Studio::Ease.remap(sec, 0.12, 4.82, 0.0, 1.0)
  dir     = dot.strand_idx.even? ? 1.0 : -1.0
  # Two evenly spaced luminous packets travel along each 16-dot strand.
  dot_pos = dot.dot_idx / Float(DOTS_PER_STRAND)
  strand_offset = dot.strand_idx * 0.14
  travel = local_u * 2.4 * dir + strand_offset

  best = 0.0
  2.times do |packet_idx|
    head = (travel + packet_idx * 0.5) % 1.0
    # Signed distance behind the moving packet head in direction of travel.
    delta = dir.positive? ? (head - dot_pos) % 1.0 : (dot_pos - head) % 1.0
    # Active span of ~3.6 dots (0.225 of the 16-dot strand) with attack_decay sparkle.
    next if delta > 0.24

    prog = delta / 0.24
    val  = Studio::Ease.attack_decay(prog, peak_at: 0.16, decay_power: 1.75)
    best = val if val > best
  end

  flicker = 0.92 + 0.08 * Math.sin(sec * 11.0 + dot.flicker_phase)
  Studio::Ease.clamp(best * flicker * env)
end

# --- Pattern 2: RGB Channel Jump (5.0s – 10.0s) -----------------------------
def channel_jump_brightness(dot, sec)
  return 0.0 if sec < 5.14 || sec >= 9.74

  local_t = (sec - 5.14) / 4.60
  # 10 discrete mechanical steps (~0.46s each) with zero fade.
  step_idx = Studio::Ease.stepped_state(local_t, total_frames: 138, hold_frames: 14, states: JUMP_STATES.length)
  active_channels = JUMP_STATES[step_idx]
  return 0.0 unless active_channels.include?(dot.channel)

  micro_flicker = 0.88 + 0.12 * Math.sin(sec * 13.0 + dot.flicker_phase)
  Studio::Ease.clamp(micro_flicker)
end

# --- Pattern 3: Diagonal Shimmer & Twinkle (10.0s – 15.0s) ------------------
def diagonal_shimmer_brightness(dot, sec)
  env = Studio::Ease.window(sec, start_s: 10.12, in_s: 0.26, hold_s: 4.16, out_s: 0.28, ease_in: :in_out_sine)
  return 0.0 if env <= 0.0

  local_u = (sec - 10.12) / 4.70
  # Slow diagonal luminous wave sweeping across (x + 0.45 * y).
  diag_phase = ((dot.x + 0.45 * dot.y) / 260.0) % 1.0
  wave = Studio::Ease.periodic_pulse((local_u * 1.5 - diag_phase) % 1.0, 0.5, 0.34, 0.38)

  # Independent prime-ratio twinkle that lets individual dots wink completely off.
  twinkle_t = (local_u * dot.twinkle_freq + dot.twinkle_phase) % 1.0
  twinkle   = Studio::Ease.periodic_pulse(twinkle_t, 0.5, 0.22, 0.28)

  combined = wave * (0.28 + 0.72 * twinkle)
  # Clean wink-off threshold so dim troughs extinguish to dark glass beads.
  return 0.0 if combined < 0.08

  Studio::Ease.clamp(Studio::Ease.remap(combined, 0.08, 0.96, 0.0, 1.0) * env)
end

# --- Pattern 4: Center-Out Burst & Curtain Drop (15.0s – 20.0s) -------------
def center_burst_brightness(dot, sec)
  return 0.0 if sec < 15.12 || sec >= 19.75

  dist_x = (dot.strand_idx - 2).abs / 2.0 # 0.0 on center strand -> 1.0 on outer strands
  dist_y = (dot.y.abs / DOT_BOT_Y)        # 0.0 at vertical center -> 1.0 at top/bottom

  # Two unhurried chevron pulses expanding outward from strand 3 (15.12s..17.20s).
  chevron_delay = dist_x * 0.26 + dist_y * 0.14
  pulse1 = Studio::Ease.window(sec, start_s: 15.14 + chevron_delay, in_s: 0.16, hold_s: 0.10, out_s: 0.42,
                               ease_in: :in_out_sine)
  pulse2 = Studio::Ease.window(sec, start_s: 16.06 + chevron_delay, in_s: 0.16, hold_s: 0.16, out_s: 0.52,
                               ease_in: :in_out_sine)

  # Full-canvas twinkling shimmer peaking at 17.5s (hero moment) and holding into curtain drop.
  peak_env = Studio::Ease.window(sec, start_s: 16.90 + dist_x * 0.12, in_s: 0.38, hold_s: 1.95, out_s: 0.40,
                                 ease_in: :in_out_sine)
  twinkle  = 0.74 + 0.26 * Math.sin(sec * 14.0 + dot.flicker_phase + dot.dot_idx * 0.7)
  peak_val = peak_env * twinkle

  raw = [pulse1 * 0.95, pulse2, peak_val].max

  # Top-to-bottom curtain drop (18.42s..19.72s) zips dots cleanly off before the 0.25s wrap blackout.
  y_norm = Studio::Ease.remap(dot.y, DOT_TOP_Y, DOT_BOT_Y, 0.0, 1.0)
  drop_start = 18.42 + y_norm * 1.02
  curtain = 1.0 - Studio::Ease.smoothstep(Studio::Ease.remap(sec, drop_start, drop_start + 0.22, 0.0, 1.0))

  Studio::Ease.clamp(raw * curtain)
end

def dot_brightness(dot, sec)
  if sec < 5.0
    waterfall_brightness(dot, sec)
  elsif sec < 10.0
    channel_jump_brightness(dot, sec)
  elsif sec < 15.0
    diagonal_shimmer_brightness(dot, sec)
  else
    center_burst_brightness(dot, sec)
  end
end

# --- Frame Composition ------------------------------------------------------
def build_frame(t)
  sec = t * LOOP_SECONDS
  bloom_by_channel = { red: [], green: [], blue: [] }
  cores = []
  pinpoints = []

  ALL_DOTS.each do |dot|
    b = dot_brightness(dot, sec)
    next if b <= 0.015

    bloom_by_channel[dot.channel] << dot.bloom_art(b)
    cores << dot.core_art(b)
    pin = dot.pinpoint_art(b)
    pinpoints << pin if pin
  end

  bloom_layers = CHANNELS.filter_map do |ch|
    list = bloom_by_channel[ch]
    next if list.empty?

    Studio.compose(*list).blurred(BLOOM_BLUR)
  end

  Studio.compose(
    STATIC_WIRES_AND_BEADS,
    *bloom_layers,
    *cores,
    *pinpoints
  )
end

animation = Asobi.nothing.animate(every: LOOP_SECONDS) { |_pic, t| build_frame(t) }

show animation, on: BG_COLOR, paper: PAPER, grain: true
