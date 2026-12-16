# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 6801
LOOP_SECONDS = 5.6
FPS          = 30
TOTAL_FRAMES = (LOOP_SECONDS * FPS).round

# Duck placement: shifted slightly right so angry noise lines have room on the left.
DUCK_X = 24.0
DUCK_Y = 8.0

# Watercolor pigment palette tuned for :wet_on_wet multiply glazing on rough cream stock (#F1E9D8).
DUCK_YELLOW   = "#FFC422"
DUCK_SHADE    = "#F0AE12"
BEAK_ORANGE   = "#F78223"
BEAK_DEEP     = "#DE6416"
MOUTH_DARK    = "#5E1515"
EYE_CHARCOAL  = "#1A1A1A"
NOISE_CRIMSON = "#C93227"
NOISE_ORANGE  = "#E85D1A"
WATER_WASH    = "#8AB8D4"
WATER_DARK    = "#5B8CAE"
WATER_LIGHT   = "#85AFCB"

BEAK_HINGE = [-52.0, -34.0].freeze

# Samples a closed contour from chained cubic Bezier segments `[p0, p1, p2, p3]`.
def sample_closed_beziers(segments, steps_per_segment: 14)
  segments.flat_map do |p0, p1, p2, p3|
    Studio::Geometry.cubic_bezier(p0, p1, p2, p3, steps: steps_per_segment)[0...-1]
  end
end

# Duck body silhouette (chest, plump belly, upturned tail tip, back saddle, neck).
BODY_POINTS = sample_closed_beziers(
  [
    [[-46.0, -14.0], [-74.0, 2.0], [-76.0, 52.0], [-42.0, 74.0]],
    [[-42.0, 74.0], [-4.0, 96.0], [64.0, 90.0], [88.0, 48.0]],
    [[88.0, 48.0], [100.0, 28.0], [100.0, 4.0], [96.0, -16.0]],
    [[96.0, -16.0], [72.0, 4.0], [42.0, 8.0], [22.0, -14.0]],
    [[22.0, -14.0], [4.0, -24.0], [-28.0, -24.0], [-46.0, -14.0]]
  ],
  steps_per_segment: 14
).freeze

# Warm ochre underbelly shading crescent for soft painted volume.
BELLY_SHADE_POINTS = sample_closed_beziers(
  [
    [[-56.0, 44.0], [-40.0, 86.0], [48.0, 92.0], [84.0, 48.0]],
    [[84.0, 48.0], [56.0, 76.0], [-24.0, 74.0], [-56.0, 44.0]]
  ],
  steps_per_segment: 12
).freeze

# Sweeping orange teardrop wing matching the sibling profile.
WING_POINTS = sample_closed_beziers(
  [
    [[-34.0, 32.0], [-36.0, 4.0], [2.0, -2.0], [26.0, 14.0]],
    [[26.0, 14.0], [42.0, 24.0], [58.0, 24.0], [70.0, 16.0]],
    [[70.0, 16.0], [68.0, 48.0], [34.0, 68.0], [-2.0, 64.0]],
    [[-2.0, 64.0], [-24.0, 62.0], [-32.0, 48.0], [-34.0, 32.0]]
  ],
  steps_per_segment: 12
).freeze

# Closed/upper beak silhouette extending left from the face.
UPPER_BEAK_POINTS = sample_closed_beziers(
  [
    [[-50.0, -44.0], [-64.0, -40.0], [-78.0, -40.0], [-92.0, -37.0]],
    [[-92.0, -37.0], [-94.0, -31.0], [-82.0, -27.0], [-50.0, -29.0]],
    [[-50.0, -29.0], [-48.0, -34.0], [-48.0, -40.0], [-50.0, -44.0]]
  ],
  steps_per_segment: 8
).freeze

# Lower beak jaw (nestled seamlessly inside the bill at rest, pivots open when angry).
LOWER_BEAK_POINTS = sample_closed_beziers(
  [
    [[-50.0, -33.0], [-72.0, -33.0], [-86.0, -32.0], [-88.0, -28.0]],
    [[-88.0, -28.0], [-82.0, -22.0], [-66.0, -22.0], [-50.0, -24.0]],
    [[-50.0, -24.0], [-48.0, -27.0], [-48.0, -30.0], [-50.0, -33.0]]
  ],
  steps_per_segment: 8
).freeze

# Closed single-piece beak for ultra-clean silhouette during the deadpan hold.
CLOSED_BEAK_POINTS = sample_closed_beziers(
  [
    [[-50.0, -44.0], [-64.0, -40.0], [-80.0, -40.0], [-92.0, -37.0]],
    [[-92.0, -37.0], [-93.0, -27.0], [-78.0, -22.0], [-50.0, -24.0]],
    [[-50.0, -24.0], [-47.0, -30.0], [-47.0, -38.0], [-50.0, -44.0]]
  ],
  steps_per_segment: 10
).freeze

