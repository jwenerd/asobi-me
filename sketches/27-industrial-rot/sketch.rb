# frozen_string_literal: true

require_relative "../../lib/studio"

# 27 — Industrial Rot
# Overdriven jagged sawtooth waveforms and teleporting industrial clipping slabs
# (360x360 1:1, 8.0s seamless loop, zero easing, conflicting stepped update rates).

module IndustrialRot
  BG      = "#050505"
  BILE    = "#E6FF00"
  WARNING = "#FF2400"
  BLOOD   = "#7A0019"
  XEROX   = "#E8E3D5"

  LOOP_DURATION = 8.0
  FPS           = 30
  TOTAL_FRAMES  = 240
  SEED          = 44_019

  HALF_W   = 180.0
  HALF_H   = 180.0
  OVERSCAN = 216.0

  VERT_STEP    = 5 # 48 states / loop
  HORIZ_STEP   = 3 # 80 states / loop
  SLAB_STEP    = 4 # 60 states / loop
  SCRATCH_STEP = 2 # 120 states / loop

  VERT_STATES    = TOTAL_FRAMES / VERT_STEP
  HORIZ_STATES   = TOTAL_FRAMES / HORIZ_STEP
  SLAB_STATES    = TOTAL_FRAMES / SLAB_STEP
  SCRATCH_STATES = TOTAL_FRAMES / SCRATCH_STEP

  CHOKE_FRAMES = (197..199)
  SLAM_FRAMES  = {
    37  => BILE,
    97  => WARNING,
    98  => BILE,
    149 => BILE,
    227 => WARNING
  }.freeze

  Geom = Studio::Geometry
  RNG  = ::Random.new(SEED)

  # Background vertical dried-blood interference traces (snap every 5 frames).
  VERT_TRACES = [
    { base_x: -136.0, width: 6.4, amp: 96.0,  segments: 19, dir: 1,  opacity: 0.94 },
    { base_x: -66.0,  width: 3.0, amp: 122.0, segments: 23, dir: -1, opacity: 0.88 },
    { base_x: 4.0,    width: 7.4, amp: 138.0, segments: 17, dir: 1,  opacity: 0.96 },
    { base_x: 78.0,   width: 2.2, amp: 118.0, segments: 25, dir: -1, opacity: 0.90 },
    { base_x: 138.0,  width: 5.6, amp: 102.0, segments: 21, dir: 1,  opacity: 0.92 }
  ].freeze

  # Midground horizontal warning/Xerox overdriven traces (snap every 3 frames, opposing dirs).
  HORIZ_TRACES = [
    { base_y: -138.0, color: WARNING, width: 6.2, amp: 74.0, segments: 22, dir: 1,  blend: nil },
    { base_y: -86.0,  color: XEROX,   width: 1.4, amp: 92.0, segments: 28, dir: -1, blend: :difference },
    { base_y: -34.0,  color: WARNING, width: 7.8, amp: 98.0, segments: 18, dir: 1,  blend: nil },
    { base_y: 6.0,    color: XEROX,   width: 2.4, amp: 88.0, segments: 24, dir: -1, blend: :difference },
    { base_y: 48.0,   color: WARNING, width: 5.4, amp: 94.0, segments: 20, dir: 1,  blend: nil },
    { base_y: 102.0,  color: XEROX,   width: 1.1, amp: 82.0, segments: 30, dir: -1, blend: nil },
    { base_y: 142.0,  color: WARNING, width: 6.8, amp: 72.0, segments: 19, dir: 1,  blend: nil }
  ].freeze

  # Pre-generated vertex offset tables for each vertical trace & stepped state.
  VERT_TABLES = VERT_TRACES.map do |trace|
    Array.new(VERT_STATES) do
      Array.new(trace[:segments] + 1) do |idx|
        sign = idx.even? ? 1.0 : -1.0
        spike = RNG.rand(0.45..1.45)
        jitter = RNG.rand(-0.22..0.22)
        [sign * spike, jitter]
      end.freeze
    end.freeze
  end.freeze

  # Pre-generated vertex offset tables for each horizontal trace & stepped state.
  HORIZ_TABLES = HORIZ_TRACES.map do |trace|
    Array.new(HORIZ_STATES) do
      Array.new(trace[:segments] + 1) do |idx|
        sign = idx.even? ? 1.0 : -1.0
        spike = RNG.rand(0.42..1.52)
        jitter = RNG.rand(-0.24..0.24)
        [sign * spike, jitter]
      end.freeze
    end.freeze
  end.freeze

  # Pre-generated clipping slab & redaction bar layouts (60 stepped states).
  SLAB_TABLES = Array.new(SLAB_STATES) do
    slabs = Array.new(14) do |idx|
      kind_roll = RNG.rand
      style =
        if idx < 4
          :bile_solid
        elsif kind_roll < 0.28
          :bile_diff
        elsif kind_roll < 0.54
          :warning_outline
        elsif kind_roll < 0.78
          :xerox_outline
        else
          :soot_solid
        end

      # Extreme industrial aspect ratios: long strips, brutalist blocks, and square stamps.
      shape_roll = RNG.rand
      w, h =
        if shape_roll < 0.42
          [RNG.rand(90.0..270.0), RNG.rand(8.0..30.0)]
        elsif shape_roll < 0.72
          [RNG.rand(14.0..54.0), RNG.rand(64.0..210.0)]
        else
          [RNG.rand(36.0..118.0), RNG.rand(26.0..92.0)]
        end

      {
        style:,
        w:        w.round(1),
        h:        h.round(1),
        x:        RNG.rand(-168.0..168.0).round(1),
        y:        RNG.rand(-168.0..168.0).round(1),
        stroke_w: RNG.rand(1.4..4.6).round(1)
      }.freeze
    end.freeze

    redactions = Array.new(4) do
      {
        w: RNG.rand(180.0..368.0).round(1),
        h: RNG.rand(10.0..34.0).round(1),
        x: RNG.rand(-95.0..95.0).round(1),
        y: RNG.rand(-162.0..162.0).round(1)
      }.freeze
    end.freeze

    { slabs:, redactions: }.freeze
  end.freeze

  # Pre-generated diagonal razor scratch bursts (120 stepped states).
  SCRATCH_TABLES = Array.new(SCRATCH_STATES) do
    Array.new(10) do
      {
        len:   RNG.rand(48.0..240.0).round(1),
        angle: RNG.rand(-78.0..78.0).round(1),
        x:     RNG.rand(-165.0..165.0).round(1),
        y:     RNG.rand(-165.0..165.0).round(1),
        w:     RNG.rand(0.8..1.6).round(2),
        color: RNG.rand < 0.82 ? XEROX : BILE
      }.freeze
    end.freeze
  end.freeze

  # Pre-generated choke slit micro-jitter for frames 197..199.
  CHOKE_TABLES = Array.new(3) do |idx|
    slit_y = RNG.rand(-9.0..9.0).round(1)
    slit_h = [3.6, 2.2, 4.4][idx]
    teeth = Array.new(29) do |j|
      sign = j.even? ? -1.0 : 1.0
      (sign * RNG.rand(2.0..14.0)).round(1)
    end.freeze
    { slit_y:, slit_h:, teeth: }.freeze
  end.freeze

  # Pre-generated inverted waveform silhouettes for full-canvas hazard slams.
  SLAM_TABLES = SLAM_FRAMES.keys.each_with_object({}) do |frame_idx, acc|
    waves = Array.new(4) do |w_idx|
      base_y = -115.0 + w_idx * 76.0 + RNG.rand(-14.0..14.0)
      pts = Array.new(23) do |j|
        x = -OVERSCAN + (2.0 * OVERSCAN * j / 22.0)
        sign = j.even? ? 1.0 : -1.0
        y = base_y + sign * RNG.rand(36.0..118.0)
        [x.round(1), y.round(1)]
      end.freeze
      { pts:, width: RNG.rand(5.0..11.0).round(1) }.freeze
    end.freeze

    bars = Array.new(5) do
      {
        w:     RNG.rand(85.0..340.0).round(1),
        h:     RNG.rand(12.0..48.0).round(1),
        x:     RNG.rand(-130.0..130.0).round(1),
        y:     RNG.rand(-155.0..155.0).round(1),
        color: RNG.rand < 0.72 ? BG : XEROX
      }.freeze
    end.freeze

    acc[frame_idx] = { waves:, bars: }.freeze
  end.freeze

  module_function

  # Stepped macro overdrive curve in [0.55, 1.0]; peaks at f=168 (t=0.70, 5.60s)
  # and steps cleanly back to baseline across frames 216..239 for a seamless loop.
  def overdrive_for(frame)
    if frame < 168
      step_u = (frame / 6) / 28.0
      0.55 + 0.45 * step_u
    elsif frame < 200
      1.0
    elsif frame < 216
      step_u = ((frame - 200) / 4) / 4.0
      1.0 - 0.08 * step_u
    else
      step_u = ((frame - 216) / 3) / 8.0
      0.92 - 0.37 * step_u
    end
  end

  def render_vertical_waveforms(frame, drive)
    state = (frame / VERT_STEP) % VERT_STATES
    span = OVERSCAN * 2.0

    waves = VERT_TRACES.each_with_index.map do |trace, idx|
      table = VERT_TABLES[idx][state]
      segs = trace[:segments]
      shift = ((state * 11 * trace[:dir]) % 44) - 22.0
      amp = trace[:amp] * (0.68 + 0.52 * drive)

      pts = table.each_with_index.map do |(spike, jitter), j|
        y = -OVERSCAN + (span * j / segs.to_f) + jitter * 14.0
        x = trace[:base_x] + shift + spike * amp
        [x.round(1), y.round(1)]
      end

      stroke_w = (trace[:width] * (0.85 + 0.35 * drive)).round(2)
      Geom.world_path(pts, smooth: false, closed: false)
          .outlined(BLOOD, width: stroke_w)
          .opacity(trace[:opacity])
    end

    Studio.compose(waves)
  end

  def render_horizontal_waveforms(frame, drive)
    state = (frame / HORIZ_STEP) % HORIZ_STATES
    span = OVERSCAN * 2.0

    waves = HORIZ_TRACES.each_with_index.map do |trace, idx|
      table = HORIZ_TABLES[idx][state]
      segs = trace[:segments]
      shift = ((state * 17 * trace[:dir]) % 56) - 28.0
      amp = trace[:amp] * (0.62 + 0.62 * drive)

      pts = table.each_with_index.map do |(spike, jitter), j|
        x = -OVERSCAN + (span * j / segs.to_f) + jitter * 16.0
        y = trace[:base_y] + shift * 0.45 + spike * amp
        [x.round(1), y.round(1)]
      end

      stroke_w = (trace[:width] * (0.82 + 0.36 * drive)).round(2)
      art = Geom.world_path(pts, smooth: false, closed: false)
                .outlined(trace[:color], width: stroke_w)
      trace[:blend] ? art.blended(trace[:blend]) : art
    end

    Studio.compose(waves)
  end

  def render_slab(slab)
    rect = Asobi.rect(slab[:w], slab[:h])
    shape =
      case slab[:style]
      when :bile_solid
        rect.colored(BILE)
      when :bile_diff
        rect.colored(BILE).blended(:difference)
      when :warning_outline
        rect.outlined(WARNING, width: slab[:stroke_w])
      when :xerox_outline
        rect.outlined(XEROX, width: slab[:stroke_w]).blended(:difference)
      else
        rect.colored(BG)
      end

    shape.move(right: slab[:x], down: slab[:y])
  end

  def render_slabs_and_redactions(frame, drive)
    state = (frame / SLAB_STEP) % SLAB_STATES
    layout = SLAB_TABLES[state]

    # Scale active slab count from 7 at baseline up to 14 at peak overdrive.
    slab_count = (7 + (drive * 7.0).floor).clamp(7, 14)
    slabs = layout[:slabs].first(slab_count).map { |slab| render_slab(slab) }

    # Opaque soot-black horizontal redaction bars cut sharply through the clutter.
    redaction_count = drive >= 0.85 ? 4 : 2
    redactions = layout[:redactions].first(redaction_count).map do |bar|
      Asobi.rect(bar[:w], bar[:h]).colored(BG).move(right: bar[:x], down: bar[:y])
    end

    Studio.compose(slabs, redactions)
  end

  def render_scratches(frame, drive)
    state = (frame / SCRATCH_STEP) % SCRATCH_STATES
    burst_count = (4 + (drive * 6.0).floor).clamp(4, 10)

    lines = SCRATCH_TABLES[state].first(burst_count).map do |scratch|
      Asobi.line(scratch[:len])
           .outlined(scratch[:color], width: scratch[:w])
           .rotate(scratch[:angle])
           .move(right: scratch[:x], down: scratch[:y])
    end

    Studio.compose(lines)
  end

  def render_choke_frame(frame)
    data = CHOKE_TABLES[frame - CHOKE_FRAMES.begin]
    slit_y = data[:slit_y]
    slit_h = data[:slit_h]

    blackout = Asobi.rect(368, 368).colored(BG)
    warning_bleed = Asobi.rect(368, slit_h + 6.0).colored(WARNING).opacity(0.65).move(down: slit_y)
    bile_slit = Asobi.rect(368, slit_h + 1.8).colored(BILE).move(down: slit_y)
    xerox_core = Asobi.rect(368, [slit_h * 0.55, 1.2].max).colored(XEROX).move(down: slit_y)

    # Jagged sawtooth teeth biting through the razor slit edges.
    teeth_pts = data[:teeth].each_with_index.map do |dy, j|
      x = -OVERSCAN + (2.0 * OVERSCAN * j / (data[:teeth].size - 1).to_f)
      [x.round(1), (slit_y + dy).round(1)]
    end
    teeth = Geom.world_path(teeth_pts, smooth: false, closed: false).outlined(XEROX, width: 1.4)

    # Heavy opaque redaction stamps biting out small gaps in the slit.
    cut_left = Asobi.rect(34, 24).colored(BG).move(right: -118.0 + (frame - 197) * 28.0, down: slit_y)
    cut_right = Asobi.rect(22, 24).colored(BG).move(right: 94.0 - (frame - 197) * 19.0, down: slit_y)

    Studio.compose(blackout, warning_bleed, bile_slit, teeth, xerox_core, cut_left, cut_right)
  end

  def render_slam_frame(frame, flood_color)
    data = SLAM_TABLES[frame]
    flood = Asobi.rect(368, 368).colored(flood_color)

    waves = data[:waves].map do |wave|
      Geom.world_path(wave[:pts], smooth: false, closed: false).outlined(BG, width: wave[:width])
    end

    bars = data[:bars].map do |bar|
      Asobi.rect(bar[:w], bar[:h]).colored(bar[:color]).move(right: bar[:x], down: bar[:y])
    end

    Studio.compose(flood, waves, bars)
  end

  def render_frame(frame)
    return render_choke_frame(frame) if CHOKE_FRAMES.cover?(frame)

    slam_color = SLAM_FRAMES[frame]
    return render_slam_frame(frame, slam_color) if slam_color

    drive = overdrive_for(frame)
    Studio.compose(
      render_vertical_waveforms(frame, drive),
      render_horizontal_waveforms(frame, drive),
      render_slabs_and_redactions(frame, drive),
      render_scratches(frame, drive)
    )
  end

  def build_scene
    Asobi.nothing.animate(every: LOOP_DURATION) do |_picture, t|
      frame = (t * TOTAL_FRAMES).floor % TOTAL_FRAMES
      render_frame(frame)
    end
  end
end

show IndustrialRot.build_scene, on: IndustrialRot::BG, paper: [360, 360], grain: true
