# frozen_string_literal: true

require_relative "../../lib/studio"

# 113 Voxel Garden Leek — Locked 24-degree orthographic raised-bed diorama
# A chunky voxel kawaii leek inspired by 19-kawaii-blinking-leek and 20-kawaii-leek-hi-liz
# with gentle material-tinted outlines, warm stationery paper, a blooming companion sprout,
# a tiny mossy toadstool, warm ambient sun-motes, and floating extruded pixel hearts
# across a seamless 10-second loop.

SEED         = 11_301
LOOP_SECONDS = 10.0
TAU          = Studio::Ease::TAU

# Palette (direct hex continuity with 19-kawaii-blinking-leek & 20-kawaii-leek-hi-liz)
BG_PAPER       = Studio::Palettes.bg(:paper)
SHADOW_OUTER   = "#dfd6c3"
SHADOW_INNER   = "#cfc4ae"
INK            = "#2b2d42"
TINT_TARGET    = "#3b3230"
SPARKLE_STROKE = "#d4a83b"

CEDAR_PLANK    = { top: "#d49b6a", lit: "#b87d4e", shade: "#8c5a34" }.freeze
CEDAR_POST     = { top: "#9c6840", lit: "#784d2c", shade: "#57361e" }.freeze
CEDAR_SEAM     = "#7a4e2e"
CEDAR_PEG      = "#57361e"
SOIL_TONES     = [
  { top: "#6e503c", lit: "#543c2d", shade: "#3b281e" }.freeze,
  { top: "#654937", lit: "#4d3729", shade: "#36241b" }.freeze,
  { top: "#775641", lit: "#5c4231", shade: "#402c20" }.freeze
].freeze
SOIL_AO        = "#2a1d16"
PEBBLE_A       = { top: "#b9b2a4", lit: "#968f82", shade: "#736c61" }.freeze
PEBBLE_B       = { top: "#cac3b6", lit: "#a59e91", shade: "#7f796e" }.freeze
MOSS_A         = { top: "#8ba878", lit: "#688557", shade: "#4a633d" }.freeze
MOSS_B         = { top: "#9ab586", lit: "#749263", shade: "#526b44" }.freeze
TOADSTOOL_RED  = { top: "#eb6767", lit: "#d94f54", shade: "#a6333c" }.freeze
TOADSTOOL_SPOT = "#fffdf8"

BULB_CREAM     = { top: "#fffdf8", lit: "#f7f4ea", shade: "#e0d6be" }.freeze
SHEATH_PALE    = { top: "#ecf3dc", lit: "#dce6c6", shade: "#becba5" }.freeze
STALK_SAGE     = { top: "#b9c7a1", lit: "#a3b18a", shade: "#7e8e67" }.freeze
COLLAR_CREASE  = "#6e8260"
LEAF_FRESH     = { top: "#97b689", lit: "#7fa074", shade: "#5c7a53" }.freeze
LEAF_MID       = { top: "#70986d", lit: "#588157", shade: "#3a5a40" }.freeze
LEAF_DEEP      = { top: "#658c61", lit: "#4d744d", shade: "#355538" }.freeze

CATCHLIGHT     = "#ffffff"
BLUSH          = "#ffb3c1"
MOUTH_DEEP     = "#3d2638"
TONGUE_PINK    = "#ff8fa3"

STEM_GREEN     = { top: "#8bb07d", lit: "#688e5e", shade: "#46663f" }.freeze
BUD_GREEN      = { top: "#cfe0b4", lit: "#a6c484", shade: "#7a985c" }.freeze
PETAL_PINK     = { top: "#ffe4ec", lit: "#ffd6e0", shade: "#e6b0bf" }.freeze
PETAL_PEACH    = { top: "#ffe2e8", lit: "#ffcad4", shade: "#de9eab" }.freeze
FLOWER_GOLD    = { top: "#fff3b0", lit: "#ffe27a", shade: "#d9b041" }.freeze

HEART_MAIN     = { top: "#ffa6b8", lit: "#ff6b8a", shade: "#cf4a68" }.freeze
HEART_SOFT     = { top: "#ffc4d0", lit: "#ff8fa3", shade: "#d9677e" }.freeze
HEART_CORAL    = { top: "#ffd4dc", lit: "#ffb3c1", shade: "#d98898" }.freeze

