# frozen_string_literal: true

require_relative "../../series/mirage-basin/shared"

# 142 — Mirage Alpenglow Bowl (Mirage Basin 3 of 4)
# Open above-treeline powder bowl bathed in coral-tangerine alpenglow beneath an
# oversized melting sun. Surreal twists: concentric sun ripples, twin sun-reflection
# pools inside the snow troughs, and ribbon tracks that keep undulating like honey wakes.

MB = Series::MirageBasin

SEED         = 142_003
LOOP_SECONDS = MB::LOOP_SECONDS
TAU          = MB::TAU

SKY_COLORS = %w[#6f4699 #b55d96 #f07b82 #ff9b5e #ffd18e].freeze
SUN_RINGS  = [
  { radius: 98.0, color: "#ffe5a3", opacity: 0.12, wobble_amp: 2.0 },
  { radius: 76.0, color: "#ffdf99", opacity: 0.22, wobble_amp: 1.5 },
  { radius: 58.0, color: "#ffecad", opacity: 0.36, wobble_amp: 1.1 }
].freeze

PALETTE = {
  rim_far:        "#8253a3",
  rim_far_hi:     "#ffde9e",
  rim_mid:        "#633a85",
  rim_mid_hi:     "#ffb79a",
  bowl_bands:     [
    { base_y: 8.0,   color: "#ffb1a1", crest: "#fff1bf", amp: 9.0,  bowl: 42.0 },
    { base_y: 44.0,  color: "#ff9575", crest: "#ffe0ad", amp: 10.0, bowl: 48.0 },
    { base_y: 78.0,  color: "#eb83a8", crest: "#ffcfb5", amp: 10.5, bowl: 54.0 },
    { base_y: 112.0, color: "#a98ce6", crest: "#f2d6ff", amp: 9.5,  bowl: 52.0 },
    { base_y: 146.0, color: "#785ec0", crest: "#cdbaff", amp: 8.5,  bowl: 44.0 },
    { base_y: 174.0, color: "#4e2e75", crest: "#a58ae0", amp: 7.5,  bowl: 36.0 }
  ].freeze,
  reflection:     "#ffea9e",
  track_mint:     "#b8f5dc",
  track_cream:    "#fff3cf",
  skier_a_jacket: "#38d9a9",
  skier_b_jacket: "#ff6b6b",
  skier_pants:    "#2a1d4f",
  skier_helmet_a: "#fff4cf",
  skier_helmet_b: "#ffe066",
  shadow:         "#341d59",
  spray:          "#fff5db"
}.freeze

def bowl_y(x, base_y:, bowl:, amp:, phase:, idx:)
  u = (Float(x) + MB::HALF) / MB::SIZE
  centered = u - 0.5
  concave = -(centered * centered) * 4.0 * bowl
  ripple = Math.sin(u * TAU * 1.35 + phase + idx * 0.72) * amp +
           Math.cos((centered.abs * 6.0) * Math::PI - phase) * (amp * 0.32)
  base_y + concave + ripple
end

def build_sky_and_sun(t, phase)
  sky = MB.sky_bands(SKY_COLORS, top_y: -184.0, bottom_y: 26.0, strips: 42)
  sun = MB.wobbly_sun(
    cx:         0.0,
    cy:         -64.0,
    radius:     43.0,
    core_color: "#ffefad",
    t:,
    ring_specs: SUN_RINGS,
    wobble_amp: 0.9,
    lobes:      5,
    steps:      96
  )

  drift = Math.sin(phase) * 14.0
  c1 = MB.cloud_wisp(cx: -116.0 + drift, cy: -114.0, width: 84.0, height: 8.5,
                     color: "#ffd9b5", opacity: 0.38)
  c2 = MB.cloud_wisp(cx: 118.0 - drift * 0.8, cy: -128.0, width: 76.0, height: 7.5,
                     color: "#ffd4d9", opacity: 0.34)

  sky + c1 + c2 + sun
end

def build_amphitheater_rims(phase)
  far_fn = lambda do |x|
    u = (Float(x) + MB::HALF) / MB::SIZE
    c = u - 0.5
    peak_dip = (c * c) * -178.0
    ridge_wave = Math.sin(u * TAU * 2.5 + 0.6) * 10.0 + Math.cos(u * TAU * 1.5 - 0.2) * 7.0
    breath = Math.sin(phase + u * TAU) * 2.4
    -12.0 + peak_dip + ridge_wave + breath
  end

  mid_fn = lambda do |x|
    u = (Float(x) + MB::HALF) / MB::SIZE
    c = u - 0.5
    peak_dip = (c * c) * -138.0
    ridge_wave = Math.sin(u * TAU * 2.0 + 1.9) * 8.0
    breath = Math.sin(-phase + u * TAU * 1.2) * 2.0
    -2.0 + peak_dip + ridge_wave + breath
  end

  far = MB.terrain_ribbon(
    base_y:        -12.0,
    color:         PALETTE[:rim_far],
    y_fn:          far_fn,
    crest_color:   PALETTE[:rim_far_hi],
    crest_width:   1.7,
    crest_opacity: 0.82
  )

  mid = MB.terrain_ribbon(
    base_y:        -2.0,
    color:         PALETTE[:rim_mid],
    y_fn:          mid_fn,
    crest_color:   PALETTE[:rim_mid_hi],
    crest_width:   1.5,
    crest_opacity: 0.72
  )

  far + mid
end

def build_bowl_contours(phase)
  PALETTE[:bowl_bands].each_with_index.map do |spec, idx|
    MB.terrain_ribbon(
      base_y:        spec[:base_y],
      color:         spec[:color],
      y_fn:          ->(x) { bowl_y(x, base_y: spec[:base_y], bowl: spec[:bowl], amp: spec[:amp], phase:, idx:) },
      crest_color:   spec[:crest],
      crest_width:   1.8,
      crest_opacity: 0.65
    )
  end.reduce(Asobi.nothing, :+)
end

def build_twin_reflections(phase)
  # Quiet surreal twist: twin melting sun reflections shimmer inside snow hollows.
  pulse = 1.0 + Math.sin(phase * 2.0) * 0.08
  pool1_y = 66.0 + Math.sin(phase) * 3.5
  pool2_y = 122.0 + Math.cos(phase) * 3.0

  p1 = Array.new(3) do |j|
    w = (72.0 - j * 18.0) * pulse
    h = (8.5 - j * 2.0)
    ox = Math.sin(phase + j * 1.1) * 4.5
    Studio::Geometry.pill(w, h)
      .colored(PALETTE[:reflection])
      .opacity(0.28 + j * 0.16)
      .move(right: -30.0 + ox, down: pool1_y + j * 5.0)
  end.reduce(Asobi.nothing, :+)

  p2 = Array.new(3) do |j|
    w = (58.0 - j * 14.0) * (2.0 - pulse)
    h = (7.2 - j * 1.6)
    ox = Math.cos(-phase + j * 0.9) * 3.8
    Studio::Geometry.pill(w, h)
      .colored(PALETTE[:reflection])
      .opacity(0.26 + j * 0.15)
      .move(right: 24.0 + ox, down: pool2_y + j * 4.2)
  end.reduce(Asobi.nothing, :+)

  p1 + p2
end

# Parametric synchronized S-turn position along depth `v in [0, 1]`.
def track_point(v, lane_offset, phase)
  base_y = 10.0 + v * 190.0
  # Undulating honey-wake S-curve keeps rippling even behind where skiers passed!
  sway = Math.sin(v * TAU * 1.65 - 0.4) * (20.0 + v * 48.0)
  living_wave = Math.sin(v * TAU * 2.2 - phase * 1.0) * (3.5 + v * 6.5)
  x = lane_offset * (14.0 + v * 34.0) + sway + living_wave
  [x, base_y]
end

def build_living_tracks_and_skiers(t, phase)
  segs = 64
  # Persistent S-turn prismatic opal ribbons stretching smoothly across the full bowl.
  opal_ramp = %w[#ffec99 #9df5d8 #7ce0ff #a599ff #f28fd4 #ff9878]
  track_defs = [
    { lane: -1.0, hw_end: 5.2, phase_offset: 0.0, dir: 1.0 },
    { lane: 1.0,  hw_end: 5.2, phase_offset: 0.5, dir: -1.0 }
  ]

  tracks = track_defs.map do |td|
    pts = Array.new(segs + 1) do |idx|
      v = Float(idx) / segs
      track_point(v, td[:lane], phase)
    end
    MB.gradient_ribbon(
      pts,
      colors:        opal_ramp,
      start_hw:      1.2,
      end_hw:        td[:hw_end],
      phase_u:       t * td[:dir] + td[:phase_offset],
      cycles:        1.35,
      start_opacity: 0.04,
      end_opacity:   0.88,
      segments:      52
    )
  end.reduce(Asobi.nothing, :+)

  # Two staggered pairs of skiers glide down synchronized S-turns.
  skiers = []
  sprays = []
  2.times do |pair_idx|
    u = (t + pair_idx * 0.5) % 1.0
    v_pos = -0.02 + u * 1.08
    next unless v_pos.between?(0.04, 0.99)

    track_defs.each_with_index do |td, s_idx|
      sx, sy = track_point(v_pos, td[:lane], phase)
      nx, ny = track_point(v_pos + 0.02, td[:lane], phase)
      dx = nx - sx
      dy = ny - sy
      sc = 0.42 + v_pos * 0.70
      facing = dx >= 0 ? 1.0 : -1.0
      tilt = Studio::Ease.clamp((dx / [dy.abs, 0.1].max) * 16.0, -24.0, 24.0)

      # Soft plum contact shadow on the bowl
      sh = ellipse(13.0 * sc, 3.8 * sc)
             .colored(PALETTE[:shadow])
             .opacity(0.32)
             .move(right: sx + 7.0 * sc, down: sy + 3.0 * sc)

      # Crisp powder-spray arc flaring outward on sharp carves
      turn_energy = (dx.abs / 4.0).clamp(0.0, 1.0)
      if turn_energy > 0.24
        spray_dir = -facing
        sp_pts = Array.new(3) do |k|
          px = sx + spray_dir * (5.5 + k * 5.8) * sc
          py = sy - (2.2 + k * 4.2) * sc
          circle((4.4 - k * 0.9) * sc * turn_energy)
            .colored(PALETTE[:spray])
            .opacity(0.68 - k * 0.16)
            .move(right: px, down: py)
        end.reduce(Asobi.nothing, :+)
        sprays << sp_pts
      end

      jacket = s_idx.zero? ? PALETTE[:skier_a_jacket] : PALETTE[:skier_b_jacket]
      helmet = s_idx.zero? ? PALETTE[:skier_helmet_a] : PALETTE[:skier_helmet_b]
      skier = MB.skier_silhouette(
        x:         sx,
        y:         sy,
        jacket:,
        pants:     PALETTE[:skier_pants],
        helmet:,
        ski_color: PALETTE[:shadow],
        scale:     sc,
        tilt:,
        facing:,
        goggles:   "#fff5cf"
      )
      skiers << (sh + skier)
    end
  end

  tracks + sprays.reduce(Asobi.nothing, :+) + skiers.reduce(Asobi.nothing, :+)
end

def build_foreground_lip(phase)
  # Deep plum foreground curve cradling the bottom border so exiting skiers tuck away cleanly.
  MB.terrain_ribbon(
    base_y:        176.0,
    color:         "#351e54",
    y_fn:          ->(x) { bowl_y(x, base_y: 176.0, bowl: 30.0, amp: 5.0, phase: -phase, idx: 7) },
    crest_color:   "#987dd9",
    crest_width:   1.6,
    crest_opacity: 0.56
  )
end

Studio.sketch(
  preset:   :square,
  on:       "#6f4699",
  seed:     SEED,
  controls: false
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    phase = t * TAU
    Studio.compose(
      build_sky_and_sun(t, phase),
      build_amphitheater_rims(phase),
      build_bowl_contours(phase),
      build_twin_reflections(phase),
      build_living_tracks_and_skiers(t, phase),
      build_foreground_lip(phase)
    )
  end
end
