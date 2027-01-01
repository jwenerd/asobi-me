# frozen_string_literal: true

require_relative "../../series/mirage-basin/shared"

# 151 — Mirage Dream Lake (Mirage Divide companion sketch)
# Blue hour inside RMNP's glacial cirque: Hallett Peak and granite spires rise
# above frozen Dream Lake. Surreal twists: mint & chartreuse snow-swirl ribbons
# orbit lazily over the ice while shoreline pines sway like underwater kelp.

MB = Series::MirageBasin

SEED         = 155_004
LOOP_SECONDS = MB::LOOP_SECONDS
TAU          = MB::TAU

SKY_COLORS  = %w[#1d1f4c #323778 #5666ba #7d8ce0].freeze
LAKE_COLORS = %w[#687ac9 #4d59a6 #323778 #231d4f].freeze

PALETTE = {
  star:        "#fff5cf",
  moon:        "#e8ffca",
  cirque_far:  "#465099",
  cirque_near: "#231d4f",
  rim_ice:     "#b8e4ff",
  swirl_mint:  "#80d8cd",
  swirl_aqua:  "#a7f0d4",
  swirl_lime:  "#d5ffbd",
  beacon_core: "#ffd166",
  beacon_halo: "#ff963b",
  pine_far:    "#3b3d82",
  pine_near:   "#161233",
  pine_trunk:  "#14102e",
  shore_snow:  "#a7f0d4",
  shore_crest: "#f2ffe0"
}.freeze

def build_sky_and_cirque(phase)
  sky = MB.sky_bands(SKY_COLORS, top_y: -184.0, bottom_y: 8.0, strips: 34)

  moon_x = -116.0
  moon_y = -130.0
  rng = ::Random.new(SEED)
  stars = []
  attempts = 0
  while stars.length < 20 && attempts < 120
    attempts += 1
    sx = rng.rand(-164.0..164.0)
    sy = rng.rand(-168.0..-82.0)
    next if Math.hypot(sx - moon_x, sy - moon_y) < 38.0

    idx = stars.length
    r = rng.rand(0.9..1.8)
    tw = 0.5 + 0.5 * Math.sin(phase * (idx.even? ? 1.0 : 2.0) + idx * 1.4)
    stars << circle(r).colored(PALETTE[:star]).opacity(tw).move(right: sx, down: sy)
  end
  stars = stars.reduce(Asobi.nothing, :+)

  moon = Studio::Geometry.crescent_moon(18.0)
           .colored(PALETTE[:moon])
           .opacity(0.94)
           .rotate(-16.0)
           .move(right: moon_x, down: moon_y)

  # Jagged Hallett Peak & Flattop Mountain cirque walls
  far_pts = [
    [-204, -52], [-152, -92], [-110, -76], [-64, -108], [-18, -72],
    [18, -94], [62, -118], [108, -78], [156, -100], [204, -64], [204, 14], [-204, 14]
  ]
  far_wall = Studio::Geometry.world_path(far_pts, smooth: false, closed: true)
               .colored(PALETTE[:cirque_far])
  far_rim = Studio::Geometry.world_path(far_pts[0..9], smooth: false, closed: false)
              .outlined(PALETTE[:rim_ice], width: 1.5).opacity(0.82)

  # Dramatic foreground granite buttress shaping the bowl of Dream Lake
  breath = Math.sin(phase) * 1.5
  hallett_pts = [
    [-204, -18], [-146, -68 - breath], [-84, -46], [-24, -18],
    [22, -26], [68, -74 + breath], [126, -86], [176, -54], [204, -36],
    [204, 18], [-204, 18]
  ]
  near_wall = Studio::Geometry.world_path(hallett_pts, smooth: false, closed: true)
                .colored(PALETTE[:cirque_near])
  near_rim = Studio::Geometry.world_path(hallett_pts[0..8], smooth: false, closed: false)
               .outlined(PALETTE[:swirl_mint], width: 1.4).opacity(0.72)

  Studio.compose(sky, stars, moon, far_wall, far_rim, near_wall, near_rim)
end

def build_frozen_lake_and_swirls(phase)
  lake = MB.sky_bands(LAKE_COLORS, top_y: 4.0, bottom_y: 204.0, strips: 26)

  # Warm amber alpine beacon anchored at the far shoreline with a soft reflection streak
  pulse = 0.65 + 0.35 * Math.sin(phase * 2.0)
  beacon_y = 14.0
  beacon_core = circle(9.0).colored(PALETTE[:beacon_halo]).opacity(0.24 * pulse).move(right: 0.0, down: beacon_y) +
                circle(3.0).colored(PALETTE[:beacon_core]).opacity(0.94).move(right: 0.0, down: beacon_y)
  shimmer = Array.new(5) do |idx|
    u = Float(idx) / 4.0
    sw = 8.0 + u * 16.0 + Math.sin(phase * 2.0 + idx) * 3.5
    MB.cloud_wisp(cx: Math.sin(phase - u * 2.0) * 3.0, cy: beacon_y + 8.0 + u * 30.0,
                  width: sw, height: 2.0, color: PALETTE[:beacon_core],
                  opacity: (0.42 - u * 0.28) * pulse)
  end.reduce(Asobi.nothing, :+)
  beacon = beacon_core + shimmer

  # Orbiting mint/aqua/chartreuse snow-swirl ribbons over the frozen ice
  swirl_specs = [
    { cx: 0.0,   cy: 92.0, rx: 132.0, ry: 42.0, color: PALETTE[:swirl_mint], w: 4.8, op: 0.44, dir: 1.0 },
    { cx: -8.0,  cy: 96.0, rx: 98.0,  ry: 31.0, color: PALETTE[:swirl_aqua], w: 3.6, op: 0.56, dir: -1.0 },
    { cx: 6.0,   cy: 90.0, rx: 64.0,  ry: 21.0, color: PALETTE[:swirl_lime], w: 2.8, op: 0.68, dir: 1.0 },
    { cx: 0.0,   cy: 94.0, rx: 34.0,  ry: 11.0, color: "#f2ffe0",            w: 2.2, op: 0.78, dir: -1.0 }
  ]

  swirls = swirl_specs.each_with_index.map do |spec, idx|
    pts = Array.new(26) do |step|
      u = Float(step) / 25.0
      ang = u * TAU * 0.72 + phase * spec[:dir] + idx * 1.4
      [spec[:cx] + Math.cos(ang) * spec[:rx], spec[:cy] + Math.sin(ang) * spec[:ry]]
    end
    Studio::Geometry.world_path(pts, smooth: true, closed: false)
      .outlined(spec[:color], width: spec[:w])
      .opacity(spec[:op])
  end.reduce(Asobi.nothing, :+)

  # Single continuous full-bleed foreground snow lip (no center seam step)
  front_lip_fn = lambda do |x|
    u = Float(x) / 204.0
    160.0 + (1.0 - u * u) * 8.0 + Math.sin(u * Math::PI * 2.0 + phase) * 3.5
  end
  front_lip = MB.terrain_ribbon(base_y: 162.0, color: PALETTE[:shore_snow], y_fn: front_lip_fn,
                                crest_color: PALETTE[:shore_crest], crest_width: 2.0)

  pines = [
    [-162.0, 146.0, 96.0, 32.0, PALETTE[:pine_near], 5.0, 0.2],
    [-132.0, 158.0, 72.0, 25.0, PALETTE[:pine_far],  4.0, 1.3],
    [-108.0, 166.0, 48.0, 18.0, PALETTE[:pine_near], 3.0, 2.5],
    [112.0,  166.0, 52.0, 19.0, PALETTE[:pine_far],  3.2, 0.8],
    [138.0,  156.0, 78.0, 26.0, PALETTE[:pine_near], 4.2, 1.9],
    [164.0,  144.0, 102.0, 34.0, PALETTE[:pine_near], 5.4, 3.0]
  ].map do |px, py, ph, pw, col, amp, off|
    MB.swaying_pine(x: px, y: py, height: ph, width: pw, color: col,
                    trunk_color: PALETTE[:pine_trunk], sway: Math.sin(phase + off) * amp, tiers: 4)
  end.reduce(Asobi.nothing, :+)

  Studio.compose(lake, beacon, swirls, front_lip, pines)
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
      build_sky_and_cirque(phase),
      build_frozen_lake_and_swirls(phase)
    )
  end
end
