# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 7001
LOOP_SECONDS = 4.0

TWILIGHT_SKY = "#1D2D44"
MOON_COLOR   = "#F4ECD8"
HILL_BACK    = "#CFE2F3"
HILL_FRONT   = "#E5F0FA"
STROKE_BLUE  = "#8EA8C3"
COAL_COLOR   = "#222730"
CARROT_COLOR = "#E76F2E"
TWIG_COLOR   = "#5B3E2B"
SCARF_RED    = "#D94E41"
SCARF_CREAM  = "#F5E4B8"

SNOW_BODY = Studio::Materials.snow(
  color:           "#F3F8FC",
  tint:            "#CFE2F3",
  sparkle_density: 0.55,
  edge_roughness:  0.22,
  boil_fps:        4,
  seed:            701
)

SNOW_FLAKES = Studio::Materials.snow(
  color:           "#F8FBFF",
  tint:            "#DCEBF7",
  sparkle_density: 0.15,
  edge_roughness:  0.10,
  quality:         :light,
  seed:            702
)

def build_flakes(stage, t, sec)
  rng = stage.rng(:snowflakes)
  Array.new(14) do |idx|
    x0 = -165.0 + rng.rand * 330.0
    y0 = -170.0 + rng.rand * 340.0
    r = 3.0 + rng.rand * 3.5
    speed_mult = 1 + (idx % 2)
    y = ((y0 + 180.0 + t * 360.0 * speed_mult) % 360.0) - 180.0
    x = x0 + Math.sin(Studio::Ease::TAU * (t + idx * 0.13)) * 10.0
    stage.circle(cx: x, cy: y, r:, fill: SNOW_FLAKES, time: sec, opacity: 0.72)
  end
end

def build_snowman_details(wave_deg, scarf_flutter)
  coal_eye_l = circle(2.8).colored(COAL_COLOR).move(left: 8.5, up: 40.0)
  coal_eye_r = circle(2.8).colored(COAL_COLOR).move(right: 8.5, up: 40.0)
  nose = Studio::Geometry.world_path([[1.0, -33.0], [21.0, -29.5], [1.0, -26.5]], closed: true).colored(CARROT_COLOR)
  smile = (-2..2).map do |i|
    ang = (90.0 + i * 18.0) * Math::PI / 180.0
    circle(1.5).colored(COAL_COLOR).move(right: Math.cos(ang) * 9.0, down: -29.0 + Math.sin(ang) * 7.0)
  end
  buttons = [0.0, 16.0, 32.0].map do |dy|
    circle(2.6).colored(COAL_COLOR).move(down: dy)
  end

  # Left twig arm
  arm_l = Studio::Geometry.world_path([[-28.0, 2.0], [-62.0, -14.0], [-72.0, -24.0]])
            .outlined(TWIG_COLOR, width: 3.2)
  # Right waving twig arm pivoted at shoulder (-1, 1)
  arm_r = Studio::Geometry.world_path([[0.0, 0.0], [34.0, -18.0], [46.0, -32.0]])
            .outlined(TWIG_COLOR, width: 3.2)
            .rotate(wave_deg)
            .move(right: 28.0, down: 2.0)

  # Striped winter scarf wrapped around neck
  scarf_band = Studio::Geometry.pill(46.0, 11.0).colored(SCARF_RED).move(down: -14.0)
  scarf_tail = Studio::Geometry.world_path(
    [[8.0, -14.0], [24.0 + scarf_flutter * 3.0, 14.0], [12.0 + scarf_flutter * 2.0, 17.0], [0.0, -11.0]],
    closed: true
  ).colored(SCARF_RED)
  stripe_a = rect(6.0, 10.5).colored(SCARF_CREAM).move(left: 9.0, down: -14.0)
  stripe_b = rect(6.0, 10.5).colored(SCARF_CREAM).move(right: 7.0, down: -14.0)

  # Cozy knit cap
  cap_dome = Studio::Geometry.arch(40.0, 28.0).colored(SCARF_RED).rotate(-8).move(left: 2.0, up: 63.0)
  cap_brim = Studio::Geometry.pill(44.0, 9.0).colored(SCARF_CREAM).rotate(-8).move(left: 1.0, up: 53.0)
  pom = circle(6.0).colored(SCARF_CREAM).move(left: 6.0, up: 79.0)

  Studio.compose(
    arm_l, arm_r, scarf_tail, scarf_band, stripe_a, stripe_b,
    coal_eye_l, coal_eye_r, *smile, nose, *buttons, cap_dome, cap_brim, pom
  )
end

Studio.sketch(
  preset:   :square,
  on:       TWILIGHT_SKY,
  seed:     SEED,
  controls: false
) do |stage|
  moon = circle(22.0).colored(MOON_COLOR).move(left: 112.0, up: 114.0)
  moon_cut = circle(19.0).colored(TWILIGHT_SKY).move(left: 103.0, up: 118.0)

  hill_back = Studio::Geometry.world_path(
    [[-190.0, 110.0], [-70.0, 74.0], [60.0, 96.0], [190.0, 78.0], [190.0, 190.0], [-190.0, 190.0]],
    smooth: true,
    closed: true
  ).colored(HILL_BACK)
  hill_front = Studio::Geometry.world_path(
    [[-190.0, 126.0], [-30.0, 104.0], [105.0, 118.0], [190.0, 108.0], [190.0, 190.0], [-190.0, 190.0]],
    smooth: true,
    closed: true
  ).colored(HILL_FRONT)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    theta = Studio::Ease::TAU * t
    sway = Math.sin(theta) * 5.0
    wave_deg = Math.sin(theta * 2.0) * 18.0 - 8.0
    scarf_flutter = Math.sin(theta)

    snowman_body = stage.with_material(SNOW_BODY, stroke_mode: :separate, time: sec) do |g|
      g.circle(cx: 0.0, cy: 60.0, r: 46.0, stroke: STROKE_BLUE, stroke_width: 2.0)
      g.circle(cx: 0.0, cy: 8.0,  r: 33.0, stroke: STROKE_BLUE, stroke_width: 2.0)
      g.circle(cx: 0.0, cy: -34.0, r: 24.0, stroke: STROKE_BLUE, stroke_width: 2.0)
    end

    snowman = (snowman_body + build_snowman_details(wave_deg, scarf_flutter))
                .rotate(sway)
                .move(down: 26.0)

    flakes = build_flakes(stage, t, sec)
    Studio.compose(moon, moon_cut, hill_back, hill_front, *flakes, snowman)
  end
end