SPARKLE_GOLD   = "#ffe27a"
SPARKLE_CREAM  = "#fff8dc"

# Locked non-rotating 24-degree orthographic 3/4 view (closer gallery hero framing).
CAMERA = Studio::Voxel.camera(pitch: 24.0, yaw: 35.0, scale: 21.5, origin: [0.0, 72.0])

# Raised-bed geometry constants (`BED_PLANK_THK = 0.66` seats inner plank faces right at `±2.67` against soil).
BED_POST_OFF  = 3.0
BED_PLANK_LEN = 5.31
BED_PLANK_THK = 0.66
BED_PLANK_H   = 1.44

# Character anchors (strictly above max soil height 1.06, separated along camera X).
LEEK_X = -0.95
LEEK_Y = 1.07
LEEK_Z = -0.10

SPROUT_X = 1.85
SPROUT_Y = 1.07
SPROUT_Z = -0.45

# Chunky extruded ASCII heart pattern (`plane: :xy`).
HEART_ROWS = [
  " XX XX ",
  "XXXXXXX",
  " XXXXX ",
  "  XXX  ",
  "   X   "
].freeze

# Builds the static raised cedar garden bed, pegs, soil tiles, AO tinting, moss, pebbles, toadstool, and shadows.
module GardenBedBuilder
  module_function

  def build(seed:)
    rng = ::Random.new(seed)
    scene = Studio::Voxel.scene(
      stroke: :tinted,
      stroke_width: 0.55,
      occlusion_color: SOIL_AO,
      tint_amount: 0.26,
      tint_target: TINT_TARGET
    )

    add_ground_shadows(scene)
    add_cedar_frame(scene)
    add_soil_grid(scene, rng)
    add_moss_and_pebbles(scene)
    add_toadstool(scene)

    scene
  end

  def add_ground_shadows(scene)
    scene.ground_shadow(
      0.0, 0.0, width: 6.72, depth: 6.72, ground_y: -0.02,
      color: SHADOW_OUTER, opacity: 0.62, spread: 0.42, sort_bias: -60.0
    )
    scene.ground_shadow(
      0.0, 0.0, width: 6.60, depth: 6.60, ground_y: -0.01,
      color: SHADOW_INNER, opacity: 0.48, spread: 0.08, sort_bias: -50.0
    )
  end

  def add_cedar_frame(scene)
    # Four slightly taller corner posts (`inner edge = ±2.66`).
    [-BED_POST_OFF, BED_POST_OFF].each do |px|
      [-BED_POST_OFF, BED_POST_OFF].each do |pz|
        scene.pillar(px, 0.0, pz, height: 1.72, size: 0.68, color: CEDAR_POST, stroke_width: 0.60)
      end
    end

    # Recessed cedar pegs on visible outer faces of the corner posts.
    add_post_pegs(scene, -BED_POST_OFF, BED_POST_OFF, %i[front])
    add_post_pegs(scene, BED_POST_OFF, BED_POST_OFF, %i[front right])
    add_post_pegs(scene, BED_POST_OFF, -BED_POST_OFF, %i[right])

    # Four non-overlapping side planks between the corner posts.
    scene.slab(0.0, 0.0, BED_POST_OFF, width: BED_PLANK_LEN, depth: BED_PLANK_THK, height: BED_PLANK_H,
               color: CEDAR_PLANK, stroke_width: 0.60)
    scene.slab(0.0, 0.0, -BED_POST_OFF, width: BED_PLANK_LEN, depth: BED_PLANK_THK, height: BED_PLANK_H,
               color: CEDAR_PLANK, stroke_width: 0.60)
    scene.slab(-BED_POST_OFF, 0.0, 0.0, width: BED_PLANK_THK, depth: BED_PLANK_LEN, height: BED_PLANK_H,
               color: CEDAR_PLANK, stroke_width: 0.60)
    scene.slab(BED_POST_OFF, 0.0, 0.0, width: BED_PLANK_THK, depth: BED_PLANK_LEN, height: BED_PLANK_H,
               color: CEDAR_PLANK, stroke_width: 0.60)

    # Subtle horizontal wood-plank join decals on visible outer cedar faces.
    scene.box_decal(0.0, 0.0, BED_POST_OFF, width: BED_PLANK_LEN, height: BED_PLANK_H, depth: BED_PLANK_THK,
                    face: :front, center_u: 0.0, center_v: 0.0, span_u: 0.96, span_v: 0.045,
                    color: CEDAR_SEAM, anchor: :bottom, offset: 0.015, opacity: 0.62)
    scene.box_decal(BED_POST_OFF, 0.0, 0.0, width: BED_PLANK_THK, height: BED_PLANK_H, depth: BED_PLANK_LEN,
                    face: :right, center_u: 0.0, center_v: 0.0, span_u: 0.96, span_v: 0.045,
                    color: CEDAR_SEAM, anchor: :bottom, offset: 0.015, opacity: 0.62)
  end

  def add_post_pegs(scene, pos_x, pos_z, faces)
    faces.each do |face|
      [0.14, -0.22].each do |peg_v|
        scene.box_decal(pos_x, 0.0, pos_z, width: 0.68, height: 1.72, depth: 0.68,
                        face:, center_u: 0.0, center_v: peg_v, span_u: 0.22, span_v: 0.075,
                        color: CEDAR_PEG, anchor: :bottom, offset: 0.015, opacity: 0.72)
      end
    end
  end

  def add_soil_grid(scene, rng)
    # `inner_span = 5.30` keeps all tiles inside `[-2.65, 2.65]`, strictly clear of corner posts (`±2.66`).
    inner_span = 5.30
    cells = 6
    pitch = inner_span / cells
    tile_size = pitch - 0.015

    cells.times do |ix|
      cells.times do |iz|
        cx = -inner_span * 0.5 + (ix + 0.5) * pitch
        cz = -inner_span * 0.5 + (iz + 0.5) * pitch
        tile_h = 1.00 + rng.rand(0.0..0.06)
        tone = SOIL_TONES[rng.rand(0...SOIL_TONES.length)]

        leek_dist = Math.hypot(cx - LEEK_X, cz - LEEK_Z)
        sprout_dist = Math.hypot(cx - SPROUT_X, cz - SPROUT_Z)
        ao = if leek_dist < 1.35
               0.42
             elsif leek_dist < 2.05
               0.24
             elsif sprout_dist < 0.85
               0.30
             end

        scene.slab(cx, 0.0, cz, width: tile_size, depth: tile_size, height: tile_h,
                   color: tone, occlusion: ao, stroke: :tinted, stroke_width: 0.35)
      end
    end
  end

  def add_moss_and_pebbles(scene)
    moss_patches = [
      [-2.15, 1.07, -2.12, 0.78, 0.15, 0.68, MOSS_A],
      [-2.32, 1.07, -1.54, 0.48, 0.12, 0.46, MOSS_B],
      [-1.55, 1.07, 2.02,  0.76, 0.14, 0.62, MOSS_A],
      [2.10,  1.07, -2.05, 0.68, 0.14, 0.60, MOSS_B],
      [1.88,  1.07, 1.98,  0.64, 0.12, 0.56, MOSS_A]
    ]
    moss_patches.each do |mx, my, mz, mw, mh, md, tone|
      scene.slab(mx, my, mz, width: mw, depth: md, height: mh, color: tone,
                 stroke: :tinted, stroke_width: 0.48)
    end

    pebbles = [
      [-2.20, 1.07, 1.38,  0.44, 0.22, 0.40, PEBBLE_A],
      [0.55,  1.07, 1.85,  0.50, 0.24, 0.42, PEBBLE_B],
      [0.75,  1.07, -2.10, 0.42, 0.20, 0.36, PEBBLE_A],
      [-0.25, 1.07, 2.12,  0.34, 0.17, 0.32, PEBBLE_B]
    ]
    pebbles.each do |px, py, pz, pw, ph, pd, tone|
      scene.slab(px, py, pz, width: pw, depth: pd, height: ph, color: tone,
                 stroke: :tinted, stroke_width: 0.48)
    end
  end

  def add_toadstool(scene)
    # Perched cleanly atop front-left moss patch (`y = 1.07 + 0.14 = 1.21`).
    scene.pillar(-1.55, 1.21, 2.02, height: 0.30, width: 0.22, depth: 0.22, color: BULB_CREAM, stroke_width: 0.44)
    scene.box(-1.55, 1.51, 2.02, width: 0.50, height: 0.24, depth: 0.50, color: TOADSTOOL_RED,
              anchor: :bottom, stroke_width: 0.48)
    scene.box_decal(-1.55, 1.51, 2.02, width: 0.50, height: 0.24, depth: 0.50,
                    face: :top, center_u: -0.18, center_v: 0.14, span_u: 0.22, span_v: 0.22,
                    color: TOADSTOOL_SPOT, anchor: :bottom, offset: 0.012)
    scene.box_decal(-1.55, 1.51, 2.02, width: 0.50, height: 0.24, depth: 0.50,
                    face: :top, center_u: 0.20, center_v: -0.16, span_u: 0.18, span_v: 0.18,
                    color: TOADSTOOL_SPOT, anchor: :bottom, offset: 0.012)
  end
