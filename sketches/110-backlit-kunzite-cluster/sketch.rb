# frozen_string_literal: true

require_relative "../../lib/studio"

# 110 — Backlit Kunzite Cluster (v2 — Dramatic Eclipse Study)
# High-contrast stained-glass kunzite spires rising from obsidian rock, pierced
# from behind by an off-center drifting backlight that peeks through the hero gap
# with sharp god-rays, an anamorphic streak, cool-cyan outer rims, and a dark
# foreground occlusion shard over an asymmetric 8.0s surge loop.

module BacklitKunziteCluster
  CANVAS_SIZE   = 360
  LOOP_DURATION = 8.0
  SEED          = 1_102_026
  TAU           = Studio::Ease::TAU
  BG_VOID       = "#030308"

  BACKLIGHT_BASE_X = 15.0
  BACKLIGHT_BASE_Y = 8.0
  DRIFT_AMP_X      = 12.0
  DRIFT_AMP_Y      = 4.0

  # High-contrast Icy Kunzite & Electric Cyan palette
  CORE_WHITE   = "#fff5fb"
  HALO_BLUSH   = "#ffd2ec"
  WASH_ROSE    = "#f05cb5"
  HAZE_PLUM    = "#4e1446"

  FACET_LIT    = "#ffd4ee"
  FACET_MID    = "#e887c2"
  FACET_REFR   = "#b84d95"
  FACET_DEEP   = "#6f255f"
  FACET_SHADOW = "#3f123d"
  FACET_VOID   = "#2b0b29"
  OCCLUDER_DK  = "#1a061c"
  OCCLUDER_MID = "#2d0b2c"

  RIM_HOT      = "#fff5fb"
  RIM_BLUSH    = "#ffbae3"
  RIM_CYAN     = "#72f2ff"
  RIM_CYAN_HOT = "#c7faff"

  ROCK_VOID    = "#040409"
  ROCK_FACET   = "#080812"
  ROCK_RIDGE   = "#0e0f1e"

  # Shard specifications ordered back-to-front.
  # Local origin (0, 0) sits buried inside the rock base; negative y rises toward the tip.
  # `cyan_side` marks the cold outer grazing silhouette; the opposite flank catches hot pink-white light.
  ShardSpec = Data.define(
    :id, :layer, :cx, :cy, :angle, :hw, :taper, :shaft_h, :tip_h,
    :tip_dx, :left_drop, :right_drop, :split, :phase, :cyan_side, :alpha_scale
  )

  SHARDS = [
    ShardSpec.new(
      id: :far_left, layer: :back, cx: -58.0, cy: 114.0, angle: -42.0,
      hw: 12.5, taper: 0.84, shaft_h: 72.0, tip_h: 26.0, tip_dx: -2.0,
      left_drop: 9.0, right_drop: 0.0, split: 0.18, phase: 0.09,
      cyan_side: :left, alpha_scale: 0.84
    ),
    ShardSpec.new(
      id: :far_right, layer: :back, cx: 64.0, cy: 116.0, angle: 43.0,
      hw: 12.0, taper: 0.83, shaft_h: 68.0, tip_h: 24.0, tip_dx: 2.0,
      left_drop: 0.0, right_drop: 9.0, split: -0.20, phase: 0.10,
      cyan_side: :right, alpha_scale: 0.82
    ),
    ShardSpec.new(
      id: :mid_left, layer: :mid, cx: -32.0, cy: 109.0, angle: -24.0,
      hw: 16.0, taper: 0.86, shaft_h: 118.0, tip_h: 38.0, tip_dx: -2.5,
      left_drop: 11.0, right_drop: 2.0, split: 0.24, phase: 0.05,
      cyan_side: :left, alpha_scale: 0.90
    ),
    ShardSpec.new(
      id: :mid_right, layer: :mid, cx: 34.0, cy: 111.0, angle: 26.0,
      hw: 18.0, taper: 0.86, shaft_h: 126.0, tip_h: 42.0, tip_dx: 3.0,
      left_drop: 2.0, right_drop: 12.0, split: -0.24, phase: 0.03,
      cyan_side: :right, alpha_scale: 0.90
    ),
    ShardSpec.new(
      id: :hero, layer: :front, cx: -5.0, cy: 108.0, angle: -8.5,
      hw: 25.0, taper: 0.88, shaft_h: 184.0, tip_h: 60.0, tip_dx: -3.5,
      left_drop: 16.0, right_drop: 4.0, split: 0.16, phase: 0.00,
      cyan_side: :left, alpha_scale: 0.94
    ),
    ShardSpec.new(
      id: :front_right, layer: :front, cx: 44.0, cy: 120.0, angle: 34.0,
      hw: 12.5, taper: 0.82, shaft_h: 62.0, tip_h: 22.0, tip_dx: 2.0,
      left_drop: 0.0, right_drop: 7.0, split: -0.26, phase: 0.06,
      cyan_side: :right, alpha_scale: 0.88
    ),
    ShardSpec.new(
      id: :front_left, layer: :front, cx: -45.0, cy: 119.0, angle: -33.0,
      hw: 13.0, taper: 0.83, shaft_h: 74.0, tip_h: 26.0, tip_dx: -1.8,
      left_drop: 7.0, right_drop: 0.0, split: 0.25, phase: 0.07,
      cyan_side: :left, alpha_scale: 0.88
    ),
    # Near-black foreground occlusion shard creating dramatic 3D depth separation.
    ShardSpec.new(
      id: :fg_shadow, layer: :occluder, cx: 14.0, cy: 128.0, angle: 16.0,
      hw: 15.5, taper: 0.82, shaft_h: 68.0, tip_h: 24.0, tip_dx: 2.0,
      left_drop: 4.0, right_drop: 9.0, split: -0.22, phase: 0.02,
      cyan_side: :right, alpha_scale: 0.97
    )
  ].freeze

  # Stark obsidian horizon rock base overlapping all crystal roots cleanly.
  ROCK_SILHOUETTE = [
    [-184.0, 184.0], [-184.0, 132.0], [-146.0, 124.0], [-108.0, 118.0],
    [-76.0, 108.0],  [-52.0, 106.0],  [-32.0, 96.0],   [-14.0, 103.0],
    [8.0, 94.0],     [28.0, 101.0],   [50.0, 98.0],    [78.0, 108.0],
    [112.0, 117.0],  [148.0, 124.0],  [184.0, 132.0],  [184.0, 184.0]
  ].freeze

  ROCK_SUB_LEFT = [
    [-184.0, 184.0], [-184.0, 132.0], [-146.0, 124.0], [-108.0, 118.0],
    [-76.0, 108.0],  [-52.0, 106.0],  [-38.0, 134.0],  [-76.0, 158.0],
    [-124.0, 170.0], [-156.0, 184.0]
  ].freeze

  ROCK_SUB_RIGHT = [
    [184.0, 184.0], [184.0, 132.0], [148.0, 124.0], [112.0, 117.0],
    [78.0, 108.0],  [50.0, 98.0],   [38.0, 128.0],  [72.0, 154.0],
    [122.0, 170.0], [154.0, 184.0]
  ].freeze

  ROCK_SUB_CENTER = [
    [-32.0, 96.0], [-14.0, 103.0], [8.0, 94.0], [28.0, 101.0],
    [16.0, 136.0], [-16.0, 146.0], [-38.0, 134.0]
  ].freeze

  # Crisp razor-thin rim lights and caustic bounce slashes right beneath the bright gaps.
  ROCK_RIM_SEGMENTS = [
    { pts: [[-108.0, 118.0], [-76.0, 108.0], [-52.0, 106.0]], color: RIM_CYAN,  width: 0.72, alpha: 0.55 },
    { pts: [[-52.0, 106.0], [-32.0, 96.0], [-14.0, 103.0]],   color: RIM_BLUSH, width: 0.90, alpha: 0.72 },
    { pts: [[-14.0, 103.0], [8.0, 94.0], [28.0, 101.0]],      color: RIM_HOT,   width: 1.25, alpha: 0.96 },
    { pts: [[28.0, 101.0], [50.0, 98.0], [78.0, 108.0]],      color: RIM_BLUSH, width: 0.95, alpha: 0.82 },
    { pts: [[78.0, 108.0], [112.0, 117.0]],                   color: RIM_CYAN,  width: 0.72, alpha: 0.52 }
  ].freeze

  # Crisp grazing highlights anchored directly to real rock sub-facet ridge creases.
  ROCK_CREASE_HIGHLIGHTS = [
    { pts: [[-14.0, 103.0], [-20.0, 113.0]], color: RIM_BLUSH, width: 0.65, alpha: 0.42 },
    { pts: [[8.0, 94.0], [11.0, 108.0]],     color: RIM_HOT,   width: 0.85, alpha: 0.62 },
    { pts: [[28.0, 101.0], [21.0, 116.0]],   color: RIM_BLUSH, width: 0.72, alpha: 0.48 },
    { pts: [[50.0, 98.0], [45.0, 111.0]],    color: RIM_BLUSH, width: 0.68, alpha: 0.44 },
    { pts: [[78.0, 108.0], [74.0, 120.0]],   color: RIM_CYAN,  width: 0.58, alpha: 0.34 }
  ].freeze

  # Crisp asymmetric god-rays extending cleanly off-frame so no boxy ends appear in the sky.
  # Rose-tinted outer beams prevent milky grey falloff on the obsidian ground.
  SHAFT_SPECS = [
    { angle: -38.0, root: 2.0, tip: 16.0, length: 320.0, alpha: 0.22, color: WASH_ROSE },
    { angle: -18.0, root: 2.4, tip: 18.0, length: 330.0, alpha: 0.26, color: HALO_BLUSH },
    { angle: 9.0,   root: 3.4, tip: 26.0, length: 340.0, alpha: 0.30, color: WASH_ROSE },
    { angle: 9.0,   root: 1.8, tip: 11.0, length: 330.0, alpha: 0.36, color: CORE_WHITE },
    { angle: 16.5,  root: 2.2, tip: 15.0, length: 330.0, alpha: 0.28, color: HALO_BLUSH },
    { angle: 34.0,  root: 2.0, tip: 16.0, length: 320.0, alpha: 0.20, color: WASH_ROSE }
  ].freeze

  MoteSpec = Data.define(:x, :y, :r, :amp_x, :amp_y, :phase, :harm_y, :color, :base_alpha, :bokeh)

  module_function

  # Asymmetric surge peaking sharply at u = 0.25 (t = 2.0s) with a long moody dark hold.
  def surge(u, lag = 0.0)
    raw = 0.5 + (0.5 * Math.sin(TAU * (u - lag)))
    raw**2.8
  end

  def backlight_pos(u)
    bx = BACKLIGHT_BASE_X + (DRIFT_AMP_X * Math.sin(TAU * u))
    by = BACKLIGHT_BASE_Y + (DRIFT_AMP_Y * Math.cos(TAU * u))
    [bx, by]
  end

  def lerp(a_val, b_val, amount)
    Studio::Ease.lerp(a_val, b_val, amount)
  end

  def build_motes
    rng = ::Random.new(SEED)
    distant = Array.new(12) do |idx|
      angle = rng.rand(-162.0..-18.0)
      radius = rng.rand(54.0..158.0)
      MoteSpec.new(
        x:          (BACKLIGHT_BASE_X + (Math.cos(Studio::Geometry.deg_to_rad(angle)) * radius)).clamp(-158.0, 158.0),
        y:          (BACKLIGHT_BASE_Y + (Math.sin(Studio::Geometry.deg_to_rad(angle)) * radius)).clamp(-160.0, 74.0),
        r:          rng.rand(0.65..1.45),
        amp_x:      rng.rand(2.0..6.0),
        amp_y:      rng.rand(3.0..9.0),
        phase:      rng.rand(0.0..1.0),
        harm_y:     idx.even? ? 1.0 : 2.0,
        color:      (idx % 3).zero? ? RIM_CYAN_HOT : RIM_HOT,
        base_alpha: rng.rand(0.24..0.56),
        bokeh:      false
      )
    end

    foreground_positions = [
      [-126.0, -76.0], [122.0, -58.0], [-108.0, 42.0], [116.0, 56.0]
    ]
    bokeh = foreground_positions.map.with_index do |(px, py), idx|
      MoteSpec.new(
        x:          px + rng.rand(-12.0..12.0),
        y:          py + rng.rand(-12.0..12.0),
        r:          rng.rand(2.8..4.6),
        amp_x:      rng.rand(4.0..9.0),
        amp_y:      rng.rand(4.0..8.0),
        phase:      rng.rand(0.0..1.0),
        harm_y:     1.0,
        color:      idx.even? ? HALO_BLUSH : RIM_CYAN,
        base_alpha: rng.rand(0.16..0.30),
        bokeh:      true
      )
    end

    distant + bokeh
  end

  def poly(points, fill:, opacity: 1.0)
    art = Studio::Geometry.world_path(points, smooth: false, closed: true).colored(fill)
    opacity < 0.999 ? art.opacity(opacity) : art
  end

  def edge(points, color:, width:, opacity: 1.0)
    art = Studio::Geometry.world_path(points, smooth: false, closed: false).outlined(color, width:)
    opacity < 0.999 ? art.opacity(opacity) : art
  end

  def world_points(local_pts, shard)
    rotated = Studio::Geometry.rotate_points(local_pts, shard.angle)
    rotated.map { |px, py| [px + shard.cx, py + shard.cy] }
  end

  def centroid(points)
    sum_x = points.sum { |pt| pt[0] }
    sum_y = points.sum { |pt| pt[1] }
    [sum_x / points.size.to_f, sum_y / points.size.to_f]
  end

  # Anisotropic falloff so spire tips naturally fall into moody plum shadow while the waist blazes.
  def backlight_weight(points, bl_x, bl_y)
    cx, cy = centroid(points)
    dx = (cx - bl_x) * 1.15
    dy = cy < bl_y ? (cy - bl_y) * 1.38 : (cy - bl_y) * 1.0
    dist = Math.hypot(dx, dy)
    (1.0 - (dist / 146.0)).clamp(0.0, 1.0)**1.35
  end

  def build_backlight(u)
    pulse = surge(u)
    bl_x, bl_y = backlight_pos(u)
    scale_mod = lerp(0.84, 1.18, pulse)

    haze = Asobi.circle(158.0 * scale_mod)
             .colored(HAZE_PLUM)
             .opacity(lerp(0.18, 0.42, pulse))
             .blurred(amount: 26)
             .move(right: bl_x * 0.55, down: bl_y + 10.0)

    wash = Asobi.circle(92.0 * scale_mod)
             .colored(WASH_ROSE)
             .opacity(lerp(0.22, 0.58, pulse))
             .blurred(amount: 17)
             .move(right: bl_x, down: bl_y)

    halo = Asobi.circle(54.0 * lerp(0.82, 1.24, pulse))
             .colored(HALO_BLUSH)
             .opacity(lerp(0.32, 0.84, pulse))
             .blurred(amount: 10.5)
             .move(right: bl_x, down: bl_y - 2.0)

    core = Asobi.circle(26.0 * lerp(0.80, 1.25, pulse))
             .colored(CORE_WHITE)
             .opacity(lerp(0.55, 0.98, pulse))
             .blurred(amount: 5.0)
             .move(right: bl_x, down: bl_y - 3.0)

    pinpoint = Asobi.circle(9.5 * lerp(0.76, 1.32, pulse))
                 .colored(CORE_WHITE)
                 .opacity(lerp(0.62, 1.0, pulse))
                 .blurred(amount: 3.0)
                 .move(right: bl_x, down: bl_y - 3.0)

    shafts = SHAFT_SPECS.map do |spec|
      hr = spec[:root]
      ht = spec[:tip] * lerp(0.84, 1.18, pulse)
      local = [[-hr, 0.0], [hr, 0.0], [ht, -spec[:length]], [-ht, -spec[:length]]]
      pts = Studio::Geometry.rotate_points(local, spec[:angle]).map { |x, y| [x + bl_x, y + bl_y] }
      poly(pts, fill: spec[:color], opacity: spec[:alpha] * lerp(0.28, 1.24, pulse))
    end
    shaft_layer = Studio.compose(*shafts).blurred(amount: 6.2).blended(:screen)

    Studio.compose(haze, wash, shaft_layer, halo, core, pinpoint)
  end

  def shard_geometry(shard)
    hw_b = shard.hw
    hw_t = shard.hw * shard.taper
    sh_l = -(shard.shaft_h - shard.left_drop)
    sh_r = -(shard.shaft_h - shard.right_drop)
    ridge_b = hw_b * shard.split
    ridge_t = hw_t * shard.split
    ridge_y = -[sh_l.abs, sh_r.abs].min + 15.0
    apex = [shard.tip_dx, -(shard.shaft_h + shard.tip_h)]

    bevel_frac = 0.23
    bl_b = -hw_b + (hw_b * 2.0 * bevel_frac)
    bl_t = -hw_t + (hw_t * 2.0 * bevel_frac)
    br_b = hw_b - (hw_b * 2.0 * bevel_frac)
    br_t = hw_t - (hw_t * 2.0 * bevel_frac)

    {
      outer:       world_points([[-hw_b, 0.0], [-hw_t, sh_l], apex, [hw_t, sh_r], [hw_b, 0.0]], shard),
      left_bevel:  world_points([[-hw_b, 0.0], [-hw_t, sh_l], [bl_t, sh_l + 6.0], [bl_b, 0.0]], shard),
      left_main:   world_points([[bl_b, 0.0], [bl_t, sh_l + 6.0], [ridge_t, ridge_y], [ridge_b, 0.0]], shard),
      right_main:  world_points([[ridge_b, 0.0], [ridge_t, ridge_y], [br_t, sh_r + 6.0], [br_b, 0.0]], shard),
      right_bevel: world_points([[br_b, 0.0], [br_t, sh_r + 6.0], [hw_t, sh_r], [hw_b, 0.0]], shard),
      tip_left:    world_points([[-hw_t, sh_l], apex, [ridge_t, ridge_y]], shard),
      tip_right:   world_points([[ridge_t, ridge_y], apex, [hw_t, sh_r]], shard),
      ridge_line:  world_points([[ridge_b, 0.0], [ridge_t, ridge_y], apex], shard),
      sh_left:     world_points([[-hw_t, sh_l], [ridge_t, ridge_y]], shard),
      sh_right:    world_points([[ridge_t, ridge_y], [hw_t, sh_r]], shard),
      edge_left:   world_points([[-hw_b, 0.0], [-hw_t, sh_l], apex], shard),
      edge_right:  world_points([[hw_b, 0.0], [hw_t, sh_r], apex], shard)
    }
  end

  def shard_facet_palette(shard)
    case shard.id
    when :occluder, :fg_shadow
      [OCCLUDER_MID, OCCLUDER_DK, OCCLUDER_DK, FACET_VOID, OCCLUDER_MID, OCCLUDER_DK]
    when :hero
      [FACET_VOID, FACET_SHADOW, FACET_REFR, FACET_MID, FACET_SHADOW, FACET_DEEP]
    else
      if shard.cx >= 0.0
        [FACET_MID, FACET_REFR, FACET_SHADOW, FACET_VOID, FACET_MID, FACET_VOID]
      else
        [FACET_VOID, FACET_SHADOW, FACET_REFR, FACET_MID, FACET_SHADOW, FACET_DEEP]
      end
    end
  end

  def render_shard_fills(shard, geom, pulse, bl_x, bl_y)
    is_occluder = shard.layer == :occluder
    l_bevel, l_main, r_main, r_bevel, t_left, t_right = shard_facet_palette(shard)

    # Hot core-facing bevels ignite brightly while cold outer flanks hold bruised plum-black shadow.
    hot_left  = shard.cyan_side == :right
    hot_right = shard.cyan_side == :left

    facets = [
      { pts: geom[:left_bevel],  base: l_bevel, hot: hot_left ? CORE_WHITE : RIM_CYAN,
        boost: hot_left ? 0.62 : 0.22, op: is_occluder ? 0.96 : 0.88 },
      { pts: geom[:left_main],   base: l_main,  hot: hot_left ? FACET_LIT : FACET_REFR,
        boost: hot_left ? 0.44 : 0.20, op: is_occluder ? 0.97 : 0.78 },
      { pts: geom[:right_main],  base: r_main,  hot: hot_right ? FACET_LIT : FACET_DEEP,
        boost: hot_right ? 0.46 : 0.16, op: is_occluder ? 0.97 : 0.80 },
      { pts: geom[:right_bevel], base: r_bevel, hot: hot_right ? CORE_WHITE : RIM_CYAN,
        boost: hot_right ? 0.66 : 0.24, op: is_occluder ? 0.96 : 0.88 },
      { pts: geom[:tip_left],    base: t_left,  hot: hot_left ? CORE_WHITE : FACET_MID,
        boost: hot_left ? 0.48 : 0.20, op: is_occluder ? 0.95 : 0.84 },
      { pts: geom[:tip_right],   base: t_right, hot: hot_right ? HALO_BLUSH : FACET_DEEP,
        boost: hot_right ? 0.50 : 0.16, op: is_occluder ? 0.96 : 0.88 }
    ]

    backing_col = is_occluder ? ROCK_VOID : FACET_VOID
    backing_op  = is_occluder ? 0.92 : 0.56
    backing = poly(geom[:outer], fill: backing_col, opacity: backing_op)

    planes = facets.map do |facet|
      prox = backlight_weight(facet[:pts], bl_x, bl_y)
      # Occluder shard stays aggressively dark so only its rim ignites.
      surge_scale = is_occluder ? lerp(0.10, 0.34, pulse) : lerp(0.32, 1.48, pulse)
      mix = (prox * facet[:boost] * surge_scale).clamp(0.0, 0.88)
      tint = Studio::Color.lerp(facet[:base], facet[:hot], mix, space: :oklab)
      alpha = (facet[:op] * shard.alpha_scale).clamp(0.42, 0.99)
      poly(facet[:pts], fill: tint, opacity: alpha)
    end

    Studio.compose(backing, *planes)
  end

  def render_shard_edges(shard, geom, pulse)
    is_hero     = shard.id == :hero
    is_occluder = shard.layer == :occluder
    cold_left   = shard.cyan_side == :left
    hot_edge    = cold_left ? geom[:edge_right] : geom[:edge_left]
    cold_edge   = cold_left ? geom[:edge_left]  : geom[:edge_right]

    hot_w  = is_hero || is_occluder ? 2.4 : 1.7
    cold_w = is_hero || is_occluder ? 1.8 : 1.35

    hot_glow  = edge(hot_edge,  color: RIM_HOT,  width: hot_w,  opacity: lerp(0.34, 0.86, pulse))
    cold_glow = edge(cold_edge, color: RIM_CYAN, width: cold_w, opacity: lerp(0.24, 0.68, pulse))

    inner_op = lerp(0.38, 0.88, pulse)
    inner_lines = Studio.compose(
      edge(geom[:ridge_line], color: is_occluder ? FACET_DEEP : RIM_BLUSH,
                              width: is_hero ? 0.88 : 0.66, opacity: inner_op * (is_occluder ? 0.50 : 0.82)),
      edge(geom[:sh_left], color: RIM_BLUSH, width: 0.60, opacity: inner_op * 0.62),
      edge(geom[:sh_right], color: RIM_BLUSH, width: 0.60, opacity: inner_op * 0.62)
    )

    Studio.compose(hot_glow, cold_glow, inner_lines)
  end

  def render_crisp_rim_pass(shard, geom, pulse)
    is_hero     = shard.id == :hero
    is_occluder = shard.layer == :occluder
    cold_left   = shard.cyan_side == :left
    hot_edge    = cold_left ? geom[:edge_right] : geom[:edge_left]
    cold_edge   = cold_left ? geom[:edge_left]  : geom[:edge_right]

    rim_hot_col = is_hero || is_occluder ? RIM_HOT : RIM_BLUSH
    Studio.compose(
      edge(hot_edge,  color: rim_hot_col,  width: is_hero || is_occluder ? 1.15 : 0.82,
                      opacity: lerp(0.56, 1.0, pulse)),
      edge(cold_edge, color: RIM_CYAN_HOT, width: is_hero || is_occluder ? 0.92 : 0.72,
                      opacity: lerp(0.36, 0.88, pulse))
    )
  end

  def render_shards(u, layer_name, bl_x, bl_y)
    group = SHARDS.select { |shard| shard.layer == layer_name }
    fills = []
    glow_edges = []
    crisp_edges = []

    group.each do |shard|
      pulse = surge(u, shard.phase)
      geom = shard_geometry(shard)
      fills << render_shard_fills(shard, geom, pulse, bl_x, bl_y)
      glow_edges << render_shard_edges(shard, geom, pulse)
      crisp_edges << render_crisp_rim_pass(shard, geom, pulse)
    end

    glow_col = layer_name == :occluder ? WASH_ROSE : RIM_BLUSH
    Studio.compose(
      Studio.compose(*fills),
      Studio.compose(*glow_edges).glowing(size: 2.8, color: glow_col),
      Studio.compose(*crisp_edges)
    )
  end

  # Needle-sharp horizontal anamorphic lens streak slicing across the peeking backlight spot.
  def render_anamorphic_flare(u, bl_x, bl_y)
    pulse = surge(u)
    half_len = lerp(74.0, 152.0, pulse)
    half_h   = lerp(0.65, 1.55, pulse)
    flare_y  = bl_y - 3.0

    cyan_wings = [
      [bl_x - half_len, flare_y],
      [bl_x, flare_y - half_h],
      [bl_x + half_len, flare_y],
      [bl_x, flare_y + half_h]
    ]
    hot_core = [
      [bl_x - (half_len * 0.42), flare_y],
      [bl_x, flare_y - (half_h * 0.85)],
      [bl_x + (half_len * 0.42), flare_y],
      [bl_x, flare_y + (half_h * 0.85)]
    ]

    wrap = Asobi.circle(42.0 * lerp(0.84, 1.24, pulse))
             .colored(HALO_BLUSH)
             .opacity(lerp(0.06, 0.24, pulse))
             .blurred(amount: 12.0)
             .move(right: bl_x, down: flare_y + 4.0)

    streak = Studio.compose(
      poly(cyan_wings, fill: RIM_CYAN, opacity: lerp(0.10, 0.42, pulse)),
      poly(hot_core, fill: CORE_WHITE, opacity: lerp(0.24, 0.86, pulse))
    ).blurred(amount: 0.7)

    Studio.compose(wrap, streak).blended(:screen)
  end

  def render_rock_base(u)
    pulse = surge(u)
    base   = poly(ROCK_SILHOUETTE, fill: ROCK_VOID)
    left   = poly(ROCK_SUB_LEFT, fill: ROCK_FACET, opacity: 0.78)
    right  = poly(ROCK_SUB_RIGHT, fill: ROCK_FACET, opacity: 0.68)
    center = poly(ROCK_SUB_CENTER, fill: ROCK_RIDGE, opacity: 0.56)

    rims = ROCK_RIM_SEGMENTS.map do |seg|
      edge(seg[:pts], color: seg[:color], width: seg[:width], opacity: seg[:alpha] * lerp(0.38, 1.18, pulse))
    end

    creases = ROCK_CREASE_HIGHLIGHTS.map do |seg|
      edge(seg[:pts], color: seg[:color], width: seg[:width], opacity: seg[:alpha] * lerp(0.24, 1.25, pulse))
    end

    Studio.compose(base, left, right, center, *rims, *creases)
  end

  def render_motes(motes, u)
    pulse = surge(u)
    distant = []
    bokeh = []

    motes.each do |mote|
      theta = TAU * (u + mote.phase)
      dx = Math.sin(theta) * mote.amp_x
      dy = -Math.cos(theta * mote.harm_y) * mote.amp_y
      twinkle = 0.50 + (0.50 * Math.sin(TAU * (u + mote.phase + 0.14)))
      op = (mote.base_alpha * twinkle * lerp(0.55, 1.38, pulse)).clamp(0.06, 0.86)
      dot = Asobi.circle(mote.r)
              .colored(mote.color)
              .opacity(op)
              .move(right: mote.x + dx, down: mote.y + dy)
      if mote.bokeh
        bokeh << dot
      else
        distant << dot
      end
    end

    Studio.compose(
      Studio.compose(*distant),
      Studio.compose(*bokeh).blurred(amount: 2.4)
    )
  end

  def render_frame(motes, u)
    bl_x, bl_y = backlight_pos(u)
    Studio.compose(
      build_backlight(u),
      render_shards(u, :back, bl_x, bl_y),
      render_shards(u, :mid, bl_x, bl_y),
      render_shards(u, :front, bl_x, bl_y),
      render_shards(u, :occluder, bl_x, bl_y),
      render_anamorphic_flare(u, bl_x, bl_y),
      render_rock_base(u),
      render_motes(motes, u)
    )
  end
end

Studio.sketch(
  preset: :square,
  paper:  [BacklitKunziteCluster::CANVAS_SIZE, BacklitKunziteCluster::CANVAS_SIZE],
  on:     BacklitKunziteCluster::BG_VOID,
  grain:  0.045,
  seed:   BacklitKunziteCluster::SEED
) do |_stage|
  motes = BacklitKunziteCluster.build_motes

  Asobi.nothing.animate(every: BacklitKunziteCluster::LOOP_DURATION) do |_picture, u|
    BacklitKunziteCluster.render_frame(motes, u)
  end
end
