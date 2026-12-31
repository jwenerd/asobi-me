# frozen_string_literal: true

require_relative "../../series/mirage-basin/shared"

# 143 — Mirage Bluehour Glade (Mirage Basin 4 of 4)
# Quiet tree-skiing glade under twilight indigo, cool mint & chartreuse snow waves,
# and distant amber lift-tower beacons. Surreal twist: pine trunks sway lazily out of
# phase like underwater kelp above glowing undulating contour waves.

MB = Series::MirageBasin

SEED         = 143_004
LOOP_SECONDS = MB::LOOP_SECONDS
TAU          = MB::TAU

SKY_COLORS = %w[#1d1f4c #323778 #5666ba #7d8ce0].freeze

PALETTE = {
  star: "#fff5cf",
  moon: "#e8ffca",
  far_ridge: "#465099",
  far_crest: "#b8e4ff",
  beacon_core: "#ffd166",
  beacon_halo: "#ff963b",
  tower: "#211c48",
  snow_bands: [
    { base_y: -38.0, color: "#687ac9", crest: "#c7f2e8", amp: 8.5,  tilt: 6.0 },
    { base_y: 8.0,   color: "#80d8cd", crest: "#e2ffd0", amp: 9.5,  tilt: -10.0 },
    { base_y: 56.0,  color: "#a7f0d4", crest: "#f2ffe0", amp: 10.0, tilt: 8.0 },
    { base_y: 108.0, color: "#d5ffbd", crest: "#ffffff", amp: 8.5,  tilt: -6.0 },
    { base_y: 156.0, color: "#4d59a6", crest: "#a5f0d8", amp: 7.5,  tilt: 12.0 }
  ].freeze,
  pine_far: "#3b3d82",
  pine_mid: "#231d4f",
  pine_fore: "#161233",
  pine_trunk: "#191438",
  shadow: "#271952",
  wake: "#eaffba",
  skier_jacket: "#ff6b81",
  skier_pants: "#1b173d",
  skier_helmet: "#eaffba",
  skier_skis: "#14102e"
}.freeze

def band_y(x, spec, phase, idx)
  MB.wave_y(
    x,
    base_y:          spec[:base_y],
    phase:           phase * (idx.even? ? 1.0 : -1.0) + idx * 1.15,
    amp:             spec[:amp],
    freq:            1.0,
    tilt:            spec[:tilt],
    secondary_amp:   3.2,
    secondary_freq:  2.0,
    secondary_phase: -phase + idx * 0.7
  )
end

def build_sky_stars_and_moon(phase)
  sky = MB.sky_bands(SKY_COLORS, top_y: -184.0, bottom_y: 0.0, strips: 38)

  rng = ::Random.new(SEED)
  stars = Array.new(18) do |idx|
    sx = rng.rand(-164.0..164.0)
    sy = rng.rand(-168.0..-68.0)
    base_r = rng.rand(0.9..1.9)
    twinkle = 0.55 + 0.45 * Math.sin(phase * (idx.even? ? 1.0 : 2.0) + idx * 1.3)
    circle(base_r).colored(PALETTE[:star]).opacity(twinkle).move(right: sx, down: sy)
  end.reduce(Asobi.nothing, :+)

  # Quiet slender crescent sliver tucked upper-left.
  moon = Studio::Geometry.crescent_moon(18.0)
           .colored(PALETTE[:moon])
           .opacity(0.92)
           .rotate(-18.0)
           .move(right: -116.0, down: -128.0)

  sky + stars + moon
end

def build_distant_ridge_and_beacons(phase)
  ridge_fn = lambda do |x|
    MB.wave_y(x, base_y: -58.0, phase: phase * 1.0 + 0.4, amp: 11.0, freq: 1.0,
                 tilt: -14.0, secondary_amp: 5.0, secondary_freq: 2.0)
  end

  ridge = MB.terrain_ribbon(
    base_y:        -58.0,
    color:         PALETTE[:far_ridge],
    y_fn:          ridge_fn,
    crest_color:   PALETTE[:far_crest],
    crest_width:   1.3,
    crest_opacity: 0.55
  )

  # Distant lift towers with warm pulsing amber beacons echoing plate 140.
  beacons = [
    [-78.0, 26.0, 0.0],
    [12.0, 32.0, 1.8],
    [94.0, 24.0, 3.6]
  ].map do |tx, th, off|
    ty = ridge_fn.call(tx) + 4.0
    pulse = 0.72 + 0.28 * Math.sin(phase * 2.0 + off)
    shaft = Studio::Geometry.world_path([[tx, ty], [tx, ty - th]], smooth: false, closed: false)
              .outlined(PALETTE[:tower], width: 2.0)
    arm = Studio::Geometry.world_path([[tx - 7.0, ty - th + 2.0], [tx + 7.0, ty - th + 2.0]],
                                      smooth: false, closed: false)
            .outlined(PALETTE[:tower], width: 1.8)
    halo_outer = circle(13.0 * pulse).colored(PALETTE[:beacon_halo]).opacity(0.18)
                   .move(right: tx, down: ty - th)
    halo_inner = circle(6.5 * pulse).colored(PALETTE[:beacon_halo]).opacity(0.36)
                   .move(right: tx, down: ty - th)
    core = circle(2.4).colored(PALETTE[:beacon_core]).move(right: tx, down: ty - th)
    shaft + arm + halo_outer + halo_inner + core
  end.reduce(Asobi.nothing, :+)

  ridge + beacons
end

def build_snow_waves(phase)
  PALETTE[:snow_bands].each_with_index.map do |spec, idx|
    MB.terrain_ribbon(
      base_y:        spec[:base_y],
      color:         spec[:color],
      y_fn:          ->(x) { band_y(x, spec, phase, idx) },
      crest_color:   spec[:crest],
      crest_width:   1.6,
      crest_opacity: 0.78
    )
  end.reduce(Asobi.nothing, :+)
end

# Smooth central S-curve corridor winding from behind the ridge through the glade.
def skier_corridor_point(v, phase)
  x = Math.sin(v * TAU * 1.15 + 0.65) * (16.0 + v * 36.0) + Math.sin(phase + v * 3.0) * 3.0
  y = -40.0 + v * 232.0
  [x, y]
end

def build_far_pines(phase)
  specs = [
    [-148.0, -34.0, 46.0, 0.2],
    [-112.0, -28.0, 52.0, 1.4],
    [-44.0, -36.0, 38.0, 2.3],
    [48.0, -34.0, 40.0, 0.9],
    [116.0, -26.0, 50.0, 2.8],
    [152.0, -30.0, 44.0, 1.9]
  ]

  specs.map do |px, py_base, ph, off|
    py = py_base + Math.sin(phase + off) * 2.5
    sway = Math.sin(phase + off) * 6.5
    MB.swaying_pine(
      x:           px,
      y:           py,
      height:      ph,
      width:       ph * 0.36,
      color:       PALETTE[:pine_far],
      trunk_color: PALETTE[:pine_trunk],
      sway:,
      tiers:       4,
      opacity:     0.86
    )
  end.reduce(Asobi.nothing, :+)
end

def build_hero_pines(phase)
  # Framed around an open center skiing corridor so the skier weaves cleanly between trunks.
  specs = [
    { x: -124.0, y: 24.0,  h: 92.0,  w: 28.0, off: 0.3 },
    { x: -78.0,  y: 72.0,  h: 108.0, w: 32.0, off: 1.7 },
    { x: 118.0,  y: 30.0,  h: 94.0,  w: 29.0, off: 2.6 },
    { x: 76.0,   y: 88.0,  h: 112.0, w: 34.0, off: 0.9 },
    { x: -116.0, y: 142.0, h: 114.0, w: 35.0, off: 3.1 },
    { x: 142.0,  y: 146.0, h: 114.0, w: 34.0, off: 4.0 }
  ]

  specs.map do |sp|
    trunk_sway = Math.sin(phase + sp[:off]) * 14.0
    py = sp[:y] + Math.sin(phase + sp[:off] * 0.6) * 2.2
    MB.swaying_pine(
      x:           sp[:x],
      y:           py,
      height:      sp[:h],
      width:       sp[:w],
      color:       PALETTE[:pine_mid],
      trunk_color: PALETTE[:pine_trunk],
      sway:        trunk_sway,
      tiers:       5,
      trunk_ratio: 0.28
    )
  end.reduce(Asobi.nothing, :+)
end

def build_solo_skier_and_wake(t, phase)
  # Two staggered glade passes at half-loop separation keep the forest alive on every frame.
  wakes = []
  skiers = []

  2.times do |idx|
    u = (t + idx * 0.54) % 1.0
    v_head = -0.04 + u * 1.12
    v_start = [v_head - 0.38, -0.02].max

    if v_head > 0.02
      segs = 32
      pts = Array.new(segs + 1) do |j|
        frac = Float(j) / segs
        v = v_start + (v_head - v_start) * frac
        skier_corridor_point(Studio::Ease.clamp(v, 0.0, 1.06), phase)
      end
      end_hw = 4.6 * (0.48 + Studio::Ease.clamp(v_head, 0.0, 1.0) * 0.55)
      opal_ramp = %w[#eaffba #8ff5da #74e4ff #a09cff #f08ce0 #ffad82]

      outer = MB.gradient_ribbon(
        pts,
        colors:        opal_ramp,
        start_hw:      0.9,
        end_hw:,
        phase_u:       t * 1.0 + idx * 0.5,
        cycles:        1.25,
        start_opacity: 0.0,
        end_opacity:   0.92,
        segments:      32
      )
      core = Studio::Geometry.world_path(pts, smooth: false, closed: false)
               .outlined("#f6ffd6", width: 1.0)
               .opacity(0.38)
      wakes << (outer + core)
    end

    next unless v_head.between?(0.02, 1.04)

    sx, sy = skier_corridor_point(v_head, phase)
    nx, ny = skier_corridor_point(v_head + 0.02, phase)
    dx = nx - sx
    dy = ny - sy
    sc = 0.44 + v_head * 0.72
    facing = dx >= 0 ? 1.0 : -1.0
    tilt = Studio::Ease.clamp((dx / [dy.abs, 0.1].max) * 16.0, -22.0, 22.0)

    sh = ellipse(14.0 * sc, 4.0 * sc)
           .colored(PALETTE[:shadow])
           .opacity(0.32)
           .move(right: sx + 8.0 * sc, down: sy + 3.0 * sc)

    jacket = idx.zero? ? PALETTE[:skier_jacket] : "#66e8d4"
    helmet = idx.zero? ? PALETTE[:skier_helmet] : "#fff4cf"
    figure = MB.skier_silhouette(
      x:         sx,
      y:         sy,
      jacket:,
      pants:     PALETTE[:skier_pants],
      helmet:,
      ski_color: PALETTE[:skier_skis],
      scale:     sc,
      tilt:,
      facing:,
      goggles:   "#ffd166"
    )
    skiers << (sh + figure)
  end

  wakes.reduce(Asobi.nothing, :+) + skiers.reduce(Asobi.nothing, :+)
end

def build_foreground_frame_pines(phase)
  # Partial extreme-edge silhouettes framing depth without obstructing the skier.
  left_sway = Math.sin(phase + 0.8) * 12.0
  right_sway = Math.sin(phase + 2.4) * -12.0

  left_p = MB.swaying_pine(
    x: -176.0, y: 196.0, height: 175.0, width: 52.0,
    color: PALETTE[:pine_fore], trunk_color: PALETTE[:pine_fore],
    sway: left_sway, tiers: 5, trunk_ratio: 0.34
  )
  right_p = MB.swaying_pine(
    x: 176.0, y: 202.0, height: 182.0, width: 54.0,
    color: PALETTE[:pine_fore], trunk_color: PALETTE[:pine_fore],
    sway: right_sway, tiers: 5, trunk_ratio: 0.34
  )

  left_p + right_p
end

Studio.sketch(
  preset:   :square,
  on:       "#1d1f4c",
  seed:     SEED,
  controls: false
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    phase = t * TAU

    Studio.compose(
      build_sky_stars_and_moon(phase),
      build_distant_ridge_and_beacons(phase),
      build_snow_waves(phase),
      build_far_pines(phase),
      build_solo_skier_and_wake(t, phase),
      build_hero_pines(phase),
      build_foreground_frame_pines(phase)
    )
  end
end