STATIC_BODY = Studio::Geometry.world_path(BODY_POINTS, smooth: false, closed: true).colored(DUCK_YELLOW)
STATIC_BELLY_SHADE = Studio::Geometry.world_path(BELLY_SHADE_POINTS, smooth: false, closed: true).colored(DUCK_SHADE)
STATIC_HEAD = ellipse(46.0, 44.0).colored(DUCK_YELLOW).move(left: 16.0, up: 46.0)
STATIC_WING = Studio::Geometry.world_path(WING_POINTS, smooth: false, closed: true).colored(BEAK_ORANGE)
STATIC_CLOSED_BEAK = Studio::Geometry.world_path(CLOSED_BEAK_POINTS, smooth: false, closed: true).colored(BEAK_ORANGE)

def build_water_wash_and_ripples(t, anger, jitter_state)
  theta = Studio::Ease::TAU * t
  sway = 2.5 * Math.sin(theta)
  ripple_boost = anger * (jitter_state.even? ? 6.0 : -4.0)

  # Soft translucent cerulean watercolor puddle so wet-on-wet pooling forms a real tide-line.
  outer_puddle = ellipse(146.0 + ripple_boost * 0.5, 28.0)
                 .colored(WATER_WASH).opacity(0.28).move(right: 12.0 + sway * 0.6, down: 102.0)
  inner_puddle = ellipse(104.0, 17.0)
                 .colored(WATER_LIGHT).opacity(0.22).move(right: 14.0 - sway * 0.5, down: 99.0)

  primary = Studio::Geometry.world_path(
    [[-92.0 + sway - ripple_boost * 0.4, 98.0], [116.0 + sway + ripple_boost * 0.4, 98.0]]
  ).stroke(WATER_DARK, width: 5.2)

  left_dash = Studio::Geometry.world_path(
    [[-72.0 - sway, 111.0], [-14.0 - sway, 111.0]]
  ).stroke(WATER_LIGHT, width: 4.6)

  right_dash = Studio::Geometry.world_path(
    [[14.0 - sway, 111.0], [92.0 - sway, 111.0]]
  ).stroke(WATER_LIGHT, width: 4.6)

  Studio.compose(outer_puddle, inner_puddle, primary, left_dash, right_dash)
end

def build_beak(anger)
  return STATIC_CLOSED_BEAK if anger <= 0.02

  upper_pts = Studio::Geometry.rotate_points(UPPER_BEAK_POINTS, 22.0 * anger, pivot: BEAK_HINGE)
  lower_pts = Studio::Geometry.rotate_points(LOWER_BEAK_POINTS, -26.0 * anger, pivot: BEAK_HINGE)

  mouth_pts = [
    BEAK_HINGE,
    Studio::Geometry.rotate_point([-84.0, -34.0], 17.0 * anger, pivot: BEAK_HINGE),
    Studio::Geometry.rotate_point([-78.0, -30.0], -20.0 * anger, pivot: BEAK_HINGE)
  ]

  mouth = Studio::Geometry.world_path(mouth_pts, smooth: false, closed: true).colored(MOUTH_DARK)
  lower = Studio::Geometry.world_path(lower_pts, smooth: false, closed: true).colored(BEAK_DEEP)
  upper = Studio::Geometry.world_path(upper_pts, smooth: false, closed: true).colored(BEAK_ORANGE)

  Studio.compose(mouth, lower, upper)
end

def build_eye_and_brow(blink, anger)
  eye_x = -38.0
  eye_y = -52.0

  # Calm blink squashes the eye vertically for a brief deadpan moment.
  eye_ry = Studio::Ease.lerp(8.0, 2.0, blink)
  eye = ellipse(8.0, eye_ry).colored(EYE_CHARCOAL).move(right: eye_x, down: eye_y)

  return eye if anger <= 0.05

  # Yellow eyelid wedge masks the upper-left corner of the eye to narrow the gaze,
  # topped by a bold angled charcoal brow that stays legible through wet-on-wet bloom.
  lid_drop = Studio::Ease.lerp(-14.0, -6.5, anger)
  brow_y = Studio::Ease.lerp(-66.0, -60.5, anger)

  lid_mask = rect(22.0, 10.0).colored(DUCK_YELLOW).rotate(-22.0).move(right: eye_x + 1.0, down: eye_y + lid_drop)
  brow = Studio::Geometry.world_path(
    [[eye_x - 10.0, brow_y + 4.5], [eye_x + 11.0, brow_y - 4.0]]
  ).stroke(EYE_CHARCOAL, width: 5.8)

  Studio.compose(eye, lid_mask, brow)
end

