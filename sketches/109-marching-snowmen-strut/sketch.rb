# frozen_string_literal: true

require_relative "../../lib/studio"

module MarchingSnowmenStrut
  PAPER = [480, 270].freeze
  LOOP_SECONDS = 6.0
  FPS = 30
  TOTAL_FRAMES = (LOOP_SECONDS * FPS).to_i
  SEED = 109
  TAU = Studio::Ease::TAU
  BOIL_STATES = 4

  # Exact issue #157 reference SVG palette.
  BG     = "#a0b4b2"
  CREAM  = "#ebe7d8"
  SHADOW = "#d2cebf"
  INK    = "#141412"
  CARROT = "#dd7b31"
  TWIG   = "#5c3c26"
  GROUND = "#8fa3a1"

  # Slightly bolder felt-tip outer ink weights vs. crisp thinner inner marks.
  OUTER_W = 2.05
  INNER_W = 1.35
  GROUND_Y = 76.0
  SPACING  = 90.0

  # Five snowmen preserving the exact issue #157 SVG colorways.
  # Each starts on its corresponding pose in the 5-stage bear strut cycle (0..4).
  SNOWMEN = [
    { name: :blue_yellow,  hat: "#2860aa", band: "#f6ed51", x: -SPACING * 2, pose_offset: 0 },
    { name: :green_blue,   hat: "#4ca85d", band: "#2860aa", x: -SPACING,     pose_offset: 1 },
    { name: :yellow_cyan,  hat: "#f6ed51", band: "#50afe6", x: 0.0,          pose_offset: 2, hero: true },
    { name: :orange_green, hat: "#dd7b31", band: "#4ca85d", x: SPACING,      pose_offset: 3 },
    { name: :pink_blue,    hat: "#e59cb9", band: "#2860aa", x: SPACING * 2,  pose_offset: 4 }
  ].freeze

  # Classic 5-stage Grateful Dead Marching Bears strut cycle:
  # 0: Forward stride (Blue bear)       — eager forward lean, back arm swung high-back
  # 1: Wide-open recovery (Green bear)  — open chest, mid-step tall recovery
  # 2: Tucked passing pose (Yellow)     — narrow silhouette, arms close to hips
  # 3: Sweeping follow-through (Orange) — playful lean back, arms sweeping forward
  # 4: High-energy kick apex (Pink)     — boldest contrapposto kick, arms flung sky-high
  STRUT_POSES = [
    {
      hop: -8.5, sx: 0.99, sy: 1.01,
      b_dx: 5.0, b_rot: -9.0, t_dx: 2.0, t_rot: 8.5, h_dx: 3.5, h_rot: 10.0,
      whip: -3.2, face_shift: 1.5,
      lu: 146, lf: 102, ru: -24, rf: -52
    },
    {
      hop: -2.0, sx: 1.03, sy: 0.97,
      b_dx: 1.5, b_rot: -3.0, t_dx: 0.5, t_rot: 2.5, h_dx: 1.0, h_rot: 3.5,
      whip: -1.4, face_shift: 0.8,
      lu: 158, lf: 132, ru: 10, rf: -14
    },
    {
      hop: -5.5, sx: 0.94, sy: 1.06,
      b_dx: -1.0, b_rot: 2.5, t_dx: -0.5, t_rot: -2.0, h_dx: 0.0, h_rot: -2.5,
      whip: 0.8, face_shift: 0.0,
      lu: 118, lf: 82, ru: 56, rf: 78
    },
    {
      hop: -1.5, sx: 1.04, sy: 0.96,
      b_dx: -4.2, b_rot: 7.5, t_dx: -1.8, t_rot: -5.5, h_dx: -2.2, h_rot: -6.5,
      whip: 2.6, face_shift: -0.6,
      lu: 162, lf: 142, ru: -6, rf: -28
    },
    {
      hop: -13.5, sx: 0.96, sy: 1.04,
      b_dx: 6.8, b_rot: -13.0, t_dx: -2.6, t_rot: -8.5, h_dx: -3.8, h_rot: -9.5,
      whip: 3.8, face_shift: 1.8,
      lu: 170, lf: 146, ru: -34, rf: -66
    }
  ].freeze

  module_function

  # Smooth cyclic interpolation across the 5-stage bear strut pose table.
  def sample_pose(phase)
    count = STRUT_POSES.length
    scaled = (phase % 1.0) * count
    idx0 = scaled.floor % count
    idx1 = (idx0 + 1) % count
    u = Studio::Ease.apply(:in_out_sine, scaled - scaled.floor)
    a = STRUT_POSES[idx0]
    b = STRUT_POSES[idx1]

    result = {}
    a.each_key do |k|
      result[k] = if %i[b_rot t_rot h_rot lu lf ru rf].include?(k)
                    Studio::Ease.lerp_angle(a[k], b[k], u)
                  else
                    Studio::Ease.lerp(a[k], b[k], u)
                  end
    end
    result
  end

  # Deterministic subtle hand-inked line-boil vertex jitter.
  def boil_points(points, boil_state:, id:, amp: 0.28)
    points.each_with_index.map do |(x, y), i|
      h1 = Math.sin((id * 37.3) + (i * 19.7) + (boil_state * 91.1))
      h2 = Math.cos((id * 53.1) + (i * 29.3) + (boil_state * 67.9))
      [x + (h1 * amp), y + (h2 * amp)]
    end
  end

  def boiled_ellipse(rx, ry, cx, cy, boil_state:, id:, fill: CREAM, stroke_w: OUTER_W, amp: 0.26, steps: 20)
    pts = Studio::Geometry.ellipse_points(rx, ry, center: [cx, cy], steps:)
    jittered = boil_points(pts, boil_state:, id:, amp:)
    Studio::Geometry.world_path(jittered, smooth: true, closed: true)
      .colored(fill)
      .stroke(INK, width: stroke_w)
  end

  def stroke_arc_path(points, boil_state:, id:, color: SHADOW, width: 2.0, smooth: true, amp: 0.16)
    jittered = boil_points(points, boil_state:, id:, amp:)
    Studio::Geometry.world_path(jittered, smooth:, closed: false)
      .colored(:none)
      .stroke(color, width:)
  end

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

  # Outward-popping cream snow puffs on downbeat landings.
  def render_landing_puffs(x, phase, boil_state, id_base)
    # Trigger puff right after passing low contact points in the 5-stage cycle (near 0.28 and 0.68).
    [0.28, 0.68].each_with_index.map do |beat, bi|
      delta = (phase - beat) % 1.0
      next Asobi.nothing if delta > 0.20

      u = delta / 0.20
      env = Studio::Ease.attack_decay(u, peak_at: 0.18, decay_power: 1.5)
      spread = 14.0 + (u * 18.0)
      lift_y = GROUND_Y - 1.0 - (u * 8.5)
      r = (3.1 + (u * 2.6)) * env
      next Asobi.nothing if r < 0.35

      left_puff = boiled_ellipse(
        r * 1.35, r * 0.92, x - spread, lift_y,
        boil_state:, id: id_base + (bi * 2), fill: CREAM, stroke_w: 0.0, amp: 0.25, steps: 10
      ).opacity(env * 0.92)
      right_puff = boiled_ellipse(
        r * 1.25, r * 0.88, x + spread, lift_y - 0.8,
        boil_state:, id: id_base + (bi * 2) + 1, fill: CREAM, stroke_w: 0.0, amp: 0.25, steps: 10
      ).opacity(env * 0.92)
      Studio.compose(left_puff, right_puff)
    end.reduce(:+)
  end

  # Bold marker-inked articulated forked twig arm.
  def render_twig_arm(shoulder, elbow, wrist, fork_angle_deg, boil_state:, id:)
    u_tip = Studio::Geometry.polar_point(8.2, fork_angle_deg - 24.0, origin: wrist)
    l_tip = Studio::Geometry.polar_point(7.0, fork_angle_deg + 26.0, origin: wrist)

    main_pts = boil_points([shoulder, elbow, wrist], boil_state:, id:, amp: 0.20)
    u_seg = boil_points([wrist, u_tip], boil_state:, id: id + 1, amp: 0.15)
    l_seg = boil_points([wrist, l_tip], boil_state:, id: id + 2, amp: 0.15)

    ink_w = 5.6
    fill_w = 2.7

    ink_layer = Studio.compose(
      Studio::Geometry.world_path(main_pts, smooth: true, closed: false)
        .colored(:none).stroke(INK, width: ink_w),
      Studio::Geometry.world_path(u_seg, smooth: false, closed: false)
        .colored(:none).stroke(INK, width: ink_w - 0.8),
      Studio::Geometry.world_path(l_seg, smooth: false, closed: false)
        .colored(:none).stroke(INK, width: ink_w - 0.8)
    )

    fill_layer = Studio.compose(
      Studio::Geometry.world_path(main_pts, smooth: true, closed: false)
        .colored(:none).stroke(TWIG, width: fill_w),
      Studio::Geometry.world_path(u_seg, smooth: false, closed: false)
        .colored(:none).stroke(TWIG, width: fill_w - 0.6),
      Studio::Geometry.world_path(l_seg, smooth: false, closed: false)
        .colored(:none).stroke(TWIG, width: fill_w - 0.6)
    )

    Studio.compose(ink_layer, fill_layer)
  end

  def fk_arm(shoulder, upper_len, upper_deg, fore_len, fore_deg)
    elbow = Studio::Geometry.polar_point(upper_len, upper_deg, origin: shoulder)
    wrist = Studio::Geometry.polar_point(fore_len, fore_deg, origin: elbow)
    [shoulder, elbow, wrist]
  end

  def ik_arm(shoulder, target, upper_len, fore_len, bend_sign: 1.0)
    dx = target[0] - shoulder[0]
    dy = target[1] - shoulder[1]
    raw_dist = Math.hypot(dx, dy)
    dist = raw_dist.clamp(0.1, upper_len + fore_len - 0.2)
    base_angle = Math.atan2(dy, dx)
    cos_a = ((upper_len**2) + (dist**2) - (fore_len**2)) / (2.0 * upper_len * dist)
    angle_a = Math.acos(cos_a.clamp(-1.0, 1.0))
    elbow_angle = base_angle + (bend_sign * angle_a)
    elbow = [
      shoulder[0] + (Math.cos(elbow_angle) * upper_len),
      shoulder[1] + (Math.sin(elbow_angle) * upper_len)
    ]
    scale_d = dist / [raw_dist, 0.001].max
    wrist = [shoulder[0] + (dx * scale_d), shoulder[1] + (dy * scale_d)]
    [shoulder, elbow, wrist]
  end

  # Asymmetric whipping Grateful-Dead-style collar drawn BEHIND the rounded head circle.
  # Centered at local (0, 0) so `.rotate` pivots cleanly around the neck!
  def render_whipping_collar(color, whip_x, boil_state:, id:)
    pts = [
      [-13.0, -3.2],
      [-17.8 + (whip_x * 0.8), 1.4],
      [-12.8 + (whip_x * 0.6), 2.8],
      [-14.8 + (whip_x * 1.1), 8.0],
      [-8.2 + (whip_x * 0.5),  5.2],
      [-6.2 + (whip_x * 1.2),  12.0],
      [-0.5 + (whip_x * 0.4),  6.2],
      [4.4 + (whip_x * 1.1),   12.2],
      [7.4 + (whip_x * 0.5),   5.4],
      [13.4 + (whip_x * 1.0),  8.2],
      [12.2 + (whip_x * 0.6),  2.8],
      [17.6 + (whip_x * 0.9),  1.0],
      [12.8, -3.2]
    ]
    jittered = boil_points(pts, boil_state:, id:, amp: 0.24)
    Studio::Geometry.world_path(jittered, smooth: false, closed: true)
      .colored(color)
      .stroke(INK, width: OUTER_W - 0.15)
  end

  def render_hat(hat_color, band_color, pivot, angle_deg, boil_state:, id:)
    brim_pts = boil_points(
      Studio::Geometry.ellipse_points(18.2, 5.4, center: [0.0, 1.0], steps: 22),
      boil_state:, id:, amp: 0.22
    )
    crown_pts = boil_points(
      [
        [-10.8, 0.2], [-11.8, -6.2], [-14.0, -17.0],
        [-7.2, -19.8], [0.0, -20.6], [7.2, -19.8],
        [13.6, -17.0], [11.4, -6.2], [10.8, 0.2]
      ],
      boil_state:, id: id + 1, amp: 0.22
    )
    band_pts = boil_points(
      [
        [-11.0, 0.2], [-11.7, -4.6], [0.0, -5.6],
        [11.6, -4.6], [11.0, 0.2], [0.0, 1.2]
      ],
      boil_state:, id: id + 2, amp: 0.16
    )

    brim = Studio::Geometry.world_path(brim_pts, smooth: true, closed: true)
             .colored(hat_color).stroke(INK, width: OUTER_W)
    crown = Studio::Geometry.world_path(crown_pts, smooth: true, closed: true)
              .colored(hat_color).stroke(INK, width: OUTER_W)
    band = Studio::Geometry.world_path(band_pts, smooth: true, closed: true)
             .colored(band_color).stroke(INK, width: INNER_W + 0.35)
    shine = stroke_arc_path(
      [[-9.8, -15.2], [-9.2, -10.5], [-8.4, -7.2]],
      boil_state:, id: id + 3, color: Studio::Color.tint(hat_color, 0.28), width: 1.5, amp: 0.2
    )

    grab_local = [16.0, 0.4]
    hat_art = Studio.compose(brim, crown, band, shine)
                .rotate(angle_deg)
                .move(right: pivot[0], down: pivot[1])

    rot_grab = Studio::Geometry.rotate_point(grab_local, angle_deg, pivot: [0.0, 0.0])
    [hat_art, [pivot[0] + rot_grab[0], pivot[1] + rot_grab[1]]]
  end

  # Expressive 3/4 snowman face with subtle fake-3D shift & slightly wider coal-dot smile.
  def render_face(hx, hy, shift_x:, blink:, boil_state:, id:)
    eye_sy = 1.0 - (0.82 * blink)
    left_eye = Asobi.ellipse(3.4, [4.7 * eye_sy, 0.85].max)
                 .colored(INK).rotate(-6).move(right: hx - 2.6 + shift_x, down: hy - 2.2)
    right_eye = Asobi.ellipse(3.1, [4.4 * eye_sy, 0.85].max)
                  .colored(INK).rotate(-4).move(right: hx + 3.9 + shift_x, down: hy - 2.8)

    nose_pts = boil_points(
      [
        [hx + 1.0 + shift_x, hy - 0.5],
        [hx + 1.8 + shift_x, hy + 2.8],
        [hx + 14.0 + shift_x, hy - 0.9],
        [hx + 3.4 + shift_x, hy - 1.3]
      ],
      boil_state:, id:, amp: 0.12
    )
    nose = Studio::Geometry.world_path(nose_pts, smooth: true, closed: true)
             .colored(CARROT).stroke(INK, width: 1.35)

    smile_dots = Studio.compose(
      [
        [-6.6, 3.6], [-4.5, 4.9], [-2.2, 5.7], [0.2, 6.0],
        [2.6, 5.9], [4.9, 5.3], [7.0, 4.4], [8.8, 3.2]
      ].map do |dx, dy|
        Asobi.circle(0.95).colored(INK).move(right: hx + dx + shift_x, down: hy + dy)
      end
    )

    Studio.compose(left_eye, right_eye, smile_dots, nose)
  end

  def render_snowman(spec, index, t, boil_state)
    sec = t * LOOP_SECONDS
    phase = ((spec[:pose_offset] / 5.0) + t) % 1.0
    lag_phase = (phase - 0.045) % 1.0

    pose = sample_pose(phase)
    lag_pose = sample_pose(lag_phase)
    id_base = (index + 1) * 100

    # Center Yellow/Cyan hero hat-tip greeting window.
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

    hop_y = pose[:hop]
    base_y = GROUND_Y + hop_y
    base_x = spec[:x]

    # Ground contact shadow shrinks & softens as the snowman kicks upward.
    hop_norm = (-hop_y / 14.0).clamp(0.0, 1.0)
    shadow = Asobi.ellipse(50.0 - (hop_norm * 13.0), 8.2)
               .colored(GROUND).opacity(0.66 - (hop_norm * 0.22))
               .move(right: base_x + (pose[:b_dx] * 0.35), down: GROUND_Y + 1.5)

    puffs = render_landing_puffs(base_x, phase, boil_state, id_base + 80)

    # Independent contrapposto snowball stack (no rigid single-block rotation!).
    b_cx = base_x + pose[:b_dx]
    b_cy = base_y - 23.0
    bottom_ball = Studio.compose(
      boiled_ellipse(26.5 * pose[:sx], 23.5 * pose[:sy], 0.0, 0.0, boil_state:, id: id_base + 1),
      stroke_arc_path([[-19.0, -5.5], [-20.5, 4.0], [-16.2, 12.2], [-9.0, 17.0]],
                      boil_state:, id: id_base + 2, width: 2.1),
      stroke_arc_path([[17.8, -8.0], [20.2, -3.5]],
                      boil_state:, id: id_base + 3, width: 1.75)
    ).rotate(pose[:b_rot]).move(right: b_cx, down: b_cy)

    t_cx = base_x + pose[:t_dx]
    t_cy = base_y - 54.0
    torso_ball = Studio.compose(
      boiled_ellipse(19.2 * pose[:sx], 16.6 * pose[:sy], 0.0, 0.0, boil_state:, id: id_base + 10),
      stroke_arc_path([[-13.6, -3.2], [-13.0, 5.0], [-8.2, 10.2]],
                      boil_state:, id: id_base + 11, width: 1.85),
      Asobi.circle(2.05).colored(INK).move(right: 2.0 + (pose[:face_shift] * 0.6), down: 1.6),
      Asobi.circle(1.95).colored(INK).move(right: 1.6 + (pose[:face_shift] * 0.6), down: 8.6)
    ).rotate(pose[:t_rot]).move(right: t_cx, down: t_cy)

    h_cx = base_x + pose[:h_dx] + (lift * 1.2)
    h_cy = base_y - 80.5 + (lift * 1.4)

    collar = render_whipping_collar(
      spec[:band], pose[:whip], boil_state:, id: id_base + 20
    ).rotate(pose[:t_rot] * 0.55).move(right: (t_cx + h_cx) * 0.5, down: base_y - 69.5)

    head_ball = Studio.compose(
      boiled_ellipse(14.6, 13.0, 0.0, 0.0, boil_state:, id: id_base + 30),
      render_face(0.0, 0.0, shift_x: pose[:face_shift], blink:, boil_state:, id: id_base + 31)
    ).rotate(pose[:h_rot] + (lift * 4.5)).move(right: h_cx, down: h_cy)

    # Delayed follow-through hat bounce on all 5 snowmen + IK lift on hero.
    hat_lag_dy = (lag_pose[:hop] - hop_y) * 0.35
    hat_lag_rot = (lag_pose[:h_rot] - pose[:h_rot]) * 0.45
    hat_pivot = [
      h_cx - 2.0 + (lift * 16.5),
      h_cy - 9.4 + hat_lag_dy - (lift * 18.0)
    ]
    hat_angle = -13.5 + (pose[:h_rot] * 0.55) + hat_lag_rot + (lift * 23.0)
    hat_art, hat_grab = render_hat(spec[:hat], spec[:band], hat_pivot, hat_angle,
                                   boil_state:, id: id_base + 40)

    # Articulated forked twig arms anchored to the counter-tilting torso shoulders.
    l_sh = Studio::Geometry.rotate_point([-16.2, -4.0], pose[:t_rot], pivot: [0.0, 0.0])
    r_sh = Studio::Geometry.rotate_point([16.2, -4.0], pose[:t_rot], pivot: [0.0, 0.0])
    l_shoulder = [t_cx + l_sh[0], t_cy + l_sh[1]]
    r_shoulder = [t_cx + r_sh[0], t_cy + r_sh[1]]

    left_arm_pts = fk_arm(l_shoulder, 13.5, pose[:lu], 11.5, pose[:lf])
    left_arm = render_twig_arm(left_arm_pts[0], left_arm_pts[1], left_arm_pts[2], pose[:lf],
                               boil_state:, id: id_base + 50)

    fk_right = fk_arm(r_shoulder, 13.5, pose[:ru], 11.5, pose[:rf])
    if spec[:hero] && lift > 0.001
      ik_right = ik_arm(r_shoulder, hat_grab, 24.5, 22.5, bend_sign: 1.0)
      blend = ->(a, b) { [Studio::Ease.lerp(a[0], b[0], lift), Studio::Ease.lerp(a[1], b[1], lift)] }
      r_elbow = blend.call(fk_right[1], ik_right[1])
      r_wrist = blend.call(fk_right[2], ik_right[2])
      r_hand_deg = Studio::Ease.lerp_angle(
        pose[:rf],
        Math.atan2(r_wrist[1] - r_elbow[1], r_wrist[0] - r_elbow[0]) * 180.0 / Math::PI,
        lift
      )
      right_arm = render_twig_arm(r_shoulder, r_elbow, r_wrist, r_hand_deg,
                                  boil_state:, id: id_base + 60)
    else
      right_arm = render_twig_arm(fk_right[0], fk_right[1], fk_right[2], pose[:rf],
                                  boil_state:, id: id_base + 60)
    end

    Studio.compose(
      shadow, puffs,
      left_arm,
      bottom_ball,
      torso_ball,
      collar,
      head_ball,
      hat_art,
      right_arm
    )
  end
