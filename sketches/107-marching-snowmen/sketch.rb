# frozen_string_literal: true

require_relative "../../lib/studio"

module MarchingSnowmen
  PAPER = [480, 270].freeze
  LOOP_SECONDS = 6.0
  SEED = 157
  TAU = Studio::Ease::TAU

  # Palette sampled directly from the issue #157 reference SVG (604x230).
  BG       = "#a0b4b2"
  CREAM    = "#ebe7d8"
  SHADOW   = "#d2cebf"
  INK      = "#141412"
  CARROT   = "#dd7b31"
  TWIG     = "#5c3c26"
  GROUND   = "#8fa3a1"

  STROKE_W = 1.75
  GROUND_Y = 76.0
  SPACING  = 90.0

  # Five snowmen matching the exact left-to-right colorways from the reference SVG.
  # pose: [left_shoulder_deg, left_elbow_deg, right_shoulder_deg, right_elbow_deg]
  # Angles are in degrees in screen coords (+x right, +y down, 0 = right, 90 = down, -90 = up).
  SNOWMEN = [
    { name: :blue_yellow,  hat: "#2860aa", band: "#f6ed51", x: -SPACING * 2, pose: [152, 110, -28, -58] },
    { name: :green_blue,   hat: "#4ca85d", band: "#2860aa", x: -SPACING,     pose: [158, 134,  16,  -4] },
    { name: :yellow_cyan,  hat: "#f6ed51", band: "#50afe6", x: 0.0,          pose: [148, 122,  14,  -6], hero: true },
    { name: :orange_green, hat: "#dd7b31", band: "#4ca85d", x: SPACING,      pose: [164, 146, -12, -38] },
    { name: :pink_blue,    hat: "#e59cb9", band: "#2860aa", x: SPACING * 2,  pose: [156, 126, -24, -64] }
  ].freeze

  module_function

  # Deterministic background and foreground snow specks that loop seamlessly.
  def build_snow_flakes(count:, radius_range:, opacity_range:, loops:, rng:)
    Array.new(count) do
      {
        x:         rng.rand(-250.0..250.0),
        y0:        rng.rand(-150.0..150.0),
        r:         rng.rand(radius_range),
        opacity:   rng.rand(opacity_range),
        drift_amp: rng.rand(4.0..11.0),
        drift_ph:  rng.rand(0.0..TAU),
        drift_fr:  rng.rand(1..2),
        loops:
      }
    end
  end

  def render_snow_flakes(flakes, t)
    Studio.compose(
      flakes.map do |f|
        y = ((f[:y0] + 150.0 + (t * f[:loops] * 300.0)) % 300.0) - 150.0
        x = f[:x] + (Math.sin((TAU * f[:drift_fr] * t) + f[:drift_ph]) * f[:drift_amp])
        Asobi.circle(f[:r]).colored(CREAM).opacity(f[:opacity]).move(right: x, down: y)
      end
    )
  end

  # Clean outlined stroke helper matching the reference SVG's uniform rounded ink line.
  def ink_ellipse(rx, ry, cx, cy, fill: CREAM, stroke_w: STROKE_W)
    Asobi.ellipse(rx * 2.0, ry * 2.0)
      .colored(fill)
      .stroke(INK, width: stroke_w)
      .move(right: cx, down: cy)
  end

  def stroke_arc_path(points, color: SHADOW, width: 2.2, smooth: true)
    Studio::Geometry.world_path(points, smooth:, closed: false)
      .colored(:none)
      .stroke(color, width:)
  end

  # Clean articulated forked twig arm: draws uniform ink casing then warm brown core.
  def render_twig_arm(shoulder, elbow, wrist, fork_angle_deg)
    u_dir = Studio::Geometry.polar_point(8.5, fork_angle_deg - 24.0, origin: wrist)
    l_dir = Studio::Geometry.polar_point(7.2, fork_angle_deg + 26.0, origin: wrist)

    main_pts = [shoulder, elbow, wrist]
    prongs = [[wrist, u_dir], [wrist, l_dir]]

    ink_w = 5.4
    fill_w = 2.7

    ink_layer = Studio.compose(
      Studio::Geometry.world_path(main_pts, smooth: true, closed: false)
                      .colored(:none).stroke(INK, width: ink_w),
      prongs.map do |seg|
        Studio::Geometry.world_path(seg, smooth: false, closed: false)
                        .colored(:none).stroke(INK, width: ink_w - 0.6)
      end
    )

    fill_layer = Studio.compose(
      Studio::Geometry.world_path(main_pts, smooth: true, closed: false)
                      .colored(:none).stroke(TWIG, width: fill_w),
      prongs.map do |seg|
        Studio::Geometry.world_path(seg, smooth: false, closed: false)
                        .colored(:none).stroke(TWIG, width: fill_w - 0.5)
      end
    )

    Studio.compose(ink_layer, fill_layer)
  end

  # Two-bone joint helper given shoulder position, segment lengths, and angles.
  def fk_arm(shoulder, upper_len, upper_deg, fore_len, fore_deg)
    elbow = Studio::Geometry.polar_point(upper_len, upper_deg, origin: shoulder)
    wrist = Studio::Geometry.polar_point(fore_len, fore_deg, origin: elbow)
    [shoulder, elbow, wrist]
  end

  # Two-bone analytic IK helper (used when the hero snowman lifts its hat brim).
  def ik_arm(shoulder, target, upper_len, fore_len, bend_sign: 1.0)
    dx = target[0] - shoulder[0]
    dy = target[1] - shoulder[1]
    dist = Math.hypot(dx, dy).clamp(0.1, upper_len + fore_len - 0.2)
    base_angle = Math.atan2(dy, dx)
    cos_a = ((upper_len**2) + (dist**2) - (fore_len**2)) / (2.0 * upper_len * dist)
    angle_a = Math.acos(cos_a.clamp(-1.0, 1.0))
    elbow_angle = base_angle + (bend_sign * angle_a)
    elbow = [
      shoulder[0] + (Math.cos(elbow_angle) * upper_len),
      shoulder[1] + (Math.sin(elbow_angle) * upper_len)
    ]
    wrist = [
      shoulder[0] + (dx * (dist / [Math.hypot(dx, dy), 0.001].max)),
      shoulder[1] + (dy * (dist / [Math.hypot(dx, dy), 0.001].max))
    ]
    [shoulder, elbow, wrist]
  end

  # Classic jagged Grateful-Dead-style jester collar draped cleanly over the shoulders.
  def render_collar(color, cx, cy)
    collar_pts = [
      [cx - 12.6, cy - 3.0],
      [cx - 17.2, cy + 1.6],
      [cx - 12.6, cy + 2.8],
      [cx - 14.4, cy + 7.6],
      [cx - 8.0,  cy + 5.2],
      [cx - 6.0,  cy + 11.6],
      [cx - 0.6,  cy + 6.2],
      [cx + 4.2,  cy + 12.0],
      [cx + 7.2,  cy + 5.4],
      [cx + 13.0, cy + 8.2],
      [cx + 12.0, cy + 2.8],
      [cx + 17.0, cy + 1.2],
      [cx + 12.4, cy - 3.0]
    ]
    Studio::Geometry.world_path(collar_pts, smooth: false, closed: true)
      .colored(color)
      .stroke(INK, width: STROKE_W - 0.15)
  end

  # Tilted jaunty top hat with curved brim, flared stovepipe crown, and contrasting band.
  # Returns [hat_art, grab_point_in_local_coords] so the hero's hand can track the brim.
  def render_hat(hat_color, band_color, pivot, angle_deg)
    # Build hat around local origin (0, 0) at center of the brim seat.
    brim_pts = Studio::Geometry.ellipse_points(18.0, 5.2, center: [0.0, 1.0], steps: 28)

    crown_pts = [
      [-10.8, 0.2],
      [-11.8, -6.0],
      [-13.8, -16.8],
      [-7.2,  -19.6],
      [0.0,   -20.4],
      [7.2,   -19.6],
      [13.4,  -16.8],
      [11.4,  -6.0],
      [10.8,  0.2]
    ]

    band_pts = [
      [-10.9, 0.2],
      [-11.6, -4.4],
      [0.0,   -5.4],
      [11.5,  -4.4],
      [10.9,  0.2],
      [0.0,   1.2]
    ]

    brim = Studio::Geometry.world_path(brim_pts, smooth: true, closed: true)
             .colored(hat_color)
             .stroke(INK, width: STROKE_W)
    crown = Studio::Geometry.world_path(crown_pts, smooth: true, closed: true)
              .colored(hat_color)
              .stroke(INK, width: STROKE_W)
    band = Studio::Geometry.world_path(band_pts, smooth: true, closed: true)
             .colored(band_color)
             .stroke(INK, width: STROKE_W - 0.25)

    # Subtle curved crease/highlight arc on the crown left face.
    shine = stroke_arc_path([[-9.8, -15.0], [-9.2, -10.5], [-8.4, -7.2]],
                            color: Studio::Color.tint(hat_color, 0.28), width: 1.4)

    # Right brim rim point in hat-local coordinates where the hero grabs to tip the hat.
    grab_local = [15.8, 0.4]

    hat_art = Studio.compose(brim, crown, band, shine)
                .rotate(angle_deg)
                .move(right: pivot[0], down: pivot[1])

    rotated_grab = Studio::Geometry.rotate_point(grab_local, angle_deg, pivot: [0.0, 0.0])
    grab_world = [pivot[0] + rotated_grab[0], pivot[1] + rotated_grab[1]]

    [hat_art, grab_world]
  end

  # Expressive 3/4 snowman face (eyes with optional blink, carrot nose, dotted coal smile).
  def render_face(hx, hy, blink: 0.0)
    eye_scale_y = 1.0 - (0.82 * blink)
    left_eye = Asobi.ellipse(3.3, [4.6 * eye_scale_y, 0.85].max)
                 .colored(INK)
                 .rotate(-6)
                 .move(right: hx - 2.6, down: hy - 2.2)
    right_eye = Asobi.ellipse(3.0, [4.3 * eye_scale_y, 0.85].max)
                  .colored(INK)
                  .rotate(-4)
                  .move(right: hx + 3.8, down: hy - 2.8)

    nose_pts = [
      [hx + 1.0, hy - 0.4],
      [hx + 1.8, hy + 2.8],
      [hx + 13.8, hy - 0.8],
      [hx + 3.4, hy - 1.2]
    ]
    nose = Studio::Geometry.world_path(nose_pts, smooth: true, closed: true)
             .colored(CARROT)
             .stroke(INK, width: 1.35)
    nose_tip_line = stroke_arc_path([[hx + 10.6, hy - 0.2], [hx + 13.5, hy - 0.8]],
                                    color: INK, width: 1.15, smooth: false)

    smile_dots = Studio.compose(
      [
        [-5.6, 4.0], [-3.6, 5.1], [-1.4, 5.7], [0.8, 5.8],
        [3.0, 5.5], [5.1, 4.8], [7.0, 3.8]
      ].map do |dx, dy|
        Asobi.circle(0.88).colored(INK).move(right: hx + dx, down: hy + dy)
      end
    )

    Studio.compose(left_eye, right_eye, smile_dots, nose, nose_tip_line)
  end

  def render_snowman(spec, index, t)
    sec = t * LOOP_SECONDS
    phase = index * 0.16
    # 3 full left-right sway cycles & 6 cheerful bounces per 6s seamless loop.
    sway = Math.sin(TAU * ((3.0 * t) - phase))
    bounce = (1.0 - Math.cos(TAU * ((6.0 * t) - phase))) * 0.5

    # Hat-tip "hello" choreography for the center Yellow/Cyan hero snowman.
    lift = if spec[:hero]
             Studio::Ease.window(sec, start_s: 1.35, in_s: 0.72, hold_s: 1.15, out_s: 0.72,
                                      ease_in: :in_out_cubic, ease_out: :in_out_cubic)
           else
             0.0
           end

    blink = if spec[:hero]
              Studio::Ease.window(sec, start_s: 2.35, in_s: 0.10, hold_s: 0.08, out_s: 0.14,
                                       ease_in: :in_out_sine, ease_out: :in_out_sine)
            else
              0.0
            end

    # Gentle vertical hop + area-preserving squash/stretch.
    hop_y = -bounce * 9.5
    sx = 1.0 + ((1.0 - bounce) * 0.045) - (bounce * 0.025)
    sy = 1.0 / sx
    lean_deg = (sway * 5.2) + (lift * 4.5)

    # Local snowman body centers (origin = ground contact).
    bottom_cy = -23.5
    torso_cx  = sway * 1.4
    torso_cy  = -55.0
    head_cx   = (sway * 2.4) + (lift * 1.2)
    head_cy   = -80.5 + (lift * 1.4)

    # Soft ground contact shadow staying anchored on the ground line.
    shadow_w = 50.0 - (bounce * 10.0)
    ground_shadow = Asobi.ellipse(shadow_w, 8.2)
                      .colored(GROUND)
                      .opacity(0.65 - (bounce * 0.18))
                      .move(right: spec[:x], down: GROUND_Y + 1.5)

    # Base snowball + cartoon cel-shading crescent marks from the reference SVG.
    bottom_ball = ink_ellipse(26.5, 23.5, 0.0, bottom_cy)
    bottom_crescent_l = stroke_arc_path(
      [[-19.2, -29.0], [-20.8, -19.5], [-16.6, -11.0], [-9.4, -5.8]],
      color: SHADOW, width: 2.3
    )
    bottom_crescent_r = stroke_arc_path(
      [[18.2, -31.5], [20.4, -27.2]],
      color: SHADOW, width: 1.9
    )

    # Middle torso snowball + subtle crescent + 2 clean coal buttons below collar.
    torso_ball = ink_ellipse(19.2, 16.6, torso_cx, torso_cy)
    torso_crescent = stroke_arc_path(
      [[torso_cx - 13.8, torso_cy - 3.5], [torso_cx - 13.2, torso_cy + 4.8], [torso_cx - 8.4, torso_cy + 10.2]],
      color: SHADOW, width: 2.0
    )
    buttons = Studio.compose(
      Asobi.circle(1.95).colored(INK).move(right: torso_cx + 2.0, down: torso_cy + 1.6),
      Asobi.circle(1.85).colored(INK).move(right: torso_cx + 1.6, down: torso_cy + 8.6)
    )

    # Head snowball + face.
    head_ball = ink_ellipse(14.5, 13.0, head_cx, head_cy)
    face = render_face(head_cx, head_cy, blink:)

    # Jagged Grateful-Dead-style collar overlapping neck seam cleanly.
    collar = render_collar(spec[:band], (torso_cx + head_cx) * 0.5, -70.0)

    # Hat pivot and cheerful lift/tilt for the hero beat.
    hat_pivot = [
      head_cx - 2.2 + (lift * 16.5),
      head_cy - 9.4 - (lift * 18.0)
    ]
    hat_angle = -13.5 + (sway * 3.0) + (lift * 23.0)
    hat_art, hat_grab = render_hat(spec[:hat], spec[:band], hat_pivot, hat_angle)

    # Articulated forked twig arms.
    l_sh = [torso_cx - 16.2, torso_cy - 4.0]
    r_sh = [torso_cx + 16.2, torso_cy - 4.0]

    l_upper_deg = spec[:pose][0] + (sway * 10.0)
    l_fore_deg  = spec[:pose][1] + (sway * 18.0)
    left_arm_pts = fk_arm(l_sh, 13.5, l_upper_deg, 11.5, l_fore_deg)
    left_arm = render_twig_arm(left_arm_pts[0], left_arm_pts[1], left_arm_pts[2], l_fore_deg)

    # Right arm either grooves normally or smoothly IK-reaches to grab the lifted hat brim.
    r_upper_deg = spec[:pose][2] + (sway * 11.0)
    r_fore_deg  = spec[:pose][3] + (sway * 19.0)
    fk_right = fk_arm(r_sh, 13.5, r_upper_deg, 11.5, r_fore_deg)

    if spec[:hero] && lift > 0.001
      ik_right = ik_arm(r_sh, hat_grab, 24.5, 22.5, bend_sign: 1.0)
      blend = ->(a, b) { [Studio::Ease.lerp(a[0], b[0], lift), Studio::Ease.lerp(a[1], b[1], lift)] }
      r_elbow = blend.call(fk_right[1], ik_right[1])
      r_wrist = blend.call(fk_right[2], ik_right[2])
      r_hand_deg = Studio::Ease.lerp_angle(
        r_fore_deg,
        Math.atan2(r_wrist[1] - r_elbow[1], r_wrist[0] - r_elbow[0]) * 180.0 / Math::PI,
        lift
      )
      right_arm = render_twig_arm(r_sh, r_elbow, r_wrist, r_hand_deg)
    else
      right_arm = render_twig_arm(fk_right[0], fk_right[1], fk_right[2], r_fore_deg)
    end

    snowman_body = Studio.compose(
      left_arm,
      bottom_ball, bottom_crescent_l, bottom_crescent_r,
      torso_ball, torso_crescent, buttons,
      collar,
      head_ball, face,
      hat_art,
      right_arm
    ).scale(width: sx, height: sy).rotate(lean_deg).move(right: spec[:x], down: GROUND_Y + hop_y)

    Studio.compose(ground_shadow, snowman_body)
  end
end

Studio.sketch(preset: :widescreen, paper: MarchingSnowmen::PAPER, on: MarchingSnowmen::BG,
              seed: MarchingSnowmen::SEED) do |_stage|
  rng = ::Random.new(MarchingSnowmen::SEED)
  back_snow = MarchingSnowmen.build_snow_flakes(
    count: 26, radius_range: 0.9..1.8, opacity_range: 0.25..0.52, loops: 1, rng:
  )
  front_snow = MarchingSnowmen.build_snow_flakes(
    count: 10, radius_range: 1.4..2.3, opacity_range: 0.32..0.62, loops: 2, rng:
  )

  Asobi.nothing.animate(every: MarchingSnowmen::LOOP_SECONDS) do |_pic, t|
    Studio.compose(
      MarchingSnowmen.render_snow_flakes(back_snow, t),
      MarchingSnowmen::SNOWMEN.each_with_index.map do |spec, idx|
        MarchingSnowmen.render_snowman(spec, idx, t)
      end,
      MarchingSnowmen.render_snow_flakes(front_snow, t)
    )
  end
end
