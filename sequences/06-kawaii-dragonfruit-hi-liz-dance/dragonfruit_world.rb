# frozen_string_literal: true

require_relative "../../lib/studio"

module KawaiiDragonfruitHiLizDance
  # Shared halved-dragonfruit character, speech-bubble, and musical-note rig for
  # `06-kawaii-dragonfruit-hi-liz-dance`. Mirrors `05-kawaii-leek-hi-liz-dance` beat-for-beat
  # with a cut-open kawaii dragonfruit (vivid magenta-pink rind, lime-tipped swaying scale fins,
  # bright white seed-speckled inner flesh forming the face, and matching magenta-pink stubby limbs).
  module World
    BG_PAPER      = Studio::Palettes.bg(:paper)
    SHADOW_OUTER  = "#dfd6c3"
    SHADOW_INNER  = "#cfc4ae"

    RIND_MAIN     = "#e84a7f"
    RIND_DEEP     = "#d83d73"
    RIND_SHADE    = "#c62e65"
    RIND_INNER    = "#f47ca3"

    SCALE_LIME    = "#8ac926"
    SCALE_LIGHT   = "#a7db4d"

    FLESH_WHITE   = "#ffffff"
    FLESH_SHADE   = "#f2efe8"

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

    BASE_Y          = 76.0
    STAND_LIFT      = 14.0
    BUBBLE_CENTER_X = 112.0
    BUBBLE_CENTER_Y = -36.0
    TAIL_TIP_X      = 60.0
    TAIL_TIP_Y      = -2.0

    Ease = Studio::Ease
    Geom = Studio::Geometry

    # Plump halved-dragonfruit outer rind contour (local y = 0 at base, y = -124 at crown).
    RIND_PTS = [
      [0.0, 3.0], [22.0, 1.5], [42.0, -12.0], [53.0, -34.0],
      [55.0, -60.0], [50.0, -88.0], [36.0, -110.0], [16.0, -122.0],
      [0.0, -124.5], [-16.0, -122.0], [-36.0, -110.0], [-50.0, -88.0],
      [-55.0, -60.0], [-53.0, -34.0], [-42.0, -12.0], [-22.0, 1.5]
    ].freeze

    # Soft crescent shadow along the lower-right outer rind.
    RIND_SHADE_PTS = [
      [44.0, -82.0], [54.0, -58.0], [52.0, -33.0], [41.0, -12.0],
      [21.0, 1.5], [0.0, 3.0], [-8.0, 2.0], [14.0, -4.0],
      [34.0, -18.0], [44.0, -42.0], [45.0, -66.0]
    ].freeze

    # Inner soft-pink transition rim where magenta rind meets white flesh.
    INNER_RIM_PTS = [
      [0.0, -6.5], [18.5, -7.8], [35.5, -19.0], [45.0, -38.0],
      [46.5, -60.0], [42.0, -83.5], [30.0, -102.5], [13.5, -112.5],
      [0.0, -114.5], [-13.5, -112.5], [-30.0, -102.5], [-42.0, -83.5],
      [-46.5, -60.0], [-45.0, -38.0], [-35.5, -19.0], [-18.5, -7.8]
    ].freeze

    # Bright white inner flesh cross-section that serves as the kawaii face.
    FLESH_PTS = [
      [0.0, -10.5], [16.5, -11.5], [32.0, -22.0], [41.0, -40.0],
      [42.5, -60.0], [38.5, -81.5], [27.0, -99.0], [12.0, -108.5],
      [0.0, -110.5], [-12.0, -108.5], [-27.0, -99.0], [-38.5, -81.5],
      [-42.5, -60.0], [-41.0, -40.0], [-32.0, -22.0], [-16.5, -11.5]
    ].freeze

    # Subtle warm-cream lower-right crescent inside the white flesh.
    FLESH_SHADE_PTS = [
      [38.0, -74.0], [42.0, -58.0], [40.5, -40.0], [31.5, -22.0],
      [16.0, -11.5], [0.0, -10.5], [-6.0, -11.0], [11.0, -16.0],
      [26.5, -27.5], [34.5, -45.5], [36.5, -62.0]
    ].freeze

    # Halo-clustered tiny dark seeds around the perimeter of the white flesh,
    # keeping the central face region (eyes, blush, mouth) completely clear.
    SEED_SPECS = [
      [-12.0, -101.0, -18.0, 1.00], [0.0, -103.5, 4.0, 0.96], [12.5, -100.5, 20.0, 1.02],
      [-24.0, -91.0, -34.0, 0.94], [24.5, -90.5, 35.0, 0.98],
      [-32.5, -78.0, -48.0, 1.00], [33.0, -77.0, 46.0, 0.94],
      [-36.0, -63.0, -75.0, 0.92], [36.5, -62.0, 74.0, 0.96],
      [-35.0, -47.0, -102.0, 0.96], [35.0, -46.5, 100.0, 0.94],
      [-29.0, -32.5, -125.0, 1.00], [29.5, -32.0, 124.0, 0.96],
      [-19.5, -21.5, -148.0, 0.95], [19.5, -21.0, 150.0, 0.98],
      [-7.5, -17.5, -168.0, 0.92], [7.5, -17.5, 166.0, 0.94],
      [-17.5, -94.0, -24.0, 0.84], [18.0, -93.5, 26.0, 0.86],
      [-28.5, -83.5, -40.0, 0.84], [28.5, -83.0, 42.0, 0.84],
      [-22.0, -27.0, -138.0, 0.84], [22.0, -26.5, 138.0, 0.84]
    ].freeze

    # 7 outer flame-like scale fins around the dragonfruit rind.
    FIN_SPECS = [
      { key: :crown, anchor: [0.0, -118.0], sway: :sway_c, base_rot: 4.0, scale: 1.05, flip: 1 },
      { key: :ul,    anchor: [-34.0, -104.0], sway: :sway_l, base_rot: -36.0, scale: 0.98, flip: -1 },
      { key: :ur,    anchor: [34.0, -104.0],  sway: :sway_r, base_rot: 36.0,  scale: 0.98, flip: 1 },
      { key: :ml,    anchor: [-48.0, -72.0],  sway: :sway_l, base_rot: -64.0, scale: 0.92, flip: -1 },
      { key: :mr,    anchor: [48.0, -72.0],   sway: :sway_r, base_rot: 64.0,  scale: 0.92, flip: 1 },
      { key: :ll,    anchor: [-47.0, -34.0],  sway: :sway_l, base_rot: -92.0, scale: 0.84, flip: -1 },
      { key: :lr,    anchor: [47.0, -34.0],   sway: :sway_r, base_rot: 92.0,  scale: 0.84, flip: 1 }
    ].freeze

    NOTE_SPECS = [
      { kind: :beamed, side: -1, base_x: -88.0, base_y: -36.0, drift_x: -16.0, rise: 54.0,
        phase: 0.00, color_idx: 0, scale: 0.96, tilt: -8.0 },
      { kind: :single, side: 1, base_x: 90.0, base_y: -42.0, drift_x: 15.0, rise: 58.0,
        phase: 0.22, color_idx: 1, scale: 0.92, tilt: 7.0 },
      { kind: :single, side: -1, base_x: -108.0, base_y: -82.0, drift_x: -12.0, rise: 46.0,
        phase: 0.45, color_idx: 2, scale: 0.86, tilt: -10.0 },
      { kind: :beamed, side: 1, base_x: 106.0, base_y: -88.0, drift_x: 14.0, rise: 48.0,
        phase: 0.62, color_idx: 3, scale: 0.90, tilt: 9.0 },
      { kind: :single, side: -1, base_x: -82.0, base_y: 8.0, drift_x: -18.0, rise: 52.0,
        phase: 0.78, color_idx: 4, scale: 0.84, tilt: -6.0 },
      { kind: :beamed, side: 1, base_x: 84.0, base_y: 12.0, drift_x: 16.0, rise: 50.0,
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
        render_dragonfruit(p),
        render_speech_bubble(p),
        render_notes(p)
      )
    end

    def render_shadow(pose)
      height_factor = Ease.clamp(1.0 - (pose[:jump_y] / 95.0), 0.45, 1.0)
      width_flex = (1.0 + 0.006 * pose[:breath] + 0.45 * pose[:squash]) * height_factor
      alpha_scale = Ease.clamp(1.0 - (pose[:jump_y] / 120.0), 0.35, 1.0)

      outer = Asobi.ellipse(120.0 * width_flex, 21.0 * height_factor)
                .colored(SHADOW_OUTER).opacity(0.65 * alpha_scale)
                .move(down: BASE_Y + 4.5)
      inner = Asobi.ellipse(78.0 * width_flex, 11.5 * height_factor)
                .colored(SHADOW_INNER).opacity(0.55 * alpha_scale)
                .move(down: BASE_Y + 3.5)
      outer + inner
    end

    def render_dragonfruit(pose)
      breath = pose[:breath]
      squash = pose[:squash]
      sx = (1.0 + 0.005 * breath) * (1.0 + squash)
      sy = (1.0 + 0.005 * breath) * (1.0 - squash * 1.15)
      face_bob = -0.25 * breath

      leg_lift = STAND_LIFT * Ease.clamp(pose[:leg_reveal], 0.0, 1.0)
      body_ground_y = BASE_Y - leg_lift - pose[:jump_y]

      legs = render_stubby_legs(pose[:leg_reveal], pose[:leg_bounce], sx:, sy:)
      fins = render_scale_fins(pose, sx:, sy:, face_bob:)
      arms = render_stubby_arms(pose, sx:, sy:)
      body = render_body(sx:, sy:)
      seeds = render_seeds(sx:, sy:)
      face = render_face(pose, sy:).move(down: face_bob)

      parts = Studio.compose(legs, fins, arms, body, seeds, face)
      parts = parts.rotate(pose[:tilt]) if pose[:tilt].abs > 1e-4
      parts.move(down: body_ground_y)
    end

    def scale_pts(pts, sx, sy)
      pts.map { |x, y| [x * sx, y * sy] }
    end

    def render_stubby_legs(reveal, bounce, sx:, sy:)
      return Asobi.nothing if reveal <= 0.01

      r = Ease.clamp(reveal, 0.0, 1.2)
      leg_h = (16.5 * r) * (1.0 - 0.12 * bounce)
      leg_w = (13.0 * [r, 1.0].min) * (1.0 + 0.08 * bounce)
      foot_y = (leg_h * 0.5) - 1.5
      offset_x = 18.5 * sx

      [-1, 1].map do |dir|
        cx = dir * offset_x
        base = Asobi.ellipse(leg_w, leg_h).colored(RIND_MAIN)
                 .move(right: cx, down: foot_y * sy)
        shade = Asobi.ellipse(leg_w * 0.55, leg_h * 0.72).colored(RIND_SHADE).opacity(0.62)
                  .move(right: cx + (dir * 2.0), down: (foot_y + 1.4) * sy)
        foot_pad = Asobi.ellipse(leg_w * 1.06, leg_h * 0.44).colored(RIND_MAIN)
                     .move(right: cx + (dir * 1.4), down: (leg_h - 3.2) * sy)
        Studio.compose(base, shade, foot_pad)
      end.sum(Asobi.nothing)
    end

    # Supports both symmetrical dance pumping (`arm_angle`) and independent waving (`arm_angle_l`/`r`).
    def render_stubby_arms(pose, sx:, sy:)
      reveal = pose[:arm_reveal]
      return Asobi.nothing if reveal <= 0.01

      r = Ease.clamp(reveal, 0.0, 1.2)
      arm_len = 18.0 * r
      arm_thick = 10.6 * [r, 1.0].min
      shoulder_x = 49.5 * sx
      shoulder_y = -48.0 * sy

      angle_l = pose[:arm_angle_l].nil? ? pose[:arm_angle] : pose[:arm_angle_l]
      angle_r = pose[:arm_angle_r].nil? ? pose[:arm_angle] : pose[:arm_angle_r]

      [[-1, angle_l], [1, angle_r]].map do |dir, angle|
        local_angle = dir * (-24.0 - angle)
        nub_fill = Asobi.ellipse(arm_len, arm_thick).colored(RIND_MAIN)
                     .move(right: dir * (arm_len * 0.42))
        nub_shade = Asobi.ellipse(arm_len * 0.78, arm_thick * 0.46).colored(RIND_SHADE).opacity(0.58)
                      .move(right: dir * (arm_len * 0.44), down: 2.0)
        Studio.compose(nub_fill, nub_shade)
          .rotate(local_angle)
          .move(right: dir * shoulder_x, down: shoulder_y)
      end.sum(Asobi.nothing)
    end

    # Builds one curved dragonfruit flame-scale fin (magenta base + fresh lime-green tip).
    def build_scale_fin(flip:)
      f = flip.to_f
      base_pts = [
        [-10.5, 4.0], [-11.0, -7.0], [-5.5, -19.0], [3.5 * f, -28.0],
        [9.5 * f, -16.0], [10.5, -4.0], [8.5, 5.0]
      ]
      tip_pts = [
        [-6.5, -13.5], [-3.0, -21.5], [3.8 * f, -29.5],
        [8.5 * f, -20.5], [6.5, -12.5], [0.5 * f, -15.5]
      ]
      vein_pts = [
        [0.0, -2.0], [1.2 * f, -12.0], [3.2 * f, -23.5]
      ]

      base = Geom.world_path(base_pts, smooth: true, closed: true).colored(RIND_DEEP)
      tip = Geom.world_path(tip_pts, smooth: true, closed: true).colored(SCALE_LIME)
      vein = Geom.world_path(vein_pts, smooth: true, closed: false)
               .outlined(SCALE_LIGHT, width: 1.5).opacity(0.45)

      Studio.compose(base, tip, vein)
    end

    def fin_shapes
      @fin_shapes ||= {
        1  => build_scale_fin(flip: 1),
        -1 => build_scale_fin(flip: -1)
      }
    end

    def render_scale_fins(pose, sx:, sy:, face_bob:)
      shapes = fin_shapes
      FIN_SPECS.map do |spec|
        ax, ay = spec[:anchor]
        sway = pose[spec[:sway]]
        shapes[spec[:flip]]
          .scale(spec[:scale])
          .rotate(spec[:base_rot] + sway)
          .move(right: ax * sx, down: (ay * sy) + (face_bob * 0.9))
      end.sum(Asobi.nothing)
    end

    def render_body(sx:, sy:)
      rind = Geom.world_path(scale_pts(RIND_PTS, sx, sy), smooth: true, closed: true)
               .colored(RIND_MAIN)
      rind_shade = Geom.world_path(scale_pts(RIND_SHADE_PTS, sx, sy), smooth: true, closed: true)
                     .colored(RIND_SHADE).opacity(0.48)
      inner_rim = Geom.world_path(scale_pts(INNER_RIM_PTS, sx, sy), smooth: true, closed: true)
                    .colored(RIND_INNER)
      flesh = Geom.world_path(scale_pts(FLESH_PTS, sx, sy), smooth: true, closed: true)
                .colored(FLESH_WHITE)
      flesh_shade = Geom.world_path(scale_pts(FLESH_SHADE_PTS, sx, sy), smooth: true, closed: true)
                      .colored(FLESH_SHADE).opacity(0.75)

      Studio.compose(rind, rind_shade, inner_rim, flesh, flesh_shade)
    end

    def render_seeds(sx:, sy:)
      SEED_SPECS.map do |x, y, rot, s|
        Asobi.ellipse(2.3 * s, 3.6 * s)
          .colored(INK)
          .opacity(0.86)
          .rotate(rot)
          .move(right: x * sx, down: y * sy)
      end.sum(Asobi.nothing)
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
      eye_y = -60.0 * sy
      happy = pose[:happy_mix] >= 0.5

      left_eye = if happy
                   render_happy_eye(-15.5, eye_y, pose[:sparkle_peek])
                 else
                   render_idle_eye(-15.5, eye_y, pose[:blink])
                 end
      right_eye = if happy
                    render_happy_eye(15.5, eye_y, pose[:sparkle_peek])
                  else
                    render_idle_eye(15.5, eye_y, pose[:blink])
                  end

      warmth = [pose[:happy_mix], pose[:greet_mouth].clamp(0.0, 1.0)].max
      blush_opacity = Ease.lerp(0.68, 0.84, warmth)
      blush_w = Ease.lerp(13.5, 14.8, pose[:happy_mix])
      blush_left = Asobi.ellipse(blush_w, 8.2).colored(BLUSH).opacity(blush_opacity)
                     .move(right: -24.0, down: eye_y + 10.2)
      blush_right = Asobi.ellipse(blush_w, 8.2).colored(BLUSH).opacity(blush_opacity)
                      .move(right: 24.0, down: eye_y + 10.2)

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

    # Renders the happy kawaii "D" open mouth with clipped rosy tongue.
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
