# frozen_string_literal: true

require_relative "../../lib/studio"

# 17 — Snowman Wave
# Cozy starry winter twilight square plate (360x360, 4.0s seamless loop):
# a small 3-ball snowman stands near the crest of an ultra-minimal snowy hill
# beneath a glowing crescent moon and twinkling stars, steadily waving its right
# twig arm hello back and forth while three parallax layers of snow drift down.

module SnowmanWave
  SKY_DEEP       = "#0f1933"
  SKY_HORIZON    = "#192d57"
  MOON_PALE      = "#fff4cc"
  STAR_WHITE     = "#e8f1ff"

  SNOW_WHITE     = "#f7fbff"
  SNOW_PURE      = "#ffffff"
  SNOW_MID       = "#dcebfa"
  SNOW_SHADE     = "#bdd6ef"
  SNOW_CONTACT   = "#a7c4e2"
  SNOW_DEEP      = "#89acd2"
  SNOW_BACK_FLAKE = "#d9e9ff"
  SNOW_MID_FLAKE = "#eef6ff"

  SCARF_RED      = "#d94b4b"
  SCARF_SHADOW   = "#b53636"
  SCARF_GOLD     = "#f4c95d"
  CARROT_ORANGE  = "#f07c2e"
  CARROT_SHADE   = "#c95d18"
  COAL_DARK      = "#1e2436"
  COAL_RIM       = "#3b4768"
  HAT_CHARCOAL   = "#2c3654"
  HAT_HIGHLIGHT  = "#566791"
  TWIG_WOOD      = "#946948"
  TWIG_DARK      = "#6f4b32"
  TWIG_LIT       = "#b88c68"

  LOOP_DURATION  = 4.0
  WAVE_CYCLES    = 2.0
  MOON_POS       = [-112.0, -114.0].freeze
  WRAP_HALF      = 198.0

  Ease = Studio::Ease
  Geom = Studio::Geometry

  module_function

  def hill_y(x_pos)
    74.0 + 0.00095 * Float(x_pos) * Float(x_pos)
  end

  # Deterministic upper-sky starfield avoiding a clean halo margin around the moon.
  def build_stars(rng)
    stars = []
    attempts = 0
    while stars.size < 38 && attempts < 300
      attempts += 1
      sx = rng.rand(-168.0..168.0)
      sy = rng.rand(-168.0..56.0)
      next if sy > hill_y(sx) - 18.0
      next if Math.hypot(sx - MOON_POS[0], sy - MOON_POS[1]) < 40.0

      stars << {
        x:      sx,
        y:      sy,
        r:      rng.rand(0.75..1.55),
        spark:  stars.size < 5,
        warm:   rng.rand < 0.22,
        cycles: rng.rand < 0.5 ? 1.0 : 2.0,
        phase:  rng.rand(0.0..Ease::TAU),
        base_a: rng.rand(0.45..0.82)
      }
    end
    stars
  end

  # Periodic vertical tiling (`tile_h`) gives each parallax depth layer its own calm
  # fall speed while guaranteeing bit-for-bit seamless wrapping between t = 0 and t = 1.
  def build_snow_layer(rng, count:, tile_h:, r_range:, alpha_range:, sway_range:, color:, soft_halo: false)
    Array.new(count) do
      {
        x0:        rng.rand(-186.0..186.0),
        y0:        rng.rand(0.0...tile_h),
        tile_h:,
        r:         rng.rand(r_range),
        alpha:     rng.rand(alpha_range),
        sway_amp:  rng.rand(sway_range),
        phase:     rng.rand(0.0..Ease::TAU),
        color:,
        soft_halo: soft_halo && rng.rand < 0.35
      }
    end
  end

  def render_sky_atmosphere
    horizon = Asobi.ellipse(460.0, 170.0).colored(SKY_HORIZON).opacity(0.42).move(down: 76.0)
    upper_haze = Asobi.ellipse(320.0, 180.0).colored(SKY_HORIZON).opacity(0.18).move(right: -85.0, down: -115.0)
    horizon + upper_haze
  end

  def render_stars(stars, t)
    stars.map do |st|
      twinkle = 0.5 + 0.5 * Math.sin(t * st[:cycles] * Ease::TAU + st[:phase])
      alpha = Ease.clamp(st[:base_a] * (0.52 + 0.48 * twinkle), 0.18, 0.96)
      col = st[:warm] ? MOON_PALE : STAR_WHITE

      if st[:spark]
        len = st[:r] * (2.6 + 1.1 * twinkle)
        thick = 0.55
        cross = Geom.star_spike(len, thick).colored(col) +
                Geom.star_spike(len, thick).colored(col).rotate(90)
        core = Asobi.circle(st[:r] * 0.72).colored(SNOW_PURE)
        (cross + core).opacity(alpha).move(right: st[:x], down: st[:y])
      else
        Asobi.circle(st[:r]).colored(col).opacity(alpha).move(right: st[:x], down: st[:y])
      end
    end.sum(Asobi.nothing)
  end

  def render_moon(t)
    mx, my = MOON_POS
    breath = 1.0 + Math.sin(t * Ease::TAU) * 0.04
    halo_outer = Asobi.circle(44.0 * breath).colored(MOON_PALE).opacity(0.05).move(right: mx, down: my)
    halo_inner = Asobi.circle(26.0 * breath).colored(MOON_PALE).opacity(0.10).move(right: mx, down: my)
    crescent = Geom.crescent_moon(34.0).colored(MOON_PALE).rotate(-18).glowing.move(right: mx, down: my)
    halo_outer + halo_inner + crescent
  end

  def render_hill
    crest_pts = (-195..195).step(15).map { |x| [Float(x), hill_y(x)] } + [[200.0, 200.0], [-200.0, 200.0]]
    base_hill = Geom.world_path(crest_pts, smooth: true, closed: true).colored(SNOW_WHITE)

    mid_pts = (-195..195).step(15).map { |x| [Float(x), hill_y(x) + 18.0 + 0.00035 * x * x] } +
              [[200.0, 200.0], [-200.0, 200.0]]
    mid_shade = Geom.world_path(mid_pts, smooth: true, closed: true).colored(SNOW_MID).opacity(0.68)

    deep_pts = (-195..195).step(15).map { |x| [Float(x), hill_y(x) + 46.0 - 0.06 * x] } +
               [[200.0, 200.0], [-200.0, 200.0]]
    deep_shade = Geom.world_path(deep_pts, smooth: true, closed: true).colored(SNOW_SHADE).opacity(0.45)

    # Soft cool-blue contact shadow directly beneath the small snowman on the crest.
    shadow_soft = Asobi.ellipse(54.0, 13.0).colored(SNOW_CONTACT).opacity(0.72).move(right: 2.5, down: 78.5)
    shadow_core = Asobi.ellipse(36.0, 7.5).colored(SNOW_DEEP).opacity(0.55).move(right: 2.0, down: 78.0)

    base_hill + mid_shade + deep_shade + shadow_soft + shadow_core
  end

  # Three-step moonlight shading strictly contained inside `circle(r)` (zero mask overhead).
  def shaded_snowball(cx, cy, r)
    outer = Asobi.circle(r).colored(SNOW_SHADE).move(right: cx, down: cy)
    mid = Asobi.circle(r * 0.94).colored(SNOW_MID)
            .move(right: cx - r * 0.04, down: cy - r * 0.035)
    lit = Asobi.circle(r * 0.87).colored(SNOW_WHITE)
            .move(right: cx - r * 0.09, down: cy - r * 0.08)
    outer + mid + lit
  end

  def twig_segment(p0, p1, hw0:, hw1:, color: TWIG_WOOD)
    poly = Geom.tapered_ribbon([p0, p1], start_hw: hw0, end_hw: hw1)
    cap0 = Asobi.circle(hw0).colored(color).move(right: p0[0], down: p0[1])
    cap1 = Asobi.circle(hw1).colored(color).move(right: p1[0], down: p1[1])
    Geom.world_path(poly, smooth: false, closed: true).colored(color) + cap0 + cap1
  end

  def step_point(origin, deg, length)
    rad = deg * Math::PI / 180.0
    [origin[0] + Math.cos(rad) * length, origin[1] + Math.sin(rad) * length]
  end

  # Calm resting left twig arm with subtle counter-balance sway.
  def render_left_arm(wave_phase)
    shoulder = [-13.5, 23.0]
    sway = -Math.sin(wave_phase) * 2.5
    upper_deg = 152.0 + sway
    elbow = step_point(shoulder, upper_deg, 13.5)
    fore_deg = 166.0 + sway * 1.3
    wrist = step_point(elbow, fore_deg, 11.5)

    finger_a = step_point(wrist, fore_deg - 28.0, 5.2)
    finger_b = step_point(wrist, fore_deg + 26.0, 4.8)

    twig_segment(shoulder, elbow, hw0: 1.65, hw1: 1.25, color: TWIG_DARK) +
      twig_segment(elbow, wrist, hw0: 1.25, hw1: 0.90, color: TWIG_WOOD) +
      twig_segment(wrist, finger_a, hw0: 0.78, hw1: 0.42, color: TWIG_WOOD) +
      twig_segment(wrist, finger_b, hw0: 0.72, hw1: 0.40, color: TWIG_WOOD)
  end

  # Articulated waving right twig arm: smooth steady shoulder oscillation with gentle
  # forearm follow-through and three forked twig fingers silhouetted cleanly on the sky.
  def render_waving_arm(wave_phase)
    shoulder = [13.5, 21.5]
    upper_deg = -44.0 + Math.sin(wave_phase) * 16.0
    elbow = step_point(shoulder, upper_deg, 14.5)

    fore_deg = upper_deg - 20.0 + Math.sin(wave_phase - 0.42) * 15.0
    wrist = step_point(elbow, fore_deg, 14.5)

    finger_l = step_point(wrist, fore_deg - 34.0, 6.2)
    finger_m = step_point(wrist, fore_deg + 2.0, 7.6)
    finger_r = step_point(wrist, fore_deg + 36.0, 5.8)

    twig_segment(shoulder, elbow, hw0: 1.75, hw1: 1.30, color: TWIG_DARK) +
      twig_segment(elbow, wrist, hw0: 1.30, hw1: 0.95, color: TWIG_WOOD) +
      twig_segment(elbow, wrist, hw0: 0.48, hw1: 0.34, color: TWIG_LIT).move(left: 0.4, up: 0.45) +
      twig_segment(wrist, finger_l, hw0: 0.82, hw1: 0.44, color: TWIG_WOOD) +
      twig_segment(wrist, finger_m, hw0: 0.86, hw1: 0.46, color: TWIG_LIT) +
      twig_segment(wrist, finger_r, hw0: 0.78, hw1: 0.42, color: TWIG_WOOD)
  end

  def render_scarf(wave_phase)
    flutter = Math.sin(wave_phase + 0.6) * 1.4

    # Draped scarf tail hanging gently over the front-left of the torso.
    tail_spine = Geom.quad_bezier(
      [-6.8, 14.0],
      [-9.2 + flutter * 0.45, 22.5],
      [-7.8 + flutter, 32.0],
      steps: 8
    )
    tail_poly = Geom.tapered_ribbon(tail_spine, start_hw: 3.6, end_hw: 4.3)
    tail_body = Geom.world_path(tail_poly, smooth: true, closed: true).colored(SCARF_RED)

    stripe_p1 = Geom.sample_polyline(tail_spine, 0.62)
    stripe_p2 = Geom.sample_polyline(tail_spine, 0.80)
    tail_stripes = Geom.pill(7.8, 1.5).colored(SCARF_GOLD).rotate(6 + flutter * 2.0)
                     .move(right: stripe_p1[0], down: stripe_p1[1]) +
                   Geom.pill(8.2, 1.5).colored(SCARF_GOLD).rotate(6 + flutter * 2.0)
                     .move(right: stripe_p2[0], down: stripe_p2[1])

    # Tiny cozy fringe ticks at the scarf tail tip.
    tip = tail_spine.last
    fringe = [-2.6, 0.0, 2.6].map do |dx|
      Geom.pill(1.1, 3.0).colored(SCARF_GOLD)
        .rotate(flutter * 3.0)
        .move(right: tip[0] + dx, down: tip[1] + 1.8)
    end.sum(Asobi.nothing)

    # Neck wrap curving cleanly around the collar between head and torso.
    wrap_spine = Geom.quad_bezier([-11.8, 11.2], [0.0, 15.2], [11.8, 11.2], steps: 10)
    wrap_poly = Geom.tapered_ribbon(wrap_spine, start_hw: 3.1, end_hw: 3.1)
    wrap_shadow = Geom.world_path(wrap_poly, smooth: true, closed: true)
                    .colored(SCARF_SHADOW).move(down: 0.9)
    wrap_body = Geom.world_path(wrap_poly, smooth: true, closed: true).colored(SCARF_RED)

    wrap_stripes = [0.24, 0.52, 0.78].map do |frac|
      pt = Geom.sample_polyline(wrap_spine, frac)
      tilt = (frac - 0.5) * -24.0
      Geom.pill(1.7, 6.0).colored(SCARF_GOLD).rotate(tilt).move(right: pt[0], down: pt[1])
    end.sum(Asobi.nothing)

    knot = Asobi.ellipse(7.2, 6.2).colored(SCARF_RED).move(right: -6.8, down: 13.6) +
           Asobi.ellipse(5.0, 3.4).colored(SCARF_SHADOW).opacity(0.45).move(right: -6.2, down: 15.0)

    tail_body + tail_stripes + fringe + wrap_shadow + wrap_body + wrap_stripes + knot
  end

  def render_face
    # Expressive coal eyes with tiny crisp catchlights.
    eye_l = Asobi.circle(1.65).colored(COAL_DARK).move(right: -4.2, down: -1.4) +
            Asobi.circle(0.52).colored(SNOW_PURE).move(right: -4.7, down: -2.0)
    eye_r = Asobi.circle(1.65).colored(COAL_DARK).move(right: 4.2, down: -1.4) +
            Asobi.circle(0.52).colored(SNOW_PURE).move(right: 3.7, down: -2.0)

    # Warm carrot nose pointing slightly right and down.
    carrot_pts = [
      [0.4, -0.3],
      [10.8, 2.4],
      [0.2, 3.3],
      [-0.6, 1.5]
    ]
    carrot_shade_pts = [
      [0.4, 1.8],
      [10.4, 2.5],
      [0.2, 3.3]
    ]
    carrot = Geom.world_path(carrot_pts, smooth: true, closed: true).colored(CARROT_ORANGE) +
             Geom.world_path(carrot_shade_pts, smooth: false, closed: true).colored(CARROT_SHADE).opacity(0.65)

    # Friendly dotted coal smile.
    smile_dots = [
      [-4.6, 4.8], [-2.5, 6.1], [0.0, 6.6], [2.5, 6.1], [4.6, 4.8]
    ].map do |dx, dy|
      Asobi.circle(0.92).colored(COAL_DARK).move(right: dx, down: dy)
    end.sum(Asobi.nothing)

    eye_l + eye_r + smile_dots + carrot
  end

  def render_buttons
    [[0.4, 22.8], [0.7, 29.6], [0.4, 36.4]].map do |bx, by|
      Asobi.circle(2.0).colored(COAL_DARK).move(right: bx, down: by) +
        Asobi.circle(0.65).colored(COAL_RIM).move(right: bx - 0.55, down: by - 0.55)
    end.sum(Asobi.nothing)
  end

  def render_top_hat
    # Local coordinates centered at hat brim center, then rotated slightly & placed on head.
    crown_pts = [[-8.2, 0.0], [-9.4, -15.5], [9.4, -15.5], [8.2, 0.0]]
    crown = Geom.world_path(crown_pts, smooth: false, closed: true)
              .colored(HAT_CHARCOAL).outlined(HAT_HIGHLIGHT, width: 0.65)
    crown_rim = Geom.world_path([[-7.9, -1.0], [-9.0, -15.0], [-5.8, -15.0], [-5.1, -1.0]], closed: true)
                  .colored(HAT_HIGHLIGHT).opacity(0.45)

    ribbon_pts = [[-8.4, -0.4], [-8.8, -4.4], [8.8, -4.4], [8.4, -0.4]]
    ribbon = Geom.world_path(ribbon_pts, smooth: false, closed: true).colored(SCARF_RED)
    buckle = Asobi.rect(3.8, 3.2).colored(SCARF_GOLD).move(right: 2.2, down: -2.4) +
             Asobi.rect(1.8, 1.4).colored(SCARF_RED).move(right: 2.2, down: -2.4)

    brim = Geom.pill(27.5, 4.0).colored(HAT_CHARCOAL).move(down: 0.8)
    brim_top = Geom.pill(25.5, 1.4).colored(HAT_HIGHLIGHT).opacity(0.65).move(down: -0.3)

    # Cozy puff of fresh snow resting across the top-left of the hat crown.
    snow_puff = Asobi.ellipse(11.5, 3.6).colored(SNOW_WHITE).move(right: -2.6, down: -15.8) +
                Asobi.circle(2.4).colored(SNOW_WHITE).move(right: -7.2, down: -15.4) +
                Asobi.circle(2.0).colored(SNOW_MID).opacity(0.7).move(right: 2.4, down: -15.3)

    hat = crown + crown_rim + ribbon + buckle + brim + brim_top + snow_puff
    hat.rotate(-7.5).move(right: -1.4, down: -9.8)
  end

  def render_snowman(t)
    wave_phase = t * WAVE_CYCLES * Ease::TAU

    base_ball = shaded_snowball(0.0, 58.0, 22.0)
    torso_ball = shaded_snowball(0.0, 27.0, 16.5)
    head_ball = shaded_snowball(0.0, 1.5, 12.2)

    Studio.compose(
      render_left_arm(wave_phase),
      render_waving_arm(wave_phase),
      base_ball,
      torso_ball,
      render_buttons,
      head_ball,
      render_scarf(wave_phase),
      render_face,
      render_top_hat
    )
  end

  def render_snow_layer(flakes, t)
    flakes.map do |fl|
      tile_h = fl[:tile_h]
      sway = Math.sin(t * Ease::TAU + fl[:phase]) * fl[:sway_amp]
      fx = fl[:x0] + sway
      y_base = (fl[:y0] + t * tile_h) % tile_h - WRAP_HALF

      copies = []
      y = y_base
      while y <= WRAP_HALF
        dot = Asobi.circle(fl[:r]).colored(fl[:color]).opacity(fl[:alpha]).move(right: fx, down: y)
        if fl[:soft_halo]
          halo = Asobi.circle(fl[:r] * 1.85).colored(fl[:color]).opacity(fl[:alpha] * 0.24)
                   .move(right: fx, down: y)
          copies << (halo + dot)
        else
          copies << dot
        end
        y += tile_h
      end
      copies.sum(Asobi.nothing)
    end.sum(Asobi.nothing)
  end
