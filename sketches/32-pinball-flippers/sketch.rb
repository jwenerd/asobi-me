# frozen_string_literal: true

require_relative "../../lib/studio"

# 32 — Pinball Flippers (v2)
# Minimalist flat-color kinetic study (300x400, 15.0s seamless loop):
# a pair of arcade flippers anchored in the bottom quarter answer four
# choreographed pinball volleys with mid-swing anticipation, physically
# aligned shot angles, a Volley 1 land-and-roll beat, snappy arcade
# launch velocities, and subtle 2-frame kinetic launch stretch.

module PinballFlippers
  BG_COLOR        = "#181C24"
  RUBBER_COLOR    = "#E63946"
  CORE_COLOR      = "#F4F1EA"
  PIVOT_COLOR     = "#2B3240"
  BALL_SILVER     = "#CFD6E0"
  BALL_SHADOW     = "#94A0B2"
  BALL_SPECULAR   = "#F8FAFC"

  PAPER           = [300, 400].freeze
  LOOP_DURATION   = 15.0

  PIVOT_X         = 88.0
  PIVOT_Y         = 128.0
  FLIPPER_LEN     = 72.0
  OUTER_R_PIVOT   = 12.0
  OUTER_R_TIP     = 6.0
  CORE_R_PIVOT    = 8.0
  CORE_R_TIP      = 3.5
  PIN_R           = 3.5

  BALL_R          = 10.0
  OFFSCREEN_Y     = -220.0
  HIDE_Y          = -215.0

  REST_ANGLE      = 26.0
  FULL_PEAK_ANGLE = -28.0
  TAP_PEAK_ANGLE  = -4.0

  UP_DUR          = 0.12
  HOLD_DUR        = 0.05
  RETURN_DUR      = 0.24
  APEX_OVERSHOOT  = 2.0

  DROP_GRAVITY    = 720.0
  LAUNCH_GRAVITY  = 760.0
  JUGGLE_GRAVITY  = 620.0

  STRETCH_DUR     = 0.075
  STRETCH_X       = 0.16
  SQUASH_Y        = 0.10

  Ease = Studio::Ease
  Geom = Studio::Geometry

  module_function

  # Builds a tapered capsule centered on its pivot at `[0, 0]`, extending along
  # `+x` (side_sign = 1.0) or `-x` (side_sign = -1.0) to `length`.
  def tapered_capsule(length, r_pivot, r_tip, side_sign:, color:)
    sin_a = (r_pivot - r_tip) / length
    cos_a = Math.sqrt(1.0 - sin_a * sin_a)

    p0_top = [side_sign * r_pivot * sin_a, -r_pivot * cos_a]
    p1_top = [side_sign * (length + r_tip * sin_a), -r_tip * cos_a]
    p1_bot = [side_sign * (length + r_tip * sin_a), r_tip * cos_a]
    p0_bot = [side_sign * r_pivot * sin_a, r_pivot * cos_a]

    body = Geom.world_path([p0_top, p1_top, p1_bot, p0_bot], closed: true).colored(color)
    pivot_cap = Asobi.circle(r_pivot).colored(color)
    tip_cap = Asobi.circle(r_tip).colored(color).move(right: side_sign * length)

    Studio.compose(body, pivot_cap, tip_cap)
  end

  # Builds a static local flipper with pivot locked at `[0, 0]` for clean rotation.
  def build_flipper_art(side)
    side_sign = side == :left ? 1.0 : -1.0
    rubber = tapered_capsule(FLIPPER_LEN, OUTER_R_PIVOT, OUTER_R_TIP, side_sign:, color: RUBBER_COLOR)
    core   = tapered_capsule(FLIPPER_LEN, CORE_R_PIVOT, CORE_R_TIP, side_sign:, color: CORE_COLOR)
    pin    = Asobi.circle(PIN_R).colored(PIVOT_COLOR)

    Studio.compose(rubber, core, pin)
  end

  # Computes the exact ball center `[x, y]` tangent to the top surface of a
  # flipper at `angle_deg` and spine distance `dist` from the pivot.
  def contact_point(side, dist, angle_deg = REST_ANGLE)
    side_sign = side == :left ? 1.0 : -1.0
    r_at_d = OUTER_R_PIVOT - (OUTER_R_PIVOT - OUTER_R_TIP) * (dist / FLIPPER_LEN)
    sin_a = (OUTER_R_PIVOT - OUTER_R_TIP) / FLIPPER_LEN
    cos_a = Math.sqrt(1.0 - sin_a * sin_a)

    theta = angle_deg * Math::PI / 180.0
    local_x = dist + (r_at_d + BALL_R) * sin_a
    local_y = -(r_at_d + BALL_R) * cos_a

    rot_x = local_x * Math.cos(theta) - local_y * Math.sin(theta)
    rot_y = local_x * Math.sin(theta) + local_y * Math.cos(theta)

    [side_sign * (-PIVOT_X + rot_x), PIVOT_Y + rot_y]
  end

  # Builds the flat-color silver pinball with an exact interior shadow crescent
  # so no shading bleeds past the `BALL_R` silhouette.
  def build_ball_art
    base = Asobi.circle(BALL_R).colored(BALL_SILVER)

    steps = 22
    start_deg = -28.0
    end_deg = 148.0
    outer_pts = []
    inner_pts = []

    (0..steps).each do |idx|
      u = Float(idx) / steps
      ang = (start_deg + (end_deg - start_deg) * u) * Math::PI / 180.0
      ca = Math.cos(ang)
      sa = Math.sin(ang)

      outer_pts << [BALL_R * ca, BALL_R * sa]
      depth = 3.2 * (Math.sin(u * Math::PI)**0.85)
      r_in = BALL_R - depth
      inner_pts << [r_in * ca, r_in * sa]
    end

    crescent = Geom.world_path(outer_pts + inner_pts.reverse, closed: true).colored(BALL_SHADOW)
    specular = Asobi.circle(2.7).colored(BALL_SPECULAR).move(left: 3.1, up: 3.1)

    Studio.compose(base, crescent, specular)
  end

  # Exact parabolic gravity interpolation returning position and velocity `[x, y, vx, vy]`.
  def parabolic_state(sec, t0, t1, p0, p1, gravity)
    dt = t1 - t0
    u = sec - t0
    vx = (p1[0] - p0[0]) / dt
    vy0 = (p1[1] - p0[1]) / dt - 0.5 * gravity * dt
    x = p0[0] + vx * u
    y = p0[1] + vy0 * u + 0.5 * gravity * u * u
    vy = vy0 + gravity * u
    [x, y, vx, vy]
  end

  # Evaluates flipper angle (degrees) across all scheduled strikes for one side.
  # Uses `smoothstep` so peak angular velocity lands mid-swing at ball impact
  # without outrunning the launched ball, followed by a subtle apex bounce.
  def flipper_angle(sec, strikes)
    strikes.each do |start_t, peak_angle, up_dur|
      elapsed = sec - start_t
      next if elapsed < 0.0 || elapsed >= up_dur + HOLD_DUR + RETURN_DUR

      if elapsed < up_dur
        u = elapsed / up_dur
        return Ease.lerp(REST_ANGLE, peak_angle, Ease.smoothstep(u))
      elsif elapsed < up_dur + HOLD_DUR
        h = (elapsed - up_dur) / HOLD_DUR
        # Tiny 2-degree mechanical solenoid stop bounce at the apex
        bounce = Math.sin(h * Math::PI) * APEX_OVERSHOOT * (peak_angle < -10.0 ? 1.0 : 0.35)
        return peak_angle - bounce
      else
        ret_u = (elapsed - up_dur - HOLD_DUR) / RETURN_DUR
        return Ease.lerp(peak_angle, REST_ANGLE, Ease.in_out_cubic(ret_u))
      end
    end

    REST_ANGLE
  end

  def build_choreography
    # Flipper strikes start BEFORE ball launch so the bat meets the ball mid-swing
    # at peak angular velocity rather than snapping late from rest.
    left_strikes = [
      [1.36, FULL_PEAK_ANGLE, UP_DUR], # Volley 1: drives ball off end of roll
      [7.79, TAP_PEAK_ANGLE,  0.14]    # Volley 3: gentle mid-swing juggle tap
    ]

    right_strikes = [
      [4.545,  FULL_PEAK_ANGLE, UP_DUR], # Volley 2: mid-swing steep cross-shot
      [8.89,   FULL_PEAK_ANGLE, UP_DUR], # Volley 3: mid-swing center-left rocket
      [12.495, FULL_PEAK_ANGLE, UP_DUR]  # Volley 4: late tip-save cross-shot
    ]

    # Exact tangent contact coordinates computed from each flipper's live angle at impact
    v1_land   = contact_point(:left, 15.0, REST_ANGLE)
    v1_launch = contact_point(:left, 47.0, flipper_angle(1.405, left_strikes))
    v2_hit    = contact_point(:right, 42.0, flipper_angle(4.60, right_strikes))
    v3_tap    = contact_point(:left, 50.0, flipper_angle(7.855, left_strikes))
    v3_catch  = contact_point(:right, 44.0, flipper_angle(8.95, right_strikes))
    v4_tip    = contact_point(:right, 62.0, flipper_angle(12.545, right_strikes))

    segments = [
      # Volley 1 — Land, Roll & Left Cross-Shot (up-right aligned with +5 deg normal)
      { kind: :arc,  t0: 0.25,  t1: 1.10,  p0: [-74.0, OFFSCREEN_Y], p1: v1_land, g: DROP_GRAVITY },
      { kind: :roll, t0: 1.10,  t1: 1.36,  side: :left, d0: 15.0, d1: 44.0, power: 1.35 },
      { kind: :roll, t0: 1.36,  t1: 1.405, side: :left, d0: 44.0, d1: 47.0, power: 1.0 },
      { kind: :arc,  t0: 1.405, t1: 1.885, p0: v1_launch, p1: [112.0, OFFSCREEN_Y], g: LAUNCH_GRAVITY,
        power_launch: true },

      # Volley 2 — Right Mid-Swing Cross-Shot (up-left aligned with +6 deg normal)
      { kind: :arc,  t0: 3.70,  t1: 4.60,  p0: [58.0, OFFSCREEN_Y], p1: v2_hit, g: DROP_GRAVITY },
      { kind: :arc,  t0: 4.60,  t1: 5.08,  p0: v2_hit, p1: [-106.0, OFFSCREEN_Y], g: LAUNCH_GRAVITY,
        power_launch: true },

      # Volley 3 (Hero Beat) — Soft Left-to-Right Juggle & Center-Left Power Rocket
      { kind: :arc,  t0: 6.95,  t1: 7.855, p0: [-38.0, OFFSCREEN_Y], p1: v3_tap,   g: DROP_GRAVITY },
      { kind: :arc,  t0: 7.855, t1: 8.95,  p0: v3_tap, p1: v3_catch,               g: JUGGLE_GRAVITY },
      { kind: :arc,  t0: 8.95,  t1: 9.41,  p0: v3_catch, p1: [-24.0, OFFSCREEN_Y], g: LAUNCH_GRAVITY,
        power_launch: true },

      # Volley 4 — Right Late Tip-Save Cross-Shot (wide up-left aligned with +11 deg normal)
      { kind: :arc,  t0: 11.65, t1: 12.545, p0: [24.0, OFFSCREEN_Y], p1: v4_tip, g: DROP_GRAVITY },
      { kind: :arc,  t0: 12.545, t1: 13.045, p0: v4_tip, p1: [-118.0, OFFSCREEN_Y], g: LAUNCH_GRAVITY,
        power_launch: true }
    ]

    { segments:, left_strikes:, right_strikes: }
  end

  # Returns `{ x:, y:, vx:, vy:, stretch: }` for the active ball segment, or nil.
  def ball_state(sec, assets)
    assets[:segments].each do |seg|
      next unless sec >= seg[:t0] && sec <= seg[:t1]

      if seg[:kind] == :roll
        u = (sec - seg[:t0]) / (seg[:t1] - seg[:t0])
        dist = Ease.lerp(seg[:d0], seg[:d1], u**seg[:power])
        strikes = seg[:side] == :left ? assets[:left_strikes] : assets[:right_strikes]
        ang = flipper_angle(sec, strikes)
        x, y = contact_point(seg[:side], dist, ang)
        return { x:, y:, vx: 0.0, vy: 0.0, stretch: 0.0 }
      else
        x, y, vx, vy = parabolic_state(sec, seg[:t0], seg[:t1], seg[:p0], seg[:p1], seg[:g])
        stretch = 0.0
        if seg[:power_launch]
          since_hit = sec - seg[:t0]
          stretch = Ease.out_cubic(1.0 - since_hit / STRETCH_DUR) if since_hit < STRETCH_DUR
        end
        return { x:, y:, vx:, vy:, stretch: }
      end
    end

    nil
  end

  def render_ball(state, ball_art)
    return Asobi.nothing if state.nil? || state[:y] < HIDE_Y

    art = ball_art
    if state[:stretch] > 0.01
      vel_deg = Math.atan2(state[:vy], state[:vx]) * 180.0 / Math::PI
      sx = 1.0 + STRETCH_X * state[:stretch]
      sy = 1.0 - SQUASH_Y * state[:stretch]
      # Rotate into velocity space, stretch, and rotate back so global lighting stays fixed
      art = art.rotate(-vel_deg).scale(width: sx, height: sy).rotate(vel_deg)
    end

    art.move(right: state[:x], down: state[:y])
  end

  def render_frame(t, assets)
    sec = t * LOOP_DURATION
    left_ang  = flipper_angle(sec, assets[:left_strikes])
    right_ang = flipper_angle(sec, assets[:right_strikes])

    left_flipper  = assets[:left_art].rotate(left_ang).move(left: PIVOT_X, down: PIVOT_Y)
    right_flipper = assets[:right_art].rotate(-right_ang).move(right: PIVOT_X, down: PIVOT_Y)
    ball          = render_ball(ball_state(sec, assets), assets[:ball_art])

    Studio.compose(left_flipper, right_flipper, ball)
  end
end

assets = PinballFlippers.build_choreography.merge(
  left_art: PinballFlippers.build_flipper_art(:left),
  right_art: PinballFlippers.build_flipper_art(:right),
  ball_art: PinballFlippers.build_ball_art
)

animation = nothing.animate(every: PinballFlippers::LOOP_DURATION) do |_picture, t|
  PinballFlippers.render_frame(t, assets)
end

show animation, on: PinballFlippers::BG_COLOR, paper: PinballFlippers::PAPER, grain: false