end

# Faint deterministic warm sun-motes drifting lazily in the airy upper stationery margin.
class AmbientSunMotes
  def initialize(seed:)
    rng = ::Random.new(seed + 404)
    colors = ["#e8cf86", "#efe1b4"]
    @motes = [
      { x: -124.0, y: -116.0, size: 2.8, amp_x: 5.5, amp_y: 6.0, freq: 1, phase: rng.rand(0.0..TAU),
        base: 0.24, amp_o: 0.18, color: colors[0] },
      { x: 118.0,  y: -102.0, size: 2.4, amp_x: 4.5, amp_y: 5.0, freq: 2, phase: rng.rand(0.0..TAU),
        base: 0.22, amp_o: 0.20, color: colors[1] },
      { x: -96.0,  y: -62.0,  size: 2.2, amp_x: 4.0, amp_y: 4.5, freq: 1, phase: rng.rand(0.0..TAU),
        base: 0.20, amp_o: 0.16, color: colors[1] },
      { x: 128.0,  y: -58.0,  size: 3.0, amp_x: 5.0, amp_y: 5.5, freq: 1, phase: rng.rand(0.0..TAU),
        base: 0.25, amp_o: 0.18, color: colors[0] }
    ]
  end

  def render(t)
    @motes.map do |mote|
      ang = t * mote[:freq] * TAU + mote[:phase]
      mx = mote[:x] + Math.sin(ang) * mote[:amp_x]
      my = mote[:y] + Math.cos(ang) * mote[:amp_y]
      alpha = mote[:base] + mote[:amp_o] * (0.5 + 0.5 * Math.sin(ang))
      Asobi.square(mote[:size]).colored(mote[:color]).opacity(alpha).move(right: mx, down: my)
    end.reduce(Asobi.nothing, :+)
  end