end

Studio.sketch(preset: :square, on: SnowmanWave::SKY_DEEP, grain: false, seed: 1701) do |stage|
  sky_atmosphere = SnowmanWave.render_sky_atmosphere
  hill = SnowmanWave.render_hill
  stars = SnowmanWave.build_stars(stage.rng(:stars))

  snow_back = SnowmanWave.build_snow_layer(
    stage.rng(:snow_back),
    count:       22,
    tile_h:      198.0,
    r_range:     0.9..1.6,
    alpha_range: 0.36..0.58,
    sway_range:  5.0..10.0,
    color:       SnowmanWave::SNOW_BACK_FLAKE
  )
  snow_mid = SnowmanWave.build_snow_layer(
    stage.rng(:snow_mid),
    count:       18,
    tile_h:      264.0,
    r_range:     1.5..2.4,
    alpha_range: 0.56..0.78,
    sway_range:  7.0..13.0,
    color:       SnowmanWave::SNOW_MID_FLAKE
  )
  snow_front = SnowmanWave.build_snow_layer(
    stage.rng(:snow_front),
    count:       16,
    tile_h:      396.0,
    r_range:     2.2..3.3,
    alpha_range: 0.78..0.95,
    sway_range:  9.0..15.0,
    color:       SnowmanWave::SNOW_PURE,
    soft_halo:   true
  )

  nothing.animate(every: SnowmanWave::LOOP_DURATION) do |_picture, t|
    Studio.compose(
      sky_atmosphere,
      SnowmanWave.render_stars(stars, t),
      SnowmanWave.render_moon(t),
      SnowmanWave.render_snow_layer(snow_back, t),
      hill,
      SnowmanWave.render_snowman(t),
      SnowmanWave.render_snow_layer(snow_mid, t),
      SnowmanWave.render_snow_layer(snow_front, t)
    )
  end
end
