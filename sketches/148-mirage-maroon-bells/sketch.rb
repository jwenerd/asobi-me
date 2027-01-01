# frozen_string_literal: true

require_relative "../../series/mirage-basin/shared"

# 148 — Mirage Maroon Bells (Mirage Divide companion sketch)
# Dawn over Aspen's twin striated pyramidal peaks above Maroon Lake.
# Surreal twists: the twin summits subtly breathe taller/shorter independently, while
# their lake reflection drifts horizontally out of phase beneath silk-smooth ripples.

MB = Series::MirageBasin

SEED         = 148_001
LOOP_SECONDS = MB::LOOP_SECONDS
TAU          = MB::TAU
LAKE_Y       = 26.0

SKY_COLORS  = %w[#bcc2f5 #e8cfe6 #ffd6c4 #ffb898].freeze
LAKE_COLORS = %w[#cabcf4 #b8d8f0 #aeead5 #8ea8ff #6e5aa8].freeze

SUN_RINGS = [
  { radius: 66.0, color: "#fff0d1", opacity: 0.14, wobble_amp: 1.9 },
  { radius: 46.0, color: "#ffebd0", opacity: 0.25, wobble_amp: 1.5 },
  { radius: 31.0, color: "#fff5dc", opacity: 0.42, wobble_amp: 1.0 }
].freeze

PALETTE = {
  far_shoulder: "#b8afe8",
  far_crest:    "#efe4ff",
  rock_lit:     "#c98aa0",
  rock_mid:     "#9a78ad",
  rock_shadow:  "#564882",
  rock_warm:    "#d9847f",
  snow_band:    "#fff2d1",
  snow_cool:    "#e2f5ee",
  lake_ripple:  "#fff5dc",
  lake_mint:    "#aeead5",
  shore_snow:   "#fff2d1",
  shore_mid:    "#c2efe0",
  shore_crest:  "#fffbef",
  shore_shade:  "#6f5ca8",
  pine_far:     "#6f63a6",
  pine_near:    "#3f3569",
  pine_trunk:   "#2e2652",
  grass_light:  "#e5ffba",
  grass_gold:   "#ffd166",
  cloud:        "#ffe8dc"
}.freeze

def lerp(a, b, u)
  Float(a) + (Float(b) - Float(a)) * Float(u)
end

def peak_x_at_u(x_base, x_apex, u)
  lerp(x_base, x_apex, u)
end

def build_sky_and_sun(t, phase)
  sky = MB.sky_bands(SKY_COLORS, top_y: -184.0, bottom_y: LAKE_Y + 6.0, strips: 34)
  sun = MB.wobbly_sun(
    cx:         8.0,
    cy:         -52.0,
    radius:     23.0,
    core_color: "#fff5dc",
    t:,
    ring_specs: SUN_RINGS,
    wobble_amp: 0.9,
    lobes:      5,
    steps:      72
  )

  drift = Math.sin(phase) * 24.0
  c1 = MB.cloud_wisp(cx: -108.0 + drift, cy: -132.0, width: 88.0, height: 8.5,
                     color: PALETTE[:cloud], opacity: 0.46)
  c2 = MB.cloud_wisp(cx: 112.0 - drift * 0.75, cy: -120.0, width: 74.0, height: 7.5,
                     color: "#fff1e0", opacity: 0.42)
  c3 = MB.cloud_wisp(cx: 6.0 + drift * 0.45, cy: -148.0, width: 56.0, height: 6.0,
                     color: PALETTE[:cloud], opacity: 0.34)

  Studio.compose(sky, c1, c2, c3, sun)
end

def build_shoulders(phase)
  left_fn = lambda do |x|
    u = (Float(x) + 190.0) / 140.0
    taper = Studio::Ease.clamp(1.0 - (u - 0.15).abs * 0.9, 0.0, 1.0)
    LAKE_Y - 36.0 * (taper**1.4) + Math.sin(phase + x * 0.04) * 1.4
  end
  right_fn = lambda do |x|
    u = (Float(x) - 45.0) / 155.0
    taper = Studio::Ease.clamp(1.0 - (u - 0.72).abs * 1.05, 0.0, 1.0)
    LAKE_Y - 46.0 * (taper**1.35) + Math.sin(phase * -1.0 + x * 0.035) * 1.6
  end

  left = MB.terrain_ribbon(base_y: LAKE_Y, color: PALETTE[:far_shoulder], y_fn: left_fn,
                           left_x: -204.0, right_x: -10.0, bottom_y: LAKE_Y + 4.0,
                           steps: 24, crest_color: PALETTE[:far_crest], crest_width: 1.2)
  right = MB.terrain_ribbon(base_y: LAKE_Y, color: PALETTE[:far_shoulder], y_fn: right_fn,
                            left_x: 20.0, right_x: 204.0, bottom_y: LAKE_Y + 4.0,
                            steps: 24, crest_color: PALETTE[:far_crest], crest_width: 1.2)
  left + right
end

# Builds one iconic striated Maroon Bell peak with natural jagged ridge shoulders
# and irregular angled rock/snow couloir bands.
def build_bell_peak(apex_x:, apex_y:, base_left:, base_right:, ridge_x:, base_y: LAKE_Y,
                    strata_count: 6, flip_y: 1.0, opacity: 1.0, shift_x: 0.0, seed_off: 0.0)
  map_pt = lambda do |x, y|
    dy = (base_y - y) * flip_y
    [Float(x) + shift_x, base_y - dy]
  end

  # Natural shouldered silhouette edges (breaks up rigid triangle geometry)
  left_edge = lambda do |u|
    x = lerp(base_left, apex_x, u)
    notch = Math.sin(u * Math::PI * 3.0 + seed_off) * (1.0 - u) * 7.5
    x + notch
  end
  right_edge = lambda do |u|
    x = lerp(base_right, apex_x, u)
    notch = Math.cos(u * Math::PI * 2.5 + seed_off) * (1.0 - u) * 8.0
    x + notch
  end
  mid_ridge = lambda do |u|
    x = lerp(ridge_x, apex_x, u)
    x + Math.sin(u * Math::PI * 2.0 - seed_off) * (1.0 - u) * 5.0
  end

  steps = 8
  l_pts = Array.new(steps + 1) do |i|
    u = Float(i) / steps
    map_pt.call(left_edge.call(u), lerp(base_y, apex_y, u))
  end
  r_pts = Array.new(steps + 1) do |i|
    u = Float(i) / steps
    map_pt.call(right_edge.call(u), lerp(base_y, apex_y, u))
  end
  m_pts = Array.new(steps + 1) do |i|
    u = Float(i) / steps
    map_pt.call(mid_ridge.call(u), lerp(base_y, apex_y, u))
  end

  shadow_face = Studio::Geometry.world_path(l_pts + m_pts.reverse, smooth: false, closed: true)
                  .colored(PALETTE[:rock_shadow])
  lit_face = Studio::Geometry.world_path(m_pts + r_pts.reverse, smooth: false, closed: true)
               .colored(PALETTE[:rock_lit])

  # Natural irregular snow ledges & rose-taupe sedimentary couloirs (broken short
  # of edges so peaks never read like uniform horizontal stripes)
  strata_us = [0.10, 0.24, 0.35, 0.51, 0.63, 0.76, 0.85].first(strata_count)
  strata = strata_us.each_with_index.map do |u0, idx|
    thick = idx.even? ? (0.018 + (idx % 3) * 0.010) : (0.028 + (idx % 2) * 0.018)
    u1 = [u0 + thick, 0.94].min
    y0 = lerp(base_y, apex_y, u0)
    y1 = lerp(base_y, apex_y, u1)
    tilt = (idx.even? ? 5.2 : -3.8) * (1.0 - u0 * 0.42)

    lx0 = left_edge.call(u0)
    left_edge.call(u1)
    rx0 = right_edge.call(u0)
    rx1 = right_edge.call(u1)
    mx0 = mid_ridge.call(u0)
    mx1 = mid_ridge.call(u1)

    # Gently pull every other band back from the outer flank for organic couloir gaps
    l_in = idx.odd? ? lerp(lx0, mx0, 0.22) : lx0
    r_in = idx % 3 == 1 ? lerp(rx0, mx0, 0.26) : rx0

    lit_col = idx.even? ? PALETTE[:snow_band] : PALETTE[:rock_warm]
    shd_col = idx.even? ? PALETTE[:snow_cool] : PALETTE[:rock_mid]

    left_band = Studio::Geometry.world_path([
      map_pt.call(l_in, y0),
      map_pt.call(mx0, y0 + tilt),
      map_pt.call(mx1, y1 + tilt),
      map_pt.call(lerp(l_in, mx1, 0.08), y1)
    ], smooth: false, closed: true).colored(shd_col).opacity(idx.even? ? 0.46 : 0.34)

    right_band = Studio::Geometry.world_path([
      map_pt.call(mx0, y0 + tilt),
      map_pt.call(r_in, y0 - tilt * 0.35),
      map_pt.call(lerp(r_in, rx1, 0.35), y1 - tilt * 0.35),
      map_pt.call(mx1, y1 + tilt)
    ], smooth: false, closed: true).colored(lit_col).opacity(idx.even? ? 0.66 : 0.42)

    left_band + right_band
  end.reduce(Asobi.nothing, :+)

  # Crisp sunlit snow rim along right ridge descending from apex
  rim = Studio::Geometry.world_path(r_pts.reverse, smooth: false, closed: false)
          .outlined(PALETTE[:snow_band], width: 1.5).opacity(0.84)

  art = Studio.compose(shadow_face, lit_face, strata, rim)
  opacity < 0.999 ? art.opacity(opacity) : art
end

def build_twin_peaks(phase)
  # Subtle independent harmonic breathing on each summit (Maroon Bells uncanny touch)
  left_breath  = Math.sin(phase) * 2.8
  right_breath = Math.sin(phase + 2.1) * 2.8

  # North Maroon Peak (left, slightly sharper spire)
  north = build_bell_peak(
    apex_x:       -58.0,
    apex_y:       -92.0 - left_breath,
    base_left:    -164.0,
    base_right:   24.0,
    ridge_x:      -40.0,
    strata_count: 6,
    seed_off:     0.6
  )

  # Maroon Peak (right, broader bell pyramid — iconic silhouette)
  main = build_bell_peak(
    apex_x:       54.0,
    apex_y:       -106.0 - right_breath,
    base_left:    -44.0,
    base_right:   172.0,
    ridge_x:      36.0,
    strata_count: 7,
    seed_off:     1.9
  )

  north + main
end

def build_lake_and_reflection(phase)
  water = MB.sky_bands(LAKE_COLORS, top_y: LAKE_Y - 2.0, bottom_y: 204.0, strips: 26)

  # Offbeat twist: inverted reflection drifts horizontally out of phase with the summits
  drift_a = Math.sin(phase - 1.35) * 9.5
  drift_b = Math.sin(phase - 2.05) * 11.0
  left_breath  = Math.sin(phase + 1.6) * 2.6
  right_breath = Math.sin(phase - 0.8) * 2.6

  ref_north = build_bell_peak(
    apex_x:       -58.0,
    apex_y:       -80.0 - left_breath,
    base_left:    -164.0,
    base_right:   24.0,
    ridge_x:      -40.0,
    strata_count: 5,
    flip_y:       -1.0,
    opacity:      0.46,
    shift_x:      drift_a,
    seed_off:     0.6
  )

  ref_main = build_bell_peak(
    apex_x:       54.0,
    apex_y:       -92.0 - right_breath,
    base_left:    -44.0,
    base_right:   172.0,
    ridge_x:      36.0,
    strata_count: 6,
    flip_y:       -1.0,
    opacity:      0.48,
    shift_x:      drift_b,
    seed_off:     1.9
  )

  # Soft shimmering sun reflection column between the reflected bells
  sun_shimmer = Array.new(7) do |idx|
    u = Float(idx) / 6.0
    ry = LAKE_Y + 12.0 + u * 86.0
    rw = 26.0 + u * 36.0 + Math.sin(phase * 2.0 + idx * 1.1) * 7.0
    rx = 8.0 + Math.sin(phase - u * 3.0) * 10.0
    MB.cloud_wisp(cx: rx, cy: ry, width: rw, height: 2.8 + u * 1.6,
                  color: PALETTE[:lake_ripple], opacity: 0.34 - u * 0.22)
  end.reduce(Asobi.nothing, :+)

  # Gentle undulating silk ripple ribbons sweeping over the lake reflection
  ripples = Array.new(8) do |idx|
    ry = LAKE_Y + 10.0 + idx * 17.5
    amp = 1.6 + idx * 0.45
    ph = phase * (idx.even? ? 1.0 : -1.0) + idx * 0.9
    pts = Array.new(36) do |step|
      x = -196.0 + 392.0 * (Float(step) / 35.0)
      y = ry + Math.sin((x + 180.0) / 360.0 * TAU * 2.0 + ph) * amp
      [x, y]
    end
    col = idx.even? ? PALETTE[:lake_ripple] : PALETTE[:lake_mint]
    Studio::Geometry.world_path(pts, smooth: false, closed: false)
      .outlined(col, width: idx.even? ? 1.2 : 1.7)
      .opacity(0.24 + (idx % 3) * 0.06)
  end.reduce(Asobi.nothing, :+)

  # Crisp horizon waterline
  horizon = Studio::Geometry.world_path([[-200.0, LAKE_Y], [200.0, LAKE_Y]], smooth: false, closed: false)
              .outlined(PALETTE[:shore_crest], width: 1.5)
              .opacity(0.72)

  Studio.compose(water, ref_north, ref_main, sun_shimmer, ripples, horizon)
end

def grass_tuft(x:, y:, height:, sway:, color:, blades: 5)
  Array.new(blades) do |idx|
    spread = (Float(idx) / (blades - 1) - 0.5) * 1.25
    bh = height * (0.72 + Math.sin(idx * 2.1).abs * 0.34)
    pts = [
      [x + spread * 2.0, y + 1.0],
      [x + spread * 6.0 + sway * 0.45, y - bh * 0.55],
      [x + spread * 10.5 + sway, y - bh]
    ]
    Studio::Geometry.world_path(pts, smooth: true, closed: false)
      .outlined(color, width: 1.35)
  end.reduce(Asobi.nothing, :+)
end

def build_foreground_shore_and_pines(phase)
  # Curved left & right shoreline snowbanks framing Maroon Lake
  left_bank_fn = lambda do |x|
    u = Studio::Ease.clamp((Float(x) + 200.0) / 170.0, 0.0, 1.0)
    132.0 + (u * u) * 58.0 + Math.sin(phase + x * 0.03) * 2.8
  end
  right_bank_fn = lambda do |x|
    u = Studio::Ease.clamp((200.0 - Float(x)) / 185.0, 0.0, 1.0)
    126.0 + (u * u) * 64.0 + Math.sin(-phase + x * 0.032) * 2.8
  end

  left_bank = MB.terrain_ribbon(base_y: 150.0, color: PALETTE[:shore_snow], y_fn: left_bank_fn,
                                left_x: -204.0, right_x: -8.0, bottom_y: 212.0,
                                steps: 28, crest_color: PALETTE[:shore_crest], crest_width: 2.0)
  right_bank = MB.terrain_ribbon(base_y: 150.0, color: PALETTE[:shore_mid], y_fn: right_bank_fn,
                                 left_x: -4.0, right_x: 204.0, bottom_y: 212.0,
                                 steps: 28, crest_color: PALETTE[:shore_crest], crest_width: 2.0)

  # Full-bleed bottom snow lip so wave troughs never reveal canvas gaps
  front_lip_fn = lambda do |x|
    MB.wave_y(x, base_y: 162.0, phase: phase * 1.0 + 0.6, amp: 5.5, freq: 1.0, tilt: -4.0,
                 secondary_amp: 2.0, secondary_freq: 2.0, secondary_phase: -phase)
  end
  front_lip = MB.terrain_ribbon(base_y: 162.0, color: PALETTE[:shore_snow], y_fn: front_lip_fn,
                                crest_color: PALETTE[:shore_crest], crest_width: 2.1)

  # Flanking kelp-swaying shoreline pines (keep center open for twin peaks + reflection)
  pine_specs = [
    [-162.0, 146.0, 88.0, 30.0, PALETTE[:pine_far],  4.8, 0.0],
    [-136.0, 154.0, 68.0, 24.0, PALETTE[:pine_near], 3.8, 1.1],
    [-112.0, 164.0, 48.0, 18.0, PALETTE[:pine_near], 2.9, 2.2],
    [122.0,  160.0, 52.0, 20.0, PALETTE[:pine_near], 3.1, 0.7],
    [148.0,  150.0, 78.0, 28.0, PALETTE[:pine_far],  4.2, 1.8],
    [170.0,  144.0, 96.0, 32.0, PALETTE[:pine_near], 5.1, 2.8]
  ]
  pines = pine_specs.map do |px, py, ph, pw, col, amp, off|
    sway = Math.sin(phase + off) * amp
    MB.swaying_pine(x: px, y: py, height: ph, width: pw, color: col,
                    trunk_color: PALETTE[:pine_trunk], sway:, tiers: 4)
  end.reduce(Asobi.nothing, :+)

  # Snowy winter grass tufts anchored along the foreground crest
  rng = ::Random.new(SEED)
  tufts = Array.new(12) do |idx|
    gx = -168.0 + idx * 30.5 + rng.rand(-6.0..6.0)
    gy = front_lip_fn.call(gx) + rng.rand(1.0..10.0)
    gh = rng.rand(10.0..17.0)
    sway = Math.sin(phase + idx * 0.75) * 3.2
    col = idx.even? ? PALETTE[:grass_light] : PALETTE[:grass_gold]
    grass_tuft(x: gx, y: gy, height: gh, sway:, color: col, blades: rng.rand(4..6))
  end.reduce(Asobi.nothing, :+)

  Studio.compose(left_bank, right_bank, front_lip, pines, tufts)
end

Studio.sketch(
  preset:   :square,
  on:       SKY_COLORS.first,
  seed:     SEED,
  controls: false
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    phase = t * TAU

    Studio.compose(
      build_sky_and_sun(t, phase),
      build_shoulders(phase),
      build_twin_peaks(phase),
      build_lake_and_reflection(phase),
      build_foreground_shore_and_pines(phase)
    )
  end
end
