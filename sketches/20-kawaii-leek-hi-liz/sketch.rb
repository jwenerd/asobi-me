# frozen_string_literal: true

require_relative "../../lib/studio"

# 20 — Kawaii Leek Says Hi Liz
# Soft flat-pastel kawaii character study (360x360, 8.0s seamless loop):
# the plump leek sits calmly during the 1st half (0-4s), then opens a happy
# kawaii "D" smile and pops out a rounded speech bubble saying "hi liz"
# in bouncy lowercase Fredoka lettering during the 2nd half (4-8s).

module KawaiiLeekHiLiz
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
  BUBBLE_FILL   = "#ffffff"

  LOOP_DURATION = 8.0
  BASE_Y        = 110.0

  BUBBLE_CENTER_X = 104.0
  BUBBLE_CENTER_Y = 36.0
  TAIL_TIP_X      = 43.0
  TAIL_TIP_Y      = 65.0

  Ease = Studio::Ease
  Geom = Studio::Geometry

  module_function

  # Computes blink closure in [0.0, 1.0] using seam-safe periodic pulses:
  # a calm single blink in the 1st half (t = 0.22) and a happy double-blink in the 2nd half.
  def blink_amount(t)
    single = Ease.periodic_pulse(t, 0.22, 0.017, 0.020)
    dbl_a  = Ease.periodic_pulse(t, 0.72, 0.016, 0.019)
    dbl_b  = Ease.periodic_pulse(t, 0.775, 0.016, 0.019)
    [single, dbl_a, dbl_b].max
  end

  # Mouth openness in [0.0, ~1.1]: rests closed in 0.0..0.50, springs open in the 2nd half,
  # holds cheerfully with a tiny breath pulse, and closes smoothly before t = 0.95.
  def mouth_amount(t)
    if t < 0.50 || t >= 0.95
      0.0
    elsif t < 0.54
      u = (t - 0.50) / 0.04
      Ease.apply(:out_back, u)
    elsif t < 0.89
      chatter = Math.sin((t - 0.54) / 0.35 * 2.0 * Ease::TAU)
      1.0 + 0.04 * chatter
    else
      u = (t - 0.89) / 0.06
      1.0 - Ease.apply(:in_out_cubic, u)
    end
  end

  # Speech bubble spring envelope [0.0, ~1.1] pivoting out from the tail tip.
  def bubble_amount(t)
    if t < 0.505 || t >= 0.955
      0.0
    elsif t < 0.565
      u = (t - 0.505) / 0.06
      Ease.apply(:out_back, u)
    elsif t < 0.90
      1.0
    else
      u = (t - 0.90) / 0.055
      [1.0 - Ease.apply(:in_cubic, u), 0.0].max
    end
  end

  def render_shadow(breath)
    w_scale = 1.0 + 0.006 * breath
    outer = Asobi.ellipse(104.0 * w_scale, 20.0).colored(SHADOW_OUTER).opacity(0.65)
              .move(down: BASE_Y + 4.5)
    inner = Asobi.ellipse(66.0 * w_scale, 11.0).colored(SHADOW_INNER).opacity(0.55)
              .move(down: BASE_Y + 3.5)
    outer + inner
  end

  # Builds wispy curved rootlets in local coordinates anchored at the bulb base (y = 0).
  def build_rootlets
    strands = [
      [[-15.0, -4.0], [-19.0, 2.0], [-23.0, 6.5]],
      [[-9.0, -3.0], [-11.5, 3.5], [-13.0, 8.5]],
      [[-3.0, -2.5], [-3.5, 4.0], [-5.0, 9.5]],
      [[3.5, -2.5], [4.5, 4.0], [3.5, 9.0]],
      [[10.0, -3.0], [12.0, 3.5], [14.5, 8.0]],
      [[16.0, -4.0], [20.5, 1.5], [24.0, 6.0]]
    ]

    strands.map do |pts|
      Geom.world_path(pts, smooth: true, closed: false)
        .outlined(ROOT_COLOR, width: 1.9)
    end.sum(Asobi.nothing)
  end

  # Builds a tapered curved leaf blade in local coordinates anchored at [0, 0].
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

  def build_leaf_parts
    left = build_leaf_blade(
      [-14.0, -34.0], [-42.0, -68.0], [-66.0, -96.0],
      start_hw: 13.5, end_hw: 4.2, fill: LEAF_MID, fold_color: LEAF_DEEP, fold_offset: 3.0
    )
    center = build_leaf_blade(
      [-2.0, -42.0], [4.0, -86.0], [10.0, -118.0],
      start_hw: 14.5, end_hw: 4.5, fill: STALK_FRESH, fold_color: LEAF_HIGH, fold_offset: -3.2
    )
    right = build_leaf_blade(
      [14.0, -32.0], [40.0, -62.0], [64.0, -88.0],
      start_hw: 13.0, end_hw: 4.0, fill: LEAF_MID, fold_color: LEAF_DEEP, fold_offset: -2.8
    )
    { left:, center:, right: }
  end

  def render_back_leaves(leaves, t)
    sway_l = Math.sin(t * 2.0 * Ease::TAU) * 2.6
    sway_c = Math.sin(t * 2.0 * Ease::TAU - 0.65) * 2.1
    sway_r = Math.sin(t * 2.0 * Ease::TAU - 1.35) * 2.8

    left = leaves[:left].rotate(sway_l).move(right: -12.0, down: -120.0)
    right = leaves[:right].rotate(sway_r).move(right: 12.0, down: -120.0)
    center = leaves[:center].rotate(sway_c).move(right: 0.0, down: -124.0)

    left + right + center
  end

  def build_body
    stalk_pts = [
      [-25.0, -126.0], [-26.5, -90.0], [-28.5, -56.0], [-37.0, -26.0],
      [-32.5, -5.0], [-14.0, 2.0], [0.0, 3.0], [14.0, 2.0],
      [32.5, -5.0], [37.0, -26.0], [28.5, -56.0], [26.5, -90.0],
      [25.0, -126.0], [0.0, -129.0]
    ]
    base_silhouette = Geom.world_path(stalk_pts, smooth: true, closed: true).colored(STALK_SAGE)

    stalk_shade_pts = [
      [12.0, -127.0], [25.0, -126.0], [26.5, -90.0], [28.5, -56.0], [18.0, -56.0], [16.0, -90.0]
    ]
    stalk_shade = Geom.world_path(stalk_shade_pts, smooth: true, closed: true)
                    .colored(STALK_FRESH).opacity(0.42)

    celadon_pts = [
      [-27.5, -92.0], [-28.8, -56.0], [-37.0, -26.0], [-32.5, -5.0],
      [-14.0, 2.0], [0.0, 3.0], [14.0, 2.0], [32.5, -5.0],
      [37.0, -26.0], [28.8, -56.0], [27.5, -92.0], [10.0, -83.0],
      [0.0, -81.0], [-10.0, -83.0]
    ]
    celadon_band = Geom.world_path(celadon_pts, smooth: true, closed: true).colored(STALK_PALE)

    bulb_pts = [
      [-29.0, -64.0], [-37.0, -26.0], [-32.5, -5.0], [-14.0, 2.0],
      [0.0, 3.0], [14.0, 2.0], [32.5, -5.0], [37.0, -26.0],
      [29.0, -64.0], [12.0, -55.0], [0.0, -53.0], [-12.0, -55.0]
    ]
    bulb_fill = Geom.world_path(bulb_pts, smooth: true, closed: true).colored(BULB_CREAM)

    bulb_shade_pts = [
      [26.0, -50.0], [36.2, -25.0], [31.8, -5.5], [13.5, 1.8],
      [-2.0, 2.6], [10.5, -4.0], [23.5, -16.0], [26.5, -34.0]
    ]
    bulb_shade = Geom.world_path(bulb_shade_pts, smooth: true, closed: true)
                   .colored(BULB_SHADE).opacity(0.75)

    bulb_highlight = Asobi.ellipse(10.0, 24.0).colored(BULB_LIGHT).opacity(0.8)
                       .rotate(-12.0)
                       .move(right: -21.5, down: -30.0)

    collar_left = Geom.world_path(
      [[-26.0, -125.0], [-14.0, -110.0], [-3.0, -104.0], [-18.0, -132.0]],
      smooth: true, closed: true
    ).colored(STALK_FRESH).opacity(0.65)

    collar_right = Geom.world_path(
      [[26.0, -125.0], [14.0, -110.0], [3.0, -104.0], [18.0, -132.0]],
      smooth: true, closed: true
    ).colored(LEAF_MID).opacity(0.45)

    collar_crease = Geom.world_path(
      [[-15.0, -124.0], [-3.0, -106.0], [12.0, -122.0]],
      smooth: true, closed: false
    ).outlined(LEAF_DEEP, width: 1.5).opacity(0.28)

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

  def render_eye(cx, cy, blink)
    if blink >= 0.55
      arc_pts = [
        [cx - 5.2, cy + 0.2],
        [cx, cy + 2.4],
        [cx + 5.2, cy + 0.2]
      ]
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

  # Renders the closed smile arc at rest and morphs smoothly into a happy kawaii "D" open mouth.
  def render_mouth(eye_y, mouth_open)
    mouth_y = eye_y + 8.5
    if mouth_open <= 0.04
      return Geom.world_path(
        [[-5.0, mouth_y], [0.0, mouth_y + 3.7], [5.0, mouth_y]],
        smooth: true, closed: false
      ).outlined(INK, width: 2.3)
    end

    clamped = [mouth_open, 1.0].min
    mw = Ease.lerp(5.0, 6.4, clamped)
    top_y = mouth_y - 0.8 * clamped
    dip_y = top_y + 1.1
    bot_y = top_y + 9.2 * mouth_open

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

    if mouth_open > 0.28
      tongue_r = 4.5 * [mouth_open, 1.05].min
      tongue = Asobi.ellipse(tongue_r * 2.1, tongue_r * 1.45)
                 .colored(TONGUE_PINK)
                 .move(down: bot_y - tongue_r * 0.15)
                 .clipped_by(cavity)
      cavity_fill + tongue + cavity_rim
    else
      cavity_fill + cavity_rim
    end
  end

  # Renders the low-set kawaii face in local bulb coordinates (anchored at base y = 0).
  def render_face(blink, mouth_open)
    eye_y = -46.0
    left_eye = render_eye(-15.0, eye_y, blink)
    right_eye = render_eye(15.0, eye_y, blink)

    blush_opacity = Ease.lerp(0.68, 0.82, [mouth_open, 1.0].min)
    blush_left = Asobi.ellipse(13.5, 8.0).colored(BLUSH).opacity(blush_opacity)
                   .move(right: -23.0, down: eye_y + 10.5)
    blush_right = Asobi.ellipse(13.5, 8.0).colored(BLUSH).opacity(blush_opacity)
                    .move(right: 23.0, down: eye_y + 10.5)

    mouth = render_mouth(eye_y, mouth_open)
    Studio.compose(blush_left, blush_right, left_eye, right_eye, mouth)
  end

  # Builds the unified single-contour speech bubble (pill + curved tail) relative to tail tip [0, 0].
  def build_bubble_shape(layout)
    cx = BUBBLE_CENTER_X - TAIL_TIP_X
    cy = BUBBLE_CENTER_Y - TAIL_TIP_Y

    hw = layout.width * 0.5 + 16.0
    hh = layout.height * 0.5 + 12.0
    r = hh
    sx = hw - r

    tail_exit_x = cx - sx + 9.0
    tail_exit_y = cy + r

    entry_deg = 248.0
    entry_rad = entry_deg * Math::PI / 180.0
    ix = cx - sx + r * Math.sin(entry_rad)
    iy = cy - r * Math.cos(entry_rad)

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

  def render_speech_bubble(bubble_shape, glyphs, t)
    b_amt = bubble_amount(t)
    return Asobi.nothing if b_amt <= 0.005

    bubble_cx = BUBBLE_CENTER_X - TAIL_TIP_X
    bubble_cy = BUBBLE_CENTER_Y - TAIL_TIP_Y
    float_y = t < 0.90 ? Math.sin((t - 0.505) / 0.395 * 2.0 * Ease::TAU) * 0.85 : 0.0

    shadow = bubble_shape.colored(SHADOW_OUTER).opacity(0.65).move(right: 1.5, down: 2.6)
    shell = bubble_shape.colored(BUBBLE_FILL).stroke(INK, width: 2.1)

    letter_idx = 0
    letters = glyphs.filter_map do |glyph|
      next if glyph.whitespace?

      start_t = 0.535 + letter_idx * 0.016
      letter_idx += 1
      next if t < start_t

      u = [(t - start_t) / 0.055, 1.0].min
      pop = Ease.apply(:out_back, u)
      hop = (1.0 - Ease.apply(:out_cubic, u)) * 4.0
      sway = u >= 1.0 ? Math.sin((t - start_t - 0.055) * 3.0 * Ease::TAU) * 0.35 : 0.0
      l_scale = [pop, 0.01].max

      glyph.local_art
        .colored(INK)
        .scale(l_scale)
        .move(right: bubble_cx + glyph.cx, down: bubble_cy + glyph.cy + hop + sway)
    end.sum(Asobi.nothing)

    Studio.compose(shadow, shell, letters)
      .scale([b_amt, 0.01].max)
      .move(right: TAIL_TIP_X, down: TAIL_TIP_Y + float_y)
  end
