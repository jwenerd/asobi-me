# frozen_string_literal: true

require_relative "../../lib/studio"

# 31 — Aloe Mouse Ponder
# Minimalist 2D line-drawing vignette (360x360, 16.0s seamless loop):
# a potted aloe vera sits completely still left-of-center on solid warm paper
# while a small mouse scurries in from the right in cautious start-stop bursts,
# sits back to tilt its head up and ponder with a slow tail-tip curl and double
# tap, then turns around and walks calmly back off-frame.

module AloeMousePonder
  PAPER_BG        = "#faf6ee"
  INK             = "#242423"
  SAGE_FRONT      = "#a3b18a"
  SAGE_BACK       = "#829c77"
  TERRACOTTA_CLAY = "#d89778"

  STROKE_W        = 1.9
  PLANT_STROKE_W  = 1.15
  THIN_STROKE_W   = 1.45
  WHISKER_W       = 1.05

  LOOP_DURATION = 16.0
  GROUND_Y      = 82.0
  ALOE_X        = -56.0
  OFFSCREEN_X   = 226.0
  STOP_X        = 48.0

  Ease = Studio::Ease
  Geom = Studio::Geometry

  module_function

  # Draws a closed shape with an opaque fill (either sage accent or paper background
  # for clean hidden-line occlusion) and a crisp uniform ink outline.
  def lined_shape(points, fill: PAPER_BG, smooth: true, stroke_width: STROKE_W)
    path = Geom.world_path(points, smooth:, closed: true)
    path.colored(fill) + path.outlined(INK, width: stroke_width)
  end

  def ink_line(points, smooth: true, width: STROKE_W)
    Geom.world_path(points, smooth:, closed: false).outlined(INK, width:)
  end

  # Builds a single curved aloe vera blade with subtle marginal serrations along
  # both edges, returning a filled + ink-outlined Asobi::Art piece.
  def build_aloe_blade(p0, p1, p2, p3, base_hw:, teeth: 4, fill: SAGE_FRONT)
    spine = Geom.cubic_bezier(p0, p1, p2, p3, steps: 28)
    last_idx = spine.length - 1
    left_edge = []
    right_edge = []

    spine.each_with_index do |(px, py), idx|
      s = Float(idx) / last_idx
      # Smooth succulent taper: plump base narrowing gracefully to a pointed tip
      profile = ((1.0 - s)**0.78) * (1.0 - 0.14 * (s**2))
      half_w = base_hw * profile

      # Subtle marginal aloe teeth along the middle 75% of the blade
      tooth_bump = 0.0
      if teeth.positive? && s > 0.14 && s < 0.88
        phase = ((s - 0.14) / 0.74) * teeth
        frac = phase - phase.floor
        if frac > 0.62 && frac < 0.90
          u = (frac - 0.62) / 0.28
          tooth_bump = Math.sin(u * Math::PI) * (1.9 * (1.0 - 0.45 * s))
        end
      end

      prev = spine[[idx - 1, 0].max]
      nxt = spine[[idx + 1, last_idx].min]
      dx = nxt[0] - prev[0]
      dy = nxt[1] - prev[1]
      len = Math.hypot(dx, dy)
      nx, ny = len > 1e-9 ? [-dy / len, dx / len] : [0.0, -1.0]

      w = half_w + tooth_bump
      left_edge << [px + nx * w, py + ny * w]
      right_edge << [px - nx * w, py - ny * w]
    end

    tip = spine.last
    pts = left_edge[0...-1] + [tip] + right_edge[0...-1].reverse
    lined_shape(pts, fill:, smooth: false, stroke_width: PLANT_STROKE_W)
  end

  def build_aloe_pot
    rim_y = GROUND_Y - 62.0
    body_top_y = rim_y + 11.0

    # Tapered ceramic pot body in solid light terracotta clay
    body_pts = [
      [ALOE_X - 36.0, body_top_y],
      [ALOE_X + 36.0, body_top_y],
      [ALOE_X + 27.0, GROUND_Y],
      [ALOE_X - 27.0, GROUND_Y]
    ]
    pot_body = lined_shape(body_pts, fill: TERRACOTTA_CLAY, smooth: false, stroke_width: PLANT_STROKE_W)

    # Clean minimalist top collar / rim band
    rim_pts = [
      [ALOE_X - 41.0, rim_y],
      [ALOE_X + 41.0, rim_y],
      [ALOE_X + 40.0, body_top_y],
      [ALOE_X - 40.0, body_top_y]
    ]
    pot_rim = lined_shape(rim_pts, fill: TERRACOTTA_CLAY, smooth: false, stroke_width: PLANT_STROKE_W)

    pot_body + pot_rim
  end

  # Static potted aloe vera anchored left-of-center; never moves across the loop.
  def build_static_aloe
    base_y = GROUND_Y - 56.0
    bx = ALOE_X

    back_blades = [
      # Far-left arching blade
      build_aloe_blade(
        [bx - 16.0, base_y], [bx - 38.0, base_y - 26.0], [bx - 56.0, base_y - 46.0], [bx - 66.0, base_y - 62.0],
        base_hw: 10.5, teeth: 4, fill: SAGE_BACK
      ),
      # Tall center-left blade
      build_aloe_blade(
        [bx - 7.0, base_y], [bx - 16.0, base_y - 48.0], [bx - 21.0, base_y - 92.0], [bx - 16.0, base_y - 126.0],
        base_hw: 12.5, teeth: 5, fill: SAGE_BACK
      ),
      # Tall center-right blade leaning gently toward the mouse
      build_aloe_blade(
        [bx + 9.0, base_y], [bx + 18.0, base_y - 46.0], [bx + 29.0, base_y - 84.0], [bx + 36.0, base_y - 116.0],
        base_hw: 11.5, teeth: 5, fill: SAGE_BACK
      )
    ]

    front_blades = [
      # Short front-left rosette blade
      build_aloe_blade(
        [bx - 12.0, base_y + 2.0], [bx - 24.0, base_y - 18.0], [bx - 36.0, base_y - 30.0], [bx - 42.0, base_y - 38.0],
        base_hw: 9.0, teeth: 3, fill: SAGE_FRONT
      ),
      # Center upright hero blade
      build_aloe_blade(
        [bx - 1.0, base_y + 2.0], [bx - 3.0, base_y - 38.0], [bx + 1.0, base_y - 76.0], [bx + 6.0, base_y - 108.0],
        base_hw: 12.0, teeth: 4, fill: SAGE_FRONT
      ),
      # Mid-right arching blade extending gracefully toward the mouse's gaze
      build_aloe_blade(
        [bx + 13.0, base_y + 2.0], [bx + 32.0, base_y - 20.0], [bx + 50.0, base_y - 40.0], [bx + 62.0, base_y - 58.0],
        base_hw: 10.0, teeth: 4, fill: SAGE_FRONT
      )
    ]

    Studio.compose(*back_blades, *front_blades, build_aloe_pot)
  end

  # Rotates a 2D point around a pivot `(px, py)` by `deg` (positive = clockwise in screen space).
  def rotate_pt(pt, deg, pivot_x: 0.0, pivot_y: 0.0)
    rad = deg * Math::PI / 180.0
    cos_a = Math.cos(rad)
    sin_a = Math.sin(rad)
    dx = pt[0] - pivot_x
    dy = pt[1] - pivot_y
    [pivot_x + dx * cos_a - dy * sin_a, pivot_y + dx * sin_a + dy * cos_a]
  end

  # Maps a mouse-local point `[forward_x, y]` (where `+forward_x` is snout direction,
  # `y = 0` is ground contact, negative `y` is up) into world space using `dir_x` in `[-1, 1]`.
  def to_world_pts(pts, cx, cy, dir_x)
    pts.map { |fx, fy| [cx + fx * dir_x, cy + fy] }
  end

  def render_tail(cx, cy, dir_x, state)
    curl = state[:tail_curl]
    tap = state[:tail_tap]
    walk_sway = Math.sin(state[:walk_phase] * 1.0) * 2.2 * state[:walk_speed]
    sit = state[:sit]

    # Tail base at rear of mouse body
    p0 = [-14.0, Ease.lerp(-6.5, -5.5, sit)]

    # Relaxed trailing tail vs. contemplative curled tail with gentle tip tap
    c1_relaxed = [-24.0, -3.5 + walk_sway * 0.4]
    c2_relaxed = [-33.0, -9.5 - walk_sway * 0.6]
    p3_relaxed = [-41.0, -5.5 + walk_sway]

    c1_curled = [-25.0, -2.5]
    c2_curled = [-33.0, -19.0 + tap * 5.0]
    p3_curled = [-25.5, -13.5 + tap * 10.5]

    c1 = [Ease.lerp(c1_relaxed[0], c1_curled[0], curl), Ease.lerp(c1_relaxed[1], c1_curled[1], curl)]
    c2 = [Ease.lerp(c2_relaxed[0], c2_curled[0], curl), Ease.lerp(c2_relaxed[1], c2_curled[1], curl)]
    p3 = [Ease.lerp(p3_relaxed[0], p3_curled[0], curl), Ease.lerp(p3_relaxed[1], p3_curled[1], curl)]

    pts = Geom.cubic_bezier(p0, c1, c2, p3, steps: 20)
    ink_line(to_world_pts(pts, cx, cy, dir_x), smooth: true, width: THIN_STROKE_W)
  end

  def render_legs(cx, cy, dir_x, state, far:)
    walk_speed = state[:walk_speed]
    phase = state[:walk_phase] + (far ? Math::PI : 0.0)
    sit = state[:sit]
    stride = Math.sin(phase) * 4.2 * walk_speed
    lift = [Math.cos(phase), 0.0].max * 2.4 * walk_speed

    # Back foot stays grounded (with subtle stride during walk)
    back_x = -8.5 + (far ? 1.8 : 0.0) - stride * 0.8
    back_y = -lift * 0.8
    back_paw = ink_line(
      to_world_pts([[back_x - 2.2, back_y - 3.6], [back_x + 0.5, back_y], [back_x + 4.4, back_y]], cx, cy, dir_x),
      smooth: true, width: THIN_STROKE_W
    )

    # Front foot trots when walking; lifts softly and tucks near chest when sitting up to ponder
    front_walk_x = 8.5 + (far ? -1.6 : 0.0) + stride
    front_walk_y = -([Math.cos(phase + Math::PI), 0.0].max * 2.4 * walk_speed)
    front_sit_x = 11.2 + (far ? -1.2 : 0.0)
    front_sit_y = -9.8

    fx = Ease.lerp(front_walk_x, front_sit_x, sit)
    fy = Ease.lerp(front_walk_y, front_sit_y, sit)
    front_paw = ink_line(
      to_world_pts([[fx - 2.4, fy - 3.0], [fx + 0.6, fy], [fx + 3.8, fy - 0.3 * sit]], cx, cy, dir_x),
      smooth: true, width: THIN_STROKE_W
    )

    back_paw + front_paw
  end

  def render_mouse(state)
    cx = state[:x]
    cy = GROUND_Y + state[:hop_y]
    dir_x = state[:dir_x]
    sit = state[:sit]
    turn_factor = 1.0 - dir_x.abs

    # Body contour: horizontal rounded pear when scurrying, pitching gently upright onto haunches when pondering
    body_pivot_x = -7.0
    body_pivot_y = -6.0
    body_pitch = -24.0 * sit # tilts front upward

    raw_body = [
      [-15.5, -7.5],
      [-12.5, -14.8],
      [-3.0, -17.5],
      [7.0, -15.0],
      [13.0, -9.8],
      [10.5, -2.5],
      [0.0, -1.6],
      [-10.5, -2.2]
    ]
    pitched_body = raw_body.map { |pt| rotate_pt(pt, body_pitch, pivot_x: body_pivot_x, pivot_y: body_pivot_y) }

    # During mid-turn (|dir_x| -> 0), widen body slightly so the silhouette stays plump and natural
    body_pts = pitched_body.map do |fx, fy|
      world_x = cx + fx * dir_x + (fx * 0.42 * turn_factor)
      [world_x, cy + fy]
    end
    body = lined_shape(body_pts, fill: PAPER_BG, smooth: true, stroke_width: STROKE_W)

    # Neck pivot moves upward as the mouse sits back
    neck_x = Ease.lerp(11.0, 7.5, sit)
    neck_y = Ease.lerp(-10.5, -18.5, sit)
    head_tilt = -state[:head_tilt] # negative deg pitches snout upward in +forward_x local space

    # Head silhouette in head-local coords (origin at neck)
    raw_head = [
      [-3.5, -5.0],
      [2.5, -7.2],
      [9.5, -4.5],
      [15.2, -0.4],
      [14.5, 1.8],
      [8.0, 4.2],
      [0.0, 4.6],
      [-4.2, 1.0]
    ]
    head_pts = raw_head.map do |hx, hy|
      rx, ry = rotate_pt([hx, hy], head_tilt)
      fx = neck_x + rx
      fy = neck_y + ry
      world_x = cx + fx * dir_x + (hx * 0.35 * turn_factor)
      [world_x, cy + fy]
    end
    head = lined_shape(head_pts, fill: PAPER_BG, smooth: true, stroke_width: STROKE_W)

    # Round minimalist ears (with subtle ear-perk during pauses)
    perk = state[:ear_perk]
    ear_center = lambda do |ex, ey|
      rx, ry = rotate_pt([ex, ey - perk * 1.1], head_tilt)
      [cx + (neck_x + rx) * dir_x, cy + neck_y + ry]
    end

    # When turning through center, ears separate symmetrically left/right of the head
    far_ex, far_ey = ear_center.call(2.5, -8.5)
    near_ex, near_ey = ear_center.call(-1.0, -7.8)
    far_ex -= 6.5 * turn_factor
    near_ex += 6.5 * turn_factor

    far_ear_r = 5.4
    near_ear_r = 5.8
    far_ear = (Asobi.circle(far_ear_r).colored(PAPER_BG) + Asobi.circle(far_ear_r).outlined(INK, width: STROKE_W))
                .move(right: far_ex, down: far_ey)
    near_ear = (Asobi.circle(near_ear_r).colored(PAPER_BG) + Asobi.circle(near_ear_r).outlined(INK, width: STROKE_W))
                 .move(right: near_ex, down: near_ey)

    # Eye, nose, and whiskers (softly fade/hide only at the exact dead-center of the turn)
    face_detail = if dir_x.abs < 0.22
                    Asobi.nothing
                  else
                    ex, ey = rotate_pt([7.6, -2.2], head_tilt)
                    eye_wx = cx + (neck_x + ex) * dir_x
                    eye_wy = cy + neck_y + ey

                    eye = if state[:blink] > 0.55
                            ink_line(
                              [[eye_wx - 1.8, eye_wy], [eye_wx, eye_wy + 0.8], [eye_wx + 1.8, eye_wy]],
                              smooth: true, width: 1.35
                            )
                          else
                            Asobi.circle(1.45).colored(INK).move(right: eye_wx, down: eye_wy)
                          end

                    nx, ny = rotate_pt([15.2, 0.2], head_tilt)
                    nose = Asobi.circle(1.55).colored(INK)
                             .move(right: cx + (neck_x + nx) * dir_x, down: cy + neck_y + ny)

                    w1_a = rotate_pt([12.2, 1.0], head_tilt)
                    w1_b = rotate_pt([18.4, -0.5], head_tilt)
                    w2_a = rotate_pt([11.8, 2.2], head_tilt)
                    w2_b = rotate_pt([17.6, 3.0], head_tilt)
                    whisker_a = ink_line(
                      to_world_pts([[neck_x + w1_a[0], neck_y + w1_a[1]], [neck_x + w1_b[0], neck_y + w1_b[1]]],
                                   cx, cy, dir_x),
                      smooth: false, width: WHISKER_W
                    )
                    whisker_b = ink_line(
                      to_world_pts([[neck_x + w2_a[0], neck_y + w2_a[1]], [neck_x + w2_b[0], neck_y + w2_b[1]]],
                                   cx, cy, dir_x),
                      smooth: false, width: WHISKER_W
                    )

                    Studio.compose(eye, nose, whisker_a, whisker_b)
                  end

    tail = render_tail(cx, cy, dir_x, state)
    far_legs = render_legs(cx, cy, dir_x, state, far: true)
    near_legs = render_legs(cx, cy, dir_x, state, far: false)

    Studio.compose(tail, far_legs, body, near_legs, far_ear, head, face_detail, near_ear)
  end

  # Evaluates the complete mouse animation state for any `t` in `[0, 1)` (16.0s loop).
  def mouse_state(t)
    sec = Float(t) * LOOP_DURATION

    x = OFFSCREEN_X
    dir_x = -1.0
    walk_speed = 0.0
    walk_phase = 0.0
    sit = 0.0
    head_tilt = 0.0
    ear_perk = 0.0
    tail_curl = 0.0
    tail_tap = 0.0
    hop_y = 0.0
    blink = 0.0

    if sec < 1.5
      # Quiet opening hold — aloe alone
      x = OFFSCREEN_X
    elsif sec < 5.0
      # Approach (3.5s): 3 cautious start-stop scurries toward the aloe
      if sec < 2.25
        u = Ease.in_out_cubic(Ease.remap(sec, 1.50, 2.25))
        x = Ease.lerp(218.0, 142.0, u)
        walk_speed = Math.sin(Ease.remap(sec, 1.50, 2.25) * Math::PI)
        walk_phase = (sec - 1.50) * 20.0
      elsif sec < 2.85
        # Pause 1: brief curious sniff & ear perk
        x = 142.0
        p_u = Ease.remap(sec, 2.25, 2.85)
        ear_perk = Math.sin(p_u * Math::PI)
        head_tilt = 6.0 * Math.sin(p_u * Math::PI)
      elsif sec < 3.55
        u = Ease.in_out_cubic(Ease.remap(sec, 2.85, 3.55))
        x = Ease.lerp(142.0, 86.0, u)
        walk_speed = Math.sin(Ease.remap(sec, 2.85, 3.55) * Math::PI)
        walk_phase = (sec - 2.85) * 19.0
      elsif sec < 4.15
        # Pause 2: second look up toward the aloe
        x = 86.0
        p_u = Ease.remap(sec, 3.55, 4.15)
        ear_perk = Math.sin(p_u * Math::PI)
        head_tilt = 10.0 * Math.sin(p_u * Math::PI)
      else
        # Final gentle step to stopping position
        u = Ease.out_cubic(Ease.remap(sec, 4.15, 5.00))
        x = Ease.lerp(86.0, STOP_X, u)
        walk_speed = Math.sin(Ease.remap(sec, 4.15, 5.00) * Math::PI) * 0.85
        walk_phase = (sec - 4.15) * 15.0
      end
      hop_y = -Math.sin(walk_phase).abs * 1.4 * walk_speed
    elsif sec < 9.5
      # Ponder (4.5s): sits back, tilts head up at the aloe, slow tail-tip curl & double tap
      x = STOP_X
      settle_u = Ease.smootherstep(Ease.remap(sec, 5.00, 5.80))
      sit = settle_u
      gentle_bob = Math.sin((sec - 5.80) * 1.8) * 2.2 * settle_u
      head_tilt = 30.0 * settle_u + gentle_bob
      ear_perk = 0.35 * settle_u

      # Tail curls gently upward into a reflective loop, then taps twice cleanly
      curl_in = Ease.smootherstep(Ease.remap(sec, 5.55, 6.35))
      curl_out = 1.0 - Ease.smootherstep(Ease.remap(sec, 8.70, 9.45))
      tail_curl = [curl_in, curl_out].min

      tap1 = Ease.periodic_pulse(t, 6.85 / LOOP_DURATION, 0.24 / LOOP_DURATION, 0.28 / LOOP_DURATION)
      tap2 = Ease.periodic_pulse(t, 7.95 / LOOP_DURATION, 0.24 / LOOP_DURATION, 0.28 / LOOP_DURATION)
      tail_tap = (tap1 + tap2) * tail_curl

      # One calm slow blink during contemplation
      blink = Ease.periodic_pulse(t, 7.35 / LOOP_DURATION, 0.10 / LOOP_DURATION, 0.12 / LOOP_DURATION)
    elsif sec < 10.7
      # Turn (1.2s): lowers from sit, turns smoothly from left-facing to right-facing
      x = STOP_X
      lower_u = 1.0 - Ease.smootherstep(Ease.remap(sec, 9.50, 9.90))
      sit = lower_u
      head_tilt = 30.0 * lower_u

      turn_u = Ease.in_out_cubic(Ease.remap(sec, 9.90, 10.50))
      dir_x = Ease.lerp(-1.0, 1.0, turn_u)
      hop_y = -Math.sin(turn_u * Math::PI) * 2.2
    elsif sec < 13.5
      # Departure (2.8s): walks steadily back off-frame to the right
      dir_x = 1.0
      dep_u = Ease.remap(sec, 10.70, 13.50)
      # Gentle ease-in at the very beginning, then steady unhurried exit
      move_u = dep_u < 0.15 ? 0.15 * Ease.in_cubic(dep_u / 0.15) : dep_u
      x = Ease.lerp(STOP_X, OFFSCREEN_X, move_u)
      walk_speed = Ease.smoothstep(Ease.remap(sec, 10.70, 11.05))
      walk_phase = (sec - 10.70) * 16.5
      hop_y = -Math.sin(walk_phase).abs * 1.3 * walk_speed
    else
      # Quiet closing hold (2.5s) — aloe alone before seamless loop restart
      x = OFFSCREEN_X
      dir_x = 1.0
    end

    {
      x:,
      dir_x:,
      walk_speed:,
      walk_phase:,
      sit:,
      head_tilt:,
      ear_perk:,
      tail_curl:,
      tail_tap:,
      hop_y:,
      blink:
    }
  end

  def render_frame(t, static_aloe)
    state = mouse_state(t)
    mouse = state[:x] >= OFFSCREEN_X - 2.0 ? Asobi.nothing : render_mouse(state)
    Studio.compose(static_aloe, mouse)
  end
end

Studio.sketch(preset: :square, on: AloeMousePonder::PAPER_BG, grain: false, clip: true, seed: 3101) do |_stage|
  static_aloe = AloeMousePonder.build_static_aloe

  nothing.animate(every: AloeMousePonder::LOOP_DURATION) do |_picture, t|
    AloeMousePonder.render_frame(t, static_aloe)
  end
end
