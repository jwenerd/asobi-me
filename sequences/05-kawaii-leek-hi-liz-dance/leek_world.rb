# frozen_string_literal: true

require_relative "../../lib/studio"

module KawaiiLeekHiLizDance
  # Shared character, speech-bubble, and musical-note rig for `05-kawaii-leek-hi-liz-dance`.
  # Unifies `20-kawaii-leek-hi-liz` (rosy "D" greeting mouth, unified pill+tail speech bubble,
  # bouncy Fredoka "hi liz" vector typography) with `04-kawaii-leek-dance` (squash-and-stretch,
  # lineless creamy-white stubby limbs, happy dance expressions, and floating pastel notes).
  module World
    BG_PAPER      = Studio::Palettes.bg(:paper)
    SHADOW_OUTER  = "#dfd6c3"
    SHADOW_INNER  = "#cfc4ae"

    ROOT_COLOR    = "#cfc3aa"
    BULB_CREAM    = "#f7f4ea"
    BULB_LIGHT    = "#fffdf8"
    BULB_SHADE    = "#e8e0cc"

    STALK_PALE    = "#dce6c6"
    STALK_SAGE    = "#a3b18a"
    STALK_FRESH   = "#7fa074"
    LEAF_MID      = "#588157"
    LEAF_DEEP     = "#3a5a40"
    LEAF_HIGH     = "#92b082"

    INK           = "#2b2d42"
    CATCHLIGHT    = "#ffffff"
    BLUSH         = "#ffb3c1"
    MOUTH_DEEP    = "#3d2638"
    TONGUE_PINK   = "#ff8fa3"
    MOUTH_FILL    = "#ff8fa3"
    BUBBLE_FILL   = "#ffffff"

    NOTE_COLORS   = [
      "#ff9ebb", # pastel pink
      "#ffd166", # butter yellow
      "#80ed99", # soft mint
      "#7cc6fe", # sky blue
      "#c8a2ff"  # soft lavender
    ].freeze

    BASE_Y          = 110.0
    STAND_LIFT      = 13.0
    BUBBLE_CENTER_X = 104.0
    BUBBLE_CENTER_Y = 36.0
    TAIL_TIP_X      = 43.0
    TAIL_TIP_Y      = 65.0

    Ease = Studio::Ease
    Geom = Studio::Geometry

    STALK_PTS = [
      [-25.0, -126.0], [-26.5, -90.0], [-28.5, -56.0], [-37.0, -26.0],
      [-32.5, -5.0], [-14.0, 2.0], [0.0, 3.0], [14.0, 2.0],
      [32.5, -5.0], [37.0, -26.0], [28.5, -56.0], [26.5, -90.0],
      [25.0, -126.0], [0.0, -129.0]
    ].freeze

    STALK_SHADE_PTS = [
      [12.0, -127.0], [25.0, -126.0], [26.5, -90.0],
      [28.5, -56.0], [18.0, -56.0], [16.0, -90.0]
    ].freeze

    CELADON_PTS = [
      [-27.5, -92.0], [-28.8, -56.0], [-37.0, -26.0], [-32.5, -5.0],
      [-14.0, 2.0], [0.0, 3.0], [14.0, 2.0], [32.5, -5.0],
      [37.0, -26.0], [28.8, -56.0], [27.5, -92.0],
      [10.0, -83.0], [0.0, -81.0], [-10.0, -83.0]
    ].freeze

    BULB_PTS = [
      [-29.0, -64.0], [-37.0, -26.0], [-32.5, -5.0], [-14.0, 2.0],
      [0.0, 3.0], [14.0, 2.0], [32.5, -5.0], [37.0, -26.0],
      [29.0, -64.0], [12.0, -55.0], [0.0, -53.0], [-12.0, -55.0]
    ].freeze

    BULB_SHADE_PTS = [
      [26.0, -50.0], [36.2, -25.0], [31.8, -5.5], [13.5, 1.8],
      [-2.0, 2.6], [10.5, -4.0], [23.5, -16.0], [26.5, -34.0]
    ].freeze

    COLLAR_LEFT_PTS = [
      [-26.0, -125.0], [-14.0, -110.0], [-3.0, -104.0], [-18.0, -132.0]
    ].freeze

    COLLAR_RIGHT_PTS = [
      [26.0, -125.0], [14.0, -110.0], [3.0, -104.0], [18.0, -132.0]
    ].freeze

    COLLAR_CREASE_PTS = [
      [-15.0, -124.0], [-3.0, -106.0], [12.0, -122.0]
    ].freeze

    ROOTLET_STRANDS = [
      [[-15.0, -4.0], [-19.0, 2.0], [-23.0, 6.5]],
      [[-9.0, -3.0], [-11.5, 3.5], [-13.0, 8.5]],
      [[-3.0, -2.5], [-3.5, 4.0], [-5.0, 9.5]],
      [[3.5, -2.5], [4.5, 4.0], [3.5, 9.0]],
      [[10.0, -3.0], [12.0, 3.5], [14.5, 8.0]],
      [[16.0, -4.0], [20.5, 1.5], [24.0, 6.0]]
    ].freeze

    NOTE_SPECS = [
      { kind: :beamed, side: -1, base_x: -74.0, base_y: -28.0, drift_x: -16.0, rise: 54.0,
        phase: 0.00, color_idx: 0, scale: 0.96, tilt: -8.0 },
      { kind: :single, side: 1, base_x: 76.0, base_y: -36.0, drift_x: 15.0, rise: 58.0,
        phase: 0.22, color_idx: 1, scale: 0.92, tilt: 7.0 },
      { kind: :single, side: -1, base_x: -96.0, base_y: -76.0, drift_x: -12.0, rise: 46.0,
        phase: 0.45, color_idx: 2, scale: 0.86, tilt: -10.0 },
      { kind: :beamed, side: 1, base_x: 92.0, base_y: -82.0, drift_x: 14.0, rise: 48.0,
        phase: 0.62, color_idx: 3, scale: 0.90, tilt: 9.0 },
      { kind: :single, side: -1, base_x: -64.0, base_y: 8.0, drift_x: -18.0, rise: 52.0,
        phase: 0.78, color_idx: 4, scale: 0.84, tilt: -6.0 },
      { kind: :beamed, side: 1, base_x: 68.0, base_y: 12.0, drift_x: 16.0, rise: 50.0,
        phase: 0.35, color_idx: 0, scale: 0.85, tilt: 6.0 }
    ].freeze

    module_function

    def default_pose
      {
        breath:         0.0,
        blink:          0.0,
        sway_l:         0.0,
        sway_c:         0.0,
        sway_r:         0.0,
        jump_y:         0.0,
        squash:         0.0,
        tilt:           0.0,
        leg_reveal:     0.0,
        arm_reveal:     0.0,
        arm_angle:      0.0,
        arm_angle_l:    nil,
        arm_angle_r:    nil,
        leg_bounce:     0.0,
        rootlets_alpha: 1.0,
        happy_mix:      0.0,
        sparkle_peek:   0.0,
        mouth_open:     0.0,
        greet_mouth:    0.0,
        bubble_scale:   0.0,
        bubble_float_y: 0.0,
        glyph_reveal:   1.0,
        glyph_wave_t:   0.0,
        note_intensity: 0.0,
        note_phase:     0.0
      }
    end

    def render_scene(pose)
      p = default_pose.merge(pose)
      Studio.compose(
        render_shadow(p),
        render_leek(p),
        render_speech_bubble(p),
        render_notes(p)
      )
    end

    def render_shadow(pose)
      height_factor = Ease.clamp(1.0 - (pose[:jump_y] / 95.0), 0.45, 1.0)
      width_flex = (1.0 + 0.006 * pose[:breath] + 0.45 * pose[:squash]) * height_factor
      alpha_scale = Ease.clamp(1.0 - (pose[:jump_y] / 120.0), 0.35, 1.0)

      outer = Asobi.ellipse(104.0 * width_flex, 20.0 * height_factor)
                .colored(SHADOW_OUTER).opacity(0.65 * alpha_scale)
                .move(down: BASE_Y + 4.5)
      inner = Asobi.ellipse(66.0 * width_flex, 11.0 * height_factor)
                .colored(SHADOW_INNER).opacity(0.55 * alpha_scale)
                .move(down: BASE_Y + 3.5)
      outer + inner
    end

    def render_leek(pose)
      breath = pose[:breath]
      squash = pose[:squash]
      sx = (1.0 + 0.005 * breath) * (1.0 + squash)
      sy = (1.0 + 0.005 * breath) * (1.0 - squash * 1.15)
      face_bob = -0.25 * breath

      leg_lift = STAND_LIFT * Ease.clamp(pose[:leg_reveal], 0.0, 1.0)
      bulb_ground_y = BASE_Y - leg_lift - pose[:jump_y]

      rootlets = render_rootlets(pose[:rootlets_alpha], sx:, sy:)
      legs = render_stubby_legs(pose[:leg_reveal], pose[:leg_bounce], sx:, sy:)
      back_leaves = render_back_leaves(pose, sx:, sy:, face_bob:)
      body = render_body(sx:, sy:)
      arms = render_stubby_arms(pose, sx:, sy:)
      face = render_face(pose, sy:).move(down: face_bob)

      leek_parts = Studio.compose(rootlets, legs, back_leaves, arms, body, face)
      leek_parts = leek_parts.rotate(pose[:tilt]) if pose[:tilt].abs > 1e-4
      leek_parts.move(down: bulb_ground_y)
    end

    def scale_pts(pts, sx, sy)
      pts.map { |x, y| [x * sx, y * sy] }
    end

    def render_rootlets(alpha, sx:, sy:)
      return Asobi.nothing if alpha <= 0.01

      tuck_sy = sy * Ease.lerp(0.25, 1.0, alpha)
      strands = ROOTLET_STRANDS.map do |pts|
        Geom.world_path(scale_pts(pts, sx, tuck_sy), smooth: true, closed: false)
          .outlined(ROOT_COLOR, width: 1.9)
      end.sum(Asobi.nothing)

      alpha < 0.995 ? strands.opacity(alpha) : strands
    end

    def render_stubby_legs(reveal, bounce, sx:, sy:)
      return Asobi.nothing if reveal <= 0.01

      r = Ease.clamp(reveal, 0.0, 1.2)
      leg_h = (15.5 * r) * (1.0 - 0.12 * bounce)
      leg_w = (12.5 * [r, 1.0].min) * (1.0 + 0.08 * bounce)
      foot_y = (leg_h * 0.5) - 1.5
      offset_x = 14.5 * sx

      [-1, 1].map do |dir|
        cx = dir * offset_x
        base = Asobi.ellipse(leg_w, leg_h).colored(BULB_CREAM)
                 .move(right: cx, down: foot_y * sy)
        shade = Asobi.ellipse(leg_w * 0.55, leg_h * 0.72).colored(BULB_SHADE).opacity(0.68)
                  .move(right: cx + (dir * 2.0), down: (foot_y + 1.4) * sy)
        foot_pad = Asobi.ellipse(leg_w * 1.06, leg_h * 0.44).colored(BULB_CREAM)
                     .move(right: cx + (dir * 1.4), down: (leg_h - 3.2) * sy)
        Studio.compose(base, shade, foot_pad)
      end.sum(Asobi.nothing)
    end

    # Supports both symmetrical dance pumping (`arm_angle`) and independent waving (`arm_angle_l`/`r`).
    def render_stubby_arms(pose, sx:, sy:)
      reveal = pose[:arm_reveal]
      return Asobi.nothing if reveal <= 0.01

      r = Ease.clamp(reveal, 0.0, 1.2)
      arm_len = 16.5 * r
      arm_thick = 10.2 * [r, 1.0].min
      shoulder_x = 30.5 * sx
      shoulder_y = -44.0 * sy

      angle_l = pose[:arm_angle_l].nil? ? pose[:arm_angle] : pose[:arm_angle_l]
      angle_r = pose[:arm_angle_r].nil? ? pose[:arm_angle] : pose[:arm_angle_r]

      [[-1, angle_l], [1, angle_r]].map do |dir, angle|
        local_angle = dir * (-24.0 - angle)
        nub_fill = Asobi.ellipse(arm_len, arm_thick).colored(BULB_CREAM)
                     .move(right: dir * (arm_len * 0.42))
        nub_shade = Asobi.ellipse(arm_len * 0.78, arm_thick * 0.46).colored(BULB_SHADE).opacity(0.65)
                      .move(right: dir * (arm_len * 0.44), down: 2.0)
        Studio.compose(nub_fill, nub_shade)
          .rotate(local_angle)
          .move(right: dir * shoulder_x, down: shoulder_y)
      end.sum(Asobi.nothing)
    end

    def build_leaf_blade(p1, p2, tip, start_hw:, end_hw:, fill:, fold_color:, fold_offset: 2.5)
      spine = Geom.cubic_bezier([0.0, 0.0], p1, p2, tip, steps: 20)
      poly = Geom.tapered_ribbon(spine, start_hw:, end_hw:)
      blade = Geom.world_path(poly, smooth: true, closed: true).colored(fill) +
              Asobi.circle(end_hw).colored(fill).move(right: tip[0], down: tip[1])

      fold_spine = Geom.cubic_bezier(
        [fold_offset * 0.4, -4.0],
        [p1[0] + fold_offset, p1[1]],
        [p2[0] + fold_offset * 0.7, p2[1]],
        [tip[0] * 0.88 + fold_offset * 0.3, tip[1] * 0.88],
        steps: 14
      )
      fold = Geom.world_path(fold_spine, smooth: true, closed: false)
               .outlined(fold_color, width: 1.8)
               .opacity(0.38)

      blade + fold
    end

    def leaf_parts
      @leaf_parts ||= {
        left:   build_leaf_blade(
          [-14.0, -34.0], [-42.0, -68.0], [-66.0, -96.0],
          start_hw: 13.5, end_hw: 4.2, fill: LEAF_MID, fold_color: LEAF_DEEP, fold_offset: 3.0
        ),
        center: build_leaf_blade(
          [-2.0, -42.0], [4.0, -86.0], [10.0, -118.0],
          start_hw: 14.5, end_hw: 4.5, fill: STALK_FRESH, fold_color: LEAF_HIGH, fold_offset: -3.2
        ),
        right:  build_leaf_blade(
          [14.0, -32.0], [40.0, -62.0], [64.0, -88.0],
          start_hw: 13.0, end_hw: 4.0, fill: LEAF_MID, fold_color: LEAF_DEEP, fold_offset: -2.8
        )
      }
    end

    def render_back_leaves(pose, sx:, sy:, face_bob:)
      leaves = leaf_parts
      left = leaves[:left].rotate(pose[:sway_l])
               .move(right: -12.0 * sx, down: (-120.0 * sy) + face_bob * 1.2)
      right = leaves[:right].rotate(pose[:sway_r])
                .move(right: 12.0 * sx, down: (-120.0 * sy) + face_bob * 1.2)
      center = leaves[:center].rotate(pose[:sway_c])
                 .move(right: 0.0, down: (-124.0 * sy) + face_bob * 1.2)

      left + right + center
    end

    def render_body(sx:, sy:)
      base_silhouette = Geom.world_path(scale_pts(STALK_PTS, sx, sy), smooth: true, closed: true)
                          .colored(STALK_SAGE)
      stalk_shade = Geom.world_path(scale_pts(STALK_SHADE_PTS, sx, sy), smooth: true, closed: true)
                      .colored(STALK_FRESH).opacity(0.42)
      celadon_band = Geom.world_path(scale_pts(CELADON_PTS, sx, sy), smooth: true, closed: true)
                       .colored(STALK_PALE)
      bulb_fill = Geom.world_path(scale_pts(BULB_PTS, sx, sy), smooth: true, closed: true)
                    .colored(BULB_CREAM)
      bulb_shade = Geom.world_path(scale_pts(BULB_SHADE_PTS, sx, sy), smooth: true, closed: true)
                     .colored(BULB_SHADE).opacity(0.75)

      bulb_highlight = Asobi.ellipse(10.0 * sx, 24.0 * sy).colored(BULB_LIGHT).opacity(0.8)
                         .rotate(-12.0)
                         .move(right: -21.5 * sx, down: -30.0 * sy)

      collar_left = Geom.world_path(scale_pts(COLLAR_LEFT_PTS, sx, sy), smooth: true, closed: true)
                      .colored(STALK_FRESH).opacity(0.65)
      collar_right = Geom.world_path(scale_pts(COLLAR_RIGHT_PTS, sx, sy), smooth: true, closed: true)
                       .colored(LEAF_MID).opacity(0.45)
      collar_crease = Geom.world_path(scale_pts(COLLAR_CREASE_PTS, sx, sy), smooth: true, closed: false)
                        .outlined(LEAF_DEEP, width: 1.5).opacity(0.28)

      Studio.compose(
        base_silhouette,
        stalk_shade,
        celadon_band,
        bulb_fill,
        bulb_shade,
        bulb_highlight,
        collar_left,
        collar_right,
        collar_crease
      )
    end

    def render_idle_eye(cx, cy, blink)
      if blink >= 0.55
        arc_pts = [[cx - 5.2, cy + 0.2], [cx, cy + 2.4], [cx + 5.2, cy + 0.2]]
        return Geom.world_path(arc_pts, smooth: true, closed: false)
                 .outlined(INK, width: 2.5)
      end

      open_scale = Ease.lerp(1.0, 0.16, blink / 0.55)
      eye_h = 11.4 * open_scale
      iris = Asobi.ellipse(9.4, eye_h).colored(INK).move(right: cx, down: cy)
      return iris if open_scale < 0.45

      sparkle_a = Asobi.circle(2.0).colored(CATCHLIGHT)
                    .move(right: cx - 1.8, down: cy - 2.3 * open_scale)
      sparkle_b = Asobi.circle(0.85).colored(CATCHLIGHT)
                    .move(right: cx + 1.9, down: cy + 2.0 * open_scale)
      iris + sparkle_a + sparkle_b
    end

    def render_happy_eye(cx, cy, sparkle_peek)
      if sparkle_peek >= 0.5
        iris = Asobi.ellipse(9.8, 11.8).colored(INK).move(right: cx, down: cy - 0.5)
        star_a = Asobi.circle(2.3).colored(CATCHLIGHT).move(right: cx - 1.9, down: cy - 2.9)
        star_b = Asobi.circle(1.1).colored(CATCHLIGHT).move(right: cx + 2.0, down: cy + 1.7)
        return iris + star_a + star_b
      end

      arc_pts = [
        [cx - 5.8, cy + 1.6],
        [cx, cy - 3.6],
        [cx + 5.8, cy + 1.6]
      ]
      Geom.world_path(arc_pts, smooth: true, closed: false)
        .outlined(INK, width: 2.6)
    end

    def render_face(pose, sy:)
      eye_y = -46.0 * sy
      happy = pose[:happy_mix] >= 0.5

      left_eye = if happy
                   render_happy_eye(-15.0, eye_y, pose[:sparkle_peek])
                 else
                   render_idle_eye(-15.0, eye_y, pose[:blink])
                 end
      right_eye = if happy
                    render_happy_eye(15.0, eye_y, pose[:sparkle_peek])
                  else
                    render_idle_eye(15.0, eye_y, pose[:blink])
                  end

      warmth = [pose[:happy_mix], pose[:greet_mouth].clamp(0.0, 1.0)].max
      blush_opacity = Ease.lerp(0.68, 0.84, warmth)
      blush_w = Ease.lerp(13.5, 14.8, pose[:happy_mix])
      blush_left = Asobi.ellipse(blush_w, 8.2).colored(BLUSH).opacity(blush_opacity)
                     .move(right: -23.0, down: eye_y + 10.2)
      blush_right = Asobi.ellipse(blush_w, 8.2).colored(BLUSH).opacity(blush_opacity)
                      .move(right: 23.0, down: eye_y + 10.2)

      mouth = render_mouth(eye_y, pose[:happy_mix], pose[:mouth_open], pose[:greet_mouth])

      Studio.compose(blush_left, blush_right, left_eye, right_eye, mouth)
    end

    def render_mouth(eye_y, happy_mix, mouth_open, greet_mouth)
      return render_greeting_mouth(eye_y, greet_mouth) if greet_mouth > 0.04

      if happy_mix >= 0.5 && mouth_open > 0.25
        depth = Ease.lerp(4.2, 7.2, mouth_open)
        pts = [
          [-5.4, eye_y + 7.6],
          [-4.2, eye_y + 7.6 + depth],
          [0.0, eye_y + 8.4 + depth],
          [4.2, eye_y + 7.6 + depth],
          [5.4, eye_y + 7.6]
        ]
        fill = Geom.world_path(pts, smooth: true, closed: true).colored(MOUTH_FILL)
        rim = Geom.world_path(pts, smooth: true, closed: true).outlined(INK, width: 2.0)
        return fill + rim
      end

      width = Ease.lerp(5.0, 6.0, happy_mix)
      dip = Ease.lerp(12.2, 13.4, happy_mix)
      Geom.world_path(
        [[-width, eye_y + 8.5], [0.0, eye_y + dip], [width, eye_y + 8.5]],
        smooth: true, closed: false
      ).outlined(INK, width: 2.3)
    end

    # Renders the happy kawaii "D" open mouth with clipped rosy tongue from `20-kawaii-leek-hi-liz`.
    def render_greeting_mouth(eye_y, open_amt)
      mouth_y = eye_y + 8.5
      clamped = [open_amt, 1.0].min
      mw = Ease.lerp(5.0, 6.4, clamped)
      top_y = mouth_y - (0.8 * clamped)
      dip_y = top_y + 1.1
      bot_y = top_y + (9.2 * open_amt)

      cavity = Asobi::Path.build do |pen|
        pen.move(-mw, top_y)
        pen.curve(-mw * 0.4, dip_y, mw * 0.4, dip_y, mw, top_y)
        pen.curve(mw * 1.05, top_y + (bot_y - top_y) * 0.85,
                  mw * 0.55, bot_y,
                  0.0, bot_y)
        pen.curve(-mw * 0.55, bot_y,
                  -mw * 1.05, top_y + (bot_y - top_y) * 0.85,
                  -mw, top_y)
        pen.close
      end

      cavity_fill = cavity.colored(MOUTH_DEEP)
      cavity_rim = cavity.outlined(INK, width: 1.9)

      if open_amt > 0.28
        tongue_r = 4.5 * [open_amt, 1.05].min
        tongue = Asobi.ellipse(tongue_r * 2.1, tongue_r * 1.45)
                   .colored(TONGUE_PINK)
                   .move(down: bot_y - (tongue_r * 0.15))
                   .clipped_by(cavity)
        cavity_fill + tongue + cavity_rim
      else
        cavity_fill + cavity_rim
      end
    end

    def greeting_layout
      @greeting_layout ||= Studio::Typography.shape(
        "hi liz",
        font:     :cute,
        size:     19.5,
        tracking: 0.4,
        align:    :center,
        valign:   :center
      )
    end

    def bubble_shape
      @bubble_shape ||= build_bubble_shape(greeting_layout)
    end

    # Unified single-contour pill + curved tail relative to tail tip [0, 0].
    def build_bubble_shape(layout)
      cx = BUBBLE_CENTER_X - TAIL_TIP_X
      cy = BUBBLE_CENTER_Y - TAIL_TIP_Y

      hw = (layout.width * 0.5) + 16.0
      hh = (layout.height * 0.5) + 12.0
      r = hh
      sx = hw - r

      tail_exit_x = cx - sx + 9.0
      tail_exit_y = cy + r

      entry_deg = 248.0
      entry_rad = entry_deg * Math::PI / 180.0
      ix = cx - sx + (r * Math.sin(entry_rad))
      iy = cy - (r * Math.cos(entry_rad))

      Asobi::Path.build do |pen|
        pen.move(cx - sx, cy - r)
        pen.line(cx + sx, cy - r)
        Asobi::Shapes.arc_to(pen, cx + sx, cy, r, 0.0, 180.0)
        pen.line(tail_exit_x, tail_exit_y)
        pen.curve(tail_exit_x - 8.0, tail_exit_y + 9.5, 13.0, 2.5, 0.0, 0.0)
        pen.curve(9.5, -5.5, ix + 3.5, iy + 8.5, ix, iy)
        Asobi::Shapes.arc_to(pen, cx - sx, cy, r, entry_deg, 360.0)
        pen.close
      end
    end

    def render_speech_bubble(pose)
      b_scale = pose[:bubble_scale]
      return Asobi.nothing if b_scale <= 0.005

      bubble_cx = BUBBLE_CENTER_X - TAIL_TIP_X
      bubble_cy = BUBBLE_CENTER_Y - TAIL_TIP_Y
      reveal = pose[:glyph_reveal]
      wave_t = pose[:glyph_wave_t]

      shape = bubble_shape
      shadow = shape.colored(SHADOW_OUTER).opacity(0.65).move(right: 1.5, down: 2.6)
      shell = shape.colored(BUBBLE_FILL).stroke(INK, width: 2.1)

      letter_idx = 0
      letters = greeting_layout.glyphs.filter_map do |glyph|
        next if glyph.whitespace?

        start_u = letter_idx * 0.12
        idx = letter_idx
        letter_idx += 1
        next if reveal < start_u

        u = Ease.clamp((reveal - start_u) / 0.42, 0.0, 1.0)
        pop = Ease.apply(:out_back, u)
        hop = (1.0 - Ease.apply(:out_cubic, u)) * 4.0
        sway = u >= 1.0 ? Math.sin((wave_t * 2.0 * Ease::TAU) - (idx * 0.55)) * 0.4 : 0.0
        l_scale = [pop, 0.01].max

        glyph.local_art
          .colored(INK)
          .scale(l_scale)
          .move(right: bubble_cx + glyph.cx, down: bubble_cy + glyph.cy + hop + sway)
      end.sum(Asobi.nothing)

      Studio.compose(shadow, shell, letters)
        .scale([b_scale, 0.01].max)
        .move(right: TAIL_TIP_X, down: TAIL_TIP_Y + pose[:bubble_float_y])
    end

    def render_notes(pose)
      intensity = pose[:note_intensity]
      return Asobi.nothing if intensity <= 0.01

      phase = pose[:note_phase]
      NOTE_SPECS.map do |spec|
        u = (phase + spec[:phase]) % 1.0
        fade_in = Ease.smoothstep(Ease.clamp(u / 0.18, 0.0, 1.0))
        fade_out = Ease.smoothstep(Ease.clamp((1.0 - u) / 0.22, 0.0, 1.0))
        alpha = intensity * fade_in * fade_out
        next Asobi.nothing if alpha <= 0.01

        sway = Math.sin((u * 2.0 * Ease::TAU) + (spec[:phase] * Ease::TAU)) * 6.5
        x = spec[:base_x] + (spec[:drift_x] * u) + sway
        y = spec[:base_y] - (spec[:rise] * u)
        beat_pop = 1.0 + 0.08 * Math.sin(phase * 14.0 * Ease::TAU + spec[:phase] * 4.0)
        rot = spec[:tilt] + Math.sin(u * Ease::TAU) * 6.0
        color = NOTE_COLORS[spec[:color_idx]]

        glyph = spec[:kind] == :beamed ? build_beamed_note(color) : build_single_note(color)
        glyph.scale(spec[:scale] * beat_pop)
          .rotate(rot)
          .move(right: x, down: y)
          .opacity(alpha)
      end.sum(Asobi.nothing)
    end

    def build_single_note(color)
      head = Asobi.ellipse(9.5, 7.2).colored(color).rotate(-22.0).move(right: -2.0, down: 7.0)
      stem = Geom.world_path([[2.2, 6.0], [2.2, -12.5]], smooth: false, closed: false)
               .outlined(color, width: 2.6)
      flag = Geom.world_path(
        [[2.2, -12.2], [9.0, -9.2], [11.2, -3.5], [7.8, -1.5]],
        smooth: true, closed: false
      ).outlined(color, width: 2.6)
      Studio.compose(head, stem, flag)
    end

    def build_beamed_note(color)
      head_l = Asobi.ellipse(8.8, 6.6).colored(color).rotate(-22.0).move(right: -9.5, down: 8.5)
      head_r = Asobi.ellipse(8.8, 6.6).colored(color).rotate(-22.0).move(right: 6.5, down: 5.5)
      stem_l = Geom.world_path([[-5.6, 7.5], [-5.6, -10.0]], smooth: false, closed: false)
                 .outlined(color, width: 2.5)
      stem_r = Geom.world_path([[10.4, 4.5], [10.4, -13.0]], smooth: false, closed: false)
                 .outlined(color, width: 2.5)
      beam = Geom.world_path(
        [[-6.4, -10.0], [11.2, -13.2], [11.2, -9.2], [-6.4, -6.0]],
        smooth: false, closed: true
      ).colored(color)
      Studio.compose(head_l, head_r, stem_l, stem_r, beam)
    end
  end
end
