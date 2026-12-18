# frozen_string_literal: true

require_relative "../../lib/studio"

# 92 — Boognish Editorial
# Deadpan, unaccessorized portrait of Boognish in golden-age New Yorker & Al Hirschfeld
# ink-and-wash editorial caricature on warm cream magazine stock (270x480, 12.0s loop).

module BoognishEditorial
  SEED          = 9201
  LOOP_DURATION = 12.0

  SOURCE_CX     = 300.0
  SOURCE_CY     = 270.0
  SOURCE_SCALE  = 0.36
  OFFSET_Y      = 12.0
  SHRUG_PIVOT_Y = 26.0

  # Monochrome ink-and-wash palette with single warm-brass accent
  INDIA_INK   = "#141619"
  SLATE_DEEP  = "#636c75"
  SLATE_LIGHT = "#9aa3ad"
  CRISP_WHITE = "#f7f5f0"
  BRASS       = "#cfa649"
  BRASS_HI    = "#e6c87a"
  BG_CREAM    = "#f2ede4"

  Ease = Studio::Ease
  Geom = Studio::Geometry

  # Exact vector subpaths from 33-boognish-welp (600x540 viewBox).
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

  # 7 spike tips paired with their incoming segment start points for nib-pen overshoot lines.
  SPIKE_OVERSHOOTS = [
    [[119, 291], [2, 75], 9.0],
    [[131, 153], [96, 22], 8.5],
    [[197, 111], [210, 2], 7.5],
    [[272, 112], [313, 20], 7.5],
    [[344, 147], [422, 26], 8.5],
    [[431, 164], [529, 86], 8.5],
    [[513, 254], [588, 223], 8.0]
  ].freeze

  module_function

  def rotate_around(art, deg, pivot)
    px, py = pivot
    art.move(right: -px, down: -py).rotate(deg).move(right: px, down: py)
  end

  def ribbon_path(spine, **)
    pts = Geom.tapered_ribbon(spine, **)
    Geom.world_path(pts, smooth: true, closed: true)
  end

  def to_world(sx, sy)
    [
      (Float(sx) - SOURCE_CX) * SOURCE_SCALE,
      (Float(sy) - SOURCE_CY) * SOURCE_SCALE + OFFSET_Y
    ]
  end

  def sample_world_commands(commands, steps: 16)
    Geom.sample_path_commands(commands, steps:).map { |sx, sy| to_world(sx, sy) }
  end

  def world_svg_path(commands, steps: 16)
    Geom.world_path(sample_world_commands(commands, steps:), smooth: false, closed: true)
  end

  def build_cutout(commands, stroke_w:, steps: 16)
    shape = world_svg_path(commands, steps:)
    base_fill = shape.colored(CRISP_WHITE)
    wash_rim = shape.colored(SLATE_LIGHT).opacity(0.24)
    inner_white = shape.move(right: 1.8, down: 1.8).colored(CRISP_WHITE)
    shaded = Studio.compose(base_fill, wash_rim, inner_white).clipped_by(shape)
    outline = shape.outlined(INDIA_INK, width: stroke_w)

    Studio.compose(shaded, outline)
  end

  def build_eye_rig(outer_cmds:, inner_cmds:, pupil_src:, pupil_r:, side_dx:, shrug_dx:, shrug_dy:, lid_bar_h:)
    inner_pts = sample_world_commands(inner_cmds, steps: 14)
    xs = inner_pts.map(&:first)
    ys = inner_pts.map(&:last)
    min_x, max_x = xs.minmax
    min_y, max_y = ys.minmax
    px, py = to_world(pupil_src[0], pupil_src[1])
    clip_shape = Geom.world_path(inner_pts, smooth: false, closed: true)
    sclera_w = (max_x - min_x) + 4.0
    sclera_h = max_y - min_y
    sclera_cx = (min_x + max_x) / 2.0

    upper_wash = Asobi.rect(sclera_w, sclera_h * 0.28)
                   .colored(SLATE_LIGHT)
                   .opacity(0.25)
                   .move(right: sclera_cx, down: min_y + sclera_h * 0.14)

    {
      outer:         world_svg_path(outer_cmds, steps: 14).colored(INDIA_INK),
      sclera:        clip_shape.colored(CRISP_WHITE),
      upper_wash:,
      clip_shape:,
      pupil_x:       px,
      pupil_y:       py,
      pupil_r:       pupil_r * SOURCE_SCALE,
      sclera_cx:,
      sclera_top:    min_y,
      sclera_bottom: max_y,
      sclera_w:,
      sclera_h:,
      side_dx:,
      shrug_dx:,
      shrug_dy:,
      lid_bar_h:
    }
  end

  def build_wash_bleed
    puddle_a = Geom.world_path(
      [
        [-20, 72], [85, 6], [210, -14], [335, 16], [250, 175], [140, 295],
        [116, 445], [220, 548], [340, 550], [185, 515], [96, 415], [88, 290]
      ].map { |sx, sy| to_world(sx, sy) },
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT).opacity(0.22).blurred(0.9)

    puddle_b = Geom.world_path(
      [
        [6, 108], [108, 48], [190, 130], [122, 295],
        [134, 435], [255, 535], [160, 485], [104, 370]
      ].map { |sx, sy| to_world(sx, sy) },
      smooth: true,
      closed: true
    ).colored(SLATE_DEEP).opacity(0.14)

    whisper_r = Geom.world_path(
      [
        [510, 125], [606, 215], [568, 305], [492, 368], [490, 245]
      ].map { |sx, sy| to_world(sx, sy) },
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT).opacity(0.14)

    Studio.compose(puddle_a, puddle_b, whisper_r)
  end

  def stroke_source_segment(p0, p1, width:, opacity:)
    Geom.world_path([to_world(*p0), to_world(*p1)])
      .stroke(INDIA_INK, width:)
      .opacity(opacity)
  end

  def build_dip_pen_hatching
    # Lower-left jaw parallel hatching (10 strokes hugging the jaw shadow curve)
    jaw_pts = Geom.cubic_bezier([116, 386], [128, 442], [188, 502], [268, 532], steps: 9)
    jaw_parallel = jaw_pts.each_with_index.map do |(sx, sy), idx|
      len = 14.0 + (idx % 3) * 2.0
      dx = -len * 0.78
      dy = len * 0.62
      stroke_source_segment([sx + 3.0, sy - 2.0], [sx + dx, sy + dy], width: 0.85, opacity: 0.72)
    end

    # Lower-left jaw cross-hatching in the deepest shadow pocket
    pocket_pts = Geom.cubic_bezier([138, 445], [162, 476], [188, 498], [215, 510], steps: 3)
    jaw_cross = pocket_pts.map do |sx, sy|
      stroke_source_segment([sx - 4.0, sy - 7.0], [sx + 8.0, sy + 7.0], width: 0.65, opacity: 0.45)
    end

    # Inner crown valley hatching (3 clusters of 3 strokes)
    crown_clusters = [[136, 178], [206, 145], [274, 142]].flat_map do |cx, cy|
      (-1..1).map do |k|
        ox = cx + k * 5.0
        oy = cy + k * 2.5
        stroke_source_segment([ox - 4.0, oy - 7.0], [ox + 5.0, oy + 6.0], width: 0.75, opacity: 0.60)
      end
    end

    # Mouth-bar recess ticks at the upper-left corner of each tooth slot
    tooth_ticks = TEETH_SLOTS.map do |quad|
      qx, qy = quad[0]
      stroke_source_segment([qx + 1.0, qy + 1.5], [qx + 6.5, qy + 14.5], width: 0.65, opacity: 0.45)
    end

    Studio.compose(*jaw_parallel, *jaw_cross, *crown_clusters, *tooth_ticks)
  end

  def build_sketch_overshoots
    tip_lines = SPIKE_OVERSHOOTS.map do |p_from, p_tip, ext|
      vx = Float(p_tip[0] - p_from[0])
      vy = Float(p_tip[1] - p_from[1])
      mag = Math.hypot(vx, vy)
      ux = vx / mag
      uy = vy / mag
      p0 = [p_tip[0] - ux * 4.0, p_tip[1] - uy * 4.0]
      p1 = [p_tip[0] + ux * ext, p_tip[1] + uy * ext]
      stroke_source_segment(p0, p1, width: 0.75, opacity: 0.62)
    end

    jaw_arc = Geom.world_path(
      [[118, 412], [176, 496], [264, 544], [346, 541]].map { |sx, sy| to_world(sx, sy) },
      smooth: true
    ).stroke(INDIA_INK, width: 0.75).opacity(0.62)

    Studio.compose(*tip_lines, jaw_arc)
  end

  def build_assets
    wash_bleed = build_wash_bleed
    outer_shape = world_svg_path(OUTER_SILHOUETTE_CMDS, steps: 16)
    outer_fill = outer_shape.colored(SLATE_DEEP)

    # Directional right-side editorial light wash plane clipped to outer silhouette
    wash_plane = Geom.world_path(
      [
        [12.0, -100.0], [116.0, -100.0], [116.0, 120.0],
        [10.0, 120.0], [22.0, 40.0], [18.0, -30.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT).opacity(0.72).clipped_by(outer_shape)

    outer_ink = outer_shape.outlined(INDIA_INK, width: 2.2)

    crown = build_cutout(CROWN_CUTOUT_CMDS, stroke_w: 1.4, steps: 16)
    face = build_cutout(UPPER_FACE_CUTOUT_CMDS, stroke_w: 1.4, steps: 16)
    chin = build_cutout(CHIN_CUTOUT_CMDS, stroke_w: 1.35, steps: 16)

    teeth = TEETH_SLOTS.map do |quad|
      pts = quad.map { |sx, sy| to_world(sx, sy) }
      slot = Geom.world_path(pts, smooth: false, closed: true)
      Studio.compose(slot.colored(CRISP_WHITE), slot.outlined(INDIA_INK, width: 1.15))
    end

    hatching = build_dip_pen_hatching
    overshoots = build_sketch_overshoots

    base = Studio.compose(
      wash_bleed, outer_fill, wash_plane, outer_ink,
      crown, face, chin, *teeth, hatching, overshoots
    )

    left_eye = build_eye_rig(
      outer_cmds: LEFT_EYE_OUTER_CMDS,
      inner_cmds: LEFT_EYE_INNER_CMDS,
      pupil_src:  [223, 252],
      pupil_r:    5.0,
      side_dx:    1.9,
      shrug_dx:   -1.1,
      shrug_dy:   -1.0,
      lid_bar_h:  1.5
    )

    right_eye = build_eye_rig(
      outer_cmds: RIGHT_EYE_OUTER_CMDS,
      inner_cmds: RIGHT_EYE_INNER_CMDS,
      pupil_src:  [401, 281],
      pupil_r:    7.0,
      side_dx:    2.9,
      shrug_dx:   -2.0,
      shrug_dy:   -1.6,
      lid_bar_h:  1.9
    )

    glint_anchor = to_world(416, 260)

    { base:, eyes: [left_eye, right_eye], glint_anchor: }
  end

  def animation_state(t)
    sec = Float(t) * LOOP_DURATION

    # Beat 1 (2.0s–5.4s): Ultra-restrained side-eye + slow blink.
    side_eye = Ease.window(
      sec,
      start_s:  2.0,
      in_s:     0.25,
      hold_s:   2.65,
      out_s:    0.50,
      ease_in:  :out_cubic,
      ease_out: :in_out_cubic
    )

    slow_blink = Ease.window(
      sec,
      start_s:  3.1,
      in_s:     0.22,
      hold_s:   0.18,
      out_s:    0.30,
      ease_in:  :in_out_sine,
      ease_out: :in_out_sine
    )

    # Beat 2 (7.4s–10.4s): Independent quick blink + tilted "welp" shrug + brass glint.
    quick_blink = Ease.window(
      sec,
      start_s:  7.4,
      in_s:     0.11,
      hold_s:   0.03,
      out_s:    0.11,
      ease_in:  :in_out_sine,
      ease_out: :in_out_sine
    )

    shrug = Ease.window(
      sec,
      start_s:  7.65,
      in_s:     0.60,
      hold_s:   1.30,
      out_s:    0.85,
      ease_in:  :out_cubic,
      ease_out: :in_out_cubic
    )

    glint = Ease.window(
      sec,
      start_s:  8.55,
      in_s:     0.28,
      hold_s:   0.22,
      out_s:    0.42,
      ease_in:  :smootherstep,
      ease_out: :smootherstep
    )

    {
      side_eye:,
      blink:    [slow_blink, quick_blink].max,
      shrug:,
      glint:,
      lift:     6.0 * shrug,
      angle:    7.0 * shrug
    }
  end

  def render_eye(rig, state, is_right: false)
    side = state[:side_eye]
    shrug = state[:shrug]
    blink = state[:blink]
    glint = state[:glint]

    dx = rig[:side_dx] * side + rig[:shrug_dx] * shrug
    dy = 0.32 * side + rig[:shrug_dy] * shrug

    px = rig[:pupil_x] + dx
    py = rig[:pupil_y] + dy

    pupil = Asobi.circle(rig[:pupil_r])
              .colored(INDIA_INK)
              .move(right: px, down: py)
    catchlight = Asobi.circle(0.55)
                   .colored(CRISP_WHITE)
                   .move(right: px - 0.5, down: py - 0.5)

    sheen = if is_right && glint > 0.01
              sweep_x = rig[:sclera_cx] + Ease.lerp(-7.0, 7.0, glint)
              Asobi.rect(3.2, rig[:sclera_h] * 1.4)
                .colored(BRASS_HI)
                .opacity(0.45 * glint)
                .rotate(30)
                .move(right: sweep_x, down: (rig[:sclera_top] + rig[:sclera_bottom]) / 2.0)
            else
              Asobi.nothing
            end

    pupil_layer = Studio.compose(rig[:upper_wash], pupil, catchlight, sheen)

    interior = if blink <= 0.001
                 pupil_layer
               else
                 meet_y = rig[:sclera_top] + rig[:sclera_h] * 0.58
                 pad = 2.0
                 upper_edge = Ease.lerp(rig[:sclera_top] - pad, meet_y, blink)
                 upper_h = upper_edge - (rig[:sclera_top] - pad)
                 upper_cy = (rig[:sclera_top] - pad) + upper_h / 2.0

                 lower_edge = Ease.lerp(rig[:sclera_bottom] + pad, meet_y, blink)
                 lower_h = (rig[:sclera_bottom] + pad) - lower_edge
                 lower_cy = lower_edge + lower_h / 2.0

                 upper_mask = Asobi.rect(rig[:sclera_w], upper_h)
                                .colored(CRISP_WHITE)
                                .move(right: rig[:sclera_cx], down: upper_cy)
                 lower_mask = Asobi.rect(rig[:sclera_w], lower_h)
                                .colored(CRISP_WHITE)
                                .move(right: rig[:sclera_cx], down: lower_cy)
                 lid_bar = Asobi.rect(rig[:sclera_w], rig[:lid_bar_h])
                             .colored(INDIA_INK)
                             .move(right: rig[:sclera_cx], down: upper_edge)

                 Studio.compose(pupil_layer, upper_mask, lower_mask, lid_bar)
               end

    Studio.compose(rig[:outer], rig[:sclera], interior.clipped_by(rig[:clip_shape]))
  end

  def render_glint(glint, anchor)
    return Asobi.nothing if glint <= 0.01

    gx, gy = anchor
    halo = Asobi.circle(2.2 * glint)
             .colored(BRASS)
             .opacity(0.45 * glint)
             .move(right: gx, down: gy)
    spark = Asobi.star(4, 6.2 * glint)
              .colored(BRASS_HI)
              .opacity(0.92 * glint)
              .rotate(15.0 * glint)
              .move(right: gx, down: gy)
    core = Asobi.star(4, 2.8 * glint)
             .colored(CRISP_WHITE)
             .opacity(0.95 * glint)
             .rotate(15.0 * glint)
             .move(right: gx, down: gy)

    Studio.compose(halo, spark, core)
  end

  def render_ground(shrug)
    dash_pts = Geom.cubic_bezier(
      [-44.0, 130.0], [-14.0, 127.5], [18.0, 128.0], [48.0, 130.5],
      steps: 16
    )
    dash = ribbon_path(
      dash_pts,
      start_hw:  0.35,
      end_hw:    0.35,
      root_hw:   1.1,
      root_span: 0.5,
      caps:      :both
    ).colored(INDIA_INK).opacity(0.75)

    shadow = Asobi.ellipse(40.0, 4.2)
               .colored(SLATE_LIGHT)
               .opacity(0.18 * (1.0 - 0.35 * shrug))
               .scale(1.0 - 0.08 * shrug)
               .move(right: 4.0, down: 123.0)

    Studio.compose(shadow, dash)
  end

  def render_shrug_marks(shrug)
    return Asobi.nothing if shrug <= 0.15

    mark = Ease.apply(:out_cubic, Ease.remap(shrug, 0.20, 0.92, 0.0, 1.0))
    pop = (1.0 - mark) * 4.0
    alpha = 0.80 * mark

    spines = [
      # Upper-left crown-tip motion ticks
      [[-100.0 + pop, -44.0 + pop], [-95.0 + pop, -56.0 + pop], [-86.0 + pop, -66.0 + pop]],
      [[-105.0 + pop, -38.0 + pop], [-101.0 + pop, -47.0 + pop], [-95.0 + pop, -54.0 + pop]],
      # Lower-right jaw shrug ticks
      [[80.0 - pop, 64.0 - pop], [88.0 - pop, 54.0 - pop], [94.0 - pop, 42.0 - pop]],
      [[86.0 - pop, 66.0 - pop], [92.0 - pop, 59.0 - pop], [96.0 - pop, 50.0 - pop]]
    ]

    spines.map do |pts|
      ribbon_path(
        Geom.cubic_bezier(pts[0], pts[1], pts[1], pts[2], steps: 10),
        start_hw:  0.25,
        end_hw:    0.20,
        root_hw:   0.75,
        root_span: 0.5,
        caps:      :both
      ).colored(INDIA_INK).opacity(alpha)
    end.reduce(:+)
  end

  def render_frame(t, masthead, assets)
    state = animation_state(t)
    ground = render_ground(state[:shrug])

    left_eye = render_eye(assets[:eyes][0], state, is_right: false)
    right_eye = render_eye(assets[:eyes][1], state, is_right: true)
    glint = render_glint(state[:glint], assets[:glint_anchor])

    portrait = Studio.compose(assets[:base], left_eye, right_eye, glint)
    animated_portrait = if state[:shrug] <= 0.0001
                          portrait
                        else
                          rotate_around(portrait, state[:angle], [0.0, SHRUG_PIVOT_Y])
                            .move(up: state[:lift])
                        end

    shrug_marks = render_shrug_marks(state[:shrug])

    Studio.compose(masthead, ground, animated_portrait, shrug_marks)
  end

  # Calligraphic "BOOGNISH" Poiret One header with sweeping Hirschfeld flourish & brass finial.
  class EditorialMasthead
    include Asobi::Art

    def to_art
      title = Studio::Typography.text(
        "BOOGNISH",
        font:     :poiretoneregular,
        size:     28.0,
        tracking: 3.4,
        align:    :center,
        valign:   :center
      ).colored(INDIA_INK).move(up: 183)

      flourish_pts = Geom.sample_beziers(
        [82.0, -142.0],
        [
          [[96.0, -133.0], [66.0, -124.0], [12.0, -129.0]],
          [[-38.0, -134.0], [-84.0, -139.0], [-94.0, -127.0]],
          [[-99.0, -120.0], [-86.0, -118.0], [-80.0, -124.0]]
        ],
        steps: 16
      )
      flourish = BoognishEditorial.ribbon_path(
        flourish_pts,
        start_hw:  0.45,
        end_hw:    0.35,
        root_hw:   1.15,
        root_span: 0.42,
        caps:      :both
      ).colored(INDIA_INK).move(up: 25)

      finial = Geom.diamond(2.4)
                 .colored(BRASS)
                 .outlined(INDIA_INK, width: 0.7)
                 .move(right: -80.0, down: -149.0)

      title + flourish + finial
    end
  end
end

Studio.sketch(
  preset:        :reel,
  on:            BoognishEditorial::BG_CREAM,
  seed:          BoognishEditorial::SEED,
  canvas_effect: Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)
) do
  masthead = BoognishEditorial::EditorialMasthead.new.to_art
  assets = BoognishEditorial.build_assets

  nothing.animate(every: BoognishEditorial::LOOP_DURATION) do |_picture, t|
    BoognishEditorial.render_frame(t, masthead, assets)
  end
end
