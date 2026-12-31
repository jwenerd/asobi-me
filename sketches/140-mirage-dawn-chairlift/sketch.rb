# frozen_string_literal: true

require_relative "../../series/mirage-basin/shared"

# 140 — Mirage Dawn Chairlift (Mirage Basin 1 of 4 — Anchor Plate)
# Early morning fixed-grip chairlift climbing over rippling pastel-acid snow ridges.
# Surreal twists: slack standing-wave haul cable, one chair in three facing backward,
# and chair shadows drifting slightly ahead of the riders along the buttercream slope.

MB = Series::MirageBasin

SEED         = 140_001
LOOP_SECONDS = MB::LOOP_SECONDS
TAU          = MB::TAU

SKY_COLORS = %w[#bcc2f5 #e8cfe6 #ffd6c4 #ffb898].freeze
SUN_RINGS  = [
  { radius: 78.0, color: "#fff0d1", opacity: 0.14, wobble_amp: 2.2 },
  { radius: 56.0, color: "#ffebd0", opacity: 0.25, wobble_amp: 1.7 },
  { radius: 39.0, color: "#fff5dc", opacity: 0.44, wobble_amp: 1.2 }
].freeze

PALETTE = {
  far_ridge: "#b8afe8",
  far_crest: "#efe4ff",
  mid_ridge: "#cabcf4",
  mid_crest: "#fff0dc",
  mint_slope: "#aeead5",
  mint_crest: "#e9fff5",
  mint_shade: "#7d6eb8",
  main_slope: "#fff2d1",
  main_crest: "#fffbef",
  main_shade: "#b9e8d6",
  fg_slope: "#c2efe0",
  fg_crest: "#fff8e3",
  fg_shade: "#6f5ca8",
  tower_dark: "#3f3569",
  tower_edge: "#6a5ea3",
  tower_sheave: "#ff9157",
  cable_up: "#342c5c",
  cable_down: "#5c518f",
  pine_far: "#8e84c7",
  pine_mid: "#5c518f",
  pine_trunk: "#3f3569",
  shadow: "#6e5aa8",
  jackets: %w[#ff6b6b #36cf9f #5f7dff #ff9248].freeze,
  helmets: %w[#fff4d4 #2d2552 #ffe066 #e8f8ff].freeze,
  pants: "#322b59"
}.freeze

# Lift cable anchors (world coords: lower-left -> upper-right diagonal)
CABLE_START_X = -196.0
CABLE_END_X   = 196.0

TOWER_XS = [-122.0, 2.0, 118.0].freeze
TOWER_SCALES = [0.93, 1.02, 0.78].freeze
TOWER_HEIGHTS = [74.0, 82.0, 68.0].freeze

def tower_lean(idx, phase)
  Math.sin(phase + idx * 1.4) * 1.6
end

def tower_sheave_x(idx, phase, side)
  scale = TOWER_SCALES[idx]
  arm_hw = 17.0 * scale
  TOWER_XS[idx] + tower_lean(idx, phase) + (side == :right ? arm_hw : -arm_hw)
end

def far_ridge_y(x, phase)
  MB.wave_y(x, base_y: -36.0, phase: phase * 1.0, amp: 14.0, freq: 1.0, tilt: -22.0,
               secondary_amp: 6.5, secondary_freq: 2.0, secondary_phase: -phase + 0.8)
end

def mid_ridge_y(x, phase)
  MB.wave_y(x, base_y: 12.0, phase: -phase + 1.4, amp: 12.0, freq: 1.0, tilt: -44.0,
               secondary_amp: 4.5, secondary_freq: 2.0, secondary_phase: phase * 1.0 + 2.1)
end

def mint_slope_y(x, phase)
  MB.wave_y(x, base_y: 54.0, phase: phase * 1.0 + 2.2, amp: 10.0, freq: 1.0, tilt: -68.0,
               secondary_amp: 3.5, secondary_freq: 2.0, secondary_phase: -phase + 0.5)
end

def main_slope_y(x, phase)
  MB.wave_y(x, base_y: 96.0, phase: phase * 1.0 + 0.4, amp: 9.0, freq: 1.0, tilt: -72.0,
               secondary_amp: 3.2, secondary_freq: 2.0, secondary_phase: -phase + 1.7)
end

def fg_wave_y(x, phase)
  MB.wave_y(x, base_y: 148.0, phase: -phase + 0.9, amp: 9.5, freq: 1.0, tilt: -46.0,
               secondary_amp: 3.0, secondary_freq: 2.0, secondary_phase: phase + 2.5)
end

# Base diagonal line for cables; towers and orange sheaves align directly to these.
def cable_anchor_y(x, phase, y_offset: 0.0)
  u = (Float(x) - CABLE_START_X) / (CABLE_END_X - CABLE_START_X)
  base = 82.0 + u * -184.0
  sag = Math.sin(u * Math::PI) * 14.0
  ridge_breath = Math.sin(phase) * 2.2
  base + sag + ridge_breath + y_offset
end

# Slack violin-string standing-wave displacement between towers (pinned cleanly at exact sheaves!).
def cable_ripple(x, phase, amp: 5.0, mode: 1.0, side: :right)
  u = (Float(x) - CABLE_START_X) / (CABLE_END_X - CABLE_START_X)
  tower_pin = TOWER_XS.each_index.map do |idx|
    sx = tower_sheave_x(idx, phase, side)
    d = (Float(x) - sx).abs / 52.0
    Studio::Ease.clamp(d, 0.0, 1.0)
  end.min
  env = Math.sin(tower_pin * Math::PI * 0.5)
  Math.sin(u * TAU * 2.5 + phase * mode) * amp * env +
    Math.sin(u * TAU * 1.5 - phase) * (amp * 0.34) * env
end

def cable_y(x, phase, y_offset: 0.0, ripple_amp: 5.0, mode: 1.0, side: :right)
  cable_anchor_y(x, phase, y_offset:) + cable_ripple(x, phase, amp: ripple_amp, mode:, side:)
end

def build_sky_and_sun(t)
  sky = MB.sky_bands(SKY_COLORS, top_y: -184.0, bottom_y: 80.0, strips: 24)
  sun = MB.wobbly_sun(
    cx:         62.0,
    cy:         -58.0,
    radius:     29.0,
    core_color: "#fff7dc",
    t:,
    ring_specs: SUN_RINGS,
    wobble_amp: 1.2,
    lobes:      5,
    steps:      72
  )

  drift = Math.sin(t * TAU) * 16.0
  c1 = MB.cloud_wisp(cx: -94.0 + drift, cy: -116.0, width: 88.0, height: 10.0,
                     color: "#fff1df", opacity: 0.45)
  c2 = MB.cloud_wisp(cx: -28.0 - drift * 0.7, cy: -92.0, width: 62.0, height: 7.0,
                     color: "#ffe6d5", opacity: 0.36)
  c3 = MB.cloud_wisp(cx: 122.0 + drift * 0.5, cy: -130.0, width: 70.0, height: 8.0,
                     color: "#f9e8ff", opacity: 0.35)

  sky + c1 + c2 + c3 + sun
end

def build_background_ridges(phase)
  far = MB.terrain_ribbon(
    base_y:        -36.0,
    color:         PALETTE[:far_ridge],
    y_fn:          ->(x) { far_ridge_y(x, phase) },
    crest_color:   PALETTE[:far_crest],
    crest_width:   1.4,
    crest_opacity: 0.75
  )

  mid = MB.terrain_ribbon(
    base_y:        12.0,
    color:         PALETTE[:mid_ridge],
    y_fn:          ->(x) { mid_ridge_y(x, phase) },
    crest_color:   PALETTE[:mid_crest],
    crest_width:   1.6,
    crest_opacity: 0.85
  )

  # Subtle distant alpine pines on the midground lavender ridge.
  far_pines = [
    [-142.0, 26.0, 1.0, 0.2],
    [-124.0, 21.0, 0.8, 1.1],
    [-108.0, 24.0, 0.9, 2.0],
    [74.0, 22.0, 0.85, 0.7],
    [92.0, 25.0, 1.0, 1.9],
    [136.0, 20.0, 0.8, 2.8]
  ].map do |px, ph, sc, off|
    py = mid_ridge_y(px, phase) + 2.5
    sway = Math.sin(phase + off) * 2.2
    MB.swaying_pine(
      x:           px,
      y:           py,
      height:      ph,
      width:       11.0 * sc,
      color:       PALETTE[:pine_far],
      trunk_color: PALETTE[:pine_trunk],
      sway:,
      tiers:       3,
      opacity:     0.85
    )
  end.reduce(Asobi.nothing, :+)

  mint = MB.terrain_ribbon(
    base_y:        54.0,
    color:         PALETTE[:mint_slope],
    y_fn:          ->(x) { mint_slope_y(x, phase) },
    crest_color:   PALETTE[:mint_crest],
    crest_width:   1.6,
    crest_opacity: 0.85
  )

  # Translucent contour ribbon tucked inside the mint slope for silky depth.
  mint_band = MB.contour_band(
    ->(x) { mint_slope_y(x, phase) + 18.0 + Math.sin(x * 0.03 + phase) * 3.5 },
    ->(x) { mint_slope_y(x, phase) + 34.0 + Math.sin(x * 0.025 - phase) * 4.0 },
    color:   PALETTE[:mint_shade],
    opacity: 0.16
  )

  # Soft faint ski track arcs sweeping down the mint slope (signals ski resort instantly).
  track1 = Array.new(28) do |idx|
    u = Float(idx) / 27
    tx = -98.0 + u * 172.0 + Math.sin(u * TAU * 1.5 + phase) * 10.0
    ty = mint_slope_y(tx, phase) + 8.0 + u * 34.0
    [tx, ty]
  end
  track2 = Array.new(26) do |idx|
    u = Float(idx) / 25
    tx = -42.0 + u * 168.0 + Math.cos(u * TAU * 1.25 - phase) * 8.5
    ty = mint_slope_y(tx, phase) + 14.0 + u * 28.0
    [tx, ty]
  end
  tracks = Studio::Geometry.world_path(track1, smooth: false, closed: false)
             .outlined("#fff8e3", width: 1.8).opacity(0.68) +
           Studio::Geometry.world_path(track2, smooth: false, closed: false)
             .outlined("#fff4d4", width: 1.3).opacity(0.45)

  # Mid-slope pines on the right/left framing the lift.
  mid_pines = [
    [-156.0, 32.0, 1.0, 0.4],
    [-82.0, 28.0, 0.88, 1.5],
    [-58.0, 23.0, 0.74, 2.3],
    [46.0, 29.0, 0.92, 0.9],
    [146.0, 31.0, 1.05, 1.8],
    [164.0, 24.0, 0.82, 2.9]
  ].map do |px, ph, sc, off|
    py = mint_slope_y(px, phase) + 5.0
    sway = Math.sin(phase + off) * 3.0
    MB.swaying_pine(
      x:           px,
      y:           py,
      height:      ph,
      width:       13.5 * sc,
      color:       PALETTE[:pine_mid],
      trunk_color: PALETTE[:pine_trunk],
      sway:,
      tiers:       4,
      opacity:     0.94
    )
  end.reduce(Asobi.nothing, :+)

  far + mid + far_pines + mint + mint_band + tracks + mid_pines
end

def build_main_slope(phase)
  slope = MB.terrain_ribbon(
    base_y:        96.0,
    color:         PALETTE[:main_slope],
    y_fn:          ->(x) { main_slope_y(x, phase) },
    crest_color:   PALETTE[:main_crest],
    crest_width:   2.0,
    crest_opacity: 0.92
  )

  # Soft mint contour sheen undulating across the buttercream snow.
  sheen = MB.contour_band(
    ->(x) { main_slope_y(x, phase) + 22.0 + Math.sin(x * 0.025 + phase * 1.0) * 4.5 },
    ->(x) { main_slope_y(x, phase) + 42.0 + Math.cos(x * 0.02 - phase) * 5.0 },
    color:   PALETTE[:main_shade],
    opacity: 0.42
  )

  slope + sheen
end

def build_lift_towers(phase)
  TOWER_XS.each_with_index.map do |tx, idx|
    base_y = main_slope_y(tx, phase) + 14.0
    top_y = cable_anchor_y(tx, phase, y_offset: 0.0)
    scale = TOWER_SCALES[idx]
    post_w = 5.4 * scale
    arm_hw = 17.0 * scale

    # Subtle surreal lean following the slope wave phase.
    lean = tower_lean(idx, phase)

    # Long soft violet shadow stretching diagonally across the sunlit buttercream slope.
    t_shadow_pts = Studio::Geometry.tapered_ribbon(
      [[tx, base_y + 12.0], [tx + 38.0, base_y + 24.0], [tx + 68.0, base_y + 30.0]],
      start_hw: 3.8 * scale,
      end_hw:   1.8 * scale,
      caps:     :end
    )
    t_shadow = Studio::Geometry.world_path(t_shadow_pts, smooth: false, closed: true)
                 .colored(PALETTE[:shadow]).opacity(0.16)

    # Tapered steel shaft
    shaft_pts = [
      [tx - post_w * 0.85, base_y + 16.0],
      [tx + lean - post_w * 0.55, top_y],
      [tx + lean + post_w * 0.55, top_y],
      [tx + post_w * 0.85, base_y + 16.0]
    ]
    shaft = Studio::Geometry.world_path(shaft_pts, smooth: false, closed: true)
              .colored(PALETTE[:tower_dark])

    # Cross-arm + Y-braces (left arm slightly elevated in perspective for downhill line).
    arm_y_l = top_y - 3.5
    arm_y_r = top_y + 3.5
    arm = Studio::Geometry.world_path(
      [[tx + lean - arm_hw, arm_y_l], [tx + lean + arm_hw, arm_y_r]],
      smooth: false,
      closed: false
    ).outlined(PALETTE[:tower_dark], width: 3.4 * scale)

    brace_l = Studio::Geometry.world_path(
      [[tx + lean * 0.72, top_y + 16.0 * scale], [tx + lean - arm_hw * 0.72, arm_y_l + 1.0]],
      smooth: false,
      closed: false
    ).outlined(PALETTE[:tower_edge], width: 2.0 * scale)

    brace_r = Studio::Geometry.world_path(
      [[tx + lean * 0.72, top_y + 16.0 * scale], [tx + lean + arm_hw * 0.72, arm_y_r - 1.0]],
      smooth: false,
      closed: false
    ).outlined(PALETTE[:tower_edge], width: 2.0 * scale)

    # Warm tangerine sheave rollers capping both ends of the cross-arm
    sheave_l = circle(2.7 * scale).colored(PALETTE[:tower_sheave])
                 .move(right: tx + lean - arm_hw, down: arm_y_l)
    sheave_r = circle(2.7 * scale).colored(PALETTE[:tower_sheave])
                 .move(right: tx + lean + arm_hw, down: arm_y_r)

    # Footing + soft snow collar anchoring tower seamlessly into the buttercream slope
    foot = rect(13.0 * scale, 5.0 * scale).colored(PALETTE[:tower_edge])
             .move(right: tx, down: base_y + 11.5)
    collar = ellipse(14.5 * scale, 3.8 * scale).colored(PALETTE[:main_crest])
               .move(right: tx, down: base_y + 14.5)

    t_shadow + foot + collar + shaft + brace_l + brace_r + arm + sheave_l + sheave_r
  end.reduce(Asobi.nothing, :+)
end

def build_cables(phase)
  steps = 72
  # Farther downhill cable threads directly through left tower sheaves.
  down_pts = Array.new(steps + 1) do |idx|
    x = CABLE_START_X + (CABLE_END_X - CABLE_START_X) * (Float(idx) / steps)
    [x, cable_y(x, phase, y_offset: -3.5, ripple_amp: 3.6, mode: -1.0, side: :left)]
  end
  down_cable = Studio::Geometry.world_path(down_pts, smooth: false, closed: false)
                 .outlined(PALETTE[:cable_down], width: 1.25)
                 .opacity(0.78)

  # Closer uphill cable threads directly through right tower sheaves.
  up_pts = Array.new(steps + 1) do |idx|
    x = CABLE_START_X + (CABLE_END_X - CABLE_START_X) * (Float(idx) / steps)
    [x, cable_y(x, phase, y_offset: 3.5, ripple_amp: 5.6, mode: 1.0, side: :right)]
  end
  up_cable = Studio::Geometry.world_path(up_pts, smooth: false, closed: false)
               .outlined(PALETTE[:cable_up], width: 1.85)

  down_cable + up_cable
end

def build_chair_unit(x:, y:, scale:, swing_deg:, jacket:, helmet:, reversed: false, rider_count: 2)
  parts = []

  # Grip + vertical hanger stem
  parts << circle(2.0).colored(PALETTE[:tower_dark]).move(down: 0.0)
  parts << Studio::Geometry.world_path([[0.0, 0.0], [0.0, 14.0], [-4.5, 22.0], [4.5, 22.0]],
                                       smooth: false, closed: false)
             .outlined(PALETTE[:tower_dark], width: 1.5)

  # Backrest & bench seat
  parts << Studio::Geometry.world_path([[-7.5, 19.5], [-6.5, 28.5]], smooth: false, closed: false)
             .outlined(PALETTE[:tower_dark], width: 2.8)
  parts << Studio::Geometry.world_path([[-7.5, 28.5], [8.5, 28.5]], smooth: false, closed: false)
             .outlined(PALETTE[:tower_dark], width: 2.8)

  # Tiny riders (1 or 2 seats)
  rider_count.times do |r_idx|
    rx = r_idx.zero? ? -1.5 : 3.2
    ry = r_idx.zero? ? 27.5 : 27.2
    j_col = r_idx.zero? ? jacket : PALETTE[:jackets][(PALETTE[:jackets].index(jacket) + 1) % PALETTE[:jackets].length]
    h_col = r_idx.zero? ? helmet : PALETTE[:helmets][(PALETTE[:helmets].index(helmet) + 1) % PALETTE[:helmets].length]

    # Torso + helmet
    parts << rect(5.2, 8.2).colored(j_col).move(right: rx, down: ry - 4.0)
    parts << circle(2.6).colored(h_col).move(right: rx + 0.6, down: ry - 10.2)

    # Dangling legs & tiny skis tilted gently forward
    parts << Studio::Geometry.world_path([[rx + 2.5, ry + 0.4], [rx + 6.5, ry + 6.8]],
                                         smooth: false, closed: false)
               .outlined(PALETTE[:pants], width: 2.2)
    parts << Studio::Geometry.world_path([[rx + 1.5, ry + 6.8], [rx + 13.5, ry + 8.8], [rx + 15.2, ry + 7.2]],
                                         smooth: true, closed: false)
               .outlined(PALETTE[:tower_dark], width: 1.4)
  end

  # Safety bar angled across the front
  parts << Studio::Geometry.world_path([[-1.5, 19.8], [8.8, 25.0]], smooth: false, closed: false)
             .outlined(PALETTE[:tower_edge], width: 1.1)

  art = parts.reduce(Asobi.nothing, :+)
  art = art.mirror if reversed
  art = Studio::Geometry.rotate_around(art, swing_deg, [0.0, 0.0])
  art = art.scale(scale) if (scale - 1.0).abs > 0.001
  art.move(right: x, down: y)
end

def build_chairs_and_shadows(t, phase)
  # 5 uphill chairs advance by 1 full slot over `t in [0, 1)` for a seamless loop.
  up_count = 5
  up_span = 460.0
  up_start = -230.0

  shadows = []
  up_chairs = []

  up_count.times do |idx|
    u = ((Float(idx) + t) / up_count) % 1.0
    cx = up_start + u * up_span
    cy = cable_y(cx, phase, y_offset: 3.5, ripple_amp: 5.6, mode: 1.0, side: :right)
    swing = Math.sin(phase * 1.0 + idx * 1.7) * 5.2
    # Every 3rd chair rides subtly backward!
    reversed = (idx % 3 == 1)
    jacket = PALETTE[:jackets][idx % PALETTE[:jackets].length]
    helmet = PALETTE[:helmets][idx % PALETTE[:helmets].length]
    riders = idx == 3 ? 1 : 2

    up_chairs << build_chair_unit(
      x:           cx,
      y:           cy,
      scale:       1.0,
      swing_deg:   swing,
      jacket:,
      helmet:,
      reversed:,
      rider_count: riders
    )

    # Surreal twist: projected chair shadows sit noticeably ahead (+36px) along the same
    # down-right light angle as the tower shadows.
    sx = cx + 36.0 + Math.sin(phase + idx * 0.9) * 3.5
    sy = main_slope_y(sx, phase) + 27.0 + (idx.even? ? 4.0 : -2.0)
    seat_s = rect(18.0, 5.2).colored(PALETTE[:shadow]).rotate(14.0).move(right: sx, down: sy)
    rider_s = rect(8.5, 6.2).colored(PALETTE[:shadow]).rotate(14.0).move(right: sx - 1.5, down: sy - 3.6)
    ski_s = Studio::Geometry.world_path([[sx + 4.0, sy + 0.5], [sx + 17.0, sy + 4.2]],
                                        smooth: false, closed: false)
              .outlined(PALETTE[:shadow], width: 1.6)
    stem_s = Studio::Geometry.world_path([[sx - 2.0, sy - 2.0], [sx + 16.0, sy + 11.0]],
                                         smooth: false, closed: false)
               .outlined(PALETTE[:shadow], width: 1.4)
    shadows << (seat_s + rider_s + ski_s + stem_s).opacity(0.22)
  end

  # 4 empty/sparse downhill chairs descending on the back cable
  down_count = 4
  down_chairs = Array.new(down_count) do |idx|
    u = ((Float(idx) - t) / down_count) % 1.0
    cx = up_start + u * up_span
    cy = cable_y(cx, phase, y_offset: -3.5, ripple_amp: 3.6, mode: -1.0, side: :left)
    swing = Math.sin(-phase + idx * 2.1) * 4.0
    jacket = PALETTE[:jackets][(idx + 2) % PALETTE[:jackets].length]
    helmet = PALETTE[:helmets][(idx + 1) % PALETTE[:helmets].length]

    build_chair_unit(
      x:           cx,
      y:           cy,
      scale:       0.76,
      swing_deg:   swing,
      jacket:,
      helmet:,
      reversed:    idx == 2,
      rider_count: idx.even? ? 1 : 0
    ).opacity(0.86)
  end

  [shadows.reduce(Asobi.nothing, :+), down_chairs.reduce(Asobi.nothing, :+), up_chairs.reduce(Asobi.nothing, :+)]
end

def build_foreground_wave(phase)
  fg = MB.terrain_ribbon(
    base_y:        148.0,
    color:         PALETTE[:fg_slope],
    y_fn:          ->(x) { fg_wave_y(x, phase) },
    crest_color:   PALETTE[:fg_crest],
    crest_width:   2.4,
    crest_opacity: 0.94
  )

  trough = MB.contour_band(
    ->(x) { fg_wave_y(x, phase) + 18.0 + Math.sin(x * 0.03 - phase) * 3.0 },
    ->(_x) { 212.0 },
    color:   PALETTE[:fg_shade],
    opacity: 0.16
  )

  fg + trough
end

Studio.sketch(
  preset:   :square,
  on:       "#bcc2f5",
  seed:     SEED,
  controls: false
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    phase = t * TAU
    shadows, down_chairs, up_chairs = build_chairs_and_shadows(t, phase)

    Studio.compose(
      build_sky_and_sun(t),
      build_background_ridges(phase),
      build_main_slope(phase),
      shadows,
      down_chairs,
      build_cables(phase),
      build_lift_towers(phase),
      up_chairs,
      build_foreground_wave(phase)
    )
  end
end
