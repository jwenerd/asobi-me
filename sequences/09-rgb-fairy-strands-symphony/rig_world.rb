# frozen_string_literal: true

module RgbFairyStrandsSymphony
  BG_COLOR        = "#060913"
  STRAND_COUNT    = 11
  DOTS_PER_STRAND = 10
  STRAND_PITCH    = 38.0
  WIRE_TOP_Y      = -154.0
  WIRE_BOT_Y      = 154.0
  DOT_TOP_Y       = -126.0
  DOT_BOT_Y       = 126.0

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
    red: { core: "#ff3b4e", pinpoint: "#ffe0e3", bloom: "#ff1e38" }.freeze,
    green: { core: "#24e07a", pinpoint: "#e0ffef", bloom: "#00c95e" }.freeze,
    blue: { core: "#2e9aff", pinpoint: "#e0f2ff", bloom: "#147bff" }.freeze
  }.freeze

  # Lightweight value object for one fixed RGB fairy LED along a motionless draped cord.
  class LightDot
    attr_reader :strand_idx, :dot_idx, :x, :y, :channel,
                :flicker_phase, :twinkle_phase, :twinkle_cycles

    def initialize(strand_idx:, dot_idx:, x:, y:, channel:, flicker_phase:, twinkle_phase:, twinkle_cycles:)
      @strand_idx     = strand_idx
      @dot_idx        = dot_idx
      @x              = x
      @y              = y
      @channel        = channel
      @flicker_phase  = flicker_phase
      @twinkle_phase  = twinkle_phase
      @twinkle_cycles = twinkle_cycles
    end

    def palette
      LED_PALETTE[@channel]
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

  # Lightweight value object for one completely still, gently draped vertical strand.
  class Strand
    attr_reader :index, :base_x, :rain_speed, :rain_phase, :dots

    def initialize(index:, base_x:, stage:, rng:)
      @index      = index
      @base_x     = base_x
      @stage      = stage
      @amp_a      = rng.rand(1.4..2.4) * (index.even? ? 1.0 : -1.0)
      @amp_b      = rng.rand(0.4..0.85) * (index.odd? ? 1.0 : -1.0)
      @phase_a    = rng.rand(0.0..Studio::Ease::TAU)
      @phase_b    = rng.rand(0.0..Studio::Ease::TAU)
      @rain_speed = [3, 4, 5, 6].sample(random: rng)
      @rain_phase = rng.rand(0.0..1.0)
      @dots       = build_dots(rng)
    end

    def x_at(y)
      u = Studio::Ease.remap(y, WIRE_TOP_Y, WIRE_BOT_Y, 0.0, 1.0)
      sway = Math.sin(u * Math::PI * 1.35 + @phase_a) * @amp_a +
             Math.sin(u * Math::PI * 2.7 + @phase_b) * @amp_b
      @base_x + Studio::Ease.clamp(sway, -2.8, 2.8)
    end

    def wire_art
      pts = (0..10).map do |step|
        y = Studio::Ease.lerp(WIRE_TOP_Y, WIRE_BOT_Y, step / 10.0)
        [x_at(y), y]
      end
      @stage.world_path(pts, smooth: true)
            .outlined(WIRE_COLOR, width: WIRE_WIDTH)
            .opacity(WIRE_OPACITY)
    end

    private

    def build_dots(rng)
      (0...DOTS_PER_STRAND).map do |dot_idx|
        u = dot_idx / Float(DOTS_PER_STRAND - 1)
        y = Studio::Ease.lerp(DOT_TOP_Y, DOT_BOT_Y, u)
        LightDot.new(
          strand_idx:     @index,
          dot_idx:,
          x:              x_at(y),
          y:,
          channel:        CHANNELS[(@index + dot_idx) % CHANNELS.length],
          flicker_phase:  rng.rand(0.0..Studio::Ease::TAU),
          twinkle_phase:  rng.rand(0.0..1.0),
          twinkle_cycles: [1, 2, 3].sample(random: rng)
        )
      end
    end
  end

  # Shared physical rig cached per Stage so all 10 scenes and transitions share
  # identical motionless cords, beads, and prebuilt static SVG art.
  class Rig
    attr_reader :strands, :dots, :static_art

    @cache = {}

    def self.for(stage)
      @cache[stage.object_id] ||= new(stage)
    end

    def initialize(stage)
      rng = stage.rng(:fairy_rig)
      center_idx = (STRAND_COUNT - 1) / 2.0
      @strands = Array.new(STRAND_COUNT) do |idx|
        base_x = (idx - center_idx) * STRAND_PITCH
        Strand.new(index: idx, base_x:, stage:, rng:)
      end.freeze
      @dots = @strands.flat_map(&:dots).freeze
      wires = @strands.map(&:wire_art)
      beads = @dots.map(&:unlit_bead)
      @static_art = Studio.compose(*wires, *beads)
    end

    # Renders one complete frame given a block/proc mapping `LightDot -> brightness in [0, 1]`.
    def render_frame
      bloom_by_channel = { red: [], green: [], blue: [] }
      cores = []
      pinpoints = []

      @dots.each do |dot|
        b = Studio::Ease.clamp(yield(dot))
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

      Studio.compose(@static_art, *bloom_layers, *cores, *pinpoints)
    end
  end

  # Shared base class for all 10 fairy-strand pattern scenes.
  class RigScene < Studio::Sequence::Scene
    def background
      BG_COLOR
    end

    def rig
      Rig.for(stage)
    end

    def render(t)
      rig.render_frame { |dot| brightness_for(dot, t) }
    end

    def brightness_for(_dot, _t)
      0.0
    end
  end
end
