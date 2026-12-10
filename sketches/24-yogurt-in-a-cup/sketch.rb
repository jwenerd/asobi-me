# frozen_string_literal: true

require_relative "../../lib/studio"

# 24 — Yogurt in a Cup
# Hand-drawn 4-beat looping animation (360x360, 5.0s seamless loop):
# a blank 3/4 top-down tapered yogurt cup pops onto a warm apricot canvas,
# its electric sky-blue foil lid wiggles and peels off on its own, toasted
# granola and bright berries tumble into the creamy yogurt swirl with a splash
# and ripple, and after a hero beat the cup winds up and zips off-screen.

module YogurtInACup
  BG_CREAM        = "#FFF3E0"
  CUP_WHITE       = "#FFFFFF"
  CUP_RIDGE       = "#E6D9CB"
  YOGURT_WHITE    = "#FAF3E6"
  YOGURT_CREAM    = "#EFE5D4"
  SHADOW_TAUPE    = "#EAD8C0"

  FOIL_BLUE       = "#29B6F6"
  FOIL_SHEEN      = "#81D4FA"
  FOIL_UNDERSIDE  = "#E1F5FE"

  BERRY_RED       = "#FF3D57"
  BERRY_CORE      = "#FFD6DC"
  BERRY_GLINT     = "#FF8A9A"

  BLUEBERRY_IND   = "#3D5AFE"
  BLUEBERRY_GLINT = "#8C9EFF"

  GRANOLA_GOLD    = "#FFB300"
  GRANOLA_TOAST   = "#C67C00"

  INK             = "#261C1A"

  LOOP_DURATION   = 5.0
  FPS             = 30.0
  BOIL_FRAMES     = 3.0
  # Phase-shift t=0 into the Beat 4 hero hold so the default gallery poster SVG
  # shows the finished topped yogurt cup while looping seamlessly through all 4 beats.
  HERO_PHASE_OFFSET = 0.77

  # Cup geometry in local coordinates (origin at [0, 0], invisible floor at FLOOR_Y).
  FLOOR_Y         = 90.0
  RIM_Y           = -22.0
  RIM_RX          = 75.0
  RIM_RY          = 27.5
  INNER_RX        = 67.0
  INNER_RY        = 23.0
  BASE_HALF_W     = 50.0
  BASE_Y          = 76.0

  # Beat timestamps (seconds within 5.0s loop)
  T_ENTER_START   = 0.15
  T_ENTER_END     = 0.65
  T_WIGGLE_START  = 0.68
  T_WIGGLE_END    = 1.04
  T_LIFT_START    = 1.05
  T_LIFT_END      = 1.25
  T_PEEL_END      = 1.76
  T_FLICK_END     = 2.12
  T_IMPACT        = 3.08
  T_EXIT_WINDUP   = 4.30
  T_EXIT_GO       = 4.52
  T_EXIT_DONE     = 4.86

  Ease = Studio::Ease
  Geom = Studio::Geometry

  # Deterministic staggered toppings (granola first, then fruit, hero raspberry last).
  TOPPINGS = [
    { kind: :granola,    tx: -34.0, ty: -23.0, rot: -18.0, size: 1.05, start: 2.10, land: 2.44, seed: 11 },
    { kind: :granola,    tx: 16.0,  ty: -29.0, rot: 24.0,  size: 0.96, start: 2.18, land: 2.52, seed: 22 },
    { kind: :granola,    tx: -10.0, ty: -15.0, rot: 11.0,  size: 1.10, start: 2.26, land: 2.60, seed: 33 },
    { kind: :granola,    tx: 38.0,  ty: -20.0, rot: -26.0, size: 0.92, start: 2.34, land: 2.67, seed: 44 },
    { kind: :granola,    tx: 6.0,   ty: -22.0, rot: 40.0,  size: 0.88, start: 2.40, land: 2.72, seed: 55 },
    { kind: :strawberry, tx: -23.0, ty: -25.0, rot: -22.0, size: 1.06, start: 2.48, land: 2.84, seed: 66 },
    { kind: :blueberry,  tx: 29.0,  ty: -24.0, rot: 14.0,  size: 1.02, start: 2.56, land: 2.90, seed: 77 },
    { kind: :strawberry, tx: 18.0,  ty: -16.0, rot: 28.0,  size: 1.00, start: 2.64, land: 2.98, seed: 88 },
    { kind: :blueberry,  tx: -38.0, ty: -17.0, rot: -15.0, size: 0.96, start: 2.70, land: 3.02, seed: 99 },
    { kind: :blueberry,  tx: -5.0,  ty: -30.0, rot: 8.0,   size: 0.94, start: 2.74, land: 3.05, seed: 110 },
    { kind: :raspberry,  tx: -2.0,  ty: -20.0, rot: -6.0,  size: 1.08, start: 2.72, land: T_IMPACT, seed: 121 }
  ].freeze

  module_function

  # Pure deterministic pseudo-random in [-1.0, 1.0] for hand-drawn line boil.
  def hash_signed(key)
    v = Math.sin(Float(key) * 127.1 + 311.7) * 43_758.5453
    (v - v.floor) * 2.0 - 1.0
  end

  # Quantized boil step (changes every 3 frames at 30 fps -> 10 fps hand-drawn boil).
  def boil_step_for(t)
    ((Float(t) * LOOP_DURATION * FPS) / BOIL_FRAMES).floor % 50
  end

  def boil_points(points, boil, seed, amp: 1.05, closed: false)
    pts = points.each_with_index.map do |(px, py), idx|
      base_key = seed * 97.3 + idx * 13.7 + boil * 29.1
      dx = hash_signed(base_key) * amp
      dy = hash_signed(base_key + 53.9) * amp
      [Float(px) + dx, Float(py) + dy]
    end
    pts[-1] = pts[0] if closed && pts.size > 2
    pts
  end

  def ellipse_points(cx, cy, rx, ry, steps: 28, start_deg: 0.0, end_deg: 360.0)
    (0..steps).map do |idx|
      deg = Ease.lerp(start_deg, end_deg, Float(idx) / steps)
      rad = deg * Math::PI / 180.0
      [cx + rx * Math.cos(rad), cy + ry * Math.sin(rad)]
    end
  end

  def inked_polygon(points, fill:, boil:, seed:, stroke_w: 3.0, amp: 0.95, smooth: true)
    fill_pts = boil_points(points, boil, seed, amp: amp * 0.55)
    ink_pts = boil_points(points, boil, seed + 7, amp:)
    fill_shape = Geom.world_path(fill_pts, smooth:, closed: true).colored(fill)
    ink_shape = Geom.world_path(ink_pts, smooth:, closed: true).outlined(INK, width: stroke_w)
    fill_shape + ink_shape
  end

  def inked_stroke(points, color: INK, width: 2.6, boil: 0, seed: 1, amp: 0.85, smooth: true)
    pts = boil_points(points, boil, seed, amp:)
    Geom.world_path(pts, smooth:, closed: false).outlined(color, width:)
  end

  # --- Cup & Yogurt Layers ---------------------------------------------------

  def build_cup_body(boil)
    body_pts = [
      [-RIM_RX + 3.0, RIM_Y + 4.0],
      [-69.0, 12.0],
      [-61.0, 46.0],
      [-BASE_HALF_W, BASE_Y],
      [-26.0, FLOOR_Y - 1.5],
      [0.0, FLOOR_Y + 1.5],
      [26.0, FLOOR_Y - 1.5],
      [BASE_HALF_W, BASE_Y],
      [61.0, 46.0],
      [69.0, 12.0],
      [RIM_RX - 3.0, RIM_Y + 4.0]
    ]
    body = inked_polygon(body_pts, fill: CUP_WHITE, boil:, seed: 101, stroke_w: 3.2, amp: 1.05, smooth: true)

    # Subtle molded plastic tub contour ridges (blank cup, zero logos/text).
    upper_ridge_pts = [
      [-64.0, 4.0],
      [-32.0, 15.0],
      [0.0, 18.0],
      [32.0, 15.0],
      [64.0, 4.0]
    ]
    lower_ridge_pts = [
      [-51.0, 52.0],
      [-22.0, 61.0],
      [0.0, 63.0],
      [22.0, 61.0],
      [51.0, 52.0]
    ]
    upper_ridge = inked_stroke(upper_ridge_pts, color: CUP_RIDGE, width: 2.6, boil:, seed: 109, amp: 0.8)
    lower_ridge = inked_stroke(lower_ridge_pts, color: CUP_RIDGE, width: 2.2, boil:, seed: 113, amp: 0.75)

    # Subtle vertical-taper ink tick on the left side for hand-drawn marker depth.
    side_tick = inked_stroke(
      [[-58.0, 18.0], [-52.0, 42.0], [-45.5, 62.0]],
      color: CUP_RIDGE, width: 2.1, boil:, seed: 117, amp: 0.65
    )

    # Flanged top lip of the plastic cup (3/4 top-down ellipse).
    flange_lower = ellipse_points(0.0, RIM_Y + 5.0, RIM_RX + 4.5, RIM_RY + 2.5, steps: 28, start_deg: 0.0,
                                                                                end_deg: 180.0)
    flange_upper = ellipse_points(0.0, RIM_Y, RIM_RX + 4.5, RIM_RY + 2.5, steps: 28, start_deg: 180.0, end_deg: 360.0)
    flange_band = inked_polygon(flange_lower + flange_upper, fill: CUP_WHITE, boil:, seed: 121, stroke_w: 3.1, amp: 0.9)

    rim_outer_pts = ellipse_points(0.0, RIM_Y, RIM_RX + 3.5, RIM_RY + 2.0, steps: 28)
    rim_outer = inked_polygon(rim_outer_pts[0...-1], fill: CUP_WHITE, boil:, seed: 127, stroke_w: 3.0, amp: 0.9)

    Studio.compose(body, upper_ridge, lower_ridge, side_tick, flange_band, rim_outer)
  end

  def build_yogurt_surface(boil, sec)
    yogurt_pts = ellipse_points(0.0, RIM_Y, INNER_RX, INNER_RY, steps: 26)[0...-1]
    yogurt_fill = inked_polygon(yogurt_pts, fill: YOGURT_WHITE, boil:, seed: 201, stroke_w: 2.6, amp: 0.8)

    # Soft off-white sculpted cream shadow crescent on the inner back rim.
    crescent_pts = ellipse_points(0.0, RIM_Y - 1.5, INNER_RX - 5.0, INNER_RY - 4.0,
                                  steps: 14, start_deg: 200.0, end_deg: 340.0)
    crescent = inked_stroke(crescent_pts, color: YOGURT_CREAM, width: 4.0, boil:, seed: 205, amp: 0.6)

    # Crisp hand-drawn yogurt swirl spiraling cleanly toward a little center peak.
    swirl_pts = (0..22).map do |idx|
      u = Float(idx) / 22.0
      angle = u * 2.35 * Math::PI + 0.35
      rad = Ease.lerp(0.76, 0.06, u)
      [
        INNER_RX * 0.78 * rad * Math.cos(angle),
        RIM_Y + INNER_RY * 0.76 * rad * Math.sin(angle) - (u > 0.85 ? (u - 0.85) * 14.0 : 0.0)
      ]
    end
    swirl = inked_stroke(swirl_pts, color: INK, width: 2.3, boil:, seed: 211, amp: 0.75)

    ripple = build_impact_ripple(boil, sec)

    Studio.compose(yogurt_fill, crescent, swirl, ripple)
  end

  def build_impact_ripple(boil, sec)
    return Asobi.nothing if sec < T_IMPACT || sec > T_IMPACT + 0.48

    u = Ease.remap(sec, T_IMPACT, T_IMPACT + 0.48)
    e = Ease.out_cubic(u)
    rx = Ease.lerp(8.0, 44.0, e)
    ry = Ease.lerp(3.5, 15.5, e)
    alpha = (1.0 - Ease.smoothstep(u)) * 0.85

    pts = ellipse_points(-2.0, RIM_Y + 2.0, rx, ry, steps: 20)
    ring_a = inked_stroke(pts, color: INK, width: Ease.lerp(2.3, 1.1, e), boil:, seed: 233, amp: 0.6).opacity(alpha)

    if u > 0.14
      u2 = Ease.remap(u, 0.14, 1.0)
      e2 = Ease.out_cubic(u2)
      pts2 = ellipse_points(-2.0, RIM_Y + 2.0, Ease.lerp(6.0, 29.0, e2), Ease.lerp(2.5, 10.0, e2), steps: 18)
      ring_b = inked_stroke(pts2, color: INK, width: 1.5, boil:, seed: 239, amp: 0.5)
                 .opacity((1.0 - Ease.smoothstep(u2)) * 0.65)
      ring_a + ring_b
    else
      ring_a
    end
  end

  # --- Toppings & Splash Droplets --------------------------------------------

  def build_granola(boil, seed, size)
    base = [
      [-10.5, -3.0], [-6.5, -8.5], [1.5, -9.0], [9.5, -4.5],
      [10.0, 3.0], [4.5, 8.0], [-4.5, 7.5], [-10.0, 3.5]
    ].map { |px, py| [px * size, py * size] }

    nugget = inked_polygon(base, fill: GRANOLA_GOLD, boil:, seed:, stroke_w: 2.3, amp: 0.75, smooth: false)
    fleck_a = Asobi.circle(1.7 * size).colored(GRANOLA_TOAST).move(right: -3.2 * size, down: -1.5 * size)
    fleck_b = Asobi.circle(1.4 * size).colored(GRANOLA_TOAST).move(right: 3.8 * size, down: 2.1 * size)
    fleck_c = Asobi.circle(1.2 * size).colored(CUP_WHITE).opacity(0.7).move(right: 1.2 * size, down: -4.0 * size)
    Studio.compose(nugget, fleck_a, fleck_b, fleck_c)
  end

  def build_strawberry(boil, seed, size)
    outer_pts = [
      [0.0, -11.0], [8.5, -10.0], [12.5, -2.5], [8.0, 6.5],
      [0.0, 11.5], [-8.0, 6.5], [-12.5, -2.5], [-8.5, -10.0]
    ].map { |px, py| [px * size, py * size] }

    inner_pts = [
      [0.0, -6.2], [5.0, -5.2], [6.8, -0.8], [4.0, 4.2],
      [0.0, 6.4], [-4.0, 4.2], [-6.8, -0.8], [-5.0, -5.2]
    ].map { |px, py| [px * size, py * size] }

    body = inked_polygon(outer_pts, fill: BERRY_RED, boil:, seed:, stroke_w: 2.4, amp: 0.65, smooth: true)
    core = Geom.world_path(boil_points(inner_pts, boil, seed + 3, amp: 0.4), smooth: true, closed: true)
             .colored(BERRY_CORE)

    seeds = [
      [-6.5, -3.0], [6.5, -3.0], [-4.8, 3.8], [4.8, 3.8], [0.0, -7.8], [0.0, 7.6]
    ].map do |sx, sy|
      Asobi.ellipse(1.4 * size, 2.2 * size).colored(GRANOLA_GOLD).move(right: sx * size, down: sy * size)
    end.sum(Asobi.nothing)

    Studio.compose(body, core, seeds)
  end

  def build_blueberry(boil, seed, size)
    pts = ellipse_points(0.0, 0.0, 8.2 * size, 7.2 * size, steps: 14)[0...-1]
    berry = inked_polygon(pts, fill: BLUEBERRY_IND, boil:, seed:, stroke_w: 2.3, amp: 0.55, smooth: true)
    glint = Asobi.ellipse(2.6 * size, 1.7 * size).colored(BLUEBERRY_GLINT).rotate(-25.0)
              .move(right: -2.6 * size, down: -2.4 * size)
    crown_a = Geom.world_path([[1.4 * size, -1.8 * size], [4.6 * size, -3.2 * size]], smooth: false)
                .outlined(INK, width: 1.5)
    crown_b = Geom.world_path([[2.2 * size, -4.0 * size], [4.0 * size, -0.8 * size]], smooth: false)
                .outlined(INK, width: 1.5)
    Studio.compose(berry, glint, crown_a, crown_b)
  end

  def build_raspberry(boil, seed, size)
    # Bumpy drupelet cluster silhouette for the hero berry.
    drupelets = [
      [-5.5, -5.0, 4.6], [0.0, -6.5, 4.8], [5.5, -5.0, 4.6],
      [-7.2, 0.5, 4.7],  [0.0, -0.5, 5.2], [7.2, 0.5, 4.7],
      [-4.2, 6.2, 4.5],  [4.2, 6.2, 4.5],  [0.0, 8.2, 4.2]
    ]
    outline_ring = drupelets.map do |dx, dy, r|
      Asobi.circle((r + 2.1) * size).colored(INK).move(right: dx * size, down: dy * size)
    end.sum(Asobi.nothing)

    berries = drupelets.each_with_index.map do |(dx, dy, r), idx|
      jx = hash_signed(seed + idx * 17 + boil * 7) * 0.45
      jy = hash_signed(seed + idx * 23 + boil * 11) * 0.45
      Asobi.circle(r * size).colored(BERRY_RED).move(right: dx * size + jx, down: dy * size + jy)
    end.sum(Asobi.nothing)

    glints = [[-5.0, -5.6], [0.2, -7.0], [-6.8, -0.2], [0.5, -1.0], [5.2, -5.2]].map do |gx, gy|
      Asobi.circle(1.35 * size).colored(BERRY_GLINT).move(right: gx * size, down: gy * size)
    end.sum(Asobi.nothing)

    Studio.compose(outline_ring, berries, glints)
  end

  def render_topping_item(spec, boil, sec)
    return Asobi.nothing if sec < spec[:start]

    art = case spec[:kind]
          when :granola    then build_granola(boil, spec[:seed], spec[:size])
          when :strawberry then build_strawberry(boil, spec[:seed], spec[:size])
          when :blueberry  then build_blueberry(boil, spec[:seed], spec[:size])
          when :raspberry  then build_raspberry(boil, spec[:seed], spec[:size])
          end

    if sec < spec[:land]
      u = Ease.remap(sec, spec[:start], spec[:land])
      y = Ease.lerp(-215.0, spec[:ty], u * u)
      x = spec[:tx] + Math.sin(u * Math::PI) * (spec[:seed].even? ? -6.0 : 6.0)
      rot = spec[:rot] + (1.0 - u) * (spec[:seed].even? ? -55.0 : 55.0)
      art.rotate(rot).move(right: x, down: y)
    else
      bounce_dur = spec[:kind] == :raspberry ? 0.28 : 0.20
      bu = Ease.remap(sec, spec[:land], spec[:land] + bounce_dur)
      bounce_h = spec[:kind] == :granola ? 5.5 : 8.5
      dy = bu < 1.0 ? -Math.sin(bu * Math::PI) * bounce_h * (1.0 - bu * 0.45) : 0.0
      squash = bu < 0.25 ? Math.sin((bu / 0.25) * Math::PI) * 0.14 : 0.0
      art.scale(width: 1.0 + squash, height: 1.0 - squash * 0.85)
        .rotate(spec[:rot])
        .move(right: spec[:tx], down: spec[:ty] + dy)
    end
  end

  def render_toppings(boil, sec)
    TOPPINGS.map { |spec| render_topping_item(spec, boil, sec) }.sum(Asobi.nothing)
  end

  def render_splash_droplets(boil, sec)
    return Asobi.nothing if sec < T_IMPACT || sec > T_IMPACT + 0.44

    u = Ease.remap(sec, T_IMPACT, T_IMPACT + 0.44)
    drops = [
      { vx: -34.0, peak: 42.0, r: 4.4, seed: 301, delay: 0.0 },
      { vx: 8.0,   peak: 54.0, r: 5.0, seed: 307, delay: 0.03 },
      { vx: 38.0,  peak: 36.0, r: 3.9, seed: 313, delay: 0.05 }
    ]

    drops.map do |d|
      du = Ease.remap(u, d[:delay], 1.0)
      next Asobi.nothing if du <= 0.0 || du >= 1.0

      px = -2.0 + d[:vx] * du
      py = (RIM_Y + 2.0) - 4.0 * d[:peak] * du * (1.0 - du)
      scale = Math.sin(du * Math::PI)**0.45
      r = d[:r] * scale
      pts = [
        [0.0, -r * 1.45],
        [r * 0.95, 0.0],
        [r * 0.65, r * 0.95],
        [0.0, r * 1.15],
        [-r * 0.65, r * 0.95],
        [-r * 0.95, 0.0]
      ]
      tilt = (d[:vx] * 0.7) * (1.0 - 2.0 * du)
      inked_polygon(pts, fill: YOGURT_WHITE, boil:, seed: d[:seed], stroke_w: 2.0, amp: 0.45, smooth: true)
        .rotate(tilt)
        .move(right: px, down: py)
    end.sum(Asobi.nothing)
  end

  # --- Self-Peeling Foil Lid -------------------------------------------------

  def build_pull_tab(boil, lift_y: 0.0, wiggle_deg: 0.0)
    # Front-left pull-tab anchored to the rim edge around (-58, -4).
    tab_pts = [
      [0.0, -7.0],
      [-18.0, -5.5],
      [-26.0, 2.0],
      [-22.0, 10.5],
      [-6.0, 9.5],
      [4.0, 4.5]
    ]
    inked_polygon(tab_pts, fill: FOIL_BLUE, boil:, seed: 401, stroke_w: 2.8, amp: 0.75, smooth: true)
      .rotate(wiggle_deg)
      .move(right: -56.0, down: RIM_Y + 18.0 - lift_y)
  end

  def render_closed_foil(boil, sec)
    lid_pts = ellipse_points(0.0, RIM_Y - 1.0, RIM_RX + 4.0, RIM_RY + 2.5, steps: 28)[0...-1]
    lid = inked_polygon(lid_pts, fill: FOIL_BLUE, boil:, seed: 411, stroke_w: 3.1, amp: 0.9, smooth: true)

    sheen_a = inked_stroke([[-38.0, RIM_Y - 12.0], [-12.0, RIM_Y - 16.5], [14.0, RIM_Y - 15.0]],
                           color: FOIL_SHEEN, width: 3.4, boil:, seed: 417, amp: 0.5)
    sheen_b = inked_stroke([[24.0, RIM_Y - 12.0], [38.0, RIM_Y - 8.5]],
                           color: FOIL_SHEEN, width: 2.8, boil:, seed: 419, amp: 0.45)

    wiggle_deg = 0.0
    if sec.between?(T_WIGGLE_START, T_WIGGLE_END)
      wu = Ease.remap(sec, T_WIGGLE_START, T_WIGGLE_END)
      wiggle_deg = Math.sin(wu * 2.0 * Ease::TAU) * 16.0 * Math.sin(wu * Math::PI)
    end

    lift_y = 0.0
    if sec >= T_LIFT_START && sec < T_LIFT_END
      lu = Ease.smoothstep(Ease.remap(sec, T_LIFT_START, T_LIFT_END))
      lift_y = lu * 14.0
      wiggle_deg = lu * 24.0
    end

    tab = build_pull_tab(boil, lift_y:, wiggle_deg:)
    Studio.compose(tab, lid, sheen_a, sheen_b)
  end

  def render_peeling_foil(boil, peel)
    # Peel sweeps diagonally from front-left (-1.0) to back-right (+1.0).
    p = Ease.in_out_cubic(peel)
    crease_s = Ease.lerp(-0.92, 0.96, p)
    dir_x = 0.86
    dir_y = -0.51

    rx = RIM_RX + 4.0
    ry = RIM_RY + 2.5
    raw_pts = ellipse_points(0.0, RIM_Y - 1.0, rx, ry, steps: 36)[0...-1]

    unpeeled = []
    peeled = []
    raw_pts.each do |px, py|
      nx = px / rx
      ny = (py - (RIM_Y - 1.0)) / ry
      proj = nx * dir_x + ny * dir_y
      if proj >= crease_s
        unpeeled << [px, py]
      else
        peeled << [px, py, crease_s - proj]
      end
    end

    parts = []

    if unpeeled.size >= 3
      parts << inked_polygon(unpeeled, fill: FOIL_BLUE, boil:, seed: 431, stroke_w: 3.0, amp: 0.85, smooth: true)
    end

    # Curled-back foil flap rolling smoothly over the crease toward the back-right.
    if peeled.size >= 3
      curled_pts = peeled.map do |px, py, dist|
        lift = dist * 54.0 + Math.sin([dist * 2.4, Math::PI].min) * 20.0
        shift_x = dist * dir_x * rx * 1.15
        shift_y = dist * dir_y * ry * 0.95 - lift
        [px + shift_x, py + shift_y]
      end
      parts << inked_polygon(curled_pts, fill: FOIL_UNDERSIDE, boil:, seed: 443, stroke_w: 3.0, amp: 0.95, smooth: true)

      # Thin blue outer edge highlight along the curling roll lip.
      lip_pts = curled_pts.select.with_index { |_, i| (i % 2).zero? }
      parts << inked_stroke(lip_pts, color: FOIL_BLUE, width: 2.6, boil:, seed: 449, amp: 0.6) if lip_pts.size >= 2
    end

    Studio.compose(*parts)
  end

  def render_fluttering_foil(boil, sec)
    u = Ease.remap(sec, T_PEEL_END, T_FLICK_END)
    e = Ease.in_cubic(u)

    # Ribbon-like curled foil fluttering off the top-right corner like a falling/rising leaf.
    cx = Ease.lerp(54.0, 235.0, e) + Math.sin(u * 2.5 * Math::PI) * 14.0
    cy = Ease.lerp(RIM_Y - 46.0, -215.0, Ease.out_cubic(u) * 0.45 + e * 0.55) - Math.sin(u * Math::PI) * 24.0
    rot = Ease.lerp(-18.0, 52.0, u) + Math.sin(u * 3.0 * Math::PI) * 22.0
    sc = Ease.lerp(1.0, 0.78, u)

    ribbon_pts = [
      [-34.0, 10.0], [-14.0, -14.0], [16.0, -18.0], [36.0, -4.0],
      [22.0, 12.0], [0.0, 14.0], [-22.0, 18.0]
    ]
    ribbon = inked_polygon(ribbon_pts, fill: FOIL_UNDERSIDE, boil:, seed: 461, stroke_w: 2.8, amp: 0.95, smooth: true)
    stripe = inked_stroke([[-24.0, 6.0], [0.0, -4.0], [26.0, -2.0]],
                          color: FOIL_BLUE, width: 3.4, boil:, seed: 467, amp: 0.7)

    (ribbon + stripe).scale(sc).rotate(rot).move(right: cx, down: cy)
  end

  def render_foil_on_cup(boil, sec)
    if sec < T_LIFT_END
      render_closed_foil(boil, sec)
    elsif sec < T_PEEL_END
      peel = Ease.remap(sec, T_LIFT_END, T_PEEL_END)
      render_peeling_foil(boil, peel)
    else
      Asobi.nothing
    end
  end

  # --- Cup Motion & World Effects --------------------------------------------

  def cup_transform(sec)
    tx = 0.0
    ty = 0.0
    sx = 1.0
    sy = 1.0
    rot = 0.0
    visible = true

    if sec < T_ENTER_START || sec >= T_EXIT_DONE
      return { visible: false }
    elsif sec < T_ENTER_END
      # Beat 1: Pop onto the center with bouncy squash-and-stretch.
      u = Ease.remap(sec, T_ENTER_START, T_ENTER_END)
      if u < 0.42
        eu = Ease.out_cubic(u / 0.42)
        sc = Ease.lerp(0.05, 1.06, eu)
        sx = sc * Ease.lerp(0.84, 0.94, eu)
        sy = sc * Ease.lerp(1.22, 1.08, eu)
        ty = Ease.lerp(-42.0, 0.0, eu * eu)
      elsif u < 0.72
        su = (u - 0.42) / 0.30
        sq = Math.sin(su * Math::PI)
        sx = 1.0 + 0.14 * sq
        sy = 1.0 - 0.13 * sq
      else
        ru = (u - 0.72) / 0.28
        rb = Math.sin(ru * Math::PI)
        sx = 1.0 - 0.04 * rb
        sy = 1.0 + 0.045 * rb
      end
    elsif sec >= T_IMPACT && sec < T_IMPACT + 0.26
      # Beat 3: Subtle impact micro-squish when the heaviest berry lands.
      iu = Ease.remap(sec, T_IMPACT, T_IMPACT + 0.26)
      sq = Math.sin(iu * Math::PI) * (1.0 - iu * 0.5)
      sx = 1.0 + 0.045 * sq
      sy = 1.0 - 0.045 * sq
    elsif sec >= T_EXIT_WINDUP && sec < T_EXIT_GO
      # Beat 4: Backward anticipation tilt before zipping off.
      wu = Ease.in_out_cubic(Ease.remap(sec, T_EXIT_WINDUP, T_EXIT_GO))
      rot = Ease.lerp(0.0, -12.0, wu)
      tx = Ease.lerp(0.0, -14.0, wu)
      sx = Ease.lerp(1.0, 0.93, wu)
      sy = Ease.lerp(1.0, 1.06, wu)
    elsif sec >= T_EXIT_GO
      # Beat 4: Snappy zip off the right edge of the screen.
      zu = Ease.remap(sec, T_EXIT_GO, T_EXIT_DONE)
      ez = Ease.in_cubic(zu)
      tx = Ease.lerp(-14.0, 290.0, ez)
      rot = Ease.lerp(-12.0, 13.0, Ease.out_cubic([zu * 1.8, 1.0].min))
      sx = Ease.lerp(0.93, 1.14, Ease.out_cubic(zu))
      sy = Ease.lerp(1.06, 0.90, Ease.out_cubic(zu))
    end

    { visible:, tx:, ty:, sx:, sy:, rot: }
  end

  def render_shadow(xf, boil)
    return Asobi.nothing unless xf[:visible]

    lift_factor = Ease.clamp(1.0 - (-xf[:ty] / 70.0), 0.35, 1.0)
    rx = 58.0 * xf[:sx] * lift_factor
    ry = 13.0 * lift_factor
    pts = ellipse_points(0.0, 0.0, rx, ry, steps: 18)[0...-1]
    Geom.world_path(boil_points(pts, boil, 501, amp: 0.65), smooth: true, closed: true)
      .colored(SHADOW_TAUPE)
      .move(right: xf[:tx], down: FLOOR_Y + 3.0)
  end

  def render_speed_lines(boil, sec)
    return Asobi.nothing if sec < T_EXIT_GO + 0.03 || sec > T_EXIT_DONE + 0.05

    u = Ease.remap(sec, T_EXIT_GO + 0.03, T_EXIT_DONE + 0.05)
    alpha = Math.sin(u * Math::PI)**0.65
    drift = Ease.out_cubic(u) * 65.0

    lines = [
      { y: -18.0, x0: -115.0 + drift, len: 64.0, w: 2.8, seed: 601 },
      { y: 22.0,  x0: -135.0 + drift * 1.15, len: 82.0, w: 3.1, seed: 607 },
      { y: 58.0,  x0: -98.0 + drift * 0.9, len: 52.0, w: 2.4, seed: 613 }
    ]

    lines.map do |ln|
      pts = [[ln[:x0], ln[:y]], [ln[:x0] + ln[:len] * 0.5, ln[:y] - 1.2], [ln[:x0] + ln[:len], ln[:y]]]
      inked_stroke(pts, color: INK, width: ln[:w], boil:, seed: ln[:seed], amp: 0.7).opacity(alpha)
    end.sum(Asobi.nothing)
  end

  def render_frame(t)
    loop_t = (Float(t) + HERO_PHASE_OFFSET) % 1.0
    sec = loop_t * LOOP_DURATION
    boil = boil_step_for(t)
    xf = cup_transform(sec)

    shadow = render_shadow(xf, boil)
    speed_lines = render_speed_lines(boil, sec)

    cup_assembly = if xf[:visible]
                     raw_cup = Studio.compose(
                       build_cup_body(boil),
                       build_yogurt_surface(boil, sec),
                       render_toppings(boil, sec),
                       render_splash_droplets(boil, sec),
                       render_foil_on_cup(boil, sec)
                     )
                     # Pivot squash-and-stretch and tilt around the invisible floor [0, FLOOR_Y].
                     raw_cup
                       .move(up: FLOOR_Y)
                       .scale(width: xf[:sx], height: xf[:sy])
                       .rotate(xf[:rot])
                       .move(right: xf[:tx], down: FLOOR_Y + xf[:ty])
                   else
                     Asobi.nothing
                   end

    flutter_foil = sec.between?(T_PEEL_END, T_FLICK_END) ? render_fluttering_foil(boil, sec) : Asobi.nothing

    Studio.compose(shadow, speed_lines, cup_assembly, flutter_foil)
  end
end

Studio.sketch(preset: :square, on: YogurtInACup::BG_CREAM, grain: true, seed: 2401) do |_stage|
  nothing.animate(every: YogurtInACup::LOOP_DURATION) do |_picture, t|
    YogurtInACup.render_frame(t)
  end
end
