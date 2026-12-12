# frozen_string_literal: true

require_relative "../../lib/studio"

# 33 — Boognish Welp
# Deadpan minimalist portrait of Boognish on warm cream paper (360x360, 12.0s seamless loop):
# long motionless silences punctuated by two independent micro-gestures — an unhurried
# side-eye with a slow blink, and a subtle tilted "welp" head shrug.

module BoognishWelp
  SEED = 1990

  CREAM = "#F4EFE6"
  INK   = "#1E1612"

  LOOP_DURATION = 12.0
  SOURCE_CX     = 300.0
  SOURCE_CY     = 270.0
  SOURCE_SCALE  = 0.45
  OFFSET_Y      = -4.0
  SHRUG_PIVOT_Y = 12.0

  Ease = Studio::Ease
  Geom = Studio::Geometry

  # Exact vector subpaths from boognish.svg (600x540 viewBox).
  OUTER_SILHOUETTE_CMDS = [
    [:M, 119, 291],
    [:L, 2, 75],
    [:Q, 68, 100, 131, 153],
    [:L, 96, 22],
    [:Q, 152, 62, 197, 111],
    [:L, 210, 2],
    [:Q, 242, 56, 272, 112],
    [:L, 313, 20],
    [:Q, 331, 85, 344, 147],
    [:L, 422, 26],
    [:Q, 426, 95, 431, 164],
    [:L, 529, 86],
    [:Q, 520, 175, 513, 254],
    [:L, 588, 223],
    [:L, 479, 393],
    [:C, 452, 456, 396, 528, 332, 538],
    [:C, 254, 542, 162, 486, 126, 420],
    [:C, 104, 378, 106, 326, 119, 291]
  ].freeze

  CROWN_CUTOUT_CMDS = [
    [:M, 127, 274],
    [:L, 42, 112],
    [:Q, 105, 152, 156, 196],
    [:L, 125, 62],
    [:Q, 176, 108, 217, 160],
    [:L, 222, 43],
    [:Q, 252, 98, 275, 154],
    [:L, 311, 52],
    [:Q, 328, 115, 338, 173],
    [:L, 414, 64],
    [:Q, 419, 130, 424, 194],
    [:L, 516, 113],
    [:Q, 504, 196, 492, 276],
    [:L, 548, 255],
    [:L, 497, 345],
    [:C, 487, 348, 483, 342, 485, 322],
    [:C, 484, 274, 422, 212, 346, 192],
    [:C, 264, 170, 186, 195, 142, 262],
    [:C, 135, 273, 130, 276, 127, 274]
  ].freeze

  UPPER_FACE_CUTOUT_CMDS = [
    [:M, 125, 342],
    [:C, 134, 282, 184, 206, 276, 200],
    [:C, 368, 195, 454, 248, 472, 332],
    [:C, 479, 370, 462, 414, 440, 444],
    [:L, 434, 442],
    [:L, 458, 326],
    [:C, 392, 308, 265, 286, 153, 280],
    [:L, 142, 412],
    [:L, 136, 412],
    [:C, 122, 388, 121, 362, 125, 342]
  ].freeze

  CHIN_CUTOUT_CMDS = [
    [:M, 171, 446],
    [:C, 218, 442, 308, 450, 368, 462],
    [:C, 392, 468, 402, 478, 400, 484],
    [:C, 384, 514, 348, 522, 304, 516],
    [:C, 242, 508, 196, 478, 170, 452],
    [:C, 168, 449, 169, 446, 171, 446]
  ].freeze

  TEETH_SLOTS = [
    [[165, 298], [190, 299], [175, 426], [151, 421]],
    [[206, 300], [225, 302], [207, 429], [193, 427]],
    [[241, 304], [257, 305], [234, 430], [221, 429]],
    [[274, 307], [296, 309], [258, 431], [245, 430]],
    [[311, 310], [325, 312], [288, 432], [274, 430]],
    [[340, 314], [352, 316], [317, 435], [304, 433]],
    [[366, 317], [378, 319], [345, 439], [332, 436]],
    [[391, 321], [402, 323], [373, 443], [360, 440]],
    [[416, 325], [427, 327], [399, 447], [387, 444]],
    [[440, 329], [448, 331], [420, 450], [412, 448]]
  ].freeze

  LEFT_EYE_OUTER_CMDS = [
    [:M, 227, 231],
    [:C, 240, 231, 245, 242, 243, 255],
    [:C, 241, 268, 228, 276, 216, 274],
    [:C, 205, 272, 202, 258, 206, 246],
    [:C, 210, 235, 218, 231, 227, 231]
  ].freeze

  LEFT_EYE_INNER_CMDS = [
    [:M, 226, 240],
    [:C, 219, 240, 214, 246, 214, 254],
    [:C, 214, 261, 219, 266, 225, 264],
    [:C, 232, 262, 236, 255, 235, 248],
    [:C, 234, 242, 231, 240, 226, 240]
  ].freeze

  RIGHT_EYE_OUTER_CMDS = [
    [:M, 401, 254],
    [:C, 417, 254, 427, 266, 426, 282],
    [:C, 425, 298, 412, 308, 397, 307],
    [:C, 383, 306, 375, 293, 376, 278],
    [:C, 377, 264, 387, 254, 401, 254]
  ].freeze

  RIGHT_EYE_INNER_CMDS = [
    [:M, 401, 265],
    [:C, 392, 265, 386, 272, 386, 281],
    [:C, 386, 290, 393, 296, 402, 296],
    [:C, 411, 296, 417, 289, 417, 280],
    [:C, 417, 271, 410, 265, 401, 265]
  ].freeze

  module_function

  def to_world(sx, sy)
    [
      (Float(sx) - SOURCE_CX) * SOURCE_SCALE,
      (Float(sy) - SOURCE_CY) * SOURCE_SCALE + OFFSET_Y
    ]
  end

  def sample_svg_path(commands, steps: 16)
    pts = []
    cur = nil

    commands.each do |cmd|
      case cmd[0]
      when :M
        cur = to_world(cmd[1], cmd[2])
        pts << cur
      when :L
        nxt = to_world(cmd[1], cmd[2])
        pts << nxt
        cur = nxt
      when :Q
        ctrl = to_world(cmd[1], cmd[2])
        nxt = to_world(cmd[3], cmd[4])
        pts.concat(Geom.quad_bezier(cur, ctrl, nxt, steps:, include_start: false))
        cur = nxt
      when :C
        c1 = to_world(cmd[1], cmd[2])
        c2 = to_world(cmd[3], cmd[4])
        nxt = to_world(cmd[5], cmd[6])
        pts.concat(Geom.cubic_bezier(cur, c1, c2, nxt, steps:, include_start: false))
        cur = nxt
      end
    end

    pts
  end

  def filled_svg_path(commands, color, steps: 16)
    Geom.world_path(sample_svg_path(commands, steps:), smooth: false, closed: true).colored(color)
  end

  def build_eye_rig(outer_cmds:, inner_cmds:, pupil_src:, pupil_r:, side_dx:, shrug_dx:, shrug_dy:, lid_bar_h:)
    inner_pts = sample_svg_path(inner_cmds, steps: 14)
    xs = inner_pts.map(&:first)
    ys = inner_pts.map(&:last)
    min_x, max_x = xs.minmax
    min_y, max_y = ys.minmax
    px, py = to_world(pupil_src[0], pupil_src[1])

    {
      outer: filled_svg_path(outer_cmds, INK, steps: 14),
      sclera: Geom.world_path(inner_pts, smooth: false, closed: true).colored(CREAM),
      clip_shape: Geom.world_path(inner_pts, smooth: false, closed: true),
      pupil_x: px,
      pupil_y: py,
      pupil_r: pupil_r * SOURCE_SCALE,
      sclera_cx: (min_x + max_x) / 2.0,
      sclera_top: min_y,
      sclera_bottom: max_y,
      sclera_w: (max_x - min_x) + 4.0,
      sclera_h: max_y - min_y,
      side_dx:,
      shrug_dx:,
      shrug_dy:,
      lid_bar_h:
    }
  end

  def build_assets
    outer = filled_svg_path(OUTER_SILHOUETTE_CMDS, INK, steps: 16)
    crown = filled_svg_path(CROWN_CUTOUT_CMDS, CREAM, steps: 16)
    face = filled_svg_path(UPPER_FACE_CUTOUT_CMDS, CREAM, steps: 16)
    chin = filled_svg_path(CHIN_CUTOUT_CMDS, CREAM, steps: 16)

    teeth = TEETH_SLOTS.map do |quad|
      pts = quad.map { |sx, sy| to_world(sx, sy) }
      Geom.world_path(pts, smooth: false, closed: true).colored(CREAM)
    end

    base = Studio.compose(outer, crown, face, chin, *teeth)

    left_eye = build_eye_rig(
      outer_cmds: LEFT_EYE_OUTER_CMDS,
      inner_cmds: LEFT_EYE_INNER_CMDS,
      pupil_src: [223, 252],
      pupil_r: 5.0,
      side_dx: 2.4,
      shrug_dx: -1.4,
      shrug_dy: -1.2,
      lid_bar_h: 1.7
    )

    right_eye = build_eye_rig(
      outer_cmds: RIGHT_EYE_OUTER_CMDS,
      inner_cmds: RIGHT_EYE_INNER_CMDS,
      pupil_src: [401, 281],
      pupil_r: 7.0,
      side_dx: 3.6,
      shrug_dx: -2.5,
      shrug_dy: -2.0,
      lid_bar_h: 2.1
    )

    { base:, eyes: [left_eye, right_eye] }
  end

  def in_out_sine(u)
    c = Ease.clamp(u)
    0.5 * (1.0 - Math.cos(Math::PI * c))
  end

  def blink_envelope(sec, start_s, close_s, hold_s, open_s)
    t_closed = start_s + close_s
    t_open_start = t_closed + hold_s
    t_end = t_open_start + open_s

    if sec <= start_s || sec >= t_end
      0.0
    elsif sec < t_closed
      in_out_sine((sec - start_s) / close_s)
    elsif sec <= t_open_start
      1.0
    else
      1.0 - in_out_sine((sec - t_open_start) / open_s)
    end
  end

  def animation_state(t)
    sec = Float(t) * LOOP_DURATION

    # Beat 1 (2.0s–5.4s): Ultra-restrained side-eye + slow blink.
    side_eye = if sec < 2.0 || sec >= 5.4
                 0.0
               elsif sec < 2.25
                 Ease.out_cubic((sec - 2.0) / 0.25)
               elsif sec <= 4.9
                 1.0
               else
                 1.0 - Ease.in_out_cubic((sec - 4.9) / 0.5)
               end

    slow_blink = blink_envelope(sec, 3.1, 0.22, 0.18, 0.30)

    # Beat 2 (7.4s–10.4s): Independent quick blink + tilted "welp" head shrug.
    quick_blink = blink_envelope(sec, 7.4, 0.11, 0.03, 0.11)

    shrug = if sec < 7.65 || sec >= 10.4
              0.0
            elsif sec < 8.25
              Ease.out_cubic((sec - 7.65) / 0.60)
            elsif sec <= 9.55
              1.0
            else
              1.0 - Ease.in_out_cubic((sec - 9.55) / 0.85)
            end

    {
      side_eye:,
      blink: [slow_blink, quick_blink].max,
      shrug:,
      lift: 7.0 * shrug,
      angle: 7.0 * shrug
    }
  end

  def render_eye(rig, state)
    side = state[:side_eye]
    shrug = state[:shrug]
    blink = state[:blink]

    dx = rig[:side_dx] * side + rig[:shrug_dx] * shrug
    dy = 0.4 * side + rig[:shrug_dy] * shrug

    pupil = Asobi.circle(rig[:pupil_r])
                 .colored(INK)
                 .move(right: rig[:pupil_x] + dx, down: rig[:pupil_y] + dy)

    interior = if blink <= 0.001
                 pupil
               else
                 # Upper-lid-led deadpan blink: heavy top curtain sweeps to 58% sclera height
                 # while a minimal lower tuck rises to meet it, cleanly concealing the pupil.
                 meet_y = rig[:sclera_top] + rig[:sclera_h] * 0.58
                 pad = 2.0
                 upper_edge = Ease.lerp(rig[:sclera_top] - pad, meet_y, blink)
                 upper_h = upper_edge - (rig[:sclera_top] - pad)
                 upper_cy = (rig[:sclera_top] - pad) + upper_h / 2.0

                 lower_edge = Ease.lerp(rig[:sclera_bottom] + pad, meet_y, blink)
                 lower_h = (rig[:sclera_bottom] + pad) - lower_edge
                 lower_cy = lower_edge + lower_h / 2.0

                 upper_mask = Asobi.rect(rig[:sclera_w], upper_h)
                                   .colored(CREAM)
                                   .move(right: rig[:sclera_cx], down: upper_cy)
                 lower_mask = Asobi.rect(rig[:sclera_w], lower_h)
                                   .colored(CREAM)
                                   .move(right: rig[:sclera_cx], down: lower_cy)
                 lid_bar = Asobi.rect(rig[:sclera_w], rig[:lid_bar_h])
                                .colored(INK)
                                .move(right: rig[:sclera_cx], down: upper_edge)

                 Studio.compose(pupil, upper_mask, lower_mask, lid_bar)
               end

    Studio.compose(rig[:outer], rig[:sclera], interior.clipped_by(rig[:clip_shape]))
  end

  def render_frame(t, assets)
    state = animation_state(t)
    eyes = assets[:eyes].map { |rig| render_eye(rig, state) }
    portrait = Studio.compose(assets[:base], *eyes)

    if state[:shrug] <= 0.0001
      portrait
    else
      portrait
        .move(up: SHRUG_PIVOT_Y)
        .rotate(state[:angle])
        .move(down: SHRUG_PIVOT_Y - state[:lift])
    end
  end
end

Studio.sketch(preset: :square, on: BoognishWelp::CREAM, grain: false, clip: true, seed: BoognishWelp::SEED) do |_stage|
  assets = BoognishWelp.build_assets

  nothing.animate(every: BoognishWelp::LOOP_DURATION) do |_picture, t|
    BoognishWelp.render_frame(t, assets)
  end
end