end

Studio.sketch(preset: :square, on: KawaiiLeekHiLiz::BG_PAPER, grain: false, seed: 2001) do |_stage|
  rootlets = KawaiiLeekHiLiz.build_rootlets
  leaves = KawaiiLeekHiLiz.build_leaf_parts
  body = KawaiiLeekHiLiz.build_body
  greeting_layout = Studio::Typography.shape("hi liz", font: :cute, size: 19.5, tracking: 0.4,
                                                       align: :center, valign: :center)
  bubble_shape = KawaiiLeekHiLiz.build_bubble_shape(greeting_layout)

  nothing.animate(every: KawaiiLeekHiLiz::LOOP_DURATION) do |_picture, t|
    breath = Math.sin(t * 3.0 * Studio::Ease::TAU)
    blink = KawaiiLeekHiLiz.blink_amount(t)
    mouth_open = KawaiiLeekHiLiz.mouth_amount(t)

    breath_scale = 1.0 + 0.005 * breath
    face_bob = -0.25 * breath

    leek = Studio.compose(
      rootlets,
      KawaiiLeekHiLiz.render_back_leaves(leaves, t).move(down: face_bob * 1.2),
      body,
      KawaiiLeekHiLiz.render_face(blink, mouth_open).move(down: face_bob)
    ).scale(breath_scale).move(down: KawaiiLeekHiLiz::BASE_Y)

    Studio.compose(
      KawaiiLeekHiLiz.render_shadow(breath),
      leek,
      KawaiiLeekHiLiz.render_speech_bubble(bubble_shape, greeting_layout.glyphs, t)
    )
  end
end
