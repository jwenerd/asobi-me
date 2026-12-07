# frozen_string_literal: true

require_relative "../../lib/studio"

# 18 — Saguaro & Landing Bird
# Ultra-minimalist study in stillness and negative space (360x360, 9.0s seamless loop):
# a single sculpted saguaro cactus stands alone on a pure white background while one
# small vermilion bird swoops in, lands on the taller right arm with a subtle elastic
# recoil, rests quietly, and flutters cleanly off-frame.

module SaguaroBird
  BG_WHITE       = "#ffffff"
  SHADOW_SOFT    = "#e8ebe6"

  CACTUS_BASE    = "#4f7748"
  CACTUS_LIGHT   = "#6a9461"
  CACTUS_SHADE   = "#3a5a40"
  CACTUS_PLEAT   = "#2d4732"

  BIRD_RED       = "#d94e34"
  BIRD_DARK_RED  = "#b83c26"
  BIRD_OCHRE     = "#ec8f45"
  BIRD_INK       = "#2a2423"
  BIRD_WING_FAR  = "#1e1918"
  BIRD_WING_EDGE = "#463d3b"
  BIRD_EYE       = "#1b1817"

  LOOP_DURATION  = 9.0

  # Timeline phase boundaries in normalized t in [0, 1).
  T_ENTER        = 0.12
  T_LAND         = 0.34
  T_SETTLED      = 0.44
  T_TAKEOFF_PREP = 0.78
  T_LIFTOFF      = 0.81
  T_EXIT         = 0.94

  # Saguaro anchor geometry.
  TRUNK_X        = -6.0
  TRUNK_BASE_Y   = 124.0
  TRUNK_TOP_Y    = -62.0
  TRUNK_R        = 16.0

  # Right arm pivot (inside trunk) and local perch tip (top of right arm dome).
  RIGHT_PIVOT    = [4.0, 8.0].freeze
  PERCH_LOCAL    = [40.0, -60.2].freeze

  Ease = Studio::Ease
  Geom = Studio::Geometry

  module_function

  # Computes right-arm elastic flex angle (degrees, clockwise positive = downward)
  # driven by touchdown impact at T_LAND and light push-off at T_TAKEOFF_PREP..T_LIFTOFF.
  def arm_recoil_deg(t)
    recoil = 0.0

    if t >= T_LAND && t < 0.56
      dt = (t - T_LAND) / 0.22
      recoil += 3.2 * Math.exp(-5.0 * dt) * Math.sin(dt * 3.0 * Math::PI)
    end

    if t >= T_TAKEOFF_PREP && t < 0.96
      if t < T_LIFTOFF
        u = Ease.smoothstep((t - T_TAKEOFF_PREP) / (T_LIFTOFF - T_TAKEOFF_PREP))
        recoil += 1.4 * u
      else
        dt = (t - T_LIFTOFF) / (0.96 - T_LIFTOFF)
        recoil += 1.4 * Math.exp(-5.5 * dt) * Math.cos(dt * 2.5 * Math::PI)
      end
    end

    recoil
  end

  # Rotates a local offset [lx, ly] clockwise by `deg` around `pivot` (positive y down).
  def rotate_around(pivot, local, deg)
    rad = deg * Math::PI / 180.0
    cos_a = Math.cos(rad)
    sin_a = Math.sin(rad)
    [
      pivot[0] + local[0] * cos_a - local[1] * sin_a,
      pivot[1] + local[0] * sin_a + local[1] * cos_a
    ]
  end

  def perch_world_pos(recoil_deg)
    rotate_around(RIGHT_PIVOT, PERCH_LOCAL, recoil_deg)
  end

  def render_shadow
    outer = Asobi.ellipse(58.0, 9.5).colored(SHADOW_SOFT).opacity(0.55)
              .move(right: TRUNK_X + 1.0, down: TRUNK_BASE_Y + 2.0)
    inner = Asobi.ellipse(34.0, 5.5).colored(SHADOW_SOFT).opacity(0.75)
              .move(right: TRUNK_X + 1.0, down: TRUNK_BASE_Y + 1.5)
    outer + inner
  end

  def spine_tick(x, y, angle_deg, length: 3.0)
    rad = angle_deg * Math::PI / 180.0
    x2 = x + Math.cos(rad) * length
    y2 = y + Math.sin(rad) * length
    Geom.world_path([[x, y], [x2, y2]], smooth: false, closed: false)
      .outlined(CACTUS_PLEAT, width: 0.85)
      .opacity(0.62)
  end

  def build_left_arm
    spine = Geom.cubic_bezier(
      [TRUNK_X - 6.0, 28.0],
      [TRUNK_X - 42.0, 28.0],
      [TRUNK_X - 48.0, 14.0],
      [TRUNK_X - 48.0, -18.0],
      steps: 22
    )
    body_poly = Geom.tapered_ribbon(spine, start_hw: 10.6, end_hw: 10.2)
    tip = spine.last

    base_fill = Geom.world_path(body_poly, smooth: true, closed: true).colored(CACTUS_BASE) +
                Asobi.circle(10.2).colored(CACTUS_BASE).move(right: tip[0], down: tip[1])

    # Subtle lit outer rib on left side of the vertical rise.
    lit_spine = Geom.cubic_bezier(
      [TRUNK_X - 38.0, 23.0],
      [TRUNK_X - 53.0, 16.0],
      [TRUNK_X - 53.5, 4.0],
      [TRUNK_X - 53.5, -17.0],
      steps: 14
    )
    lit_rib = Geom.world_path(Geom.tapered_ribbon(lit_spine, start_hw: 2.2, end_hw: 2.5),
                              smooth: true, closed: true)
                .colored(CACTUS_LIGHT).opacity(0.55)

    # Subtle inner shadow along the underside of the bend.
    shade_spine = Geom.cubic_bezier(
      [TRUNK_X - 10.0, 34.0],
      [TRUNK_X - 36.0, 34.0],
      [TRUNK_X - 42.5, 21.0],
      [TRUNK_X - 42.5, -16.0],
      steps: 14
    )
    shade_rib = Geom.world_path(Geom.tapered_ribbon(shade_spine, start_hw: 3.0, end_hw: 2.6),
                                smooth: true, closed: true)
                  .colored(CACTUS_SHADE).opacity(0.52)

    pleat_a = Geom.world_path(
      Geom.cubic_bezier([TRUNK_X - 16.0, 27.0], [TRUNK_X - 43.0, 26.0],
                        [TRUNK_X - 48.0, 12.0], [TRUNK_X - 48.0, -24.0], steps: 14),
      smooth: true
    ).outlined(CACTUS_PLEAT, width: 0.95).opacity(0.45)

    pleat_b = Geom.world_path(
      [[TRUNK_X - 52.8, 10.0], [TRUNK_X - 52.8, -22.0]],
      smooth: false
    ).outlined(CACTUS_PLEAT, width: 0.85).opacity(0.35)

    ticks = [
      spine_tick(TRUNK_X - 58.2, -16.0, -165),
      spine_tick(TRUNK_X - 58.2, -2.0, -175),
      spine_tick(TRUNK_X - 57.0, 12.0, 165),
      spine_tick(TRUNK_X - 38.0, -12.0, -15),
      spine_tick(TRUNK_X - 38.0, 4.0, 0),
      spine_tick(TRUNK_X - 48.0, -28.0, -90, length: 2.6)
    ].sum(Asobi.nothing)

    base_fill + lit_rib + shade_rib + pleat_a + pleat_b + ticks
  end

  # Built in local coordinates around RIGHT_PIVOT so `.rotate(recoil_deg)` flexes cleanly.
  def build_right_arm_local
    spine = Geom.cubic_bezier(
      [0.0, 0.0],
      [34.0, 0.0],
      [40.0, -12.0],
      [40.0, -50.0],
      steps: 22
    )
    body_poly = Geom.tapered_ribbon(spine, start_hw: 10.6, end_hw: 10.2)
    tip = spine.last

    base_fill = Geom.world_path(body_poly, smooth: true, closed: true).colored(CACTUS_BASE) +
                Asobi.circle(10.2).colored(CACTUS_BASE).move(right: tip[0], down: tip[1])

    # Lit rib along the inner-left edge of the rising right arm.
    lit_spine = Geom.cubic_bezier(
      [14.0, -5.0],
      [31.0, -6.0],
      [34.5, -16.0],
      [34.5, -49.0],
      steps: 14
    )
    lit_rib = Geom.world_path(Geom.tapered_ribbon(lit_spine, start_hw: 2.4, end_hw: 2.5),
                              smooth: true, closed: true)
                .colored(CACTUS_LIGHT).opacity(0.55)

    # Shaded rib along the outer-right underside of the bend.
    shade_spine = Geom.cubic_bezier(
      [4.0, 6.2],
      [35.0, 6.2],
      [45.5, -8.0],
      [45.5, -48.0],
      steps: 14
    )
    shade_rib = Geom.world_path(Geom.tapered_ribbon(shade_spine, start_hw: 3.1, end_hw: 2.8),
                                smooth: true, closed: true)
                  .colored(CACTUS_SHADE).opacity(0.58)

    pleat_a = Geom.world_path(
      Geom.cubic_bezier([10.0, -0.5], [35.0, -1.0], [40.0, -14.0], [40.0, -56.0], steps: 14),
      smooth: true
    ).outlined(CACTUS_PLEAT, width: 0.95).opacity(0.45)

    pleat_b = Geom.world_path(
      [[45.0, -10.0], [45.0, -54.0]],
      smooth: false
    ).outlined(CACTUS_PLEAT, width: 0.85).opacity(0.38)

    ticks = [
      spine_tick(50.2, -46.0, -15),
      spine_tick(50.2, -30.0, 0),
      spine_tick(50.0, -14.0, 12),
      spine_tick(29.8, -42.0, -165),
      spine_tick(29.8, -24.0, 180)
    ].sum(Asobi.nothing)

    base_fill + lit_rib + shade_rib + pleat_a + pleat_b + ticks
  end

  def build_trunk
    # Gently sculpted vertical trunk with rounded dome top and clean grounded base.
    spine = [
      [TRUNK_X, TRUNK_BASE_Y - 2.0],
      [TRUNK_X, 60.0],
      [TRUNK_X, 0.0],
      [TRUNK_X, TRUNK_TOP_Y]
    ]
    trunk_poly = Geom.tapered_ribbon(spine, start_hw: TRUNK_R - 1.2, end_hw: TRUNK_R)
    body = Geom.world_path(trunk_poly, smooth: true, closed: true).colored(CACTUS_BASE) +
           Asobi.circle(TRUNK_R).colored(CACTUS_BASE).move(right: TRUNK_X, down: TRUNK_TOP_Y) +
           Asobi.ellipse((TRUNK_R - 1.2) * 2.0, 6.0).colored(CACTUS_BASE)
             .move(right: TRUNK_X, down: TRUNK_BASE_Y - 2.0)

    # Sunlit left vertical rib highlight & shaded right vertical rib.
    lit_rib = Geom.pill(5.8, 174.0).colored(CACTUS_LIGHT).opacity(0.58)
                .move(right: TRUNK_X - 8.2, down: 27.0)
    shade_rib = Geom.pill(6.8, 174.0).colored(CACTUS_SHADE).opacity(0.62)
                  .move(right: TRUNK_X + 8.6, down: 27.0)

    # Subtle vertical pleat lines running along the trunk ribs.
    pleats = [-9.8, -3.2, 3.2, 9.8].map do |dx|
      top_y = TRUNK_TOP_Y - Math.sqrt([TRUNK_R * TRUNK_R - dx * dx, 0.0].max) + 3.5
      Geom.world_path([[TRUNK_X + dx, top_y], [TRUNK_X + dx, TRUNK_BASE_Y - 2.0]], smooth: false)
        .outlined(CACTUS_PLEAT, width: 0.95)
        .opacity(0.46)
    end.sum(Asobi.nothing)

    # Sparse outer spine ticks along trunk edges and crown.
    left_ticks = [-56.0, -36.0, -14.0, 56.0, 82.0, 106.0].map do |ty|
      spine_tick(TRUNK_X - TRUNK_R + 0.4, ty, -172)
    end
    right_ticks = [-56.0, -34.0, 34.0, 62.0, 88.0, 110.0].map do |ty|
      spine_tick(TRUNK_X + TRUNK_R - 0.4, ty, -8)
    end
    crown_ticks = [
      spine_tick(TRUNK_X - 7.5, TRUNK_TOP_Y - 14.2, -118, length: 2.7),
      spine_tick(TRUNK_X + 0.0, TRUNK_TOP_Y - 16.0, -90, length: 2.8),
      spine_tick(TRUNK_X + 7.5, TRUNK_TOP_Y - 14.2, -62, length: 2.7)
    ]

    body + lit_rib + shade_rib + pleats + (left_ticks + right_ticks + crown_ticks).sum(Asobi.nothing)
  end

  def render_saguaro(left_arm, right_arm_local, trunk, recoil_deg)
    right_arm = right_arm_local.rotate(recoil_deg).move(right: RIGHT_PIVOT[0], down: RIGHT_PIVOT[1])
    left_arm + right_arm + trunk
  end

  # Computes all bird kinematics & posture state for normalized time `t`.
  def bird_state(t, recoil_deg)
    return nil if t < T_ENTER || t > T_EXIT

    perch = perch_world_pos(recoil_deg)
    perch_body = [perch[0], perch[1] - 11.5]

    if t < T_LAND
      approach_state(t, perch_body)
    elsif t < T_TAKEOFF_PREP
      perch_state(t, perch_body)
    elsif t < T_LIFTOFF
      takeoff_prep_state(t, perch_body)
    else
      takeoff_flight_state(t, perch_body)
    end
  end

  def approach_state(t, perch_body)
    p = (t - T_ENTER) / (T_LAND - T_ENTER)
    # Smooth deceleration into the landing flare while entering briskly from off-frame.
    u = 0.32 * p + 0.68 * Ease.out_cubic(p)

    p0 = [-212.0, -116.0]
    p1 = [-102.0, -76.0]
    p2 = [-12.0, -24.0]
    p3 = perch_body
    pos = sample_cubic(p0, p1, p2, p3, u)
    vel = sample_cubic_tangent(p0, p1, p2, p3, u)
    flight_deg = Math.atan2(vel[1], vel[0]) * 180.0 / Math::PI

    # Braking flare ramps in over final 26% of approach: nose pitches up, wings flare high.
    flare = Ease.smoothstep((p - 0.72) / 0.28)
    body_deg = Ease.lerp(flight_deg * 0.65, -24.0, flare)

    # 4 rhythmic wingbeats -> brief level glide -> open braking flare.
    flap = if p < 0.62
             Math.sin(p / 0.62 * 4.0 * Ease::TAU)
           elsif p < 0.76
             glide_u = Ease.smoothstep((p - 0.62) / 0.14)
             Ease.lerp(0.0, 0.25, glide_u)
           else
             Ease.lerp(0.25, 0.92, flare)
           end

    {
      x:         pos[0],
      y:         pos[1],
      body_deg:,
      head_deg:  -body_deg * 0.65,
      wing_open: 1.0,
      wing_flap: flap,
      tail_deg:  Ease.lerp(-4.0, 28.0, flare),
      legs_ext:  flare,
      blink:     false
    }
  end

  def perch_state(t, perch_body)
    # Touchdown settle: wings fold smoothly, tail bobs gently to balance.
    settle_p = Ease.clamp((t - T_LAND) / (T_SETTLED - T_LAND))
    wing_open = 1.0 - Ease.out_cubic(Ease.clamp((t - T_LAND) / 0.055))
    bob = Math.exp(-5.0 * settle_p) * Math.sin(settle_p * 2.5 * Math::PI)

    # Calm chest breath during quiet perch.
    breath = Math.sin((t - T_LAND) * 2.0 * Ease::TAU) * 0.35

    # One inquisitive head tilt during the middle of the quiet perch.
    head_tilt = if t.between?(0.53, 0.69)
                  tilt_u = (t - 0.53) / 0.16
                  13.0 * Math.sin(tilt_u * Math::PI)
                else
                  0.0
                end

    blink = t.between?(0.60, 0.622)

    {
      x:         perch_body[0],
      y:         perch_body[1] + breath + bob * 1.4,
      body_deg:  -12.0 + bob * 5.0,
      head_deg:  10.0 + head_tilt - bob * 3.0,
      wing_open:,
      wing_flap: Ease.lerp(0.0, 0.75, wing_open),
      tail_deg:  26.0 + bob * 16.0,
      legs_ext:  1.0,
      blink:
    }
  end

  def takeoff_prep_state(t, perch_body)
    u = Ease.smoothstep((t - T_TAKEOFF_PREP) / (T_LIFTOFF - T_TAKEOFF_PREP))
    {
      x:         perch_body[0] + u * 1.5,
      y:         perch_body[1] + u * 2.6,
      body_deg:  Ease.lerp(-12.0, 10.0, u),
      head_deg:  Ease.lerp(10.0, -8.0, u),
      wing_open: Ease.smoothstep((u - 0.25) / 0.75),
      wing_flap: Ease.lerp(0.0, 0.85, u),
      tail_deg:  Ease.lerp(26.0, 10.0, u),
      legs_ext:  1.0 - u * 0.2,
      blink:     false
    }
  end

  def takeoff_flight_state(t, perch_body)
    p = (t - T_LIFTOFF) / (T_EXIT - T_LIFTOFF)
    u = 0.35 * p + 0.65 * Ease.in_cubic(p)

    p0 = [perch_body[0] + 1.5, perch_body[1] + 2.6]
    p1 = [perch_body[0] + 42.0, perch_body[1] - 32.0]
    p2 = [138.0, -96.0]
    p3 = [214.0, -138.0]
    pos = sample_cubic(p0, p1, p2, p3, u)
    vel = sample_cubic_tangent(p0, p1, p2, p3, u)
    flight_deg = Math.atan2(vel[1], vel[0]) * 180.0 / Math::PI

    # Brisk upward wingbeats on departure.
    flap = Math.cos(p * 3.5 * Ease::TAU)
    legs_ext = 1.0 - Ease.smoothstep(p / 0.25)

    {
      x:         pos[0],
      y:         pos[1],
      body_deg:  flight_deg * 0.72,
      head_deg:  -flight_deg * 0.45,
      wing_open: 1.0,
      wing_flap: flap,
      tail_deg:  -2.0 - flap * 6.0,
      legs_ext:,
      blink:     false
    }
  end

  def sample_cubic(p0, p1, p2, p3, u)
    v = 1.0 - u
    v2 = v * v
    u2 = u * u
    [
      v2 * v * p0[0] + 3.0 * v2 * u * p1[0] + 3.0 * v * u2 * p2[0] + u2 * u * p3[0],
      v2 * v * p0[1] + 3.0 * v2 * u * p1[1] + 3.0 * v * u2 * p2[1] + u2 * u * p3[1]
    ]
  end

  def sample_cubic_tangent(p0, p1, p2, p3, u)
    v = 1.0 - u
    [
      3.0 * v * v * (p1[0] - p0[0]) + 6.0 * v * u * (p2[0] - p1[0]) + 3.0 * u * u * (p3[0] - p2[0]),
      3.0 * v * v * (p1[1] - p0[1]) + 6.0 * v * u * (p2[1] - p1[1]) + 3.0 * u * u * (p3[1] - p2[1])
    ]
  end

  # Builds a swept wing polygon interpolating smoothly between downstroke (-1) and upstroke (+1).
  def build_open_wing(flap, color:, scale: 1.0)
    tip_y = -flap * 21.0 * scale - 2.0 * scale
    tip_x = (-10.0 - flap.abs * 3.0) * scale
    mid_y = -flap * 12.5 * scale - 2.5 * scale
    lead_x = (3.5 - flap * 2.0) * scale
    trail_y = -flap * 4.5 * scale + 3.5 * scale

    pts = [
      [2.5 * scale, -1.5 * scale],
      [lead_x, mid_y],
      [tip_x, tip_y],
      [-12.5 * scale, trail_y],
      [-4.0 * scale, 2.5 * scale]
    ]
    Geom.world_path(pts, smooth: true, closed: true).colored(color)
  end

  def build_folded_wing
    pts = [
      [3.5, -1.5],
      [-3.0, -3.2],
      [-12.5, 1.8],
      [-9.5, 5.2],
      [1.0, 3.6]
    ]
    wing = Geom.world_path(pts, smooth: true, closed: true).colored(BIRD_INK)
    covert = Geom.world_path([[3.2, -1.4], [-2.2, -2.6], [-5.2, 0.8], [0.5, 1.6]],
                             smooth: true, closed: true).colored(BIRD_DARK_RED)
    edge = Geom.world_path([[-2.5, -1.5], [-10.8, 2.4]], smooth: false)
             .outlined(BIRD_WING_EDGE, width: 0.7).opacity(0.65)
    wing + covert + edge
  end

  def render_legs(state)
    ext = state[:legs_ext]
    if ext < 0.08
      # Tucked neatly beneath the rump during cruise flight.
      return Geom.world_path([[-3.0, 5.5], [-8.5, 7.2]], smooth: false)
               .outlined(BIRD_INK, width: 1.05)
    end

    foot_y = Ease.lerp(7.5, 11.8, ext)
    back_leg = Geom.world_path([[-2.2, 4.8], [-3.2, foot_y - 1.0], [-1.2, foot_y]], smooth: false)
                 .outlined(BIRD_INK, width: 1.0)
    front_leg = Geom.world_path([[1.0, 5.2], [0.2, foot_y - 0.6], [2.4, foot_y]], smooth: false)
                  .outlined(BIRD_INK, width: 1.1)
    toes = Geom.world_path([[-2.6, foot_y], [3.6, foot_y + 0.3]], smooth: false)
             .outlined(BIRD_INK, width: 1.05)
    back_leg + front_leg + toes
  end

  def render_bird(state)
    return Asobi.nothing if state.nil?

    # Far wing (only visible when wings are open in flight/flare).
    far_wing = if state[:wing_open] > 0.12
                 build_open_wing(state[:wing_flap] * 0.92 + 0.12, color: BIRD_WING_FAR, scale: 0.88)
                   .opacity(state[:wing_open])
                   .move(right: 1.5, down: -2.0)
               else
                 Asobi.nothing
               end

    # Tail feathers pivoting from the rump.
    tail_pts = [[0.0, -1.6], [-15.5, -3.4], [-14.2, 2.2], [0.0, 2.2]]
    tail = Geom.world_path(tail_pts, smooth: false, closed: true)
             .colored(BIRD_INK)
             .rotate(state[:tail_deg])
             .move(right: -8.5, down: 2.2)

    # Plump vermilion torso with subtle warm ochre breast highlight.
    body = Asobi.ellipse(20.5, 13.5).colored(BIRD_RED)
    breast = Asobi.ellipse(12.0, 7.5).colored(BIRD_OCHRE).opacity(0.75)
               .move(right: 2.5, down: 2.4)

    # Near wing: smooth transition between open flapping wing and sleek folded perch wing.
    near_wing = if state[:wing_open] > 0.25
                  open_w = build_open_wing(state[:wing_flap], color: BIRD_INK, scale: 1.0)
                  covert = Asobi.ellipse(7.5, 4.2).colored(BIRD_DARK_RED)
                             .rotate(-state[:wing_flap] * 18.0)
                             .move(right: -0.5, down: -1.2)
                  (open_w + covert).move(right: 0.0, down: -0.6)
                else
                  build_folded_wing.move(right: -0.4, down: 0.2)
                end

    # Head with subtle vermilion flycatcher crest, crisp beak, and eye/blink.
    head_circle = Asobi.circle(6.2).colored(BIRD_RED)
    crest = Geom.world_path([[-3.2, -4.8], [-5.2, -8.2], [1.2, -5.8]], smooth: true, closed: true)
              .colored(BIRD_RED)
    beak = Geom.world_path([[5.2, -1.4], [11.6, 0.4], [5.0, 2.1]], smooth: false, closed: true)
             .colored(BIRD_INK)
    eye = if state[:blink]
            Geom.world_path([[1.0, -1.0], [3.8, -1.0]], smooth: false)
              .outlined(BIRD_EYE, width: 0.95)
          else
            Asobi.circle(1.35).colored(BIRD_EYE).move(right: 2.4, down: -1.1) +
              Asobi.circle(0.42).colored(BG_WHITE).move(right: 2.8, down: -1.5)
          end

    head = (head_circle + crest + beak + eye)
             .rotate(state[:head_deg])
             .move(right: 8.6, down: -5.8)

    # Legs stay upright in world space so feet remain planted cleanly on the cactus tip.
    legs = render_legs(state)
    bird_body = (far_wing + tail + body + breast + near_wing + head).rotate(state[:body_deg])

    (legs + bird_body).move(right: state[:x], down: state[:y])
  end
end

Studio.sketch(preset: :square, on: SaguaroBird::BG_WHITE, grain: false, seed: 1801) do |_stage|
  shadow = SaguaroBird.render_shadow
  left_arm = SaguaroBird.build_left_arm
  right_arm_local = SaguaroBird.build_right_arm_local
  trunk = SaguaroBird.build_trunk

  nothing.animate(every: SaguaroBird::LOOP_DURATION) do |_picture, t|
    recoil = SaguaroBird.arm_recoil_deg(t)
    bird = SaguaroBird.bird_state(t, recoil)

    Studio.compose(
      shadow,
      SaguaroBird.render_saguaro(left_arm, right_arm_local, trunk, recoil),
      SaguaroBird.render_bird(bird)
    )
  end
end