end

# Renders the animated chunky voxel kawaii leek, skewed 3D face, collar crease, sprout, hearts, and sparkles.
module GardenActors
  Ease = Studio::Ease
  Geom = Studio::Geometry

  module_function

  def blink_amount(t)
    single = Ease.periodic_pulse(t, 0.18, 0.020, 0.024)
    dbl_a  = Ease.periodic_pulse(t, 0.36, 0.018, 0.022)
    dbl_b  = Ease.periodic_pulse(t, 0.405, 0.018, 0.022)
    happy  = Ease.periodic_pulse(t, 0.74, 0.020, 0.025)
    [single, dbl_a, dbl_b, happy].max
  end

  def populate(scene, t:, sec:, camera:)
    # Strictly non-negative seamless breathing envelope `[0.0, 1.0]` so stacked tiers never interpenetrate.
    breath_u = 0.5 - 0.5 * Math.cos(t * 3.0 * TAU)
    # Cheerful non-negative hop right as the second-half story beat launches.
    hop = Ease.window(
      sec, start_s: 4.95, in_s: 0.22, hold_s: 0.08, out_s: 0.42,
      ease_in: :out_cubic, ease_out: :in_out_sine
    )

    mouth_open = Ease.window(
      sec, start_s: 5.0, in_s: 0.48, hold_s: 3.42, out_s: 0.60,
      ease_in: :out_back, ease_out: :in_out_cubic
    )
    blush_boost = Ease.window(
      sec, start_s: 5.0, in_s: 0.45, hold_s: 3.45, out_s: 0.65,
      ease_in: :in_out_sine, ease_out: :in_out_sine
    )
    bloom = Ease.window(
      sec, start_s: 5.2, in_s: 0.65, hold_s: 2.85, out_s: 0.75,
      ease_in: :out_back, ease_out: :in_out_cubic
    )

    add_leek(scene, t:, breath_u:, hop:, blink: blink_amount(t), mouth_open:, blush_boost:, camera:)
    add_sprout(scene, bloom:)
    add_heart_burst(scene, t:, sec:)
    add_sparkles(scene, t:)
  end

  def add_leek(scene, t:, breath_u:, hop:, blink:, mouth_open:, blush_boost:, camera:)
    sway_l = 0.035 * Math.sin(t * 2.0 * TAU)
    sway_c = 0.030 * Math.sin(t * 2.0 * TAU - 0.65)
    sway_r = 0.035 * Math.sin(t * 2.0 * TAU - 1.35)

    scene.with_offset(LEEK_X, LEEK_Y, LEEK_Z) do |leek|
      # Flex the anchored base height upward so every upper tier sits flush with zero overlap.
      base_h = 0.44 + 0.05 * breath_u + 0.14 * hop
      bulb_y = base_h
      bulb_h = 1.78
      sheath_y = bulb_y + bulb_h
      sheath_h = 1.04
      stalk_y = sheath_y + sheath_h
      stalk_h = 0.90
      collar_y = stalk_y + stalk_h

      leek.slab(0.0, 0.0, 0.0, width: 2.34, depth: 2.12, height: base_h, color: BULB_CREAM)
      leek.box(0.0, bulb_y, 0.0, width: 2.66, height: bulb_h, depth: 2.36, color: BULB_CREAM, anchor: :bottom)
      leek.box(0.0, sheath_y, 0.0, width: 2.18, height: sheath_h, depth: 1.96, color: SHEATH_PALE, anchor: :bottom)
      leek.box(0.0, stalk_y, 0.0, width: 1.78, height: stalk_h, depth: 1.60, color: STALK_SAGE, anchor: :bottom)

      # True 3D-projected kawaii face lying flush on the angled :front bulb surface.
      face_proj = leek.face_projector(0.0, bulb_y, 0.0, width: 2.66, height: bulb_h, depth: 2.36,
                                      face: :front, camera:, anchor: :bottom, offset: 0.03)
      if face_proj
        face_art = render_face(face_proj, blink:, mouth_open:, blush_boost:)
        leek.billboard(0.0, bulb_y + bulb_h * 0.48, 1.22, face_art, sort_bias: 0.35)
      end

      # Subtle collar V-crease echoing 19-kawaii-blinking-leek's layered leaf folds.
      sheath_proj = leek.face_projector(0.0, sheath_y, 0.0, width: 2.18, height: sheath_h, depth: 1.96,
                                        face: :front, camera:, anchor: :bottom, offset: 0.025)
      if sheath_proj
        crease_uv = [[-0.28, 0.26], [0.0, -0.16], [0.28, 0.26]]
        crease_art = sheath_proj.polygon(crease_uv, smooth: true, closed: false)
                                .outlined(COLLAR_CREASE, width: 1.45)
                                .opacity(0.62)
        leek.billboard(0.0, sheath_y + sheath_h * 0.5, 1.02, crease_art, sort_bias: 0.30)
      end

      # Three fanned upper voxel leaf clusters (non-overlapping across full sway range) with wedge tips.
      leaf_l_h1 = 1.18 + 0.04 * breath_u + 0.08 * hop
      leek.with_offset(-0.92 + sway_l, collar_y, 0.14) do |leaf_l|
        leaf_l.box(0.0, 0.0, 0.0, width: 0.72, height: leaf_l_h1, depth: 0.74, color: LEAF_MID, anchor: :bottom)
        leaf_l.box(-0.34, leaf_l_h1, 0.06, width: 0.70, height: 1.02, depth: 0.70,
                   color: LEAF_DEEP, anchor: :bottom)
        leaf_l.wedge(-0.34, leaf_l_h1 + 1.02, 0.06, width: 0.70, height: 0.58, depth: 0.70,
                     facing: :neg_x, color: LEAF_DEEP)
      end

      leaf_c_h1 = 1.50 + 0.05 * breath_u + 0.08 * hop
      leek.with_offset(0.0 + sway_c, collar_y, -0.04) do |leaf_c|
        leaf_c.box(0.0, 0.0, 0.0, width: 0.80, height: leaf_c_h1, depth: 0.82, color: LEAF_FRESH, anchor: :bottom)
        leaf_c.box(0.14, leaf_c_h1, -0.04, width: 0.74, height: 0.86, depth: 0.76,
                   color: LEAF_FRESH, anchor: :bottom)
        leaf_c.wedge(0.14, leaf_c_h1 + 0.86, -0.04, width: 0.74, height: 0.54, depth: 0.76,
                     facing: :pos_x, color: LEAF_FRESH)
      end

      leaf_r_h1 = 1.12 + 0.035 * breath_u + 0.08 * hop
      leek.with_offset(0.92 + sway_r, collar_y, -0.12) do |leaf_r|
        leaf_r.box(0.0, 0.0, 0.0, width: 0.72, height: leaf_r_h1, depth: 0.74, color: LEAF_MID, anchor: :bottom)
        leaf_r.box(0.34, leaf_r_h1, -0.06, width: 0.70, height: 0.96, depth: 0.70,
                   color: LEAF_DEEP, anchor: :bottom)
        leaf_r.wedge(0.34, leaf_r_h1 + 0.96, -0.06, width: 0.70, height: 0.56, depth: 0.70,
                     facing: :pos_x, color: LEAF_DEEP)
      end
    end
  end

  def render_face(proj, blink:, mouth_open:, blush_boost:)
    blush_opacity = 0.56 + 0.34 * blush_boost
    blush_l = proj.polygon(Geom.ellipse_points(0.105, 0.065, center: [-0.30, -0.11], steps: 12), smooth: true)
                  .colored(BLUSH).opacity(blush_opacity)
    blush_r = proj.polygon(Geom.ellipse_points(0.105, 0.065, center: [0.30, -0.11], steps: 12), smooth: true)
                  .colored(BLUSH).opacity(blush_opacity)

    eye_l = render_eye(proj, -0.20, 0.06, blink)
    eye_r = render_eye(proj, 0.20, 0.06, blink)
    mouth = render_mouth(proj, mouth_open)

    Studio.compose(blush_l, blush_r, eye_l, eye_r, mouth)
  end

  def render_eye(proj, center_u, center_v, blink)
    if blink >= 0.55
      arc_uv = [
        [center_u - 0.088, center_v - 0.006],
        [center_u, center_v - 0.068],
        [center_u + 0.088, center_v - 0.006]
      ]
      return proj.polygon(arc_uv, smooth: true, closed: false).outlined(INK, width: 2.3)
    end

    open_scale = Ease.lerp(1.0, 0.16, blink / 0.55)
    rad_v = 0.165 * open_scale
    iris_uv = Geom.ellipse_points(0.082, rad_v, center: [center_u, center_v], steps: 14)
    iris = proj.polygon(iris_uv, smooth: true, closed: true).colored(INK)
    return iris if open_scale < 0.45

    hi_a = proj.point(center_u - 0.028, center_v + 0.056 * open_scale)
    hi_b = proj.point(center_u + 0.032, center_v - 0.048 * open_scale)
    spark_a = Asobi.circle(1.75).colored(CATCHLIGHT).move(right: hi_a[0], down: hi_a[1])
    spark_b = Asobi.circle(0.8).colored(CATCHLIGHT).move(right: hi_b[0], down: hi_b[1])
    Studio.compose(iris, spark_a, spark_b)
  end

  def render_mouth(proj, mouth_open)
    base_v = -0.15
    if mouth_open <= 0.04
      smile_uv = [[-0.088, base_v + 0.015], [0.0, base_v - 0.062], [0.088, base_v + 0.015]]
      return proj.polygon(smile_uv, smooth: true, closed: false).outlined(INK, width: 2.1)
    end

    clamped = [mouth_open, 1.0].min
    half_w = Ease.lerp(0.085, 0.118, clamped)
    top_v = base_v + 0.025 * clamped
    bot_v = top_v - 0.22 * mouth_open
    cavity_uv = [
      [-half_w, top_v],
      [-half_w * 0.45, top_v - 0.018],
      [half_w * 0.45, top_v - 0.018],
      [half_w, top_v],
      [half_w * 0.96, Ease.lerp(top_v, bot_v, 0.56)],
      [half_w * 0.45, bot_v],
      [0.0, bot_v - 0.012],
      [-half_w * 0.45, bot_v],
      [-half_w * 0.96, Ease.lerp(top_v, bot_v, 0.56)]
    ]
    cavity_path = proj.polygon(cavity_uv, smooth: true, closed: true)
    cavity = cavity_path.colored(MOUTH_DEEP).stroke(INK, width: 1.75)

    return cavity unless mouth_open > 0.28

    tongue_uv = Geom.ellipse_points(half_w * 0.62, 0.072 * clamped, center: [0.0, bot_v + 0.045], steps: 10)
    tongue = proj.polygon(tongue_uv, smooth: true, closed: true).colored(TONGUE_PINK).clipped_by(cavity_path)
    Studio.compose(cavity, tongue, cavity_path.outlined(INK, width: 1.75))
  end

  def add_sprout(scene, bloom:)
    scene.with_offset(SPROUT_X, SPROUT_Y, SPROUT_Z) do |sp|
      stem_h = 0.95 + 0.42 * [bloom, 0.0].max
      sp.pillar(0.0, 0.0, 0.0, height: stem_h, width: 0.28, depth: 0.28, color: STEM_GREEN, stroke_width: 0.52)

      # Twin tiny sprout leaf wedges seated cleanly outside the `±0.14` stem edges.
      sp.wedge(-0.36, 0.42, 0.0, width: 0.42, height: 0.26, depth: 0.34, facing: :neg_x,
               color: LEAF_FRESH, stroke_width: 0.50)
      sp.wedge(0.36, 0.48, 0.0, width: 0.42, height: 0.26, depth: 0.34, facing: :pos_x,
               color: LEAF_FRESH, stroke_width: 0.50)

      if bloom <= 0.14
        bud_s = 0.44 + bloom * 0.40
        sp.box(0.0, stem_h, 0.0, width: bud_s, height: 0.46, depth: bud_s, color: BUD_GREEN,
               anchor: :bottom, stroke_width: 0.52)
      else
        amt = bloom.clamp(0.0, 1.15)
        petal_s = 0.42 * (0.55 + 0.45 * amt.clamp(0.0, 1.0))
        petal_h = 0.30 + 0.08 * amt.clamp(0.0, 1.0)
        spread = 0.22 + petal_s * 0.5 + 0.025 * amt
        head_y = stem_h

        sp.box(0.0, head_y, 0.0, width: 0.44, height: 0.38, depth: 0.44, color: FLOWER_GOLD,
               anchor: :bottom, stroke_width: 0.50)
        sp.box(-spread, head_y, 0.0, width: petal_s, height: petal_h, depth: petal_s, color: PETAL_PINK,
               anchor: :bottom, stroke_width: 0.48)
        sp.box(spread, head_y, 0.0, width: petal_s, height: petal_h, depth: petal_s, color: PETAL_PINK,
               anchor: :bottom, stroke_width: 0.48)
        sp.box(0.0, head_y, spread, width: petal_s, height: petal_h, depth: petal_s, color: PETAL_PEACH,
               anchor: :bottom, stroke_width: 0.48)
        sp.box(0.0, head_y, -spread, width: petal_s, height: petal_h, depth: petal_s, color: PETAL_PEACH,
               anchor: :bottom, stroke_width: 0.48)
      end
    end
  end

  def add_heart_burst(scene, t:, sec:)
    hearts = [
      { start_s: 5.20, life_s: 3.10, off_x: -1.35, off_y: 7.95, off_z: 1.25,
        size: 0.145, depth: 0.15, color: HEART_MAIN, sway_amp: 0.20, rise: 1.55 },
      { start_s: 5.65, life_s: 3.00, off_x: 1.35, off_y: 7.75, off_z: 1.05,
        size: 0.125, depth: 0.13, color: HEART_SOFT, sway_amp: -0.18, rise: 1.45 },
      { start_s: 6.10, life_s: 2.95, off_x: 0.05, off_y: 8.35, off_z: 1.35,
        size: 0.160, depth: 0.16, color: HEART_CORAL, sway_amp: 0.16, rise: 1.65 }
    ]

    hearts.each do |ht|
      local = (sec - ht[:start_s]) / ht[:life_s]
      next if local <= 0.0 || local >= 1.0

      fade_in = Ease.clamp(local / 0.16)
      fade_out = Ease.clamp((1.0 - local) / 0.28)
      alpha = [fade_in, fade_out].min
      next if alpha <= 0.03

      scale_pop = 0.55 + 0.45 * Ease.out_back(Ease.clamp(local / 0.24))
      rise_y = Ease.out_cubic(local) * ht[:rise]
      sway_x = Math.sin(t * 2.0 * TAU + ht[:start_s]) * ht[:sway_amp]

      scene.with_offset(LEEK_X + ht[:off_x] + sway_x, ht[:off_y] + rise_y, LEEK_Z + ht[:off_z]) do |hsc|
        hsc.pixel_art(
          HEART_ROWS,
          plane: :xy,
          size: ht[:size] * scale_pop,
          depth: ht[:depth] * scale_pop,
          palette: { "X" => ht[:color] },
          stroke: :self,
          stroke_width: 0.30,
          opacity: alpha
        )
      end
    end
  end

  def add_sparkles(scene, t:)
    specs = [
      { pos: [SPROUT_X - 0.85, 3.05, SPROUT_Z + 0.45], center: 0.60, size: 4.4, color: SPARKLE_GOLD },
      { pos: [SPROUT_X + 0.85, 3.25, SPROUT_Z - 0.25], center: 0.67, size: 3.8, color: SPARKLE_CREAM },
      { pos: [SPROUT_X + 0.12, 3.70, SPROUT_Z + 0.20], center: 0.74, size: 4.6, color: SPARKLE_GOLD },
      { pos: [LEEK_X - 2.35, 8.45, LEEK_Z + 1.10],     center: 0.63, size: 4.2, color: SPARKLE_GOLD },
      { pos: [LEEK_X + 2.10, 8.65, LEEK_Z + 0.95],     center: 0.71, size: 3.8, color: SPARKLE_CREAM },
      { pos: [LEEK_X - 0.10, 9.95, LEEK_Z + 1.10],     center: 0.80, size: 4.4, color: SPARKLE_GOLD }
    ]

    specs.each do |sp|
      pulse = Ease.periodic_pulse(t, sp[:center], 0.04, 0.07)
      next if pulse <= 0.03

      px, py, pz = sp[:pos]
      scene.billboard(px, py + pulse * 0.22, pz, sort_bias: 2.0) do |sx, sy|
        Asobi.square(sp[:size] * (0.55 + 0.55 * pulse))
             .colored(sp[:color])
             .stroke(SPARKLE_STROKE, width: 0.40)
             .opacity(0.95 * pulse)
             .move(right: sx, down: sy)
      end
    end
  end
end

Studio.sketch(preset: :square, on: BG_PAPER, grain: false, seed: SEED) do
  static_bed = GardenBedBuilder.build(seed: SEED)
  motes = AmbientSunMotes.new(seed: SEED)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    actors = Studio::Voxel.scene(
      stroke: :tinted,
      stroke_width: 0.55,
      occlusion_color: SOIL_AO,
      tint_amount: 0.26,
      tint_target: TINT_TARGET
    )
    GardenActors.populate(actors, t:, sec:, camera: CAMERA)

    Studio.compose(motes.render(t), static_bed.merge(actors).render(CAMERA, sort: :aabb))
  end
end
