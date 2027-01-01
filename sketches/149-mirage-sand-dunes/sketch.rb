# frozen_string_literal: true

require_relative "../../series/mirage-basin/shared"

# 149 — Mirage Sand Dunes (Mirage Divide companion sketch)
# Great Sand Dunes under an early frost below the jagged Sangre de Cristo range.
# Surreal twist: a flat pastel lenticular cloud hovers impossibly low inside the
# valley trough, casting a drifting violet shadow UP the sunlit frosted dune face.

MB = Series::MirageBasin

SEED         = 150_003
LOOP_SECONDS = MB::LOOP_SECONDS
TAU          = MB::TAU

SKY_COLORS = %w[#9ec0ff #cabcf4 #ffd6c4 #ffb898].freeze

SUN_RINGS = [
  { radius: 58.0, color: "#fff0d1", opacity: 0.14, wobble_amp: 1.5 },
  { radius: 38.0, color: "#fff5dc", opacity: 0.30, wobble_amp: 1.0 }
].freeze

PALETTE = {
  peak_far: "#633a85",
  peak_mid: "#4e2e75",
  peak_rim: "#fff4d4",
  dune_lit_a: "#fff4d4",
  dune_lit_b: "#ffb1a1",
  dune_lit_c: "#ff9575",
  dune_shd_a: "#b8d2ff",
  dune_shd_b: "#9ae8ce",
  dune_shd_c: "#785ec0",
  frost_rim: "#fffbef",
  cloud_low: "#fff0e6",
  cloud_shadow: "#493f8a",
  cloud_sky: "#ffffff"
}.freeze

def build_sky_and_peaks(t, phase)
  sky = MB.sky_bands(SKY_COLORS, top_y: -184.0, bottom_y: 12.0, strips: 32)
  sun = MB.wobbly_sun(
    cx:         -96.0,
    cy:         -108.0,
    radius:     20.0,
    core_color: "#fff5dc",
    t:,
    ring_specs: SUN_RINGS,
    wobble_amp: 0.42,
    lobes:      5,
    steps:      72
  )

  drift = Math.sin(phase) * 14.0
  c1 = MB.cloud_wisp(cx: 92.0 - drift, cy: -136.0, width: 92.0, height: 8.5,
                     color: PALETTE[:cloud_sky], opacity: 0.45)

  # Jagged Sangre de Cristo skyline
  sangre_pts = [
    [-204, -18], [-164, -52], [-134, -36], [-98, -74], [-68, -48],
    [-34, -84], [4, -56], [42, -92], [78, -58], [116, -78],
    [152, -46], [182, -62], [204, -30], [204, 40], [-204, 40]
  ]
  sangre = Studio::Geometry.world_path(sangre_pts, smooth: false, closed: true)
             .colored(PALETTE[:peak_far])

  rim_pts = sangre_pts[0..12].map { |x, y| [x, y + Math.sin(phase + x * 0.03) * 0.9] }
  rim = Studio::Geometry.world_path(rim_pts, smooth: false, closed: false)
          .outlined(PALETTE[:peak_rim], width: 1.5)
          .opacity(0.84)

  # Subtle shaded alpine facet ribs inside the Sangre de Cristo skyline
  facet_specs = [[-98, -74, -68, 40], [-34, -84, 4, 40], [42, -92, 78, 40], [116, -78, 152, 40]]
  ridge_facets = facet_specs.map do |ax, ay, bx, by|
    Studio::Geometry.world_path([[ax, ay], [bx, by], [ax + 24, by]], smooth: false, closed: true)
      .colored(PALETTE[:peak_mid]).opacity(0.55)
  end.reduce(Asobi.nothing, :+)

  Studio.compose(sky, sun, c1, sangre, ridge_facets, rim)
end

# Builds a sculptural two-tone S-curve frosted dune body divided along a sweeping crest.
def build_dune(top_fn:, lit_color:, shd_color:, split_x:, crest_color: PALETTE[:frost_rim], steps: 48)
  top_pts = Array.new(steps + 1) do |idx|
    x = -204.0 + 408.0 * (Float(idx) / steps)
    [x, Float(top_fn.call(x))]
  end

  base_body = Studio::Geometry.world_path(top_pts + [[204.0, 214.0], [-204.0, 214.0]],
                                          smooth: false, closed: true).colored(shd_color)

  # Sunlit face to the right of the sweeping ridge split curve
  lit_pts = top_pts.select { |x, _| x >= split_x }
  split_y = Float(top_fn.call(split_x))
  ridge_curve = Array.new(12) do |idx|
    u = Float(idx) / 11.0
    rx = split_x - Math.sin(u * Math::PI * 0.9) * 32.0 + u * 26.0
    ry = split_y + u * (214.0 - split_y)
    [rx, ry]
  end
  lit_poly = [[split_x, split_y]] + lit_pts + [[204.0, 214.0]] + ridge_curve.reverse
  lit_face = Studio::Geometry.world_path(lit_poly, smooth: false, closed: true).colored(lit_color)

  frost = Studio::Geometry.world_path(top_pts, smooth: false, closed: false)
            .outlined(crest_color, width: 1.9)
            .opacity(0.88)

  Studio.compose(base_body, lit_face, frost)
end

def build_dunes_and_mirage_cloud(phase)
  # Back dune sweep
  back_fn = lambda do |x|
    u = (Float(x) + 204.0) / 408.0
    -2.0 + Math.sin(u * TAU * 1.15 + 0.4 + phase * 0.5 * 0.0) * 18.0 +
      Math.cos(u * TAU * 0.65 + phase) * 5.0
  end
  back_dune = build_dune(top_fn: back_fn, lit_color: PALETTE[:dune_lit_c],
                         shd_color: PALETTE[:dune_shd_c], split_x: -24.0 + Math.sin(phase) * 4.0)

  # Mid-left dune sweeping gracefully downward
  mid_left_fn = lambda do |x|
    u = (Float(x) + 204.0) / 408.0
    38.0 + Math.sin(u * TAU * 1.0 - 0.8 + phase) * 20.0 + (u - 0.35) * 38.0
  end
  mid_left = build_dune(top_fn: mid_left_fn, lit_color: PALETTE[:dune_lit_b],
                        shd_color: PALETTE[:dune_shd_a], split_x: 16.0 - Math.sin(phase) * 5.0)

  # Offbeat twist: soft 2-lobe flat lenticular cloud hovering inside the valley trough
  cloud_x = 12.0 + Math.sin(phase) * 20.0
  cloud_y = 66.0 + Math.cos(phase) * 3.5
  low_cloud = MB.cloud_wisp(cx: cloud_x, cy: cloud_y, width: 132.0, height: 14.0,
                            color: PALETTE[:cloud_low], opacity: 0.82)
  low_cloud_hi = MB.cloud_wisp(cx: cloud_x - 10.0, cy: cloud_y - 5.5, width: 78.0, height: 8.5,
                               color: "#ffffff", opacity: 0.68)

  # Foreground grand frosted S-curve dune crest
  fg_fn = lambda do |x|
    u = (Float(x) + 204.0) / 408.0
    110.0 - Math.sin(u * TAU * 0.95 + 0.35) * 28.0 + Math.sin(u * TAU * 1.5 - phase) * 6.5
  end
  fg_dune = build_dune(top_fn: fg_fn, lit_color: PALETTE[:dune_lit_a],
                       shd_color: PALETTE[:dune_shd_b], split_x: -44.0 + Math.sin(phase) * 3.0)

  # Offbeat twist: violet cloud shadow linked softly from low_cloud creeping UP the
  # sunlit foreground dune face while staying cleanly above the purple bottom lip.
  shadow_climb = 14.0 - Math.sin(phase) * 9.0
  shadow_cy = [fg_fn.call(cloud_x) + shadow_climb + 10.0, 146.0].min
  shadow_tether = Studio::Geometry.world_path([
    [cloud_x - 36.0, cloud_y + 4.0],
    [cloud_x + 36.0, cloud_y + 4.0],
    [cloud_x + 48.0, shadow_cy],
    [cloud_x - 28.0, shadow_cy]
  ], smooth: false, closed: true).colored(PALETTE[:dune_shd_c]).opacity(0.11)
  up_shadow = ellipse(92.0, 20.0)
                .colored(PALETTE[:dune_shd_c])
                .opacity(0.32)
                .rotate(-8.0)
                .move(right: cloud_x + 8.0, down: shadow_cy)

  # Extreme lower shadow dune lip for clean borderless bleed
  lip_fn = lambda do |x|
    MB.wave_y(x, base_y: 164.0, phase: -phase + 1.2, amp: 7.5, freq: 1.0, tilt: 14.0)
  end
  lip = MB.terrain_ribbon(base_y: 164.0, color: PALETTE[:dune_shd_c], y_fn: lip_fn,
                          crest_color: PALETTE[:dune_lit_a], crest_width: 2.0)

  Studio.compose(back_dune, mid_left, low_cloud, low_cloud_hi, fg_dune, shadow_tether, up_shadow, lip)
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
      build_sky_and_peaks(t, phase),
      build_dunes_and_mirage_cloud(phase)
    )
  end
end