end

Studio.sketch(preset: :widescreen, paper: MarchingSnowmenStrut::PAPER, on: MarchingSnowmenStrut::BG,
              seed: MarchingSnowmenStrut::SEED) do |_stage|
  rng = ::Random.new(MarchingSnowmenStrut::SEED)
  back_snow = MarchingSnowmenStrut.build_snow_flakes(
    count: 26, radius_range: 0.9..1.8, opacity_range: 0.25..0.52, loops: 1, rng:
  )
  front_snow = MarchingSnowmenStrut.build_snow_flakes(
    count: 10, radius_range: 1.4..2.3, opacity_range: 0.32..0.62, loops: 2, rng:
  )

  Asobi.nothing.animate(every: MarchingSnowmenStrut::LOOP_SECONDS) do |_pic, t|
    boil_state = Studio::Ease.stepped_state(
      t, total_frames: MarchingSnowmenStrut::TOTAL_FRAMES, hold_frames: 5, states: MarchingSnowmenStrut::BOIL_STATES
    )

    Studio.compose(
      MarchingSnowmenStrut.render_snow_flakes(back_snow, t),
      MarchingSnowmenStrut::SNOWMEN.each_with_index.map do |spec, idx|
        MarchingSnowmenStrut.render_snowman(spec, idx, t, boil_state)
      end,
      MarchingSnowmenStrut.render_snow_flakes(front_snow, t)
    )
  end
end