def build_noise_lines(anger, jitter_state)
  return nothing if anger <= 0.15

  # Stepped comic energy: bursts extend/pulse across 4 discrete 2-frame states.
  reach = 0.78 + 0.22 * anger + (jitter_state.even? ? 0.06 : -0.04)
  shift_y = [0.0, -2.5, 2.0, -1.5][jitter_state]
  origin_x = -82.0
  origin_y = -32.0 + shift_y

  # Translucent crimson-orange wet-bleed wash behind the shout bolts.
  bleed_core = ellipse(34.0 * reach, 42.0 * reach)
               .colored(NOISE_ORANGE).opacity(0.20 * anger)
               .move(right: origin_x - 36.0 * reach, down: origin_y + 2.0)
  bleed_edge = ellipse(26.0 * reach, 34.0 * reach)
               .colored(NOISE_CRIMSON).opacity(0.16 * anger)
               .move(right: origin_x - 42.0 * reach, down: origin_y - 6.0)

  # Upper zigzag squawk bolt
  bolt_top = Studio::Geometry.world_path(
    [
      [origin_x - 10.0, origin_y - 12.0],
      [origin_x - 28.0 * reach, origin_y - 24.0 * reach],
      [origin_x - 36.0 * reach, origin_y - 16.0 * reach],
      [origin_x - 56.0 * reach, origin_y - 34.0 * reach]
    ]
  ).stroke(NOISE_CRIMSON, width: 5.8)

  # Middle fiery straight-spike shout ray
  ray_mid = Studio::Geometry.world_path(
    [
      [origin_x - 14.0, origin_y + 2.0],
      [origin_x - 58.0 * reach, origin_y + 4.0]
    ]
  ).stroke(NOISE_ORANGE, width: 5.8)

  # Lower diagonal squawk burst
  bolt_low = Studio::Geometry.world_path(
    [
      [origin_x - 10.0, origin_y + 16.0],
      [origin_x - 30.0 * reach, origin_y + 24.0 * reach],
      [origin_x - 36.0 * reach, origin_y + 34.0 * reach],
      [origin_x - 52.0 * reach, origin_y + 42.0 * reach]
    ]
  ).stroke(NOISE_CRIMSON, width: 5.8)

  # Comic exclamation / fury spark above the shout
  spark_x = origin_x - 22.0
  spark_y = origin_y - 46.0 - (jitter_state.odd? ? 4.0 : 0.0)
  spark = Studio.compose(
    Studio::Geometry.world_path([[spark_x, spark_y - 14.0], [spark_x + 4.0, spark_y - 2.0]])
      .stroke(NOISE_ORANGE, width: 5.8),
    circle(3.8).colored(NOISE_CRIMSON).move(right: spark_x + 5.0, down: spark_y + 8.0)
  )

  Studio.compose(bleed_core, bleed_edge, bolt_top, ray_mid, bolt_low, spark)
end

def build_frame(t)
  sec = t * LOOP_SECONDS
  theta = Studio::Ease::TAU * t

  # Gentle calm water float across the full loop.
  bob_y = 1.6 * Math.sin(theta)

  # One brief deadpan blink halfway through the long calm hold.
  blink = Studio::Ease.window(sec, start_s: 1.75, in_s: 0.08, hold_s: 0.06, out_s: 0.09, ease_in: :in_out_sine)

  # Long 3.7s delay, then sudden angry outburst with snappy snap-back.
  anger = Studio::Ease.window(
    sec,
    start_s:  3.70,
    in_s:     0.10,
    hold_s:   0.90,
    out_s:    0.15,
    ease_in:  :out_cubic,
    ease_out: :in_cubic
  )

  jitter_state = Studio::Ease.stepped_state(t, total_frames: TOTAL_FRAMES, hold_frames: 2, states: 4)
  shake_x = anger * [-3.2, 2.8, -2.4, 3.0][jitter_state]
  shake_y = anger * [-1.8, 2.0, 1.5, -2.0][jitter_state]
  lean_deg = -4.5 * anger

  duck = Studio.compose(
    STATIC_BODY,
    STATIC_BELLY_SHADE,
    STATIC_HEAD,
    STATIC_WING,
    build_beak(anger),
    build_eye_and_brow(blink, anger)
  ).rotate(lean_deg).move(right: DUCK_X + shake_x, down: DUCK_Y + bob_y + shake_y)

  noise = build_noise_lines(anger, jitter_state).move(right: DUCK_X, down: DUCK_Y + bob_y)
  water = build_water_wash_and_ripples(t, anger, jitter_state)

  Studio.compose(water, duck, noise)
end

Studio.sketch(
  preset:        :square,
  fps:           FPS,
  seed:          SEED,
  controls:      false,
  canvas_effect: :wet_on_wet
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) { |_pic, t| build_frame(t) }
end
