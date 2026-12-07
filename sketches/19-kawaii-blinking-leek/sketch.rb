# frozen_string_literal: true

require_relative "../../lib/studio"

# 19 — Kawaii Blinking Leek
# Soft flat-pastel kawaii character study (360x360, 6.0s seamless loop):
# a plump, charming leek sits calmly on warm stationery paper with a whisper-soft
# idle breath, gentle leaf-tip sway, and crisp single + double blinks.

module KawaiiBlinkingLeek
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

  LOOP_DURATION = 6.0
  BASE_Y        = 110.0

  Ease = Studio::Ease
  Geom = Studio::Geometry

  module_function

  # Computes blink closure in [0.0, 1.0] using seam-safe periodic pulses:
  # one calm single blink at t = 0.28 and a cute double-blink at t = 0.72 & 0.785.
  def blink_amount(t)
    single = Ease.periodic_pulse(t, 0.28, 0.022, 0.026)
    dbl_a  = Ease.periodic_pulse(t, 0.72, 0.020, 0.024)
    dbl_b  = Ease.periodic_pulse(t, 0.785, 0.020, 0.024)
    [single, dbl_a, dbl_b].max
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

  # Builds the three fanned upper leaves in local pivot coordinates.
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
    sway_l = Math.sin(t * Ease::TAU) * 2.6
    sway_c = Math.sin(t * Ease::TAU - 0.65) * 2.1
    sway_r = Math.sin(t * Ease::TAU - 1.35) * 2.8

    left = leaves[:left].rotate(sway_l).move(right: -12.0, down: -120.0)
    right = leaves[:right].rotate(sway_r).move(right: 12.0, down: -120.0)
    center = leaves[:center].rotate(sway_c).move(right: 0.0, down: -124.0)

    left + right + center
  end

  # Builds the plump leek stalk, pale celadon sheath, creamy bulb, and collar accents
  # in local coordinates anchored at the bulb bottom (y = 0, top collar around y = -126).
  def build_body
    # Full outer leek silhouette (green upper stalk down to plump bulb base).
    stalk_pts = [
      [-25.0, -126.0],
      [-26.5, -90.0],
      [-28.5, -56.0],
      [-37.0, -26.0],
      [-32.5, -5.0],
      [-14.0, 2.0],
      [0.0, 3.0],
      [14.0, 2.0],
      [32.5, -5.0],
      [37.0, -26.0],
      [28.5, -56.0],
      [26.5, -90.0],
      [25.0, -126.0],
      [0.0, -129.0]
    ]
    base_silhouette = Geom.world_path(stalk_pts, smooth: true, closed: true).colored(STALK_SAGE)

    # Soft right-side green shadow band on upper stalk for gentle volume.
    stalk_shade_pts = [
      [12.0, -127.0],
      [25.0, -126.0],
      [26.5, -90.0],
      [28.5, -56.0],
      [18.0, -56.0],
      [16.0, -90.0]
    ]
    stalk_shade = Geom.world_path(stalk_shade_pts, smooth: true, closed: true)
                    .colored(STALK_FRESH).opacity(0.42)

    # Mid-stalk pale celadon transition sheath with gentle curved collar rim.
    celadon_pts = [
      [-27.5, -92.0],
      [-28.8, -56.0],
      [-37.0, -26.0],
      [-32.5, -5.0],
      [-14.0, 2.0],
      [0.0, 3.0],
      [14.0, 2.0],
      [32.5, -5.0],
      [37.0, -26.0],
      [28.8, -56.0],
      [27.5, -92.0],
      [10.0, -83.0],
      [0.0, -81.0],
      [-10.0, -83.0]
    ]
    celadon_band = Geom.world_path(celadon_pts, smooth: true, closed: true).colored(STALK_PALE)

    # Plump creamy-white lower bulb.
    bulb_pts = [
      [-29.0, -64.0],
      [-37.0, -26.0],
      [-32.5, -5.0],
      [-14.0, 2.0],
      [0.0, 3.0],
      [14.0, 2.0],
      [32.5, -5.0],
      [37.0, -26.0],
      [29.0, -64.0],
      [12.0, -55.0],
      [0.0, -53.0],
      [-12.0, -55.0]
    ]
    bulb_fill = Geom.world_path(bulb_pts, smooth: true, closed: true).colored(BULB_CREAM)

    # Soft warm-cream crescent shade along the lower-right curve of the bulb.
    bulb_shade_pts = [
      [26.0, -50.0],
      [36.2, -25.0],
      [31.8, -5.5],
      [13.5, 1.8],
      [-2.0, 2.6],
      [10.5, -4.0],
      [23.5, -16.0],
      [26.5, -34.0]
    ]
    bulb_shade = Geom.world_path(bulb_shade_pts, smooth: true, closed: true)
                   .colored(BULB_SHADE).opacity(0.75)

    # Soft left specular highlight on the plump bulb.
    bulb_highlight = Asobi.ellipse(10.0, 24.0).colored(BULB_LIGHT).opacity(0.8)
                       .rotate(-12.0)
                       .move(right: -21.5, down: -30.0)

    # Subtle hugging collar leaf folds where the leaves meet the top of the stalk.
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
      # Crisp relaxed closed-eyelid arc.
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

  # Renders the low-set kawaii face in local bulb coordinates (anchored at base y = 0).
  def render_face(blink)
    eye_y = -46.0
    left_eye = render_eye(-15.0, eye_y, blink)
    right_eye = render_eye(15.0, eye_y, blink)

    blush_left = Asobi.ellipse(13.5, 8.0).colored(BLUSH).opacity(0.68)
                   .move(right: -23.0, down: eye_y + 10.5)
    blush_right = Asobi.ellipse(13.5, 8.0).colored(BLUSH).opacity(0.68)
                    .move(right: 23.0, down: eye_y + 10.5)

    smile = Geom.world_path(
      [[-5.0, eye_y + 8.5], [0.0, eye_y + 12.2], [5.0, eye_y + 8.5]],
      smooth: true, closed: false
    ).outlined(INK, width: 2.3)

    Studio.compose(blush_left, blush_right, left_eye, right_eye, smile)
  end
end

Studio.sketch(preset: :square, on: KawaiiBlinkingLeek::BG_PAPER, grain: false, seed: 1901) do |_stage|
  rootlets = KawaiiBlinkingLeek.build_rootlets
  leaves = KawaiiBlinkingLeek.build_leaf_parts
  body = KawaiiBlinkingLeek.build_body

  nothing.animate(every: KawaiiBlinkingLeek::LOOP_DURATION) do |_picture, t|
    breath = Math.sin(t * 2.0 * Studio::Ease::TAU)
    blink = KawaiiBlinkingLeek.blink_amount(t)

    breath_scale = 1.0 + 0.005 * breath
    face_bob = -0.25 * breath

    leek = Studio.compose(
      rootlets,
      KawaiiBlinkingLeek.render_back_leaves(leaves, t).move(down: face_bob * 1.2),
      body,
      KawaiiBlinkingLeek.render_face(blink).move(down: face_bob)
    ).scale(breath_scale).move(down: KawaiiBlinkingLeek::BASE_Y)

    Studio.compose(
      KawaiiBlinkingLeek.render_shadow(breath),
      leek
    )
  end
end
