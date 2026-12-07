# frozen_string_literal: true

require_relative "../../lib/studio"

# 17 — Cobalt Pendulum Ripple
# Minimal editorial ink-on-paper kinetic study: a cobalt-and-terracotta pendulum
# swings from a top drafting pivot across warm paper, crossing a fixed nadir basin
# twice per 4-second loop to launch seamless concentric ripples and strike rings.

module CobaltPendulumRipple
  PAPER             = Studio::Palettes.bg(:paper) # #faf6ee
  COBALT_INK        = "#1b499e"
  COBALT_WASH       = "#6f96d1"
  TERRACOTTA        = "#c85a32"
  DRAFTING_HAIRLINE = "#d4cbb8"

  LOOP_DURATION = 4.0
  PIVOT_Y       = -132.0
  ARM_LENGTH    = 180.0
  COUNTERWEIGHT = 20.0
  NADIR_Y       = PIVOT_Y + ARM_LENGTH # +48.0
  MAX_ANGLE_DEG = 32.0
  MAX_ANGLE_RAD = MAX_ANGLE_DEG * Math::PI / 180.0

  RIPPLE_COUNT  = 6
  RIPPLE_R_MIN  = 11.0
  RIPPLE_R_MAX  = 114.0

  STRIKE_WINDOW = 0.72
  STRIKE_R_MIN  = 12.0
  STRIKE_R_MAX  = 82.0

  Ease  = Studio::Ease
  Color = Studio::Color
  Geom  = Studio::Geometry

  module_function

  # Point along the pendulum circle of radius `radius` centered at `[0, PIVOT_Y]`.
  # Positive `theta_rad` swings to the right (+x); `0` is straight down (+y).
  def arc_point(theta_rad, radius: ARM_LENGTH)
    [
      Math.sin(theta_rad) * radius,
      PIVOT_Y + Math.cos(theta_rad) * radius
    ]
  end

  # Builds a smooth arc polyline from `a0` to `a1` radians at `radius`.
  def arc_polyline(a0, a1, radius: ARM_LENGTH, steps: 24)
    (0..steps).map do |i|
      ang = Ease.lerp(a0, a1, Float(i) / steps)
      arc_point(ang, radius:)
    end
  end

  # Static minimal drafting guide plate: calibration arc, degree ticks, plumb line,
  # pivot crosshair, and nadir basin anchor mark.
  def build_drafting_guides
    arc_limit = 38.0 * Math::PI / 180.0
    cal_arc = Geom.world_path(arc_polyline(-arc_limit, arc_limit, steps: 32), smooth: true)
                .outlined(DRAFTING_HAIRLINE, width: 0.85).opacity(0.78)

    tick_angles = [-32.0, -16.0, 0.0, 16.0, 32.0]
    ticks = tick_angles.map do |deg|
      rad = deg * Math::PI / 180.0
      major = (deg.abs - 32.0).abs < 0.1 || deg.zero?
      half_len = major ? 5.0 : 2.8
      p0 = arc_point(rad, radius: ARM_LENGTH - half_len)
      p1 = arc_point(rad, radius: ARM_LENGTH + half_len)
      Geom.world_path([p0, p1]).outlined(DRAFTING_HAIRLINE, width: major ? 1.0 : 0.75)
        .opacity(major ? 0.88 : 0.65)
    end.reduce(:+)

    plumb = Geom.world_path([[0.0, PIVOT_Y + 12.0], [0.0, NADIR_Y - 14.0]])
              .outlined(DRAFTING_HAIRLINE, width: 0.65).opacity(0.50)

    pivot_h = Geom.world_path([[-13.0, PIVOT_Y], [13.0, PIVOT_Y]])
                .outlined(DRAFTING_HAIRLINE, width: 0.75).opacity(0.72)
    pivot_v = Geom.world_path([[0.0, PIVOT_Y - 13.0], [0.0, PIVOT_Y + 13.0]])
                .outlined(DRAFTING_HAIRLINE, width: 0.75).opacity(0.72)

    basin_ring = Asobi.circle(7.0).outlined(DRAFTING_HAIRLINE, width: 0.75)
                   .opacity(0.70).move(down: NADIR_Y)
    basin_h = Geom.world_path([[-11.0, NADIR_Y], [11.0, NADIR_Y]])
                .outlined(DRAFTING_HAIRLINE, width: 0.65).opacity(0.55)

    Studio.compose(cal_arc, ticks, plumb, pivot_h, pivot_v, basin_ring, basin_h)
  end

  # Six half-cycle phased concentric cobalt ripples radiating smoothly from the fixed nadir basin.
  def render_ripples(t)
    (0...RIPPLE_COUNT).filter_map do |idx|
      u = ((t * 2.0) + Float(idx) / RIPPLE_COUNT) % 1.0
      fade_in = Ease.smoothstep(Ease.remap(u, 0.0, 0.06, 0.0, 1.0))
      fade_out = 1.0 - Ease.smoothstep(Ease.remap(u, 0.14, 1.0, 0.0, 1.0))
      alpha = 0.86 * fade_in * fade_out
      next if alpha <= 0.01

      eased = Ease.apply(:out_cubic, u)
      radius = Ease.lerp(RIPPLE_R_MIN, RIPPLE_R_MAX, eased)
      width = Ease.lerp(2.15, 0.55, u)
      ink = Color.lerp(COBALT_INK, COBALT_WASH, eased)

      Asobi.circle(radius).outlined(ink, width:).opacity(alpha).move(down: NADIR_Y)
    end.reduce(:+) || Asobi.nothing
  end

  # Terracotta nadir strike shockwave + central impact flare at t = 0.0 and t = 0.5.
  def render_nadir_strike(t, nadir_pulse)
    parts = []

    u_strike = (t * 2.0) % 1.0
    if u_strike < STRIKE_WINDOW
      prog = u_strike / STRIKE_WINDOW
      env = Ease.attack_decay(prog, peak_at: 0.10, decay_power: 1.55)
      if env > 0.01
        eased = Ease.apply(:out_cubic, prog)
        radius = Ease.lerp(STRIKE_R_MIN, STRIKE_R_MAX, eased)
        width = Ease.lerp(2.2, 0.65, prog)
        parts << Asobi.circle(radius).outlined(TERRACOTTA, width:)
                   .opacity(0.88 * env).move(down: NADIR_Y)
      end
    end

    if nadir_pulse > 0.01
      flare_r = 11.5 + 7.5 * nadir_pulse
      parts << Asobi.circle(flare_r).outlined(TERRACOTTA, width: 1.75)
                 .opacity(0.82 * nadir_pulse).move(down: NADIR_Y)
    end

    Studio.compose(*parts)
  end

  # Crisp terracotta diamond glints illuminating the left/right apex ticks during weightless pauses.
  def render_apex_glints(t)
    right_glint = Ease.periodic_pulse(t, 0.25, 0.07, 0.09)
    left_glint = Ease.periodic_pulse(t, 0.75, 0.07, 0.09)
    parts = []

    [[MAX_ANGLE_RAD, right_glint], [-MAX_ANGLE_RAD, left_glint]].each do |ang, glint|
      next if glint <= 0.01

      gx, gy = arc_point(ang, radius: ARM_LENGTH + 11.5)
      size = 2.4 + 1.5 * glint
      parts << Geom.diamond(size).colored(TERRACOTTA)
                 .opacity(0.90 * glint).move(right: gx, down: gy)
    end

    Studio.compose(*parts)
  end

  # Velocity-weighted geometric cobalt-wash arc trail trailing behind the swinging bob.
  def render_arc_echo(theta, vel_norm)
    speed = vel_norm.abs
    return Asobi.nothing if speed <= 0.04

    dir = vel_norm >= 0.0 ? 1.0 : -1.0
    total_span = 0.28 * speed
    segments = [
      { f0: 0.04, f1: 0.36, width: 1.7,  alpha: 0.44 },
      { f0: 0.36, f1: 0.70, width: 1.15, alpha: 0.25 },
      { f0: 0.70, f1: 1.00, width: 0.65, alpha: 0.12 }
    ]

    arcs = segments.map do |seg|
      a0 = theta - dir * total_span * seg[:f0]
      a1 = theta - dir * total_span * seg[:f1]
      Geom.world_path(arc_polyline(a0, a1, steps: 8), smooth: true)
        .outlined(COBALT_WASH, width: seg[:width]).opacity(seg[:alpha] * speed)
    end

    echo_dots = [0.22, 0.44].each_with_index.map do |frac, idx|
      ex, ey = arc_point(theta - dir * total_span * frac)
      r = idx.zero? ? 3.2 : 2.1
      alpha = (idx.zero? ? 0.34 : 0.18) * speed
      Asobi.circle(r).outlined(COBALT_WASH, width: 0.9).opacity(alpha).move(right: ex, down: ey)
    end

    Studio.compose(*arcs, *echo_dots)
  end

  # Foreground horological pendulum: rod, terracotta counterweight, layered pivot pin, and bob.
  def render_pendulum(theta, nadir_pulse)
    bob_x, bob_y = arc_point(theta, radius: ARM_LENGTH)
    cw_x = -Math.sin(theta) * COUNTERWEIGHT
    cw_y = PIVOT_Y - Math.cos(theta) * COUNTERWEIGHT

    rod = Geom.world_path([[cw_x, cw_y], [bob_x, bob_y]])
            .outlined(COBALT_INK, width: 1.65)

    counterweight = Asobi.circle(3.1).colored(TERRACOTTA).move(right: cw_x, down: cw_y) +
                    Asobi.circle(3.1).outlined(COBALT_INK, width: 0.75).move(right: cw_x, down: cw_y)

    pivot_pin = Asobi.circle(4.8).colored(PAPER).move(down: PIVOT_Y) +
                Asobi.circle(4.8).outlined(COBALT_INK, width: 1.5).move(down: PIVOT_Y) +
                Asobi.circle(1.8).colored(COBALT_INK).move(down: PIVOT_Y)

    bob_collar = Asobi.circle(15.2).outlined(COBALT_INK, width: 0.95)
                   .opacity(0.45).move(right: bob_x, down: bob_y)
    bob_body = Asobi.circle(11.4).colored(COBALT_INK).move(right: bob_x, down: bob_y)
    bob_cutout = Asobi.circle(5.5).colored(PAPER).move(right: bob_x, down: bob_y)
    bob_core = Asobi.circle(3.4 + 0.9 * nadir_pulse).colored(TERRACOTTA).move(right: bob_x, down: bob_y)

    Studio.compose(rod, counterweight, pivot_pin, bob_collar, bob_body, bob_cutout, bob_core)
  end
end

Studio.sketch(preset: :square, on: CobaltPendulumRipple::PAPER, grain: true, seed: 1701) do |_stage|
  guides = CobaltPendulumRipple.build_drafting_guides

  nothing.animate(every: CobaltPendulumRipple::LOOP_DURATION) do |_picture, t|
    theta = CobaltPendulumRipple::MAX_ANGLE_RAD * Math.sin(CobaltPendulumRipple::Ease::TAU * t)
    vel_norm = Math.cos(CobaltPendulumRipple::Ease::TAU * t)
    nadir_pulse = CobaltPendulumRipple::Ease.periodic_pulse(t, 0.0, 0.06, 0.11) +
                  CobaltPendulumRipple::Ease.periodic_pulse(t, 0.5, 0.06, 0.11)

    Studio.compose(
      guides,
      CobaltPendulumRipple.render_ripples(t),
      CobaltPendulumRipple.render_nadir_strike(t, nadir_pulse),
      CobaltPendulumRipple.render_apex_glints(t),
      CobaltPendulumRipple.render_arc_echo(theta, vel_norm),
      CobaltPendulumRipple.render_pendulum(theta, nadir_pulse)
    )
  end
end
