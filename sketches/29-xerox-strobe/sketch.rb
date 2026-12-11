# frozen_string_literal: true

require_relative "../../lib/studio"

# 29 — Xerox Strobe
# Raw photocopied black-metal noise assault with barbed-wire scribbles,
# inward-stabbing scalene shards, misregistered crimson/violet edge bleed,
# and prime-frame negative photocopy inversions (360x360 1:1, 8.0s loop).

module XeroxStrobe
  BLACK   = "#000000"
  WHITE   = "#F2F2F2"
  CRIMSON = "#D90429"
  VIOLET  = "#5900FF"

  CANVAS   = 360.0
  HALF     = 180.0
  OVERSCAN = 204.0

  LOOP_DURATION = 8.0
  FPS           = 30
  TOTAL_FRAMES  = 240
  SEED          = 88_103

  SCRIBBLE_STEP = 2 # 120 states / loop (15 Hz photocopy boil)
  BLEED_STEP    = 3 # 80 states / loop (independent misregistration slip)
  SHARD_STEP    = 4 # 60 states / loop (jarring perimeter shard snaps)
  SLASH_STEP    = 6 # 40 states / loop (full-diagonal laceration cuts)

  SCRIBBLE_STATES = TOTAL_FRAMES / SCRIBBLE_STEP
  BLEED_STATES    = TOTAL_FRAMES / BLEED_STEP
  SHARD_STATES    = TOTAL_FRAMES / SHARD_STEP
  SLASH_STATES    = TOTAL_FRAMES / SLASH_STEP

  INVERT_FRAMES  = [23, 67, 68, 113, 163, 164, 223, 224].freeze
  SHATTER_FRAMES = [223, 224].freeze

  MAX_SHARDS = 32
  MIN_SHARDS = 16
  EDGES      = %i[top right bottom left].freeze

  Geom = Studio::Geometry
  RNG  = ::Random.new(SEED)

  # Precomputed 2-frame background scratches, barbed-wire clusters, and central knot.
  SCRIBBLE_TABLES = Array.new(SCRIBBLE_STATES) do
    scratches = Array.new(64) do
      x1 = RNG.rand(-OVERSCAN..OVERSCAN)
      y1 = RNG.rand(-OVERSCAN..OVERSCAN)
      angle = RNG.rand(0.0..Studio::Ease::TAU)
      len = RNG.rand(12.0..62.0)
      x2 = x1 + Math.cos(angle) * len
      y2 = y1 + Math.sin(angle) * len
      # Add occasional acute kink so scratches feel torn rather than drafted.
      pts = if RNG.rand < 0.45
              mid_x = (x1 + x2) * 0.5 + RNG.rand(-11.0..11.0)
              mid_y = (y1 + y2) * 0.5 + RNG.rand(-11.0..11.0)
              [[x1, y1], [mid_x, mid_y], [x2, y2]]
            else
              [[x1, y1], [x2, y2]]
            end
      { pts:, width: RNG.rand(0.7..2.0), opacity: RNG.rand(0.58..0.96) }.freeze
    end.freeze

    barbs = Array.new(26) do
      cx = RNG.rand(-162.0..162.0)
      cy = RNG.rand(-162.0..162.0)
      angle = RNG.rand(0.0..Studio::Ease::TAU)
      seg_count = RNG.rand(3..5)
      pts = [[cx, cy]]
      px = cx
      py = cy
      seg_count.times do
        angle += (RNG.rand < 0.5 ? 1.0 : -1.0) * RNG.rand(0.95..2.35)
        step = RNG.rand(8.0..28.0)
        px += Math.cos(angle) * step
        py += Math.sin(angle) * step
        pts << [px, py]
      end
      { pts: pts.freeze, width: RNG.rand(0.8..2.2), opacity: RNG.rand(0.68..1.0) }.freeze
    end.freeze

    knot = Array.new(22) do
      r_base = RNG.rand(4.0..58.0)
      angle = RNG.rand(0.0..Studio::Ease::TAU)
      px = Math.cos(angle) * r_base
      py = Math.sin(angle) * r_base
      pts = [[px, py]]
      RNG.rand(3..5).times do
        angle += (RNG.rand < 0.5 ? 1.0 : -1.0) * RNG.rand(1.1..2.5)
        step = RNG.rand(10.0..34.0)
        px = (px + Math.cos(angle) * step).clamp(-76.0, 76.0)
        py = (py + Math.sin(angle) * step).clamp(-76.0, 76.0)
        pts << [px, py]
      end
      { pts: pts.freeze, width: RNG.rand(0.85..2.2), accent: RNG.rand < 0.16 }.freeze
    end.freeze

    { scratches:, barbs:, knot: }.freeze
  end.freeze

  # Precomputed 3-frame misregistration offset vectors (crimson vs opposing electric violet).
  BLEED_TABLES = Array.new(BLEED_STATES) do
    mag_c = RNG.rand(3.0..9.0)
    ang_c = RNG.rand(0.0..Studio::Ease::TAU)
    mag_v = RNG.rand(3.2..9.0)
    ang_v = ang_c + Math::PI + RNG.rand(-0.55..0.55)
    {
      crimson_dx: Math.cos(ang_c) * mag_c,
      crimson_dy: Math.sin(ang_c) * mag_c,
      violet_dx: Math.cos(ang_v) * mag_v,
      violet_dy: Math.sin(ang_v) * mag_v
    }.freeze
  end.freeze

  # Precomputed 4-frame perimeter shard descriptors with jarring 19..37 degree angular jumps.
  SHARD_TABLES = begin
    angles = Array.new(MAX_SHARDS) { RNG.rand(-24.0..24.0) }
    Array.new(SHARD_STATES) do
      Array.new(MAX_SHARDS) do |idx|
        jump = RNG.rand(19.0..37.0) * (RNG.rand < 0.5 ? 1.0 : -1.0)
        angles[idx] = ((angles[idx] + jump + 42.0) % 84.0) - 42.0
        {
          edge: EDGES[idx % 4],
          along: RNG.rand(-168.0..168.0),
          base_half: RNG.rand(8.0..26.0),
          skew: RNG.rand(-0.48..0.48),
          reach_mul: RNG.rand(0.68..1.24),
          angle_deg: angles[idx],
          quad: RNG.rand < 0.42,
          shoulder_t: RNG.rand(0.32..0.66),
          shoulder_out: RNG.rand(6.0..19.0),
          shoulder_side: RNG.rand < 0.5 ? 1.0 : -1.0
        }.freeze
      end.freeze
    end.freeze
  end.freeze

  # Precomputed shatter splinters exploding from center on frames 223..224.
  SHATTER_SPLINTERS = Array.new(2) do
    Array.new(20) do
      angle = RNG.rand(0.0..Studio::Ease::TAU)
      dist = RNG.rand(18.0..158.0)
      cx = Math.cos(angle) * dist
      cy = Math.sin(angle) * dist
      len = RNG.rand(26.0..84.0)
      wid = RNG.rand(5.0..18.0)
      ca = Math.cos(angle)
      sa = Math.sin(angle)
      nx = -sa
      ny = ca
      pts = [
        [cx - ca * len * 0.45 + nx * wid, cy - sa * len * 0.45 + ny * wid],
        [cx + ca * len * 0.72, cy + sa * len * 0.72],
        [cx - ca * len * 0.25 - nx * wid * 0.65, cy - sa * len * 0.25 - ny * wid * 0.65]
      ]
      { pts: pts.freeze, crimson: RNG.rand < 0.25, violet: RNG.rand < 0.18 }.freeze
    end.freeze
  end.freeze

  # Precomputed 6-frame full-diagonal laceration slashes.
  SLASH_TABLES = Array.new(SLASH_STATES) do
    Array.new(5) do |idx|
      angle = RNG.rand(0.25..(Math::PI - 0.25))
      angle = -angle if RNG.rand < 0.5
      offset = RNG.rand(-135.0..135.0)
      dx = Math.cos(angle)
      dy = Math.sin(angle)
      nx = -dy
      ny = dx
      span = 290.0
      x1 = nx * offset - dx * span
      y1 = ny * offset - dy * span
      x2 = nx * offset + dx * span
      y2 = ny * offset + dy * span
      pts = if RNG.rand < 0.35
              mx = (x1 + x2) * 0.5 + nx * RNG.rand(-9.0..9.0)
              my = (y1 + y2) * 0.5 + ny * RNG.rand(-9.0..9.0)
              [[x1, y1], [mx, my], [x2, y2]]
            else
              [[x1, y1], [x2, y2]]
            end
      {
        pts: pts.freeze,
        width: RNG.rand(0.9..2.5),
        crimson: idx.odd? || RNG.rand < 0.32
      }.freeze
    end.freeze
  end.freeze

  module_function

  # Stepped macro choke factor in [0.28, 1.00]: peaks at frame 187 (t = 0.78 / 6.24s),
  # holds suffocating pressure until the 223..224 shatter, then steps cleanly back to frame 0.
  def choke_for(frame)
    return 0.44 if SHATTER_FRAMES.include?(frame)

    step = frame / SHARD_STEP
    if frame <= 187
      # 47 discrete steps from 0.28 up to 1.00 with zero smooth easing.
      raw = 0.28 + (step / 46.0) * 0.72
      ratchet = step.even? ? 0.0 : -0.035
      (raw + ratchet).clamp(0.28, 1.0)
    elsif frame < 223
      # Suffocating high-pressure tremor holding near center choke.
      [0.98, 0.90, 1.00, 0.92, 0.96, 0.88][step % 6]
    else
      # Post-shatter stepped recoil (frames 225..239 -> steps 56..59) back to frame-0 reach.
      recoil = [0.54, 0.44, 0.35, 0.28]
      recoil[(step - 56).clamp(0, recoil.length - 1)]
    end
  end

  def shard_polygon_points(spec, choke)
    # Reach grows from ~66px at rest up to ~174px at peak choke (nearly sealing [0, 0]).
    reach = (54.0 + choke * 118.0) * spec[:reach_mul]
    reach = reach.clamp(38.0, 174.0)
    base_half = spec[:base_half] * (0.9 + choke * 0.32)
    skew = spec[:skew] * base_half
    rad = spec[:angle_deg] * Math::PI / 180.0
    along = spec[:along]

    case spec[:edge]
    when :top
      b1 = [along - base_half, -OVERSCAN]
      b2 = [along + base_half, -OVERSCAN]
      dir_x = Math.sin(rad)
      dir_y = Math.cos(rad)
      origin_x = along + skew
      origin_y = -HALF
    when :bottom
      b1 = [along + base_half, OVERSCAN]
      b2 = [along - base_half, OVERSCAN]
      dir_x = Math.sin(rad)
      dir_y = -Math.cos(rad)
      origin_x = along + skew
      origin_y = HALF
    when :left
      b1 = [-OVERSCAN, along + base_half]
      b2 = [-OVERSCAN, along - base_half]
      dir_x = Math.cos(rad)
      dir_y = Math.sin(rad)
      origin_x = -HALF
      origin_y = along + skew
    else # :right
      b1 = [OVERSCAN, along - base_half]
      b2 = [OVERSCAN, along + base_half]
      dir_x = -Math.cos(rad)
      dir_y = Math.sin(rad)
      origin_x = HALF
      origin_y = along + skew
    end

    tip = [origin_x + dir_x * reach, origin_y + dir_y * reach]
    return [b1, tip, b2] unless spec[:quad]

    perp_x = -dir_y * spec[:shoulder_side]
    perp_y = dir_x * spec[:shoulder_side]
    st = spec[:shoulder_t]
    sx = origin_x + dir_x * (reach * st) + perp_x * spec[:shoulder_out]
    sy = origin_y + dir_y * (reach * st) + perp_y * spec[:shoulder_out]

    if spec[:shoulder_side].positive?
      [b1, [sx, sy], tip, b2]
    else
      [b1, tip, [sx, sy], b2]
    end
  end

  def active_shard_polygons(frame, choke)
    table = SHARD_TABLES[(frame / SHARD_STEP) % SHARD_STATES]
    count = (MIN_SHARDS + ((MAX_SHARDS - MIN_SHARDS) * choke)).round
    count = count.clamp(MIN_SHARDS, MAX_SHARDS)
    table.first(count).map { |spec| shard_polygon_points(spec, choke) }
  end

  def render_background(frame, choke, ground, ink)
    base = Asobi.rect(CANVAS, CANVAS).colored(ground)
    data = SCRIBBLE_TABLES[(frame / SCRIBBLE_STEP) % SCRIBBLE_STATES]

    scratch_count = (36 + (choke * 28)).round.clamp(36, data[:scratches].length)
    scratches = data[:scratches].first(scratch_count).map do |sc|
      Geom.world_path(sc[:pts], smooth: false, closed: false)
          .outlined(ink, width: sc[:width])
          .opacity(sc[:opacity])
    end

    barb_count = (14 + (choke * 12)).round.clamp(14, data[:barbs].length)
    barbs = data[:barbs].first(barb_count).map do |barb|
      Geom.world_path(barb[:pts], smooth: false, closed: false)
          .outlined(ink, width: barb[:width])
          .opacity(barb[:opacity])
    end

    # Hostile central barbed-wire knot that tightens inward as choke peaks.
    knot_scale = 1.0 - (choke * 0.42)
    knot_count = (10 + (choke * 12)).round.clamp(10, data[:knot].length)
    knot = data[:knot].first(knot_count).map do |wire|
      scaled_pts = wire[:pts].map { |px, py| [px * knot_scale, py * knot_scale] }
      stroke_color = wire[:accent] ? CRIMSON : ink
      Geom.world_path(scaled_pts, smooth: false, closed: false)
          .outlined(stroke_color, width: wire[:width])
    end

    Studio.compose(base, scratches, barbs, knot)
  end

  def render_bleed_plane(polygons, frame, inverted, shatter)
    bleed = BLEED_TABLES[(frame / BLEED_STEP) % BLEED_STATES]
    mult = shatter ? 1.45 : 1.0
    blend_mode = inverted ? :multiply : :screen

    crimson_shards = polygons.map do |pts|
      Geom.world_path(pts, smooth: false, closed: true)
          .colored(CRIMSON)
          .move(right: bleed[:crimson_dx] * mult, down: bleed[:crimson_dy] * mult)
    end

    violet_shards = polygons.map do |pts|
      Geom.world_path(pts, smooth: false, closed: true)
          .colored(VIOLET)
          .move(right: bleed[:violet_dx] * mult, down: bleed[:violet_dy] * mult)
    end

    Studio.compose(
      Studio.compose(violet_shards).opacity(0.84).blended(blend_mode),
      Studio.compose(crimson_shards).opacity(0.88).blended(blend_mode)
    )
  end

  def render_primary_shards(polygons, ink)
    shapes = polygons.map do |pts|
      Geom.world_path(pts, smooth: false, closed: true).colored(ink)
    end
    Studio.compose(shapes)
  end

  def render_shatter_burst(frame, ink)
    idx = SHATTER_FRAMES.index(frame)
    return Asobi.nothing unless idx

    splinters = SHATTER_SPLINTERS[idx].map do |sp|
      color = if sp[:crimson]
                CRIMSON
              elsif sp[:violet]
                VIOLET
              else
                ink
              end
      Geom.world_path(sp[:pts], smooth: false, closed: true).colored(color)
    end
    Studio.compose(splinters)
  end

  def render_lacerations(frame, choke, ink, shatter)
    table = SLASH_TABLES[(frame / SLASH_STEP) % SLASH_STATES]
    count = if shatter
              table.length
            elsif choke > 0.72
              4
            else
              2
            end

    slashes = table.first(count).map do |sl|
      color = sl[:crimson] ? CRIMSON : ink
      Geom.world_path(sl[:pts], smooth: false, closed: false)
          .outlined(color, width: shatter ? sl[:width] * 1.35 : sl[:width])
    end

    if shatter
      # Extra violent cross-frame lacerations on shatter frames.
      extra = SLASH_TABLES[((frame / SLASH_STEP) + 17) % SLASH_STATES].map do |sl|
        color = sl[:crimson] ? CRIMSON : ink
        Geom.world_path(sl[:pts], smooth: false, closed: false)
            .outlined(color, width: sl[:width])
      end
      return Studio.compose(slashes, extra)
    end

    Studio.compose(slashes)
  end

  def render_frame(frame)
    inverted = INVERT_FRAMES.include?(frame)
    shatter  = SHATTER_FRAMES.include?(frame)
    ground   = inverted ? WHITE : BLACK
    ink      = inverted ? BLACK : WHITE
    choke    = choke_for(frame)
    polygons = active_shard_polygons(frame, choke)

    Studio.compose(
      render_background(frame, choke, ground, ink),
      render_bleed_plane(polygons, frame, inverted, shatter),
      render_primary_shards(polygons, ink),
      render_shatter_burst(frame, ink),
      render_lacerations(frame, choke, ink, shatter)
    )
  end

  def build_scene
    Asobi.nothing.animate(every: LOOP_DURATION) do |_picture, t|
      frame = (t * TOTAL_FRAMES).floor % TOTAL_FRAMES
      render_frame(frame)
    end
  end
end

show XeroxStrobe.build_scene, on: XeroxStrobe::BLACK, paper: [360, 360], grain: true
