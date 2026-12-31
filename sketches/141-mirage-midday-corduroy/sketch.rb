# frozen_string_literal: true

require_relative "../../series/mirage-basin/shared"

# 141 — Mirage Midday Corduroy (Mirage Basin 2 of 4)
# Bright periwinkle midday cruiser run striped in flowing buttercream & mint corduroy.
# Surreal twist: corduroy furrows breathe laterally like ocean swells, gently warping
# the carving skier's wake into uphill mirage arcs as slalom gates sway with the slope.

MB = Series::MirageBasin

SEED         = 141_002
LOOP_SECONDS = MB::LOOP_SECONDS
TAU          = MB::TAU

SKY_COLORS = %w[#7692ff #9ec0ff #d4e8ff #eef6ff].freeze

PALETTE = {
  far_ridge: "#a6beff",
  far_crest: "#f0f6ff",
  mid_ridge: "#bfeee2",
  mid_crest: "#fffbe6",
  cord_cream: "#fff8d8",
  cord_mint: "#9ae8ce",
  cord_aqua: "#dcf9ee",
  cord_peri: "#b8d2ff",
  side_bank: "#d8eaff",
  side_crest: "#ffffff",
  gate_orange: "#ff7426",
  gate_violet: "#6b5ee0",
  gate_shadow: "#493f8a",
  pine_far: "#6f78c4",
  pine_near: "#3d3d85",
  pine_trunk: "#282557",
  wake_glow: "#ffffff",
  wake_tint: "#ffe28a",
  skier_jacket: "#ff586e",
  skier_pants: "#2d3073",
  skier_helmet: "#fff5d1",
  skier_skis: "#222052",
  cloud: "#ffffff"
}.freeze

SADDLE_Y    = -84.0
BOTTOM_Y    = 212.0
VANISH_X    = -8.0
NUM_STRIPS  = 22

# Smooth perspective y for depth parameter `v in [0, 1]` (0 = saddle, 1 = foreground).
def slope_y(v)
  SADDLE_Y + (BOTTOM_Y - SADDLE_Y) * (v**1.12)
end

# Subtle curved upper saddle crest so the corduroy field emerges organically from the ridge.
def saddle_crest_y(s, phase)
  Math.sin(s * Math::PI * 1.15 + phase * 0.5) * 4.5 + (s * s) * -10.0
end

# Breathing lateral ocean-swell offset across the corduroy surface.
def corduroy_swell(v, phase, x_norm = 0.0)
  amp = 3.0 + v * 20.0
  Math.sin(v * TAU * 1.45 - phase + x_norm * 1.1) * amp +
    Math.cos(v * TAU * 0.85 + phase) * (amp * 0.25)
end

# Maps normalized lane `s in [-1, 1]` and depth `v in [0, 1]` to world `[x, y]`.
def slope_point(s, v, phase)
  half_span = 148.0 + v * 210.0
  x = VANISH_X + s * half_span + corduroy_swell(v, phase, s)
  # Apply the curved saddle crest near the top and smoothly flatten into the fall line.
  y = slope_y(v) + saddle_crest_y(s, phase) * ([1.0 - v, 0.0].max**2.5)
  [x, y]
end

def build_sky_and_ridges(phase)
  sky = MB.sky_bands(SKY_COLORS, top_y: -184.0, bottom_y: 20.0, strips: 22)

  drift = Math.sin(phase) * 18.0
  c1 = MB.cloud_wisp(cx: -102.0 + drift, cy: -138.0, width: 92.0, height: 11.0,
                     color: PALETTE[:cloud], opacity: 0.62)
  c2 = MB.cloud_wisp(cx: 88.0 - drift * 0.8, cy: -124.0, width: 108.0, height: 10.0,
                     color: PALETTE[:cloud], opacity: 0.56)
  c3 = MB.cloud_wisp(cx: 4.0 + drift * 0.5, cy: -152.0, width: 58.0, height: 7.0,
                     color: PALETTE[:cloud], opacity: 0.44)

  far = MB.terrain_ribbon(
    base_y: -88.0,
    color: PALETTE[:far_ridge],
    phase: phase * 1.0 + 0.5,
    amp: 6.5,
    freq: 1.2,
    tilt: 10.0,
    secondary_amp: 2.5,
    secondary_freq: 2.0,
    crest_color: PALETTE[:far_crest],
    crest_width: 1.4,
    crest_opacity: 0.78
  )

  mid = MB.terrain_ribbon(
    base_y:        -72.0,
    color:         PALETTE[:mid_ridge],
    phase:         -phase + 1.2,
    amp:           9.0,
    freq:          1.0,
    tilt:          -10.0,
    crest_color:   PALETTE[:mid_crest],
    crest_width:   1.8,
    crest_opacity: 0.90
  )

  sky + c1 + c2 + c3 + far + mid
end

def build_corduroy_field(phase)
  # Curved solid cream backing prevents any hairline gaps without exposing a flat top edge.
  v_steps = 26
  strip_colors = [PALETTE[:cord_cream], PALETTE[:cord_mint], PALETTE[:cord_aqua], PALETTE[:cord_peri]]

  strips = Array.new(NUM_STRIPS) do |idx|
    s0 = -1.24 + (2.48 * idx) / NUM_STRIPS
    s1 = -1.24 + (2.48 * (idx + 1)) / NUM_STRIPS
    # Alternate crisp high-contrast cream/mint with occasional dreamy aqua/periwinkle sheen.
    col = if idx.even?
            (idx % 4).zero? ? strip_colors[0] : strip_colors[2]
          else
            idx % 6 == 3 ? strip_colors[3] : strip_colors[1]
          end

    left_edge = Array.new(v_steps + 1) do |j|
      slope_point(s0, Float(j) / v_steps, phase)
    end
    right_edge = Array.new(v_steps + 1) do |j|
      slope_point(s1, 1.0 - Float(j) / v_steps, phase)
    end

    Studio::Geometry.world_path(left_edge + right_edge, smooth: false, closed: true)
      .colored(col)
  end.reduce(Asobi.nothing, :+)

  # Subtle horizontal mirage light bands gliding slowly downhill across the corduroy.
  sheen1 = MB.contour_band(
    ->(x) { 18.0 + Math.sin(phase) * 26.0 + Math.sin(x * 0.025 + phase) * 8.0 },
    ->(x) { 40.0 + Math.sin(phase) * 26.0 + Math.sin(x * 0.025 + phase) * 8.0 },
    color:   "#ffffff",
    opacity: 0.24
  )
  sheen2 = MB.contour_band(
    ->(x) { 112.0 - Math.cos(phase) * 18.0 + Math.cos(x * 0.022 - phase) * 6.0 },
    ->(x) { 132.0 - Math.cos(phase) * 18.0 + Math.cos(x * 0.022 - phase) * 6.0 },
    color:   "#d4e6ff",
    opacity: 0.28
  )

  # Crisp sunlit crest ribbon hugging the curved saddle horizon.
  saddle_pts = Array.new(36) do |idx|
    s = -1.24 + 2.48 * (Float(idx) / 35)
    slope_point(s, 0.0, phase)
  end
  crest = Studio::Geometry.world_path(saddle_pts, smooth: false, closed: false)
            .outlined(PALETTE[:mid_crest], width: 2.2)
            .opacity(0.88)

  strips + sheen1 + sheen2 + crest
end

def build_side_banks_and_pines(phase)
  # Framing alpine pines drawn inward along the trail edges so both flanks read like a ski run.
  specs = [
    [-0.96, 0.10, 22.0, true],
    [-0.78, 0.24, 28.0, true],
    [-0.64, 0.44, 38.0, false],
    [-0.50, 0.68, 48.0, false],
    [0.98, 0.12, 24.0, true],
    [0.80, 0.28, 30.0, true],
    [0.64, 0.50, 40.0, false],
    [0.52, 0.74, 50.0, false]
  ]

  specs.each_with_index.map do |(s, v, ph, is_far), idx|
    px, py = slope_point(s, v, phase)
    sway = Math.sin(phase + idx * 0.9) * (is_far ? 2.5 : 4.2)
    col = is_far ? PALETTE[:pine_far] : PALETTE[:pine_near]
    MB.swaying_pine(
      x:           px,
      y:           py,
      height:      ph,
      width:       ph * 0.44,
      color:       col,
      trunk_color: PALETTE[:pine_trunk],
      sway:,
      tiers:       4,
      opacity:     is_far ? 0.86 : 0.96
    )
  end.reduce(Asobi.nothing, :+)
end

# Slalom gate lane position synchronized with the skier's S-curve.
def skier_lane(v)
  Math.sin(v * TAU * 1.15 - 0.35) * 0.30
end

def build_slalom_gates(phase)
  gates = [
    [0.14, -0.18, :orange],
    [0.30, 0.06, :violet],
    [0.48, 0.30, :orange],
    [0.68, -0.06, :violet],
    [0.85, -0.34, :orange]
  ]

  shadows = []
  poles = []

  gates.each_with_index do |(v, side_s, kind), idx|
    gx, gy = slope_point(side_s, v, phase)
    sc = 0.50 + v * 0.72
    pole_h = 34.0 * sc
    sway = Math.sin(phase + idx * 1.1) * (4.0 * sc)
    col = kind == :orange ? PALETTE[:gate_orange] : PALETTE[:gate_violet]
    flag_dir = side_s.negative? ? 1.0 : -1.0

    # Angled crisp indigo shadow hugging the corduroy wave (drawn under skiers & wakes).
    shadow = Studio::Geometry.world_path(
      [[gx, gy], [gx + 26.0 * sc, gy + 8.0 * sc]],
      smooth: false,
      closed: false
    ).outlined(PALETTE[:gate_shadow], width: 2.2 * sc).opacity(0.28)

    # Gate base dot
    base = ellipse(3.2 * sc, 1.4 * sc).colored(PALETTE[:gate_shadow]).opacity(0.35)
             .move(right: gx, down: gy)

    shadows << (shadow + base)

    # Dual slim slalom poles with fluttering panel banner
    tip_x = gx + sway
    tip_y = gy - pole_h
    pole = Studio::Geometry.world_path([[gx, gy], [tip_x, tip_y]], smooth: false, closed: false)
             .outlined(col, width: 2.2 * sc)

    flag_pts = [
      [tip_x, tip_y + 1.0],
      [tip_x + flag_dir * 16.0 * sc, tip_y + 4.5 * sc + sway * 0.3],
      [tip_x + flag_dir * 13.0 * sc, tip_y + 12.5 * sc + sway * 0.2],
      [tip_x, tip_y + 11.5 * sc]
    ]
    flag = Studio::Geometry.world_path(flag_pts, smooth: false, closed: true).colored(col)

    poles << (pole + flag)
  end

  [shadows.reduce(Asobi.nothing, :+), poles.reduce(Asobi.nothing, :+)]
end

def build_skiers_and_wakes(t, phase)
  # Two staggered skier passes at half-loop separation keep the slope endlessly lively.
  wakes = []
  skiers = []

  2.times do |idx|
    u = (t + idx * 0.5) % 1.0
    # Smooth visible pass across depth `v` from -0.05 (behind saddle) to 1.08 (past bottom).
    v_head = -0.04 + u * 1.12
    tail_len = 0.42
    v_start = [v_head - tail_len, -0.02].max

    # Build persistent wavy carving wake that inherits the corduroy swell!
    if v_head > 0.02
      segs = 28
      wake_pts = Array.new(segs + 1) do |j|
        frac = Float(j) / segs
        v_pt = v_start + (v_head - v_start) * frac
        # Slight extra mirage drift on older wake segments so they bend softly uphill.
        age = v_head - v_pt
        mirage_drift = Math.sin(age * 10.0 - phase) * (age * 0.16)
        s_pt = skier_lane(v_pt) + mirage_drift
        slope_point(s_pt, Studio::Ease.clamp(v_pt, 0.0, 1.06), phase)
      end

      end_hw = 4.6 * (0.48 + Studio::Ease.clamp(v_head, 0.0, 1.0) * 0.65)
      opal_ramp = %w[#fff7d1 #8ef5d4 #7ae8ff #8da8ff #c5a3ff #ffb4a2]

      wakes << MB.gradient_ribbon(
        wake_pts,
        colors:        opal_ramp,
        start_hw:      1.0,
        end_hw:,
        phase_u:       t * 1.0 + idx * 0.5,
        cycles:        1.2,
        start_opacity: 0.14,
        end_opacity:   0.92,
        segments:      28
      )

      # Crisp delicate cream inner highlight right behind the skis.
      wakes << Studio::Geometry.world_path(wake_pts, smooth: false, closed: false)
                 .outlined("#fffdf2", width: 1.1)
                 .opacity(0.45)
    end

    next unless v_head.between?(0.02, 1.04)

    sx, sy = slope_point(skier_lane(v_head), v_head, phase)
    nx, ny = slope_point(skier_lane(v_head + 0.02), v_head + 0.02, phase)
    dx = nx - sx
    dy = ny - sy
    sc = 0.44 + v_head * 0.72
    facing = dx >= 0 ? 1.0 : -1.0
    tilt = Studio::Ease.clamp((dx / [dy.abs, 0.1].max) * 18.0, -24.0, 24.0)

    # Tiny soft shadow hugging the corduroy under the skier
    sk_shadow = ellipse(14.0 * sc, 4.0 * sc)
                  .colored(PALETTE[:gate_shadow])
                  .opacity(0.24)
                  .move(right: sx + 8.0 * sc, down: sy + 3.0 * sc)

    jacket = idx.zero? ? PALETTE[:skier_jacket] : "#355cff"
    helmet = idx.zero? ? PALETTE[:skier_helmet] : "#ffe066"

    skier = MB.skier_silhouette(
      x:         sx,
      y:         sy,
      jacket:,
      pants:     PALETTE[:skier_pants],
      helmet:,
      ski_color: PALETTE[:skier_skis],
      scale:     sc,
      tilt:,
      facing:,
      goggles:   "#fff9df"
    )
    skiers << (sk_shadow + skier)
  end

  wakes.reduce(Asobi.nothing, :+) + skiers.reduce(Asobi.nothing, :+)
end

Studio.sketch(
  preset:   :square,
  on:       "#7692ff",
  seed:     SEED,
  controls: false
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    phase = t * TAU
    gate_shadows, gate_poles = build_slalom_gates(phase)
    Studio.compose(
      build_sky_and_ridges(phase),
      build_corduroy_field(phase),
      build_side_banks_and_pines(phase),
      gate_shadows,
      build_skiers_and_wakes(t, phase),
      gate_poles
    )
  end
end
