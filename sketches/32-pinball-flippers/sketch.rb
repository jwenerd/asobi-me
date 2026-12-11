# frozen_string_literal: true

require_relative "../../lib/studio"

# 32 — Pinball Flippers
# Minimalist flat-color kinetic study (300x400, 15.0s seamless loop):
# a pair of arcade flippers anchored in the bottom quarter answer four
# choreographed pinball volleys—alternating cross-shots, a mid-loop
# left-to-right juggle across the center gap, and a late tip-save.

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
  TAP_PEAK_ANGLE  = -6.0

  UP_DUR          = 0.08
  HOLD_DUR        = 0.05
  RETURN_DUR      = 0.24
  SNAP_OVERSHOOT  = 1.05

  DROP_GRAVITY    = 360.0
  LAUNCH_GRAVITY  = 360.0
  JUGGLE_GRAVITY  = 750.0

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

  # Computes the exact ball center `[x, y]` tangent to the top surface of the
  # resting flipper (`REST_ANGLE`) at spine distance `d` from the pivot.
  def contact_point(side, dist)
    side_sign = side == :left ? 1.0 : -1.0
    r_at_d = OUTER_R_PIVOT - (OUTER_R_PIVOT - OUTER_R_TIP) * (dist / FLIPPER_LEN)
    sin_a = (OUTER_R_PIVOT - OUTER_R_TIP) / FLIPPER_LEN
    cos_a = Math.sqrt(1.0 - sin_a * sin_a)

    theta = REST_ANGLE * Math::PI / 180.0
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

  # Exact parabolic gravity interpolation from `p0` to `p1` over `[t0, t1]`.
  def parabolic_pos(sec, t0, t1, p0, p1, gravity)
    dt = t1 - t0
    u = sec - t0
    frac = u / dt
    x = p0[0] + (p1[0] - p0[0]) * frac
    vy0 = (p1[1] - p0[1]) / dt - 0.5 * gravity * dt
    y = p0[1] + vy0 * u + 0.5 * gravity * u * u
    [x, y]
  end

  # Evaluates flipper angle (degrees) across all scheduled strikes for one side.
  def flipper_angle(sec, strikes)
    strikes.each do |hit_t, peak_angle|
      elapsed = sec - hit_t
      next if elapsed < 0.0 || elapsed >= UP_DUR + HOLD_DUR + RETURN_DUR

      if elapsed < UP_DUR
        eased = Ease.out_back(elapsed / UP_DUR, overshoot: SNAP_OVERSHOOT)
        return Ease.lerp(REST_ANGLE, peak_angle, eased)
      elsif elapsed < UP_DUR + HOLD_DUR
        return peak_angle
      else
        ret_u = (elapsed - UP_DUR - HOLD_DUR) / RETURN_DUR
        return Ease.lerp(peak_angle, REST_ANGLE, Ease.in_out_cubic(ret_u))
      end
    end

    REST_ANGLE
  end

  def build_choreography
    c1_left  = contact_point(:left, 44.0)
    c2_right = contact_point(:right, 39.0)
    c3_left  = contact_point(:left, 52.0)
    c3_right = contact_point(:right, 45.0)
    c4_right = contact_point(:right, 63.0)

    segments = [
      # Volley 1: Left cross-shot
      [0.20, 1.45, [-62.0, OFFSCREEN_Y], c1_left, DROP_GRAVITY],
      [1.45, 2.65, c1_left, [96.0, OFFSCREEN_Y], LAUNCH_GRAVITY],
      # Volley 2: Right steep return
      [3.65, 4.95, [58.0, OFFSCREEN_Y], c2_right, DROP_GRAVITY],
      [4.95, 6.15, c2_right, [-104.0, OFFSCREEN_Y], LAUNCH_GRAVITY],
      # Volley 3 (Hero Beat): Left-to-right juggle & power launch
      [7.15, 8.45, [-34.0, OFFSCREEN_Y], c3_left, DROP_GRAVITY],
      [8.45, 9.35, c3_left, c3_right, JUGGLE_GRAVITY],
      [9.35, 10.55, c3_right, [-18.0, OFFSCREEN_Y], LAUNCH_GRAVITY],
      # Volley 4: Right late tip-save
      [11.65, 12.95, [26.0, OFFSCREEN_Y], c4_right, DROP_GRAVITY],
      [12.95, 14.15, c4_right, [126.0, OFFSCREEN_Y], LAUNCH_GRAVITY]
    ]

    left_strikes = [
      [1.45, FULL_PEAK_ANGLE],
      [8.45, TAP_PEAK_ANGLE]
    ]

    right_strikes = [
      [4.95, FULL_PEAK_ANGLE],
      [9.35, FULL_PEAK_ANGLE],
      [12.95, FULL_PEAK_ANGLE]
    ]

    { segments:, left_strikes:, right_strikes: }
  end

  def ball_position(sec, segments)
    segments.each do |t0, t1, p0, p1, gravity|
      return parabolic_pos(sec, t0, t1, p0, p1, gravity) if sec >= t0 && sec <= t1
    end

    nil
  end

  def render_frame(t, assets)
    sec = t * LOOP_DURATION
    left_ang  = flipper_angle(sec, assets[:left_strikes])
    right_ang = flipper_angle(sec, assets[:right_strikes])

    left_flipper  = assets[:left_art].rotate(left_ang).move(left: PIVOT_X, down: PIVOT_Y)
    right_flipper = assets[:right_art].rotate(-right_ang).move(right: PIVOT_X, down: PIVOT_Y)

    pos = ball_position(sec, assets[:segments])
    ball = if pos && pos[1] >= HIDE_Y
             assets[:ball_art].move(right: pos[0], down: pos[1])
           else
             Asobi.nothing
           end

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
