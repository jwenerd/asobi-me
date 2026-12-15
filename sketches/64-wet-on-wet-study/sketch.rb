# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 6401
LOOP_SECONDS = 6.0

SKY_INDIGO   = "#3D4C7A"
SKY_PLUM     = "#7E547A"
SKY_CORAL    = "#D46D74"
SKY_APRICOT  = "#E8A65C"
MOON_BUTTER  = "#F7E39C"
CLOUD_ROSE   = "#E28D8C"
CLOUD_PLUM   = "#95698B"
RIDGE_FAR    = "#6B6B8D"
RIDGE_NEAR   = "#434C6E"
LAKE_TEAL    = "#486A84"
LAKE_DEEP    = "#354B6B"

def build_sky_washes(t)
  theta = Studio::Ease::TAU * t
  band_a = ellipse(450, 132).colored(SKY_INDIGO).opacity(0.46).move(right: -8, down: -136 + 3 * Math.sin(theta))
  band_b = ellipse(460, 120).colored(SKY_PLUM).opacity(0.42).move(right: 12, down: -72)
  band_c = ellipse(450, 112).colored(SKY_CORAL).opacity(0.44).move(right: -10, down: -18 + 3 * Math.cos(theta))
  band_d = ellipse(440, 98).colored(SKY_APRICOT).opacity(0.42).move(right: 6, down: 24)

  Studio.compose(band_a, band_b, band_c, band_d)
end

def build_moon_and_clouds(t)
  theta = Studio::Ease::TAU * t
  breath = Math.sin(theta)

  moon_y = -94.0 + 3.5 * breath
  halo = circle(42.0 + 4.0 * breath).colored(SKY_APRICOT).opacity(0.24).move(right: 62, down: moon_y)
  moon = circle(23.0).colored(MOON_BUTTER).opacity(0.92).move(right: 62, down: moon_y)

  # Seamless horizontal cloud wraps across [-260, 260] (span = 520)
  span = 520.0
  clouds = [
    { x0: -90.0, y: -106.0, w: 72.0, h: 19.0, color: CLOUD_PLUM, op: 0.42, dir: 1.0 },
    { x0: 150.0, y: -56.0, w: 84.0, h: 22.0, color: CLOUD_ROSE, op: 0.46, dir: 1.0 },
    { x0: -190.0, y: -38.0, w: 66.0, h: 18.0, color: SKY_APRICOT, op: 0.36, dir: 1.0 }
  ].flat_map do |cl|
    x = ((cl[:x0] + 260.0 + t * span * cl[:dir]) % span) - 260.0
    puff_a = ellipse(cl[:w], cl[:h]).colored(cl[:color]).opacity(cl[:op]).move(right: x, down: cl[:y])
    puff_b = ellipse(cl[:w] * 0.65, cl[:h] * 0.85).colored(cl[:color]).opacity(cl[:op] * 0.85)
               .move(right: x - cl[:w] * 0.32, down: cl[:y] + 4.0)
    puff_c = ellipse(cl[:w] * 0.55, cl[:h] * 0.78).colored(cl[:color]).opacity(cl[:op] * 0.80)
               .move(right: x + cl[:w] * 0.36, down: cl[:y] + 3.0)
    [puff_a, puff_b, puff_c]
  end

  Studio.compose(halo, moon, *clouds)
end

def build_mountains
  far = Studio::Geometry.world_path(
    [
      [-200, 60], [-200, 14], [-145, -14], [-86, 12], [-22, -24],
      [44, 6], [108, -18], [168, 8], [200, 0], [200, 60]
    ],
    smooth: true,
    closed: true
  ).colored(RIDGE_FAR).opacity(0.60)

  near = Studio::Geometry.world_path(
    [
      [-200, 66], [-200, 30], [-132, 6], [-58, 32], [12, 2],
      [88, 28], [156, 8], [200, 26], [200, 66]
    ],
    smooth: true,
    closed: true
  ).colored(RIDGE_NEAR).opacity(0.72)

  Studio.compose(far, near)
end

def build_lake_and_reflections(t)
  theta = Studio::Ease::TAU * t
  lake_base = ellipse(470, 165).colored(LAKE_TEAL).opacity(0.48).move(down: 118)
  lake_band = ellipse(440, 126).colored(LAKE_DEEP).opacity(0.38).move(right: -12, down: 148)

  ribbons = (0..6).map do |idx|
    u = idx / 6.0
    y = 66.0 + idx * 14.5
    w = 56.0 - idx * 5.0 + 6.0 * Math.sin(theta * 2.0 + idx * 0.9)
    dx = 62.0 + 7.5 * Math.sin(theta + idx * 1.1)
    color = idx.even? ? MOON_BUTTER : SKY_CORAL
    Studio::Geometry.pill(w, 6.5 - u * 1.5).colored(color).opacity(0.48 - u * 0.22).move(right: dx, down: y)
  end

  Studio.compose(lake_base, lake_band, *ribbons)
end

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :wet_on_wet
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(
      build_sky_washes(t),
      build_moon_and_clouds(t),
      build_mountains,
      build_lake_and_reflections(t)
    )
  end
end
