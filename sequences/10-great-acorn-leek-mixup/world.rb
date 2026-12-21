# frozen_string_literal: true

require_relative "../../lib/studio"

# Shared flat-pastel storybook world, cast, and prop builders for
# 10 — The Great Acorn-Leek Mix-Up (adapted from sketches/19-kawaii-blinking-leek).
# Kept outside scenes/ so Dir.glob load order never causes NameError.
module GreatAcornLeekMixup
  module World
    Ease = Studio::Ease
    Geom = Studio::Geometry
    Color = Studio::Color

    # Canonical scene sky backgrounds (6-digit hex for OKLab bridge blending).
    BG_MORNING   = "#f4f1e6"
    BG_SWARM     = "#f2ead3"
    BG_HEIST     = "#f0dfd1"
    BG_RESCUE    = "#e9f0e4"
    BG_ENTRANCE  = "#f7ead7"
    BG_PARTY     = "#fae8ce"
    BG_THE_END   = "#faf6ee"
    BG_BLACK     = "#000000"

    # Leek palette — exact match to sketches/19-kawaii-blinking-leek.
    SHADOW_OUTER = "#b9b39f"
    SHADOW_INNER = "#9f9984"
    ROOT_COLOR   = "#cfc3aa"
    BULB_CREAM   = "#f7f4ea"
    BULB_LIGHT   = "#fffdf8"
    BULB_SHADE   = "#e8e0cc"
    STALK_PALE   = "#dce6c6"
    STALK_SAGE   = "#a3b18a"
    STALK_FRESH  = "#7fa074"
    LEAF_MID     = "#588157"
    LEAF_DEEP    = "#3a5a40"
    LEAF_HIGH    = "#92b082"

    # Face & accent colors.
    INK          = "#2b2d42"
    CATCHLIGHT   = "#ffffff"
    BLUSH        = "#ffb3c1"
    SUN_GOLD     = "#ffe8a3"
    ACORN_NUT    = "#c7883f"
    ACORN_LIGHT  = "#f4d6a3"
    ACORN_CAP    = "#7f4e2a"

    # Bunny palette.
    BUNNY_BODY   = "#fdf7ef"
    BUNNY_SHADE  = "#e6dace"
    BUNNY_EAR_IN = "#f5c5cf"

    # Squirrel coat variations (body, shade, belly, tail).
    SQUIRREL_COATS = [
      { body: "#c98a5b", shade: "#a86d42", belly: "#f1e0cc", tail: "#b77749" }.freeze,
      { body: "#b57449", shade: "#935933", belly: "#eed8c0", tail: "#9f6239" }.freeze,
      { body: "#d49b71", shade: "#b37c54", belly: "#f6e7d6", tail: "#c2865d" }.freeze,
      { body: "#9c6844", shade: "#7d4f30", belly: "#e9d5bf", tail: "#895736" }.freeze
    ].freeze

    COOL_COAT = { body: "#8e5f40", shade: "#6e462d", belly: "#ead8c6", tail: "#a5714e" }.freeze

    CONFETTI_COLORS = %w[#ffb3c1 #ffd166 #8ecae6 #92b082 #f4a261 #e0b3ff].freeze
    NOTE_COLORS     = %w[#ff8fa3 #588157 #f4a261 #6d9dc5].freeze

    # Ground line for main meadow action in :widescreen ([480, 270]).
    GROUND_Y = 74.0

    # Shared deterministic meadow flower/cloud specs so transitions stay aligned.
    MEADOW_FLOWERS = [
      { x: -206.0, y: 92.0, r: 2.6, petal: "#fffdf8", center: "#ffd166" }.freeze,
      { x: -178.0, y: 84.0, r: 2.0, petal: "#ffccd5", center: "#ffe8a3" }.freeze,
      { x: -136.0, y: 106.0, r: 2.4, petal: "#fffdf8", center: "#ffd166" }.freeze,
      { x: -82.0,  y: 96.0, r: 2.1, petal: "#fffdf8", center: "#ffd166" }.freeze,
      { x: -18.0,  y: 112.0, r: 2.5, petal: "#ffccd5", center: "#ffe8a3" }.freeze,
      { x: 46.0,   y: 98.0, r: 2.2, petal: "#fffdf8", center: "#ffd166" }.freeze,
      { x: 108.0,  y: 109.0, r: 2.6, petal: "#fffdf8", center: "#ffd166" }.freeze,
      { x: 158.0,  y: 86.0, r: 2.1, petal: "#ffccd5", center: "#ffe8a3" }.freeze,
      { x: 198.0,  y: 102.0, r: 2.5, petal: "#fffdf8", center: "#ffd166" }.freeze,
      { x: 222.0,  y: 90.0, r: 1.9, petal: "#fffdf8", center: "#ffd166" }.freeze
    ].freeze

    MEADOW_CLOVER = [
      [-222.0, 74.0], [-156.0, 90.0], [-102.0, 78.0], [-42.0, 102.0],
      [62.0, 94.0], [88.0, 82.0], [134.0, 96.0], [182.0, 76.0], [218.0, 114.0]
    ].freeze

    module_function

    # --- Helpers -------------------------------------------------------------

    def fade_veil(opacity)
      alpha = Ease.clamp(opacity, 0.0, 1.0)
      return Asobi.nothing if alpha <= 0.001

      Asobi.rect(520.0, 310.0).colored(BG_BLACK).opacity(alpha)
    end

    def contact_shadow(rx:, ry:, x:, y:, opacity: 0.28)
      outer = Asobi.ellipse(rx * 1.18, ry * 1.18).colored(SHADOW_OUTER).opacity(opacity * 0.72)
      inner = Asobi.ellipse(rx * 0.72, ry * 0.72).colored(SHADOW_INNER).opacity(opacity)
      (outer + inner).move(right: x, down: y)
    end

    def hill_palette_for(mood_hex)
      # Gently tint meadow hills toward the active sky mood while keeping calm greens.
      {
        far:  Color.lerp("#dbe4cc", mood_hex, 0.26, space: :oklab),
        mid:  Color.lerp("#c5d6ac", mood_hex, 0.16, space: :oklab),
        near: Color.lerp("#aec48d", mood_hex, 0.10, space: :oklab),
        tuft: Color.lerp("#8fa96f", mood_hex, 0.10, space: :oklab)
      }
    end

    def render_cloud(x, y, scale: 1.0, color: "#fffdf8", opacity: 0.78)
      puffs = Studio.compose(
        Asobi.ellipse(42.0, 15.0).colored(color).move(right: 0.0, down: 4.0),
        Asobi.circle(13.0).colored(color).move(right: -13.0, down: -1.0),
        Asobi.circle(16.0).colored(color).move(right: 2.0, down: -5.0),
        Asobi.circle(11.0).colored(color).move(right: 16.0, down: -1.0)
      )
      puffs.scale(scale).opacity(opacity).move(right: x, down: y)
    end

    def render_daisy(spec)
      petals = (0...5).map do |i|
        pt = Geom.polar_point(spec[:r] * 1.25, i * 72.0 - 90.0)
        Asobi.circle(spec[:r] * 0.85).colored(spec[:petal]).move(right: pt[0], down: pt[1])
      end.sum(Asobi.nothing)
      center = Asobi.circle(spec[:r] * 0.72).colored(spec[:center])
      (petals + center).move(right: spec[:x], down: spec[:y])
    end

    def render_clover_tuft(x, y, color)
      Geom.world_path(
        [
          [x - 4.0, y], [x - 2.0, y - 5.5], [x, y],
          [x + 1.5, y - 6.5], [x + 3.5, y], [x + 5.5, y - 4.5], [x + 6.5, y]
        ],
        smooth: false, closed: false
      ).outlined(color, width: 1.4).opacity(0.65)
    end

    # Shared layered pastel storybook meadow backdrop.
    def render_meadow_backdrop(sky_hex:, drift: 0.0, sun_alpha: 0.0, sun_x: 158.0, sun_y: -78.0,
                               cloud_tint: "#fffdf8")
      hills = hill_palette_for(sky_hex)

      sky = Asobi.rect(500.0, 290.0).colored(sky_hex)

      sun = if sun_alpha > 0.01
              Studio.compose(
                Asobi.circle(48.0).colored(SUN_GOLD).opacity(sun_alpha * 0.24),
                Asobi.circle(32.0).colored(SUN_GOLD).opacity(sun_alpha * 0.42),
                Asobi.circle(21.0).colored("#fff7d6").opacity(sun_alpha * 0.85)
              ).move(right: sun_x, down: sun_y)
            else
              Asobi.nothing
            end

      cloud_a = render_cloud(-168.0 + Math.sin(drift * Ease::TAU) * 14.0, -88.0,
                             scale: 0.92, color: cloud_tint, opacity: 0.78)
      cloud_b = render_cloud(54.0 + Math.sin(drift * Ease::TAU + 1.7) * 11.0, -100.0,
                             scale: 0.74, color: cloud_tint, opacity: 0.68)
      cloud_c = render_cloud(182.0 + Math.sin(drift * Ease::TAU + 3.2) * 10.0, -68.0,
                             scale: 0.62, color: cloud_tint, opacity: 0.62)

      # Soft rounded tree canopy puffs peeking along the far-left & far-right horizon.
      far_trees = Studio.compose(
        Asobi.circle(28.0).colored("#a7bc90").move(right: -214.0, down: 14.0),
        Asobi.circle(22.0).colored("#b7c9a0").move(right: -186.0, down: 24.0),
        Asobi.circle(24.0).colored("#a7bc90").move(right: 214.0, down: 18.0),
        Asobi.circle(19.0).colored("#b7c9a0").move(right: 192.0, down: 28.0)
      ).opacity(0.68)

      far_hill = Geom.world_path(
        [[-260.0, 150.0], [-260.0, 34.0], [-145.0, 14.0], [-30.0, 36.0],
         [105.0, 8.0], [215.0, 26.0], [260.0, 18.0], [260.0, 150.0]],
        smooth: true, closed: true
      ).colored(hills[:far])

      mid_hill = Geom.world_path(
        [[-260.0, 150.0], [-260.0, 56.0], [-130.0, 44.0], [-8.0, 58.0],
         [126.0, 38.0], [260.0, 52.0], [260.0, 150.0]],
        smooth: true, closed: true
      ).colored(hills[:mid])

      near_hill = Geom.world_path(
        [[-260.0, 150.0], [-260.0, 72.0], [-115.0, 62.0], [0.0, 69.0],
         [125.0, 60.0], [260.0, 70.0], [260.0, 150.0]],
        smooth: true, closed: true
      ).colored(hills[:near])

      tufts = MEADOW_CLOVER.map { |tx, ty| render_clover_tuft(tx, ty, hills[:tuft]) }.sum(Asobi.nothing)
      daisies = MEADOW_FLOWERS.map { |f| render_daisy(f) }.sum(Asobi.nothing)

      Studio.compose(sky, sun, cloud_a, cloud_b, cloud_c, far_trees, far_hill, mid_hill, near_hill, tufts, daisies)
    end

    # --- Plump Kawaii Leek (ported faithfully from 19-kawaii-blinking-leek) --

    def build_leek_rootlets
      strands = [
        [[-15.0, -4.0], [-19.0, 2.0], [-23.0, 6.5]],
        [[-9.0, -3.0], [-11.5, 3.5], [-13.0, 8.5]],
        [[-3.0, -2.5], [-3.5, 4.0], [-5.0, 9.5]],
        [[3.5, -2.5], [4.5, 4.0], [3.5, 9.0]],
        [[10.0, -3.0], [12.0, 3.5], [14.5, 8.0]],
        [[16.0, -4.0], [20.5, 1.5], [24.0, 6.0]]
      ]
      strands.map do |pts|
        Geom.world_path(pts, smooth: true, closed: false).outlined(ROOT_COLOR, width: 2.0)
      end.sum(Asobi.nothing)
    end

    def build_leaf_blade(pt1, pt2, tip, start_hw:, end_hw:, fill:, fold_color:, fold_offset: 2.5)
      spine = Geom.cubic_bezier([0.0, 0.0], pt1, pt2, tip, steps: 18)
      poly = Geom.tapered_ribbon(spine, start_hw:, end_hw:, caps: :end)
      blade = Geom.world_path(poly, smooth: true, closed: true).colored(fill)

      fold_spine = Geom.cubic_bezier(
        [fold_offset * 0.4, -4.0],
        [pt1[0] + fold_offset, pt1[1]],
        [pt2[0] + fold_offset * 0.7, pt2[1]],
        [tip[0] * 0.88 + fold_offset * 0.3, tip[1] * 0.88],
        steps: 12
      )
      fold = Geom.world_path(fold_spine, smooth: true, closed: false)
               .outlined(fold_color, width: 1.8)
               .opacity(0.38)
      blade + fold
    end

    def build_leek_parts
      rootlets = build_leek_rootlets
      left_leaf = build_leaf_blade(
        [-14.0, -34.0], [-42.0, -68.0], [-66.0, -96.0],
        start_hw: 13.5, end_hw: 4.2, fill: LEAF_MID, fold_color: LEAF_DEEP, fold_offset: 3.0
      )
      center_leaf = build_leaf_blade(
        [-2.0, -42.0], [4.0, -86.0], [10.0, -118.0],
        start_hw: 14.5, end_hw: 4.5, fill: STALK_FRESH, fold_color: LEAF_HIGH, fold_offset: -3.2
      )
      right_leaf = build_leaf_blade(
        [14.0, -32.0], [40.0, -62.0], [64.0, -88.0],
        start_hw: 13.0, end_hw: 4.0, fill: LEAF_MID, fold_color: LEAF_DEEP, fold_offset: -2.8
      )

      stalk_pts = [
        [-25.0, -126.0], [-26.5, -90.0], [-28.5, -56.0], [-37.0, -26.0],
        [-32.5, -5.0], [-14.0, 2.0], [0.0, 3.0], [14.0, 2.0],
        [32.5, -5.0], [37.0, -26.0], [28.5, -56.0], [26.5, -90.0],
        [25.0, -126.0], [0.0, -129.0]
      ]
      celadon_pts = [
        [-27.5, -92.0], [-28.8, -56.0], [-37.0, -26.0], [-32.5, -5.0],
        [-14.0, 2.0], [0.0, 3.0], [14.0, 2.0], [32.5, -5.0],
        [37.0, -26.0], [28.8, -56.0], [27.5, -92.0], [10.0, -83.0],
        [0.0, -81.0], [-10.0, -83.0]
      ]
      bulb_pts = [
        [-29.0, -64.0], [-37.0, -26.0], [-32.5, -5.0], [-14.0, 2.0],
        [0.0, 3.0], [14.0, 2.0], [32.5, -5.0], [37.0, -26.0],
        [29.0, -64.0], [12.0, -55.0], [0.0, -53.0], [-12.0, -55.0]
      ]
      stalk_shade_pts = [
        [12.0, -127.0], [25.0, -126.0], [26.5, -90.0], [28.5, -56.0], [18.0, -56.0], [16.0, -90.0]
      ]
      bulb_shade_pts = [
        [26.0, -50.0], [36.2, -25.0], [31.8, -5.5], [13.5, 1.8],
        [-2.0, 2.6], [10.5, -4.0], [23.5, -16.0], [26.5, -34.0]
      ]

      body = Studio.compose(
        Geom.world_path(stalk_pts, smooth: true, closed: true).colored(STALK_SAGE),
        Geom.world_path(stalk_shade_pts, smooth: true, closed: true).colored(STALK_FRESH).opacity(0.42),
        Geom.world_path(celadon_pts, smooth: true, closed: true).colored(STALK_PALE),
        Geom.world_path(bulb_pts, smooth: true, closed: true).colored(BULB_CREAM),
        Geom.world_path(bulb_shade_pts, smooth: true, closed: true).colored(BULB_SHADE).opacity(0.75),
        Asobi.ellipse(10.0, 24.0).colored(BULB_LIGHT).opacity(0.8).rotate(-12.0).move(right: -21.5, down: -30.0),
        Geom.world_path([[-26.0, -125.0], [-14.0, -110.0], [-3.0, -104.0], [-18.0, -132.0]],
                        smooth: true, closed: true).colored(STALK_FRESH).opacity(0.42),
        Geom.world_path([[26.0, -125.0], [14.0, -110.0], [3.0, -104.0], [18.0, -132.0]],
                        smooth: true, closed: true).colored(LEAF_MID).opacity(0.30),
        Geom.world_path([[-15.0, -124.0], [-3.0, -106.0], [12.0, -122.0]],
                        smooth: true, closed: false).outlined(LEAF_DEEP, width: 1.5).opacity(0.20)
      )

      { rootlets:, left_leaf:, center_leaf:, right_leaf:, body: }
    end

    def render_eye(cx, cy, blink:, size: 9.4, height: 11.4, surprise: false, happy: false)
      if happy
        return Geom.world_path(
          [[cx - size * 0.56, cy + 1.4], [cx, cy - size * 0.34], [cx + size * 0.56, cy + 1.4]],
          smooth: true, closed: false
        ).outlined(INK, width: [size * 0.27, 1.8].max)
      end

      if blink >= 0.55
        return Geom.world_path(
          [[cx - size * 0.55, cy + 0.2], [cx, cy + size * 0.26], [cx + size * 0.55, cy + 0.2]],
          smooth: true, closed: false
        ).outlined(INK, width: [size * 0.27, 1.8].max)
      end

      open_scale = Ease.lerp(1.0, 0.16, blink / 0.55)
      ew = surprise ? size * 1.12 : size
      eh = (surprise ? height * 1.18 : height) * open_scale
      iris = Asobi.ellipse(ew, eh).colored(INK).move(right: cx, down: cy)
      return iris if open_scale < 0.45

      sparkle_a = Asobi.circle(size * 0.21).colored(CATCHLIGHT)
                    .move(right: cx - size * 0.19, down: cy - height * 0.2 * open_scale)
      sparkle_b = Asobi.circle(size * 0.09).colored(CATCHLIGHT)
                    .move(right: cx + size * 0.20, down: cy + height * 0.18 * open_scale)
      iris + sparkle_a + sparkle_b
    end

    def render_leek(parts, x:, y:, scale: 0.48, rot: 0.0, sx: 1.0, sy: 1.0,
                    blink: 0.0, mood: :calm, sway_l: 0.0, sway_c: 0.0, sway_r: 0.0,
                    face_dx: 0.0, face_dy: 0.0, shadow: true)
      eye_y = -46.0
      left_eye = render_eye(-15.0, eye_y, blink:, surprise: mood == :surprised, happy: mood == :happy)
      right_eye = render_eye(15.0, eye_y, blink:, surprise: mood == :surprised, happy: mood == :happy)

      blush_l = Asobi.ellipse(13.5, 8.0).colored(BLUSH).opacity(0.68).move(right: -23.0, down: eye_y + 10.5)
      blush_r = Asobi.ellipse(13.5, 8.0).colored(BLUSH).opacity(0.68).move(right: 23.0, down: eye_y + 10.5)

      mouth = case mood
              when :surprised
                Asobi.ellipse(5.8, 7.2).colored(INK).move(right: 0.0, down: eye_y + 11.5) +
                Asobi.ellipse(3.6, 3.0).colored(BLUSH).move(right: 0.0, down: eye_y + 13.0)
              when :happy
                Geom.world_path([[-6.0, eye_y + 7.6], [0.0, eye_y + 14.5], [6.0, eye_y + 7.6]],
                                smooth: true, closed: false).outlined(INK, width: 2.5)
              when :nervous
                Geom.world_path([[-5.2, eye_y + 10.6], [-2.0, eye_y + 8.6], [1.8, eye_y + 11.0], [5.2, eye_y + 9.0]],
                                smooth: true, closed: false).outlined(INK, width: 2.2)
              else
                Geom.world_path([[-5.0, eye_y + 8.5], [0.0, eye_y + 12.2], [5.0, eye_y + 8.5]],
                                smooth: true, closed: false).outlined(INK, width: 2.3)
              end

      face = Studio.compose(blush_l, blush_r, left_eye, right_eye, mouth).move(right: face_dx, down: face_dy)

      leaves = Studio.compose(
        parts[:left_leaf].rotate(sway_l).move(right: -12.0, down: -120.0),
        parts[:right_leaf].rotate(sway_r).move(right: 12.0, down: -120.0),
        parts[:center_leaf].rotate(sway_c).move(right: 0.0, down: -124.0)
      ).move(down: face_dy * 0.9)

      char = Studio.compose(parts[:rootlets], leaves, parts[:body], face)
               .scale(width: scale * sx, height: scale * sy)
               .rotate(rot)
               .move(right: x, down: y)

      return char unless shadow

      shadow_art = contact_shadow(rx: 46.0 * scale * sx, ry: 9.0 * scale, x:, y: y + 2.5, opacity: 0.30)
      shadow_art + char
    end

    # --- Small Bunny Rabbit --------------------------------------------------

    # Renders the small cream-blush bunny anchored at its feet (local y = 0).
    def render_bunny(x:, y:, scale: 0.72, facing: :left, rot: 0.0, sx: 1.0, sy: 1.0,
                     blink: 0.0, ear_perk: 0.0, mood: :calm, arm_pose: 0.0, shadow: true)
      dir = facing == :left ? -1.0 : 1.0

      # Fluffy cotton tail on the back side.
      tail = Asobi.circle(6.2).colored(BULB_LIGHT).move(right: -14.5, down: -11.0)

      # Back & front ears pivoting cleanly at top of head.
      ear_back = Studio.compose(
        Asobi.ellipse(9.4, 24.0).colored(BUNNY_SHADE),
        Asobi.ellipse(5.0, 16.5).colored(BUNNY_EAR_IN).move(down: 1.0)
      ).rotate(-16.0 + ear_perk * 10.0).move(right: -6.5, down: -52.0)

      ear_front = Studio.compose(
        Asobi.ellipse(10.0, 25.0).colored(BUNNY_BODY),
        Asobi.ellipse(5.2, 17.0).colored(BUNNY_EAR_IN).move(down: 1.2)
      ).rotate(14.0 - ear_perk * 9.0).move(right: 6.0, down: -53.0)

      # Plump small body.
      body = Studio.compose(
        Asobi.ellipse(26.0, 21.0).colored(BUNNY_BODY).move(right: 0.0, down: -11.5),
        Asobi.ellipse(15.0, 14.0).colored(BULB_LIGHT).opacity(0.65).move(right: 4.5, down: -10.5),
        Asobi.ellipse(7.5, 4.6).colored(BUNNY_SHADE).move(right: -7.5, down: -2.0),
        Asobi.ellipse(7.5, 4.6).colored(BUNNY_BODY).move(right: 7.5, down: -2.0)
      )

      # Little expressive paws for nudging acorns / cheering.
      paw_y = -13.0 - arm_pose * 5.0
      paw = Asobi.ellipse(5.6, 4.2).colored(BUNNY_BODY)
              .rotate(-18.0 - arm_pose * 25.0)
              .move(right: 11.5 + arm_pose * 2.5, down: paw_y)

      # Soft round head.
      head = Studio.compose(
        Asobi.ellipse(29.0, 24.0).colored(BUNNY_BODY).move(right: 1.5, down: -33.5),
        Asobi.ellipse(11.0, 8.0).colored(BUNNY_SHADE).opacity(0.45).move(right: -8.0, down: -28.0)
      )

      eye_y = -34.0
      eye_l = render_eye(-4.5, eye_y, blink:, size: 4.8, height: 5.8,
                                      surprise: mood == :surprised, happy: mood == :happy)
      eye_r = render_eye(9.5, eye_y, blink:, size: 4.8, height: 5.8,
                                     surprise: mood == :surprised, happy: mood == :happy)
      blush_l = Asobi.ellipse(6.5, 4.0).colored(BLUSH).opacity(0.65).move(right: -8.0, down: eye_y + 5.2)
      blush_r = Asobi.ellipse(6.5, 4.0).colored(BLUSH).opacity(0.65).move(right: 12.2, down: eye_y + 5.2)
      nose = Asobi.ellipse(3.6, 2.5).colored(BUNNY_EAR_IN).move(right: 2.8, down: eye_y + 4.0)

      mouth = case mood
              when :shout
                Asobi.ellipse(5.8, 7.6).colored(INK).move(right: 2.8, down: eye_y + 7.2) +
                Asobi.ellipse(3.6, 3.2).colored(BLUSH).move(right: 2.8, down: eye_y + 9.0)
              when :brave
                Geom.world_path([[-0.2, eye_y + 6.4], [2.8, eye_y + 5.5], [5.8, eye_y + 6.4]],
                                smooth: true, closed: false).outlined(INK, width: 1.5)
              else
                Geom.world_path([[-0.5, eye_y + 5.8], [1.2, eye_y + 7.5], [2.8, eye_y + 5.8],
                                 [4.5, eye_y + 7.5], [6.2, eye_y + 5.8]],
                                smooth: true, closed: false).outlined(INK, width: 1.3)
              end

      # Determined brow lines when brave or shouting in S3/S4.
      brows = if %i[brave shout].include?(mood)
                Geom.world_path([[-7.5, eye_y - 5.2], [-2.0, eye_y - 3.6]], smooth: false, closed: false)
                  .outlined(INK, width: 1.6) +
                  Geom.world_path([[12.2, eye_y - 5.2], [7.0, eye_y - 3.6]], smooth: false, closed: false)
                    .outlined(INK, width: 1.6)
              else
                Asobi.nothing
              end

      bunny = Studio.compose(
        tail, ear_back, ear_front, body, paw, head,
        blush_l, blush_r, eye_l, eye_r, nose, mouth, brows
      )
                .scale(width: scale * sx * dir, height: scale * sy)
                .rotate(rot)
                .move(right: x, down: y)

      return bunny unless shadow

      shadow_art = contact_shadow(rx: 18.0 * scale * sx, ry: 4.5 * scale, x:, y: y + 1.5, opacity: 0.28)
      shadow_art + bunny
    end

    # --- Squirrel (Regular + Tiny Sunglasses Squirrel) -----------------------

    def build_squirrel_tail(coat)
      spine = Geom.cubic_bezier([-8.0, -7.0], [-24.0, -14.0], [-27.0, -40.0], [-14.0, -44.0], steps: 16)
      outer = Geom.tapered_ribbon(spine, start_hw: 7.0, end_hw: 9.2, caps: :both)
      highlight = Geom.cubic_bezier([-11.0, -13.0], [-20.0, -21.0], [-21.0, -35.0], [-14.5, -39.0], steps: 12)
      inner = Geom.tapered_ribbon(highlight, start_hw: 2.5, end_hw: 3.8, caps: :both)
      Geom.world_path(outer, smooth: true, closed: true).colored(coat[:tail]) +
        Geom.world_path(inner, smooth: true, closed: true).colored(coat[:body]).opacity(0.6)
    end

    # Renders a cute kawaii squirrel anchored at its feet (local y = 0).
    def render_squirrel(x:, y:, scale: 0.72, facing: :right, coat: SQUIRREL_COATS[0],
                        rot: 0.0, sx: 1.0, sy: 1.0, tail_wag: 0.0,
                        blink: 0.0, mood: :curious, glasses: false, arm_lift: 0.0,
                        arm_reach: 0.0, shadow: true)
      dir = facing == :left ? -1.0 : 1.0

      tail = build_squirrel_tail(coat).rotate(tail_wag).move(right: 0.0, down: 0.0)

      ear_l = Geom.world_path([[-4.0, -35.0], [-1.5, -46.0], [3.5, -37.0]],
                              smooth: true, closed: true).colored(coat[:shade])
      ear_r = Geom.world_path([[4.0, -36.0], [8.5, -46.5], [10.5, -35.0]],
                              smooth: true, closed: true).colored(coat[:body])

      body = Studio.compose(
        Asobi.ellipse(22.0, 22.0).colored(coat[:body]).move(right: 1.0, down: -11.5),
        Asobi.ellipse(12.5, 15.0).colored(coat[:belly]).move(right: 6.0, down: -10.0),
        Asobi.ellipse(6.5, 4.0).colored(coat[:shade]).move(right: -3.5, down: -1.8),
        Asobi.ellipse(6.8, 4.2).colored(coat[:body]).move(right: 6.5, down: -1.8)
      )

      arm_angle = -10.0 - arm_lift * 62.0
      arm = Asobi.ellipse(10.5, 4.8).colored(coat[:body])
              .rotate(arm_angle)
              .move(right: 10.0 + arm_reach * 6.5, down: -13.5 - arm_lift * 7.5)

      head = Studio.compose(
        Asobi.ellipse(22.0, 19.0).colored(coat[:body]).move(right: 4.5, down: -29.0),
        Asobi.ellipse(9.0, 7.0).colored(coat[:belly]).opacity(0.65).move(right: 10.5, down: -26.0)
      )

      face = if glasses
               # Sleek cool sunglasses nudged cleanly over the eyes (clear of nose).
               bar = Geom.world_path([[-1.5, -31.8], [15.2, -31.8]], smooth: false, closed: false)
                       .outlined(INK, width: 1.9)
               lens_l = Asobi.rect(8.6, 5.6).colored(INK).move(right: 3.0, down: -30.5)
               lens_r = Asobi.rect(8.6, 5.6).colored(INK).move(right: 12.0, down: -30.5)
               glint_l = Geom.world_path([[0.9, -28.8], [3.8, -32.3]], smooth: false, closed: false)
                           .outlined(CATCHLIGHT, width: 1.2).opacity(0.85)
               glint_r = Geom.world_path([[9.9, -28.8], [12.8, -32.3]], smooth: false, closed: false)
                           .outlined(CATCHLIGHT, width: 1.2).opacity(0.85)
               smirk = Geom.world_path([[6.5, -23.0], [10.5, -22.2], [13.2, -23.8]],
                                       smooth: true, closed: false).outlined(INK, width: 1.4)
               Studio.compose(bar, lens_l, lens_r, glint_l, glint_r, smirk)
             else
               eye_l = render_eye(1.5, -29.5, blink:, size: 4.0, height: 4.8,
                                              surprise: mood == :excited, happy: mood == :happy)
               eye_r = render_eye(11.0, -29.5, blink:, size: 4.0, height: 4.8,
                                               surprise: mood == :excited, happy: mood == :happy)
               blush = Asobi.ellipse(5.0, 3.0).colored(BLUSH).opacity(0.55).move(right: 13.0, down: -24.5)
               nose = Asobi.circle(1.7).colored(INK).move(right: 14.2, down: -27.2)
               smile = Geom.world_path([[8.0, -23.8], [10.8, -22.4], [12.8, -24.0]],
                                       smooth: true, closed: false).outlined(INK, width: 1.2)
               Studio.compose(blush, eye_l, eye_r, nose, smile)
             end

      sq = Studio.compose(tail, ear_l, ear_r, body, arm, head, face)
             .scale(width: scale * sx * dir, height: scale * sy)
             .rotate(rot)
             .move(right: x, down: y)

      return sq unless shadow

      shadow_art = contact_shadow(rx: 15.0 * scale * sx, ry: 4.0 * scale, x:, y: y + 1.5, opacity: 0.25)
      shadow_art + sq
    end

    # --- Retro Pastel Boom Box -----------------------------------------------

    # Grounded at local y = 0, centered at x = 0.
    def render_boombox(x:, y:, scale: 1.0, beat: 0.0, press: 0.0, reel_phase: 0.0, shadow: true)
      bump = 1.0 + beat * 0.045
      cone_scale = 1.0 + beat * 0.14
      play_y = -43.5 + press * 3.8

      antenna = Geom.world_path([[20.0, -40.0], [34.0, -61.0]], smooth: false, closed: false)
                  .outlined(INK, width: 2.0) +
                Asobi.circle(2.6).colored(BLUSH).move(right: 34.0, down: -61.0)

      handle = Geom.world_path(
        [[-20.0, -39.0], [-20.0, -51.0], [20.0, -51.0], [20.0, -39.0]],
        smooth: false, closed: false
      ).outlined("#6c7b5d", width: 4.2)

      # Top buttons (coral Play button sits on the right side for clear squirrel press!).
      stop_btn = Asobi.rect(8.0, 4.5).colored("#dce6c6").move(right: -14.0, down: -42.5)
      skip_btn = Asobi.rect(8.0, 4.5).colored("#ffd166").move(right: -3.0, down: -42.5)
      play_btn = Asobi.rect(11.0, 6.0).colored(BLUSH).move(right: 11.0, down: play_y)

      shell = Studio.compose(
        Asobi.rect(74.0, 42.0).colored(BULB_LIGHT).move(right: 0.0, down: -21.0),
        Asobi.rect(74.0, 29.0).colored(STALK_SAGE).opacity(0.45).move(right: 0.0, down: -19.0),
        Asobi.rect(74.0, 4.0).colored(LEAF_MID).opacity(0.55).move(right: 0.0, down: -38.0),
        Asobi.rect(68.0, 5.0).colored("#e8e0cc").move(right: 0.0, down: -2.5)
      )

      # Dual speakers pulsing with the beat.
      speaker = lambda do |cx|
        Studio.compose(
          Asobi.circle(12.2).colored(INK),
          Asobi.circle(9.2 * cone_scale).colored("#464963"),
          Asobi.circle(4.2 * cone_scale).colored("#2b2d42"),
          Asobi.circle(1.8).colored(CATCHLIGHT).opacity(0.65).move(right: -2.2, down: -2.2)
        ).move(right: cx, down: -19.5)
      end

      # Central cassette window with spinning mini reels.
      reel_offset = Geom.polar_point(2.2, reel_phase * 360.0)
      deck = Studio.compose(
        Asobi.rect(18.0, 14.0).colored(INK).move(right: 0.0, down: -20.5),
        Asobi.rect(14.0, 9.0).colored("#f7ead7").move(right: 0.0, down: -20.5),
        Asobi.circle(2.5).colored(INK).move(right: -3.5, down: -20.5),
        Asobi.circle(2.5).colored(INK).move(right: 3.5, down: -20.5),
        Asobi.circle(0.9).colored(CATCHLIGHT).move(right: -3.5 + reel_offset[0] * 0.45,
                                                   down: -20.5 + reel_offset[1] * 0.45),
        Asobi.circle(0.9).colored(CATCHLIGHT).move(right: 3.5 + reel_offset[0] * 0.45,
                                                   down: -20.5 + reel_offset[1] * 0.45),
        Asobi.rect(10.0, 2.2).colored(BLUSH).opacity(0.9).move(right: 0.0, down: -11.5)
      )

      box = Studio.compose(antenna, handle, play_btn, stop_btn, skip_btn, shell,
                           speaker.call(-22.0), speaker.call(22.0), deck)
              .scale(width: scale * bump, height: scale * (1.0 - beat * 0.02))
              .move(right: x, down: y)

      return box unless shadow

      shadow_art = contact_shadow(rx: 43.0 * scale, ry: 7.5 * scale, x:, y: y + 2.0, opacity: 0.36)
      shadow_art + box
    end

    # --- Props & Comic FX ----------------------------------------------------

    def render_acorn(x:, y:, scale: 1.0, rot: 0.0)
      nut = Asobi.ellipse(13.0, 14.0).colored(ACORN_NUT).move(down: 2.0)
      shine = Asobi.ellipse(4.0, 6.2).colored(ACORN_LIGHT).opacity(0.75).rotate(-18.0).move(right: -3.2, down: 0.2)
      cap = Asobi.ellipse(15.2, 8.2).colored(ACORN_CAP).move(down: -4.2)
      stem = Geom.world_path([[0.0, -7.8], [1.8, -12.0]], smooth: false, closed: false).outlined(ACORN_CAP, width: 2.0)
      Studio.compose(nut, shine, cap, stem).scale(scale).rotate(rot).move(right: x, down: y)
    end

    def render_exclamation(x:, y:, scale: 1.0, color: "#ff758f", opacity: 1.0)
      return Asobi.nothing if opacity <= 0.01

      bar = Asobi.rect(3.4, 9.0).colored(color).move(down: -3.0)
      dot = Asobi.circle(1.9).colored(color).move(down: 4.5)
      (bar + dot).scale(scale).opacity(opacity).move(right: x, down: y)
    end

    def render_question_mark(x:, y:, scale: 1.0, color: "#e09f3e", opacity: 1.0)
      return Asobi.nothing if opacity <= 0.01

      hook = Geom.world_path(
        [[-3.6, -4.5], [-3.2, -7.8], [0.2, -9.0], [3.6, -7.4], [3.4, -3.8], [0.2, -1.6], [0.0, 1.2]],
        smooth: true, closed: false
      ).outlined(color, width: 2.4)
      dot = Asobi.circle(1.8).colored(color).move(down: 5.0)
      (hook + dot).scale(scale).opacity(opacity).move(right: x, down: y)
    end

    # Pure pantomime radiating comic shout arcs shooting leftward from the bunny.
    def render_shout_lines(x:, y:, progress: 0.5, opacity: 1.0)
      return Asobi.nothing if opacity <= 0.01

      arcs = [0.0, 0.28, 0.56].map do |offset|
        p = Ease.clamp(progress * 1.3 - offset, 0.0, 1.0)
        next Asobi.nothing if p <= 0.02

        r = 12.0 + p * 36.0
        pts = Geom.arc_points(r * 0.85, r * 0.72, center: [0.0, 0.0], start_deg: 140.0, end_deg: 220.0, steps: 12)
        Geom.world_path(pts, smooth: true, closed: false)
          .outlined(offset.zero? ? "#ff758f" : "#f4a261", width: 2.4 - offset * 1.2)
          .opacity(opacity * (1.0 - p * 0.55))
      end.sum(Asobi.nothing)

      # Two crisp little radiating accent ticks pointing outside the outermost curve.
      tick_x = -40.0 - progress * 28.0
      tick_len = 8.0 + progress * 8.0
      tick_a = Geom.world_path([[tick_x, -12.0], [tick_x - tick_len, -19.0]],
                               smooth: false, closed: false).outlined("#ff758f", width: 2.2)
      tick_b = Geom.world_path([[tick_x, 12.0], [tick_x - tick_len, 19.0]],
                               smooth: false, closed: false).outlined("#f4a261", width: 2.2)

      (arcs + tick_a.opacity(opacity * 0.85) + tick_b.opacity(opacity * 0.85)).move(right: x, down: y)
    end

    def render_thought_acorn(x:, y:, scale: 1.0, opacity: 1.0)
      return Asobi.nothing if opacity <= 0.01

      bubble = Studio.compose(
        Asobi.circle(11.0).colored("#fffdf8"),
        Asobi.circle(3.0).colored("#fffdf8").move(right: -6.0, down: 11.5),
        Asobi.circle(1.8).colored("#fffdf8").move(right: -9.0, down: 15.8),
        render_acorn(x: 0.0, y: 1.0, scale: 0.65)
      )
      bubble.scale(scale).opacity(opacity).move(right: x, down: y)
    end

    def render_music_note(x:, y:, color:, scale: 1.0, double: false, rot: 0.0, opacity: 1.0)
      return Asobi.nothing if opacity <= 0.01

      art = if double
              Studio.compose(
                Asobi.ellipse(5.8, 4.4).colored(color).rotate(-18.0).move(right: -4.5, down: 5.0),
                Asobi.ellipse(5.8, 4.4).colored(color).rotate(-18.0).move(right: 4.5, down: 3.5),
                Geom.world_path([[-2.2, 4.5], [-2.2, -7.5], [6.8, -9.0], [6.8, 3.0]],
                                smooth: false, closed: false).outlined(color, width: 2.0),
                Geom.world_path([[-2.2, -4.5], [6.8, -6.0]], smooth: false, closed: false).outlined(color, width: 1.8)
              )
            else
              Studio.compose(
                Asobi.ellipse(6.2, 4.6).colored(color).rotate(-18.0).move(right: -1.5, down: 4.5),
                Geom.world_path([[1.0, 4.0], [1.0, -7.5], [5.8, -5.0]],
                                smooth: true, closed: false).outlined(color, width: 2.0)
              )
            end
      art.scale(scale).rotate(rot).opacity(opacity).move(right: x, down: y)
    end

    def render_sound_ring(x:, y:, radius:, color: BLUSH, opacity: 0.5)
      return Asobi.nothing if opacity <= 0.01 || radius <= 2.0

      Asobi.circle(radius).outlined(color, width: 2.2).opacity(opacity).move(right: x, down: y)
    end

    def render_sparkle(x:, y:, r: 6.0, color: SUN_GOLD, opacity: 1.0)
      return Asobi.nothing if opacity <= 0.01

      pts = (0...8).map do |i|
        rad = i.even? ? r : r * 0.34
        Geom.polar_point(rad, i * 45.0)
      end
      Geom.world_path(pts, smooth: false, closed: true).colored(color).opacity(opacity).move(right: x, down: y)
    end

    # Deterministic 14-squirrel identity & canonical positions keyed consistently
    # by index 0..13 across S2 (swarm), S3 (heist), S4 (rescue), and S6 (party).
    def swarm_roster
      @swarm_roster ||= [
        { id: 0,  coat: 0, x_swarm: -214.0, y: 50.0,  scale: 0.56, facing: :right, phase: 0.04 },
        { id: 1,  coat: 1, x_swarm: -178.0, y: 42.0,  scale: 0.54, facing: :right, phase: 0.12 },
        { id: 2,  coat: 2, x_swarm: -140.0, y: 48.0,  scale: 0.58, facing: :right, phase: 0.21 },
        { id: 3,  coat: 3, x_swarm: -100.0, y: 42.0,  scale: 0.54, facing: :right, phase: 0.29 },
        { id: 4,  coat: 0, x_swarm: -212.0, y: 78.0,  scale: 0.66, facing: :right, phase: 0.37 },
        { id: 5,  coat: 2, x_swarm: -170.0, y: 74.0,  scale: 0.68, facing: :right, phase: 0.44 },
        { id: 6,  coat: 1, x_swarm: -126.0, y: 72.0,  scale: 0.64, facing: :right, phase: 0.51 },
        { id: 7,  coat: 3, x_swarm: -194.0, y: 102.0, scale: 0.72, facing: :right, phase: 0.59 },
        { id: 8,  coat: 0, x_swarm: -148.0, y: 104.0, scale: 0.70, facing: :right, phase: 0.66 },
        { id: 9,  coat: 2, x_swarm: -98.0,  y: 96.0,  scale: 0.68, facing: :right, phase: 0.73 },
        { id: 10, coat: 1, x_swarm: 104.0,  y: 44.0,  scale: 0.56, facing: :left,  phase: 0.16 },
        { id: 11, coat: 3, x_swarm: 146.0,  y: 50.0,  scale: 0.58, facing: :left,  phase: 0.34 },
        { id: 12, coat: 0, x_swarm: 186.0,  y: 46.0,  scale: 0.56, facing: :left,  phase: 0.52 },
        { id: 13, coat: 2, x_swarm: 162.0,  y: 84.0,  scale: 0.66, facing: :left,  phase: 0.68 }
      ].freeze
    end

    # Heist offsets relative to leek_x, keyed 0..13 matching swarm_roster.
    HEIST_OFFSETS = [
      { id: 0,  dx: -82.0, y: 60.0,  scale: 0.58, facing: :right, layer: :back,  phase: 0.20 },
      { id: 1,  dx: -52.0, y: 66.0,  scale: 0.62, facing: :right, layer: :back,  phase: 0.10 },
      { id: 2,  dx: -18.0, y: 64.0,  scale: 0.60, facing: :right, layer: :back,  phase: 0.30 },
      { id: 3,  dx: 20.0,  y: 65.0,  scale: 0.62, facing: :left,  layer: :back,  phase: 0.50 },
      { id: 4,  dx: -88.0, y: 92.0,  scale: 0.66, facing: :right, layer: :front, phase: 0.15 },
      { id: 5,  dx: -56.0, y: 84.0,  scale: 0.70, facing: :right, layer: :front, phase: 0.00 },
      { id: 6,  dx: -30.0, y: 92.0,  scale: 0.72, facing: :right, layer: :front, phase: 0.25 },
      { id: 7,  dx: -44.0, y: 108.0, scale: 0.74, facing: :right, layer: :front, phase: 0.60 },
      { id: 8,  dx: 2.0,   y: 110.0, scale: 0.74, facing: :left,  layer: :front, phase: 0.40 },
      { id: 9,  dx: 48.0,  y: 106.0, scale: 0.72, facing: :left,  layer: :front, phase: 0.85 },
      { id: 10, dx: 54.0,  y: 67.0,  scale: 0.60, facing: :left,  layer: :back,  phase: 0.70 },
      { id: 11, dx: 82.0,  y: 62.0,  scale: 0.58, facing: :left,  layer: :back,  phase: 0.40 },
      { id: 12, dx: 56.0,  y: 84.0,  scale: 0.70, facing: :left,  layer: :front, phase: 0.75 },
      { id: 13, dx: 30.0,  y: 92.0,  scale: 0.72, facing: :left,  layer: :front, phase: 0.50 }
    ].freeze

    # Party dance spots keyed 0..13 matching swarm_roster (clean separation).
    PARTY_SPOTS = [
      { id: 0,  x: -186.0, y: 46.0,  scale: 0.58, facing: :right, layer: :back,  phase: 0.00 },
      { id: 1,  x: -152.0, y: 42.0,  scale: 0.56, facing: :right, layer: :back,  phase: 0.20 },
      { id: 2,  x: -116.0, y: 48.0,  scale: 0.60, facing: :right, layer: :back,  phase: 0.40 },
      { id: 3,  x: -44.0,  y: 44.0,  scale: 0.54, facing: :right, layer: :back,  phase: 0.60 },
      { id: 4,  x: -214.0, y: 82.0,  scale: 0.66, facing: :right, layer: :front, phase: 0.15 },
      { id: 5,  x: -170.0, y: 100.0, scale: 0.70, facing: :right, layer: :front, phase: 0.45 },
      { id: 6,  x: -124.0, y: 88.0,  scale: 0.66, facing: :right, layer: :front, phase: 0.75 },
      { id: 7,  x: 142.0,  y: 90.0,  scale: 0.66, facing: :left,  layer: :front, phase: 0.25 },
      { id: 8,  x: 184.0,  y: 102.0, scale: 0.70, facing: :left,  layer: :front, phase: 0.55 },
      { id: 9,  x: 218.0,  y: 80.0,  scale: 0.64, facing: :left,  layer: :front, phase: 0.85 },
      { id: 10, x: 52.0,   y: 44.0,  scale: 0.54, facing: :left,  layer: :back,  phase: 0.10 },
      { id: 11, x: 88.0,   y: 48.0,  scale: 0.58, facing: :left,  layer: :back,  phase: 0.30 },
      { id: 12, x: 142.0,  y: 44.0,  scale: 0.56, facing: :left,  layer: :back,  phase: 0.50 },
      { id: 13, x: 178.0,  y: 48.0,  scale: 0.60, facing: :left,  layer: :back,  phase: 0.70 }
    ].freeze

    # Offscreen parked squirrel state (matching facing side).
    def offscreen_squirrels(alpha: 1.0, party_sides: false)
      swarm_roster.map do |sq|
        facing = party_sides ? PARTY_SPOTS[sq[:id]][:facing] : sq[:facing]
        layer = if party_sides
                  PARTY_SPOTS[sq[:id]][:layer]
                else
                  (sq[:y] < 60.0 ? :back : :front)
                end
        target_y = party_sides ? PARTY_SPOTS[sq[:id]][:y] : sq[:y]
        target_scale = party_sides ? PARTY_SPOTS[sq[:id]][:scale] : sq[:scale]
        {
          id: sq[:id], coat: sq[:coat],
          x: facing == :right ? -268.0 : 268.0,
          y: target_y, scale: target_scale, facing:,
          rot: 0.0, tail_wag: 0.0, arm_lift: 0.0, arm_reach: 0.0,
          mood: :excited, alpha:, layer:
        }
      end
    end

    def heist_squirrels_at(leek_x, arm_lift: 0.72, arm_reach: 0.55, tail_wag_amp: 0.0, t: 0.0, bob_amp: 0.0)
      HEIST_OFFSETS.map do |o|
        sq = swarm_roster[o[:id]]
        heave = Math.sin(t * 7.0 * Ease::TAU + o[:phase] * Ease::TAU)
        bob = heave.abs * bob_amp
        {
          id: o[:id], coat: sq[:coat],
          x: leek_x + o[:dx], y: o[:y] - bob,
          scale: o[:scale], facing: o[:facing],
          rot: 0.0, tail_wag: heave * tail_wag_amp,
          arm_lift: arm_lift + heave * (bob_amp.positive? ? 0.20 : 0.0),
          arm_reach:, mood: :excited, alpha: 1.0, layer: o[:layer]
        }
      end
    end

    def swarm_squirrels_at(alpha: 1.0, arm_lift: 0.35, tail_wag: 0.0)
      swarm_roster.map do |sq|
        {
          id: sq[:id], coat: sq[:coat],
          x: sq[:x_swarm], y: sq[:y],
          scale: sq[:scale], facing: sq[:facing],
          rot: 0.0, tail_wag:, arm_lift:, arm_reach: 0.0,
          mood: :excited, alpha:, layer: sq[:y] < 60.0 ? :back : :front
        }
      end
    end

    def party_squirrels_at(alpha: 1.0, arm_lift: 0.45, tail_wag: 0.0, rot: 0.0)
      PARTY_SPOTS.map do |p|
        sq = swarm_roster[p[:id]]
        {
          id: p[:id], coat: sq[:coat],
          x: p[:x], y: p[:y], scale: p[:scale], facing: p[:facing],
          rot:, tail_wag:, arm_lift:, arm_reach: 0.0,
          mood: :happy, alpha:, layer: p[:layer]
        }
      end
    end

    # Canonical world state hash shared by all scenes and MeadowBridge transitions.
    def default_state
      {
        sky:          BG_MORNING,
        meadow_alpha: 1.0,
        drift:        0.0,
        sun_alpha:    0.35,
        sun_x:        162.0,
        sun_y:        -82.0,
        fade_black:   0.0,
        leek:         {
          x: -38.0, y: 76.0, scale: 0.50, rot: 0.0,
          sx: 1.0, sy: 1.0, mood: :calm, shadow: true,
          sway_l: 0.0, sway_c: 0.0, sway_r: 0.0, blink: 0.0,
          face_dx: 0.0, face_dy: 0.0, alpha: 1.0
        },
        bunny:        {
          x: 46.0, y: 78.0, scale: 0.72, facing: :left,
          rot: 0.0, sx: 1.0, sy: 1.0, ear_perk: 0.0,
          arm_pose: 0.0, mood: :calm, blink: 0.0, alpha: 1.0
        },
        boombox:      {
          x: 258.0, y: 82.0, scale: 0.94, beat: 0.0,
          press: 0.0, reel_phase: 0.0, alpha: 0.0
        },
        cool_sq:      {
          x: 304.0, y: 82.0, scale: 0.68, facing: :left,
          rot: 0.0, tail_wag: 0.0, arm_lift: 0.25, arm_reach: 0.85,
          shadow: true, alpha: 0.0
        },
        squirrels:    offscreen_squirrels(alpha: 0.0)
      }
    end

    def deep_merge_state(base, overrides = {})
      merged = base.dup
      overrides.each do |k, v|
        merged[k] = if v.is_a?(Hash) && merged[k].is_a?(Hash)
                      merged[k].merge(v)
                    else
                      v
                    end
      end
      merged
    end

    def interpolate_hash(ha, hb, u)
      result = {}
      ha.each do |k, va|
        vb = hb[k]
        result[k] = if k == :rot
                      Ease.lerp_angle(va, vb, u)
                    elsif va.is_a?(Numeric) && vb.is_a?(Numeric)
                      Ease.lerp(va, vb, u)
                    else
                      u < 0.5 ? va : vb
                    end
      end
      result
    end

    # Smoothly interpolates two complete canonical world states with zero jumps.
    def interpolate_state(state_a, state_b, u, bunny_hop: false, leek_hop: false, squirrel_dash: false,
                          fade_non_leek: false)
      e = Ease.apply(:in_out_cubic, u)
      hop_arc = Math.sin(u * Math::PI)
      cast_alpha_scale = fade_non_leek ? (1.0 - Ease.apply(:out_cubic, Ease.clamp(u * 1.45, 0.0, 1.0))) : 1.0

      leek = interpolate_hash(state_a[:leek], state_b[:leek], e)
      leek[:y] -= hop_arc * 10.0 if leek_hop

      bunny = interpolate_hash(state_a[:bunny], state_b[:bunny], e)
      bunny[:y] -= Math.sin(u * 2.0 * Math::PI).abs * 14.0 if bunny_hop
      bunny[:alpha] *= cast_alpha_scale

      boombox = interpolate_hash(state_a[:boombox], state_b[:boombox], e)
      boombox[:alpha] *= cast_alpha_scale

      cool_sq = interpolate_hash(state_a[:cool_sq], state_b[:cool_sq], e)
      cool_sq[:alpha] *= cast_alpha_scale

      squirrels = state_a[:squirrels].zip(state_b[:squirrels]).map do |sa, sb|
        sq = interpolate_hash(sa, sb, e)
        sq[:y] -= Math.sin(u * 2.0 * Math::PI + sa[:id] * 0.45).abs * 8.0 if squirrel_dash
        sq[:alpha] *= cast_alpha_scale
        sq
      end

      meadow_a = state_a[:meadow_alpha]
      meadow_b = state_b[:meadow_alpha]
      meadow_alpha = Ease.lerp(meadow_a, meadow_b, e)

      {
        sky:          Color.lerp(state_a[:sky], state_b[:sky], e, space: :oklab),
        meadow_alpha:,
        drift:        Ease.lerp(state_a[:drift], state_b[:drift], u),
        sun_alpha:    Ease.lerp(state_a[:sun_alpha], state_b[:sun_alpha], e),
        sun_x:        Ease.lerp(state_a[:sun_x], state_b[:sun_x], e),
        sun_y:        Ease.lerp(state_a[:sun_y], state_b[:sun_y], e),
        fade_black:   Ease.lerp(state_a[:fade_black], state_b[:fade_black], u),
        leek:,
        bunny:,
        boombox:,
        cool_sq:,
        squirrels:
      }
    end

    # Renders a complete canonical world state in consistent z-order.
    def render_state(state, leek_parts:, extra_back: nil, extra_front: nil)
      sky_bg = Asobi.rect(500.0, 290.0).colored(state[:sky])
      meadow = if state[:meadow_alpha] > 0.005
                 render_meadow_backdrop(
                   sky_hex:   state[:sky],
                   drift:     state[:drift],
                   sun_alpha: state[:sun_alpha],
                   sun_x:     state[:sun_x],
                   sun_y:     state[:sun_y]
                 ).opacity(state[:meadow_alpha])
               else
                 Asobi.nothing
               end

      back_sq = state[:squirrels].select { |s| s[:layer] == :back && s[:alpha] > 0.01 }.map do |s|
        render_squirrel_from_hash(s)
      end.sum(Asobi.nothing)

      front_sq = state[:squirrels].select { |s| s[:layer] != :back && s[:alpha] > 0.01 }.map do |s|
        render_squirrel_from_hash(s)
      end.sum(Asobi.nothing)

      ls = state[:leek]
      leek = if ls[:alpha] > 0.01
               render_leek(
                 leek_parts,
                 x: ls[:x], y: ls[:y], scale: ls[:scale], rot: ls[:rot],
                 sx: ls[:sx], sy: ls[:sy], blink: ls[:blink], mood: ls[:mood],
                 sway_l: ls[:sway_l], sway_c: ls[:sway_c], sway_r: ls[:sway_r],
                 face_dx: ls[:face_dx], face_dy: ls[:face_dy], shadow: ls[:shadow]
               ).opacity(ls[:alpha])
             else
               Asobi.nothing
             end

      bs = state[:boombox]
      boombox = if bs[:alpha] > 0.01
                  render_boombox(
                    x: bs[:x], y: bs[:y], scale: bs[:scale],
                    beat: bs[:beat], press: bs[:press], reel_phase: bs[:reel_phase]
                  ).opacity(bs[:alpha])
                else
                  Asobi.nothing
                end

      cs = state[:cool_sq]
      cool_sq = if cs[:alpha] > 0.01
                  render_squirrel(
                    x: cs[:x], y: cs[:y], scale: cs[:scale], facing: cs[:facing],
                    coat: COOL_COAT, rot: cs[:rot], glasses: true,
                    tail_wag: cs[:tail_wag], arm_lift: cs[:arm_lift],
                    arm_reach: cs[:arm_reach], shadow: cs[:shadow]
                  ).opacity(cs[:alpha])
                else
                  Asobi.nothing
                end

      bns = state[:bunny]
      bunny = if bns[:alpha] > 0.01
                render_bunny(
                  x: bns[:x], y: bns[:y], scale: bns[:scale], facing: bns[:facing],
                  rot: bns[:rot], sx: bns[:sx], sy: bns[:sy],
                  ear_perk: bns[:ear_perk], arm_pose: bns[:arm_pose],
                  mood: bns[:mood], blink: bns[:blink]
                ).opacity(bns[:alpha])
              else
                Asobi.nothing
              end

      Studio.compose(
        sky_bg,
        meadow,
        extra_back || Asobi.nothing,
        back_sq,
        leek,
        boombox,
        cool_sq,
        bunny,
        front_sq,
        extra_front || Asobi.nothing,
        fade_veil(state[:fade_black])
      )
    end

    def render_squirrel_from_hash(sq)
      render_squirrel(
        x: sq[:x], y: sq[:y], scale: sq[:scale], facing: sq[:facing],
        coat: SQUIRREL_COATS[sq[:coat]], rot: sq[:rot],
        tail_wag: sq[:tail_wag], mood: sq[:mood],
        arm_lift: sq[:arm_lift], arm_reach: sq[:arm_reach]
      ).opacity(sq[:alpha])
    end
  end
end
