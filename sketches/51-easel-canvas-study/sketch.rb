# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 5101
LOOP_SECONDS = 6.0

SKY_TOP    = "#6C7A96"
SKY_MID    = "#D98A54"
SKY_GLOW   = "#E6B373"
SUN_GOLD   = "#F2C14E"
SEA_DEEP   = "#314359"
HEADLAND_A = "#425468"
HEADLAND_B = "#283342"
FOAM_CREAM = "#EDE1CA"

def build_coastal_backdrop
  # Keep composition inside the canvas border above the 18px bottom walnut easel ledge.
  sky_top_band = rect(350, 128).colored(SKY_TOP).move(down: -114)
  sky_mid_band = rect(350, 74).colored(SKY_MID).move(down: -16)
  sky_low_band = rect(350, 44).colored(SKY_GLOW).move(down: 34)

  sea_plane = rect(350, 114).colored(SEA_DEEP).move(down: 108)

  far_headland = Studio::Geometry.world_path(
    [[-175, 56], [-110, 26], [-32, 40], [45, 56], [-175, 56]],
    closed: true
  ).colored(HEADLAND_A)

  near_headland = Studio::Geometry.world_path(
    [[175, 56], [108, 18], [34, 42], [-24, 56], [175, 56]],
    closed: true
  ).colored(HEADLAND_B)

  Studio.compose(sky_top_band, sky_mid_band, sky_low_band, sea_plane, far_headland, near_headland)
end

def build_twilight_motion(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  sun_x = -28.0 + 18.0 * Math.sin(theta)
  sun_y = -18.0 + 10.0 * Math.cos(theta)

  sun = circle(30).colored(SUN_GOLD).move(right: sun_x, down: sun_y)

  cloud = Studio::Geometry.pill(94, 18).colored("#F0D9B5").opacity(0.65)
            .move(right: 68.0 + 16.0 * Math.sin(theta), down: -84.0)

  shimmer_bars = Array.new(6) do |i|
    w = 64.0 - i * 8.0 + 10.0 * Math.sin(theta + i * 0.9)
    y = 68.0 + i * 14.0
    x = sun_x * (1.0 - i * 0.12) + 8.0 * Math.cos(theta + i)
    rect(w, 4.5).colored(i < 2 ? SUN_GOLD : FOAM_CREAM).opacity(0.75 - i * 0.08).move(right: x, down: y)
  end

  Studio.compose(sun, cloud, *shimmer_bars)
end

BACKDROP = build_coastal_backdrop

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :easel_canvas
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(BACKDROP, build_twilight_motion(t))
  end
end
