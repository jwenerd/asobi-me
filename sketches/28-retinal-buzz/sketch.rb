# frozen_string_literal: true

require_relative "../../lib/studio"

# 28 — Retinal Buzz
# Relentless silent harsh-noise wall on a 360x360 canvas: opposing stepped moire
# hatch grids, overdriven chromatic shards, clipped horizontal signal-shear bands,
# and irregular prime-frame polarity strobe inversions (8.0s seamless loop, 30 fps).

module RetinalBuzz
  BG     = "#040404"
  RED    = "#FF002E"
  GREEN  = "#00FF2A"
  COBALT = "#1400FF"
  WHITE  = "#F5F5F5"

  LOOP_DURATION = 8.0
  FPS           = 30
  TOTAL_FRAMES  = 240
  SEED          = 19_037

  HALF_W   = 180.0
  HALF_H   = 180.0
  OVERSCAN = 250.0

  # Conflicting stepped cadences — each divides cleanly into TOTAL_FRAMES (240).
  MOIRE_A_STEP = 2 # 15 Hz, 120 states
  MOIRE_B_STEP = 3 # 10 Hz, 80 states
  SHARD_STEP   = 4 # 60 states
  SHEAR_STEP   = 5 # 48 states

  MOIRE_A_STATES = TOTAL_FRAMES / MOIRE_A_STEP
  MOIRE_B_STATES = TOTAL_FRAMES / MOIRE_B_STEP
  SHARD_STATES   = TOTAL_FRAMES / SHARD_STEP
  SHEAR_STATES   = TOTAL_FRAMES / SHEAR_STEP

  # Irregular 1-2 frame full-canvas polarity strobe inversions at prime indices.
  STROBE_FRAMES = {
    29  => { flood: WHITE,  ink: BG,    accent: RED },
    30  => { flood: RED,    ink: BG,    accent: WHITE },
    83  => { flood: WHITE,  ink: BG,    accent: GREEN },
    137 => { flood: WHITE,  ink: BG,    accent: RED },
    138 => { flood: RED,    ink: WHITE, accent: BG },
    173 => { flood: WHITE,  ink: BG,    accent: RED },
    174 => { flood: RED,    ink: BG,    accent: WHITE },
    211 => { flood: WHITE,  ink: BG,    accent: COBALT }
  }.freeze

  Geom = Studio::Geometry
  RNG  = ::Random.new(SEED)

  # Precomputed stepped offsets & stroke jitter for the two opposing moire grids.
  MOIRE_A_TABLE = Array.new(MOIRE_A_STATES) do |idx|
    {
      shift: (idx * 2.75) % 14.0 + RNG.rand(-2.2..2.2),
      angle: 11.0 + RNG.rand(-2.4..2.4),
      width: RNG.rand(0.9..1.45),
      opacity: RNG.rand(0.76..0.96)
    }
  end.freeze

  MOIRE_B_TABLE = Array.new(MOIRE_B_STATES) do |idx|
    {
      shift: -((idx * 3.1) % 14.0) + RNG.rand(-2.4..2.4),
      angle: 79.0 + RNG.rand(-2.6..2.6),
      width: RNG.rand(0.95..1.55),
      opacity: RNG.rand(0.76..0.96)
    }
  end.freeze

  # Precomputed midground shard & slash clusters (snap every 4 frames).
  SHARD_TABLE = Array.new(SHARD_STATES) do
    tris = Array.new(20) do |i|
      cx = RNG.rand(-195.0..195.0)
      cy = RNG.rand(-195.0..195.0)
      ang = RNG.rand(0.0..(2.0 * Math::PI))
      len = RNG.rand(36.0..135.0)
      spread = RNG.rand(0.14..0.52)
      tail = RNG.rand(18.0..68.0)
      pts = [
        [cx + Math.cos(ang) * len, cy + Math.sin(ang) * len],
        [cx + Math.cos(ang + Math::PI - spread) * tail, cy + Math.sin(ang + Math::PI - spread) * tail],
        [cx + Math.cos(ang + Math::PI + spread) * (tail * 0.65),
         cy + Math.sin(ang + Math::PI + spread) * (tail * 0.65)]
      ]
      color = (i % 3).zero? ? RED : COBALT
      { points: pts, color:, opacity: RNG.rand(0.72..0.96) }
    end

    slashes = Array.new(10) do |i|
      x0 = RNG.rand(-220.0..120.0)
      y0 = RNG.rand(-185.0..185.0)
      segs = RNG.rand(3..6)
      dx = RNG.rand(32.0..74.0)
      pts = [[x0, y0]]
      segs.times do |s|
        px = x0 + dx * (s + 1) + RNG.rand(-14.0..14.0)
        py = y0 + (s.even? ? 1.0 : -1.0) * RNG.rand(16.0..62.0)
        pts << [px, py]
      end
      color = i.even? ? RED : COBALT
      { points: pts, color:, width: RNG.rand(2.0..4.4), opacity: RNG.rand(0.82..1.0) }
    end

    { tris:, slashes: }
  end.freeze

  # Precomputed horizontal shear band partitions & spiky composite patterns (snap every 5 frames).
  SHEAR_TABLE = Array.new(SHEAR_STATES) do
    band_count = RNG.rand(7..11)
    weights = Array.new(band_count) { RNG.rand(0.55..1.85) }
    weight_sum = weights.sum
    cursor = -HALF_H
    bands = weights.each_with_index.map do |w, idx|
      h = idx == band_count - 1 ? (HALF_H - cursor) : (360.0 * w / weight_sum)
      top = cursor
      cursor += h
      dir = idx.even? ? 1.0 : -1.0
      {
        top:,
        bottom: cursor,
        cy: top + (h / 2.0),
        h: h + 0.6,
        seam_y: top,
        base_shift: dir * RNG.rand(14.0..48.0),
        invert: RNG.rand < 0.72,
        seam_flash: RNG.rand < 0.68
      }
    end

    # Overscanned jagged spike & bar composite sliced by the horizontal bands.
    spikes = Array.new(14) do |i|
      x_start = -OVERSCAN + (i * 38.0) + RNG.rand(-12.0..12.0)
      y_base = RNG.rand(-165.0..165.0)
      tip_x = x_start + RNG.rand(-52.0..52.0)
      tip_y = y_base + (i.even? ? -1.0 : 1.0) * RNG.rand(44.0..120.0)
      w_half = RNG.rand(12.0..34.0)
      y_edge = y_base + RNG.rand(-18.0..18.0)
      pts = [[x_start - w_half, y_base], [tip_x, tip_y], [x_start + w_half, y_edge]]
      ys = pts.map(&:last)
      color = case i % 4
              when 0 then GREEN
              when 1 then RED
              when 2 then WHITE
              else COBALT
              end
      {
        points: pts,
        y_min: ys.min,
        y_max: ys.max,
        color:,
        opacity: RNG.rand(0.75..0.98)
      }
    end

    bars = Array.new(6) do |i|
      y = RNG.rand(-170.0..170.0)
      h = RNG.rand(2.0..9.5)
      {
        y:,
        h:,
        y_min: y - (h / 2.0),
        y_max: y + (h / 2.0),
        color: i.even? ? GREEN : WHITE,
        opacity: RNG.rand(0.7..0.95)
      }
    end

    { bands:, spikes:, bars: }
  end.freeze

  # Precomputed strobe tear geometry keyed by prime frame index.
  STROBE_TABLE = STROBE_FRAMES.transform_values do |cfg|
    bars = Array.new(8) do
      {
        y: RNG.rand(-172.0..172.0),
        h: RNG.rand(4.0..28.0),
        use_accent: RNG.rand < 0.45
      }
    end
    shards = Array.new(6) do
      cx = RNG.rand(-160.0..160.0)
      cy = RNG.rand(-160.0..160.0)
      ang = RNG.rand(0.0..(2.0 * Math::PI))
      len = RNG.rand(65.0..155.0)
      [
        [cx + Math.cos(ang) * len, cy + Math.sin(ang) * len],
        [cx + Math.cos(ang + 2.75) * 44.0, cy + Math.sin(ang + 2.75) * 44.0],
        [cx + Math.cos(ang - 2.75) * 32.0, cy + Math.sin(ang - 2.75) * 32.0]
      ]
    end
    cfg.merge(bars:, shards:)
  end.freeze

  module_function

  # Quantized (zero smooth easing) macro escalation envelope in [0.0, 1.0].
  # Climbs in discrete steps to peak violence at frame 172 (t = 0.72), holds
  # jagged high energy through 203, and steps cleanly back to 0.0 across 204..239.
  def macro_intensity(frame)
    if frame <= 172
      raw = frame / 172.0
      (raw * 10.0).floor / 10.0
    elsif frame <= 203
      frame.even? ? 0.9 : 0.7
    else
      rem = (TOTAL_FRAMES - 1 - frame) / 36.0
      (rem * 6.0).floor / 6.0
    end
  end

  def build_hatch_field(step_data, color, spacing)
    count = ((OVERSCAN * 2.0) / spacing).ceil
    offset = step_data[:shift]
    lines = (0..count).map do |i|
      y = -OVERSCAN + (i * spacing) + offset
      Asobi.line(OVERSCAN * 2.2)
           .outlined(color, width: step_data[:width])
           .move(down: y)
    end
    Studio.compose(*lines)
          .rotate(step_data[:angle])
          .opacity(step_data[:opacity])
  end

  def render_moire_layer(frame, intensity)
    state_a = MOIRE_A_TABLE[(frame / MOIRE_A_STEP) % MOIRE_A_STATES]
    state_b = MOIRE_B_TABLE[(frame / MOIRE_B_STEP) % MOIRE_B_STATES]

    # Spacing tightens in discrete steps as macro density climbs.
    spacing_a = 12.0 - (intensity * 3.6)
    spacing_b = 11.4 - (intensity * 3.4)

    grid_a = build_hatch_field(state_a, GREEN, spacing_a)
    grid_b = build_hatch_field(state_b, RED, spacing_b).blended(:screen)

    Studio.compose(grid_a, grid_b)
  end

  def render_shard_layer(frame, intensity)
    state = SHARD_TABLE[(frame / SHARD_STEP) % SHARD_STATES]
    tri_count = 8 + (intensity * 12.0).floor
    slash_count = 4 + (intensity * 6.0).floor

    tris = state[:tris].first(tri_count).map do |tri|
      Geom.world_path(tri[:points], smooth: false, closed: true)
          .colored(tri[:color])
          .opacity(tri[:opacity])
    end

    slashes = state[:slashes].first(slash_count).map do |slash|
      Geom.world_path(slash[:points], smooth: false, closed: false)
          .outlined(slash[:color], width: slash[:width] * (0.85 + 0.35 * intensity))
          .opacity(slash[:opacity])
    end

    Studio.compose(*tris, *slashes).blended(:screen)
  end

  def build_shear_band_source(spikes, bars, band)
    top = band[:top] - 1.0
    bottom = band[:bottom] + 1.0

    visible_spikes = spikes.filter_map do |sp|
      next if sp[:y_max] < top || sp[:y_min] > bottom

      Geom.world_path(sp[:points], smooth: false, closed: true)
          .colored(sp[:color])
          .opacity(sp[:opacity])
    end

    visible_bars = bars.filter_map do |bar|
      next if bar[:y_max] < top || bar[:y_min] > bottom

      Asobi.rect(OVERSCAN * 2.4, bar[:h])
           .colored(bar[:color])
           .opacity(bar[:opacity])
           .move(down: bar[:y])
    end

    return nil if visible_spikes.empty? && visible_bars.empty?

    Studio.compose(*visible_spikes, *visible_bars)
  end

  def render_shear_bands(frame, intensity)
    state = SHEAR_TABLE[(frame / SHEAR_STEP) % SHEAR_STATES]
    active_spikes = state[:spikes].first(7 + (intensity * 7.0).floor)
    active_bars = state[:bars].first(3 + (intensity * 3.0).floor)
    shift_scale = 0.45 + (0.55 * intensity)

    sheared = state[:bands].filter_map do |band|
      source = build_shear_band_source(active_spikes, active_bars, band)
      next unless source

      dx = band[:base_shift] * shift_scale
      mask = Asobi.rect(364.0, band[:h]).move(down: band[:cy])
      strip = source.move(right: dx).clipped_by(mask)
      band[:invert] ? strip.blended(:difference) : strip.blended(:screen)
    end

    seams = state[:bands].filter_map do |band|
      next unless band[:seam_flash] && band[:seam_y] > -HALF_H + 2.0

      Asobi.line(364.0)
           .outlined(WHITE, width: intensity > 0.65 ? 1.5 : 0.9)
           .opacity(0.65 + (0.3 * intensity))
           .move(down: band[:seam_y])
    end

    Studio.compose(*sheared, *seams)
  end

  def render_strobe_frame(frame)
    data = STROBE_TABLE[frame]
    flood = Asobi.rect(368.0, 368.0).colored(data[:flood])

    bars = data[:bars].map do |bar|
      color = bar[:use_accent] ? data[:accent] : data[:ink]
      Asobi.rect(368.0, bar[:h]).colored(color).move(down: bar[:y])
    end

    shards = data[:shards].map do |pts|
      Geom.world_path(pts, smooth: false, closed: true).colored(data[:ink])
    end

    Studio.compose(flood, *bars, *shards)
  end

  def render_frame(frame)
    return render_strobe_frame(frame) if STROBE_TABLE.key?(frame)

    intensity = macro_intensity(frame)
    Studio.compose(
      render_moire_layer(frame, intensity),
      render_shard_layer(frame, intensity),
      render_shear_bands(frame, intensity)
    )
  end

  def build_scene
    Asobi.nothing.animate(every: LOOP_DURATION) do |_picture, t|
      frame = (t * TOTAL_FRAMES).floor % TOTAL_FRAMES
      render_frame(frame)
    end
  end
end

show RetinalBuzz.build_scene, on: RetinalBuzz::BG, paper: [360, 360], grain: true
