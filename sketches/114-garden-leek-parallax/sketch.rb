# frozen_string_literal: true

require_relative "../../lib/studio"

# 114 Garden Leek Parallax — Smooth lineless flat-pastel storybook garden (400x300, 12.0s seamless loop)
# Viewed straight-on at eye level across 5 figure-8 camera parallax planes:
# sky/sun/clouds -> rolling meadow hills -> cedar picket fence -> planted furrow with plump kawaii leek
# & companion sprout -> soft-blurred foreground grass silhouettes & drifting petals/pollen.

module GardenLeekParallax
  SEED         = 11_401
  LOOP_SECONDS = 12.0
  TAU          = Studio::Ease::TAU
  OVERSCAN_X   = 280.0

  # Morning picture-book palette (direct hex continuity with 19-kawaii-blinking-leek & 20-kawaii-leek-hi-liz)
  SKY_ZENITH   = "#d4eaf7"
  SKY_MID      = "#e6f3f5"
  SKY_HORIZON  = "#f8f4e6"
  SUN_CORE     = "#fff3bd"
  SUN_HALO     = "#fff9dc"
  SUN_BEAM     = "#fffbe6"
  CLOUD_LIT    = "#fffdf8"
  CLOUD_SHADE  = "#e8f0f4"

  HILL_FAR     = "#c7d9ca"
  HILL_MID     = "#aec8a2"
  HILL_LIT     = "#c2d8b4"
  TREE_FAR     = "#96b58b"
  TREE_SHADE   = "#83a378"

  FENCE_LIT    = "#d9ab82"
  FENCE_RAIL   = "#c49269"
  FENCE_SHADE  = "#ad7d57"
  SHRUB_LIT    = "#85a678"
  SHRUB_DEEP   = "#6f9165"

  SOIL_BACK    = "#7c5b44"
  SOIL_MAIN    = "#684b37"
  SOIL_FRONT   = "#573e2d"
  SOIL_SHADOW  = "#473123"
  PEBBLE_LIT   = "#c2b9aa"
  PEBBLE_DARK  = "#a69d8f"
  CLOVER_MID   = "#85a676"
  CLOVER_DEEP  = "#6c8e5e"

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

  INK          = "#2b2d42"
  CATCHLIGHT   = "#ffffff"
  BLUSH        = "#ffb3c1"
  MOUTH_DEEP   = "#3d2638"
  TONGUE_PINK  = "#ff8fa3"

  STEM_GREEN   = "#688e5e"
  BUD_LIGHT    = "#dce6c6"
  BUD_MID      = "#a6c484"
  PETAL_PINK   = "#ffd6e0"
  PETAL_PEACH  = "#ffcad4"
  PETAL_CREAM  = "#fff3b0"
  FLOWER_GOLD  = "#ffe27a"
  SPARKLE_HI   = "#fff8dc"

  HEART_COLORS = %w[#ff8fa3 #ffb3c1 #ff6b8a #ff9db0].freeze

  FG_GRASS     = "#486b46"
  FG_DARK      = "#385739"

  LEEK_X          = -32.0
  LEEK_GROUND_Y   = 82.0
  LEEK_SCALE      = 0.68
  SPROUT_X        = 68.0
  SPROUT_GROUND_Y = 85.0

  Ease = Studio::Ease
  Geom = Studio::Geometry

  # Figure-8 camera sway mapped across 5 parallax depth planes.
  module CameraParallax
    PLANE_AMPS = [
      [-4.0, -1.5].freeze,
      [-9.5, -2.8].freeze,
      [-15.5, -4.2].freeze,
      [-22.0, -5.8].freeze,
      [-36.0, -9.0].freeze
    ].freeze

    module_function

    def offset(t)
      [Math.sin(t * TAU), Math.sin(t * 2.0 * TAU)]
    end

    def shift(art, plane_idx, cam_x, cam_y)
      ax, ay = PLANE_AMPS.fetch(plane_idx)
      art.move(right: cam_x * ax, down: cam_y * ay)
    end
  end

  # Planes 0, 1, and 2: sky/sun/clouds, rolling meadow hills/trees/sunbeams, and cedar picket fence/shrubs.
  module BackdropPlanes
    module_function

    def build_sky_base
      sky_upper = Studio::Color.lerp(SKY_ZENITH, SKY_MID, 0.5)
      sky_lower = Studio::Color.lerp(SKY_MID, SKY_HORIZON, 0.5)

      upper_pts = [
        [-OVERSCAN_X, -76.0], [-145.0, -84.0], [-5.0, -76.0], [135.0, -82.0], [OVERSCAN_X, -72.0],
        [OVERSCAN_X, 180.0], [-OVERSCAN_X, 180.0]
      ]
      mid_pts = [
        [-OVERSCAN_X, -42.0], [-140.0, -52.0], [0.0, -44.0], [140.0, -50.0], [OVERSCAN_X, -38.0],
        [OVERSCAN_X, 180.0], [-OVERSCAN_X, 180.0]
      ]
      lower_pts = [
        [-OVERSCAN_X, -14.0], [-135.0, -24.0], [5.0, -16.0], [145.0, -24.0], [OVERSCAN_X, -14.0],
        [OVERSCAN_X, 180.0], [-OVERSCAN_X, 180.0]
      ]
      hor_pts = [
        [-OVERSCAN_X, 14.0], [-130.0, 2.0], [10.0, 10.0], [150.0, -2.0], [OVERSCAN_X, 8.0],
        [OVERSCAN_X, 180.0], [-OVERSCAN_X, 180.0]
      ]

      zenith = Asobi.rect(OVERSCAN_X * 2.0, 360.0).colored(SKY_ZENITH)
      sky_bands = Studio.compose(
        Geom.world_path(upper_pts, smooth: true, closed: true).colored(sky_upper),
        Geom.world_path(mid_pts, smooth: true, closed: true).colored(SKY_MID),
        Geom.world_path(lower_pts, smooth: true, closed: true).colored(sky_lower),
        Geom.world_path(hor_pts, smooth: true, closed: true).colored(SKY_HORIZON)
      ).blurred(3.8)

      sun_x = 118.0
      sun_y = -76.0
      sun = Studio.compose(
        Asobi.circle(68.0).colored(SUN_BEAM).opacity(0.32).blurred(2.8),
        Asobi.circle(42.0).colored(SUN_HALO).opacity(0.56),
        Asobi.circle(25.0).colored(SUN_CORE)
      ).move(right: sun_x, down: sun_y)

      Studio.compose(zenith, sky_bands, sun)
    end

    def build_clouds(rng)
      [
        { x0: -165.0, y: -96.0, scale: 0.92, cycles: 1 },
        { x0: 15.0,   y: -110.0, scale: 0.72, cycles: 1 },
        { x0: 195.0,  y: -58.0, scale: 0.80, cycles: 1 },
        { x0: -25.0,  y: -62.0, scale: 0.62, cycles: 1 }
      ].map do |spec|
        puffs = [
          [-26.0, 4.0, 16.0], [-10.0, -6.0, 21.0], [12.0, -4.0, 19.0], [28.0, 5.0, 14.0]
        ]
        shade = puffs.map do |px, py, rad|
          Asobi.circle(rad).colored(CLOUD_SHADE).move(right: px, down: py + 3.5)
        end
        body = puffs.map do |px, py, rad|
          Asobi.circle(rad).colored(CLOUD_LIT).move(right: px, down: py)
        end
        flat = Asobi.ellipse(68.0, 14.0).colored(CLOUD_SHADE).move(down: 10.0) +
               Asobi.ellipse(66.0, 12.0).colored(CLOUD_LIT).move(down: 7.5)
        art = Studio.compose(shade, flat, body).scale(spec[:scale])
        spec.merge(art:, bob_phase: rng.rand(0.0..TAU))
      end
    end

    def render_clouds(clouds, t)
      wrap_w = 560.0
      clouds.map do |cloud|
        x = ((cloud[:x0] + t * cloud[:cycles] * wrap_w + wrap_w * 0.5) % wrap_w) - wrap_w * 0.5
        y = cloud[:y] + Math.sin(t * TAU + cloud[:bob_phase]) * 2.2
        cloud[:art].move(right: x, down: y)
      end.reduce(Asobi.nothing, :+)
    end

    def build_hills_and_trees
      far_hill_pts = [
        [-OVERSCAN_X, 24.0], [-210.0, 8.0], [-125.0, 22.0], [-35.0, 4.0],
        [60.0, 20.0], [150.0, 2.0], [225.0, 14.0], [OVERSCAN_X, 22.0],
        [OVERSCAN_X, 180.0], [-OVERSCAN_X, 180.0]
      ]
      far_hill = Geom.world_path(far_hill_pts, smooth: true, closed: true).colored(HILL_FAR)

      # Soft angled morning sunbeam washes fanning gently from the sun disk.
      beams = [
        [[118.0, -76.0], [-45.0, 145.0], [5.0, 145.0], [126.0, -70.0]],
        [[124.0, -72.0], [52.0, 145.0], [108.0, 145.0], [134.0, -68.0]],
        [[112.0, -78.0], [-155.0, 130.0], [-115.0, 130.0], [116.0, -72.0]]
      ].map.with_index do |pts, idx|
        Geom.world_path(pts, smooth: false, closed: true)
            .colored(SUN_BEAM)
            .opacity(idx == 1 ? 0.18 : 0.11)
            .blurred(2.2)
      end

      # Varied organic distant treeline clusters nestled along the far_hill crest behind mid_hill.
      copse_clusters = [
        [-214.0, 20.0, 1.05], [-174.0, 22.0, 0.85], [-86.0, 20.0, 0.82],
        [-38.0, 16.0, 0.96], [108.0, 18.0, 0.88], [158.0, 12.0, 1.12], [222.0, 21.0, 0.94]
      ].map do |cx, cy, sc|
        mound = Studio.compose(
          Asobi.ellipse(38.0, 24.0).colored(TREE_SHADE).move(right: cx + 4.0, down: cy + 2.0),
          Asobi.circle(13.0).colored(TREE_FAR).move(right: cx - 10.0, down: cy + 1.0),
          Asobi.ellipse(26.0, 28.0).colored(TREE_FAR).move(right: cx, down: cy - 3.0),
          Asobi.circle(11.0).colored(TREE_FAR).move(right: cx + 11.0, down: cy + 2.0),
          Asobi.ellipse(16.0, 12.0).colored(HILL_LIT).opacity(0.85).move(right: cx - 5.0, down: cy - 9.0)
        )
        mound.scale(sc, from: [cx, cy + 8.0])
      end

      poplars = [
        [-194.0, 14.0, 12.0, 32.0], [-56.0, 14.0, 10.5, 28.0],
        [130.0, 12.0, 13.0, 36.0], [198.0, 16.0, 11.0, 30.0]
      ].map do |px, py, pw, ph|
        Studio.compose(
          Asobi.ellipse(pw, ph).colored(TREE_SHADE).move(right: px + 2.0, down: py - ph * 0.18),
          Asobi.ellipse(pw * 0.92, ph * 0.96).colored(TREE_FAR).move(right: px, down: py - ph * 0.22),
          Asobi.ellipse(pw * 0.48, ph * 0.45).colored(HILL_LIT).opacity(0.72)
               .move(right: px - pw * 0.18, down: py - ph * 0.36)
        )
      end
      far_trees = Studio.compose(copse_clusters, poplars)

      mid_hill_pts = [
        [-OVERSCAN_X, 46.0], [-195.0, 34.0], [-95.0, 48.0], [10.0, 30.0],
        [118.0, 42.0], [208.0, 28.0], [OVERSCAN_X, 38.0],
        [OVERSCAN_X, 180.0], [-OVERSCAN_X, 180.0]
      ]
      mid_hill = Geom.world_path(mid_hill_pts, smooth: true, closed: true).colored(HILL_MID)

      hill_glow_pts = [
        [-210.0, 42.0], [-95.0, 50.0], [10.0, 33.0], [115.0, 44.0], [210.0, 32.0],
        [210.0, 52.0], [10.0, 46.0], [-210.0, 56.0]
      ]
      hill_glow = Geom.world_path(hill_glow_pts, smooth: true, closed: true)
                      .colored(HILL_LIT).opacity(0.45)

      valley_haze = Asobi.rect(OVERSCAN_X * 2.0, 150.0)
                      .colored(SKY_HORIZON).opacity(0.16).blurred(5.0).move(down: 45.0)

      Studio.compose(far_hill, beams, far_trees, mid_hill, hill_glow, valley_haze)
    end

    def build_fence_and_shrubs(rng)
      rail_top = Asobi.rect(OVERSCAN_X * 2.0, 7.5).colored(FENCE_SHADE).move(down: 41.5) +
                 Asobi.rect(OVERSCAN_X * 2.0, 6.0).colored(FENCE_RAIL).move(down: 40.0)
      rail_bot = Asobi.rect(OVERSCAN_X * 2.0, 7.5).colored(FENCE_SHADE).move(down: 64.5) +
                 Asobi.rect(OVERSCAN_X * 2.0, 6.0).colored(FENCE_RAIL).move(down: 63.0)

      pickets = (-12..12).map do |idx|
        px = idx * 22.0
        jitter_h = rng.rand(-2.5..2.5)
        top_y = 22.0 + jitter_h
        cap_cy = top_y + 6.8
        cap_pts = Geom.arc_points(6.8, 6.8, center: [px, cap_cy], start_deg: 180.0, end_deg: 360.0, steps: 12)
        body_pts = cap_pts + [[px + 6.8, 86.0], [px - 6.8, 86.0]]
        shade_cap = Geom.arc_points(6.8, 6.8, center: [px, cap_cy], start_deg: -68.0, end_deg: 0.0, steps: 8)
        shade_pts = shade_cap + [[px + 6.8, 86.0], [px + 2.5, 86.0]]
        Geom.world_path(body_pts, smooth: false, closed: true).colored(FENCE_LIT) +
          Geom.world_path(shade_pts, smooth: false, closed: true).colored(FENCE_SHADE).opacity(0.36)
      end

      shrub_groups = [
        [-215.0, 62.0, 1.15], [-172.0, 66.0, 0.92], [-134.0, 69.0, 0.72],
        [136.0, 68.0, 0.80], [176.0, 64.0, 1.05], [222.0, 60.0, 1.18]
      ].map do |sx, sy, sc|
        base = Studio.compose(
          Asobi.circle(18.0).colored(SHRUB_DEEP).move(right: sx + 4.0, down: sy + 4.0),
          Asobi.circle(17.0).colored(SHRUB_LIT).move(right: sx - 12.0, down: sy + 4.0),
          Asobi.circle(20.0).colored(SHRUB_LIT).move(right: sx, down: sy - 4.0),
          Asobi.circle(15.0).colored(SHRUB_LIT).move(right: sx + 14.0, down: sy + 5.0),
          Asobi.circle(10.0).colored(HILL_LIT).move(right: sx - 5.0, down: sy - 11.0)
        )
        base.scale(sc, from: [sx, sy])
      end

      # Tiny pastel meadow wildflowers tucked along the lower shrubs & fence base.
      flower_colors = [PETAL_CREAM, PETAL_PINK, CLOUD_LIT]
      wildflowers = Array.new(12) do |idx|
        fx = idx < 6 ? rng.rand(-225.0..-98.0) : rng.rand(96.0..225.0)
        fy = rng.rand(58.0..76.0)
        petal_c = flower_colors[idx % flower_colors.length]
        petals = (0...5).map do |p_idx|
          px, py = Geom.polar_point(2.8, p_idx * 72.0, origin: [fx, fy])
          Asobi.circle(1.9).colored(petal_c).move(right: px, down: py)
        end
        Studio.compose(petals, Asobi.circle(1.4).colored(FLOWER_GOLD).move(right: fx, down: fy))
      end

      Studio.compose(rail_top, rail_bot, pickets, shrub_groups, wildflowers)
    end
  end

  # Smooth planted cocoa soil furrow split behind and in front of the hero leek & sprout.
  module GardenFurrow
    module_function

    def build_back
      pts = [
        [-OVERSCAN_X, 78.0], [-185.0, 68.0], [-75.0, 74.0], [18.0, 66.0],
        [120.0, 75.0], [210.0, 68.0], [OVERSCAN_X, 76.0],
        [OVERSCAN_X, 180.0], [-OVERSCAN_X, 180.0]
      ]
      mound = Geom.world_path(pts, smooth: true, closed: true).colored(SOIL_BACK)

      tufts = [
        { x: -146.0, y: 71.0, scale: 0.92, bud: PETAL_CREAM },
        { x: -102.0, y: 73.0, scale: 0.78, bud: nil },
        { x: 124.0,  y: 74.5, scale: 0.88, bud: PETAL_PINK },
        { x: 170.0,  y: 71.5, scale: 0.80, bud: nil }
      ].map do |tuft|
        leaf_l = Geom.world_path(
          Geom.tapered_ribbon(
            Geom.cubic_bezier([0.0, 0.0], [-4.0, -4.5], [-7.5, -7.5], [-9.5, -6.0], steps: 8),
            start_hw: 1.9, end_hw: 0.7, caps: :end
          ), smooth: true, closed: true
        ).colored(CLOVER_MID)
        leaf_r = Geom.world_path(
          Geom.tapered_ribbon(
            Geom.cubic_bezier([0.0, 0.0], [3.8, -5.0], [7.2, -8.5], [9.2, -6.8], steps: 8),
            start_hw: 1.8, end_hw: 0.7, caps: :end
          ), smooth: true, closed: true
        ).colored(STALK_FRESH)
        leaf_c = Geom.world_path(
          Geom.tapered_ribbon(
            Geom.cubic_bezier([0.0, 0.0], [-1.0, -5.0], [1.2, -8.5], [0.8, -10.5], steps: 8),
            start_hw: 1.6, end_hw: 0.6, caps: :end
          ), smooth: true, closed: true
        ).colored(LEAF_MID)
        bud = tuft[:bud] ? Asobi.circle(2.1).colored(tuft[:bud]).move(right: 0.8, down: -11.2) : Asobi.nothing
        Studio.compose(leaf_l, leaf_r, leaf_c, bud)
              .scale(tuft[:scale])
              .move(right: tuft[:x], down: tuft[:y])
      end

      Studio.compose(tufts, mound)
    end

    def build_soil_nest(cx, cy, width:, height:)
      hollow = Asobi.ellipse(width * 0.96, height * 0.82).colored(SOIL_SHADOW).opacity(0.45)
                 .move(right: cx, down: cy + 0.5)
      lip = Asobi.ellipse(width * 1.12, height * 0.78).colored(SOIL_BACK)
              .move(right: cx, down: cy + height * 0.25)
      front_mound = Asobi.ellipse(width * 1.06, height * 0.82).colored(SOIL_MAIN)
                      .move(right: cx, down: cy + height * 0.42)
      Studio.compose(hollow, lip, front_mound)
    end

    def build_front(rng)
      main_pts = [
        [-OVERSCAN_X, 92.0], [-180.0, 82.0], [-72.0, 86.0], [14.0, 80.0],
        [118.0, 88.0], [208.0, 81.0], [OVERSCAN_X, 90.0],
        [OVERSCAN_X, 180.0], [-OVERSCAN_X, 180.0]
      ]
      main_soil = Geom.world_path(main_pts, smooth: true, closed: true).colored(SOIL_MAIN)

      leek_nest = build_soil_nest(LEEK_X, LEEK_GROUND_Y - 1.5, width: 52.0, height: 11.5)
      sprout_nest = build_soil_nest(SPROUT_X, SPROUT_GROUND_Y - 1.0, width: 24.0, height: 6.5)

      lip_pts = [
        [-OVERSCAN_X, 114.0], [-165.0, 106.0], [-55.0, 112.0], [45.0, 104.0],
        [155.0, 110.0], [OVERSCAN_X, 106.0],
        [OVERSCAN_X, 180.0], [-OVERSCAN_X, 180.0]
      ]
      front_lip = Geom.world_path(lip_pts, smooth: true, closed: true).colored(SOIL_FRONT)

      pebbles = Array.new(11) do |idx|
        px = rng.rand(-215.0..215.0)
        py = rng.rand(94.0..136.0)
        rx = rng.rand(4.0..7.5)
        ry = rx * rng.rand(0.55..0.72)
        color = idx.even? ? PEBBLE_LIT : PEBBLE_DARK
        Asobi.ellipse(rx * 2.0, ry * 2.0).colored(color).move(right: px, down: py)
      end

      clovers = [-156.0, -96.0, 26.0, 128.0, 174.0].map do |cx|
        cy = rng.rand(96.0..118.0)
        Studio.compose(
          Asobi.circle(3.8).colored(CLOVER_DEEP).move(right: cx + 3.2, down: cy + 1.0),
          Asobi.circle(4.2).colored(CLOVER_MID).move(right: cx - 3.0, down: cy),
          Asobi.circle(4.0).colored(CLOVER_MID).move(right: cx, down: cy - 3.2)
        )
      end

      Studio.compose(main_soil, leek_nest, sprout_nest, front_lip, pebbles, clovers)
    end
  end

  # Smooth organic kawaii leek mirroring 19-kawaii-blinking-leek / 20-kawaii-leek-hi-liz
  # with base-anchored squash-and-stretch, glance right, blinks, ^ ^ happy eyes, and clipped "D" mouth.
  module HeroLeek
    module_function

    def build_leaf_blade(ctrl1, ctrl2, tip, start_hw:, end_hw:, fill:, fold_color:, fold_offset: 2.5)
      spine = Geom.cubic_bezier([0.0, 0.0], ctrl1, ctrl2, tip, steps: 20)
      poly = Geom.tapered_ribbon(spine, start_hw:, end_hw:, caps: :end)
      blade = Geom.world_path(poly, smooth: true, closed: true).colored(fill)

      fold_spine = (0..12).map do |idx|
        u = 0.08 + (idx / 12.0) * 0.74
        pt_x, pt_y = Geom.cubic_point([0.0, 0.0], ctrl1, ctrl2, tip, u)
        tan_x, tan_y = Geom.cubic_tangent([0.0, 0.0], ctrl1, ctrl2, tip, u)
        len = Math.hypot(tan_x, tan_y)
        shift = fold_offset * (0.75 - 0.5 * u)
        len > 1e-4 ? [pt_x - tan_y / len * shift, pt_y + tan_x / len * shift] : [pt_x, pt_y]
      end
      fold = Geom.world_path(fold_spine, smooth: true, closed: false)
               .outlined(fold_color, width: 1.5)
               .opacity(0.28)

      blade + fold
    end

    def build_parts
      leaves = {
        left: build_leaf_blade(
          [-9.0, -44.0], [-36.0, -86.0], [-74.0, -86.0],
          start_hw: 13.5, end_hw: 4.4, fill: LEAF_MID, fold_color: LEAF_DEEP, fold_offset: 3.0
        ),
        center: build_leaf_blade(
          [-4.0, -46.0], [0.0, -92.0], [18.0, -116.0],
          start_hw: 14.5, end_hw: 4.8, fill: STALK_FRESH, fold_color: LEAF_HIGH, fold_offset: -3.2
        ),
        right: build_leaf_blade(
          [8.0, -42.0], [36.0, -80.0], [72.0, -78.0],
          start_hw: 13.0, end_hw: 4.2, fill: LEAF_MID, fold_color: LEAF_DEEP, fold_offset: -2.8
        )
      }

      rootlets = [
        [[-15.0, -4.0], [-19.0, 2.0], [-23.0, 6.5]],
        [[-9.0, -3.0], [-11.5, 3.5], [-13.0, 8.5]],
        [[-3.0, -2.5], [-3.5, 4.0], [-5.0, 9.5]],
        [[3.5, -2.5], [4.5, 4.0], [3.5, 9.0]],
        [[10.0, -3.0], [12.0, 3.5], [14.5, 8.0]],
        [[16.0, -4.0], [20.5, 1.5], [24.0, 6.0]]
      ].map do |pts|
        Geom.world_path(pts, smooth: true, closed: false).outlined(ROOT_COLOR, width: 1.9)
      end.reduce(Asobi.nothing, :+)

      { leaves:, rootlets:, body: build_body }
    end

    def build_body
      stalk_pts = [
        [-25.0, -126.0], [-26.5, -90.0], [-28.5, -56.0], [-37.0, -26.0],
        [-32.5, -5.0], [-14.0, 2.0], [0.0, 3.0], [14.0, 2.0],
        [32.5, -5.0], [37.0, -26.0], [28.5, -56.0], [26.5, -90.0],
        [25.0, -126.0], [0.0, -129.0]
      ]
      stalk_shape = Geom.world_path(stalk_pts, smooth: true, closed: true)
      base_silhouette = stalk_shape.colored(STALK_SAGE)

      sheath_top = Asobi::Path.build do |pen|
        pen.move(-34.0, -142.0)
        pen.line(34.0, -142.0)
        pen.line(34.0, -118.0)
        pen.curve(16.0, -108.0, -16.0, -108.0, -34.0, -118.0)
        pen.close
      end.colored(STALK_FRESH)

      wrap_left = Asobi::Path.build do |pen|
        pen.move(-34.0, -142.0)
        pen.line(-8.5, -142.0)
        pen.curve(-10.0, -128.0, -14.0, -117.0, -34.0, -114.0)
        pen.close
      end.colored(LEAF_MID)

      wrap_right = Asobi::Path.build do |pen|
        pen.move(34.0, -142.0)
        pen.line(8.5, -142.0)
        pen.curve(10.0, -128.0, 14.0, -117.0, 34.0, -114.0)
        pen.close
      end.colored(LEAF_MID)

      sage_collar = Asobi::Path.build do |pen|
        pen.move(-36.0, -116.0)
        pen.curve(-16.0, -105.0, 16.0, -105.0, 36.0, -116.0)
        pen.line(38.0, -76.0)
        pen.line(-38.0, -76.0)
        pen.close
      end.colored(STALK_SAGE)

      collar_highlight = Asobi::Path.build do |pen|
        pen.move(-24.0, -111.5)
        pen.curve(-10.0, -106.5, 10.0, -106.5, 24.0, -111.5)
      end.outlined(LEAF_HIGH, width: 1.4).opacity(0.36)

      stalk_shade = Asobi::Path.build do |pen|
        pen.move(14.5, -112.0)
        pen.line(38.0, -112.0)
        pen.line(38.0, -52.0)
        pen.line(18.0, -52.0)
        pen.curve(17.0, -72.0, 15.5, -92.0, 14.5, -112.0)
        pen.close
      end.colored(STALK_FRESH).opacity(0.28)

      celadon_band = Asobi::Path.build do |pen|
        pen.move(-38.0, -90.0)
        pen.curve(-16.0, -78.0, 16.0, -78.0, 38.0, -90.0)
        pen.line(42.0, 10.0)
        pen.line(-42.0, 10.0)
        pen.close
      end.colored(STALK_PALE)

      bulb_fill = Asobi::Path.build do |pen|
        pen.move(-40.0, -64.0)
        pen.curve(-16.0, -52.0, 16.0, -52.0, 40.0, -64.0)
        pen.line(42.0, 10.0)
        pen.line(-42.0, 10.0)
        pen.close
      end.colored(BULB_CREAM)

      bulb_shade_pts = [
        [26.0, -50.0], [36.2, -25.0], [31.8, -5.5], [13.5, 1.8],
        [-2.0, 2.6], [10.5, -4.0], [23.5, -16.0], [26.5, -34.0]
      ]
      bulb_shade = Geom.world_path(bulb_shade_pts, smooth: true, closed: true)
                     .colored(BULB_SHADE).opacity(0.75)

      bulb_highlight = Asobi.ellipse(10.0, 24.0).colored(BULB_LIGHT).opacity(0.82)
                         .rotate(-12.0)
                         .move(right: -21.5, down: -30.0)

      inner_layers = Studio.compose(
        sheath_top, wrap_left, wrap_right, sage_collar, collar_highlight,
        stalk_shade, celadon_band, bulb_fill, bulb_shade, bulb_highlight
      ).clipped_by(stalk_shape)

      Studio.compose(base_silhouette, inner_layers)
    end

    def blink_amount(t)
      single = Ease.periodic_pulse(t, 1.6 / LOOP_SECONDS, 0.015, 0.018)
      dbl_a  = Ease.periodic_pulse(t, 3.1 / LOOP_SECONDS, 0.014, 0.017)
      dbl_b  = Ease.periodic_pulse(t, 3.5 / LOOP_SECONDS, 0.014, 0.017)
      happy  = Ease.periodic_pulse(t, 9.6 / LOOP_SECONDS, 0.015, 0.019)
      [single, dbl_a, dbl_b, happy].max
    end

    def bounce_kinematics(sec)
      # Beat 3: anticipation dip -> elastic upward bounce -> soft landing settle.
      dip = Ease.window(sec, start_s: 5.85, in_s: 0.14, hold_s: 0.04, out_s: 0.12,
                        ease_in: :in_out_sine, ease_out: :in_out_sine)
      pop = Ease.window(sec, start_s: 6.10, in_s: 0.24, hold_s: 0.16, out_s: 0.36,
                        ease_in: :out_cubic, ease_out: :in_out_sine)
      settle = Ease.window(sec, start_s: 6.76, in_s: 0.12, hold_s: 0.0, out_s: 0.20,
                           ease_in: :in_out_sine, ease_out: :in_out_sine)
      {
        hop_y: 12.5 * pop,
        sq_x: 1.0 + 0.085 * dip - 0.075 * pop + 0.04 * settle,
        sq_y: 1.0 - 0.095 * dip + 0.085 * pop - 0.045 * settle
      }
    end

    def render(parts, t:, sec:)
      breath = Math.sin(t * 3.0 * TAU)
      bounce = bounce_kinematics(sec)
      blink = blink_amount(t)

      glance = Ease.window(sec, start_s: 4.15, in_s: 0.35, hold_s: 1.25, out_s: 0.35,
                           ease_in: :in_out_cubic, ease_out: :in_out_cubic)
      happy_eyes = Ease.window(sec, start_s: 6.10, in_s: 0.22, hold_s: 2.35, out_s: 0.30,
                               ease_in: :out_back, ease_out: :in_out_sine)
      mouth_open = Ease.window(sec, start_s: 6.00, in_s: 0.38, hold_s: 4.25, out_s: 0.55,
                               ease_in: :out_back, ease_out: :in_out_cubic)
      blush_boost = Ease.window(sec, start_s: 5.95, in_s: 0.42, hold_s: 4.30, out_s: 0.60,
                                ease_in: :in_out_sine, ease_out: :in_out_sine)
      flutter_env = Ease.window(sec, start_s: 5.95, in_s: 0.35, hold_s: 2.40, out_s: 0.65,
                                ease_in: :in_out_sine, ease_out: :in_out_sine)

      leaves = parts[:leaves]
      flutter = Math.sin(t * 14.0 * TAU) * 5.2 * flutter_env
      sway_l = Math.sin(t * 2.0 * TAU) * 3.2 - flutter
      sway_c = Math.sin(t * 2.0 * TAU - 0.65) * 2.4 + flutter * 0.45
      sway_r = Math.sin(t * 2.0 * TAU - 1.35) * 3.4 + flutter

      back_leaves = Studio.compose(
        leaves[:left].rotate(sway_l).move(right: -12.0, down: -120.0),
        leaves[:right].rotate(sway_r).move(right: 12.0, down: -120.0),
        leaves[:center].rotate(sway_c).move(right: 0.0, down: -124.0)
      )

      face = render_face(blink:, glance:, happy_eyes:, mouth_open:, blush_boost:)
      scale_x = (1.0 - 0.012 * breath) * bounce[:sq_x] * LEEK_SCALE
      scale_y = (1.0 + 0.015 * breath) * bounce[:sq_y] * LEEK_SCALE

      shadow = Asobi.ellipse(62.0 * (1.0 - 0.14 * (bounce[:hop_y] / 12.5)), 11.0)
                 .colored(SOIL_SHADOW).opacity(0.36)
                 .move(right: LEEK_X, down: LEEK_GROUND_Y + 2.0)

      tilt_deg = 2.8 * glance
      character = Studio.compose(parts[:rootlets], back_leaves, parts[:body], face)
                    .scale(width: scale_x, height: scale_y)
                    .rotate(tilt_deg)
                    .move(right: LEEK_X, down: LEEK_GROUND_Y - bounce[:hop_y])

      shadow + character
    end

    def render_face(blink:, glance:, happy_eyes:, mouth_open:, blush_boost:)
      eye_y = -46.0
      gaze_x = 5.4 * glance

      blush_l = Asobi.ellipse(14.0, 8.2).colored(BLUSH).opacity(0.62 + 0.26 * blush_boost)
                  .move(right: -23.0 + gaze_x * 0.35, down: eye_y + 10.5)
      blush_r = Asobi.ellipse(14.0, 8.2).colored(BLUSH).opacity(0.62 + 0.26 * blush_boost)
                  .move(right: 23.0 + gaze_x * 0.35, down: eye_y + 10.5)

      eye_l = render_eye(-15.0 + gaze_x, eye_y, blink:, happy_eyes:, glance:)
      eye_r = render_eye(15.0 + gaze_x, eye_y, blink:, happy_eyes:, glance:)
      mouth = render_mouth(eye_y, mouth_open:, gaze_x:, glance:)

      Studio.compose(blush_l, blush_r, eye_l, eye_r, mouth)
    end

    def render_eye(cx, cy, blink:, happy_eyes:, glance:)
      if happy_eyes >= 0.40
        lift = 4.2 * [happy_eyes, 1.0].min
        arc_pts = [[cx - 5.6, cy + 1.8], [cx, cy - lift], [cx + 5.6, cy + 1.8]]
        return Geom.world_path(arc_pts, smooth: true, closed: false).outlined(INK, width: 2.8)
      end

      if blink >= 0.55
        arc_pts = [[cx - 5.2, cy + 0.2], [cx, cy + 2.4], [cx + 5.2, cy + 0.2]]
        return Geom.world_path(arc_pts, smooth: true, closed: false).outlined(INK, width: 2.6)
      end

      open_scale = Ease.lerp(1.0, 0.16, blink / 0.55)
      iris = Asobi.ellipse(9.6, 11.6 * open_scale).colored(INK).move(right: cx, down: cy)
      return iris if open_scale < 0.45

      spark_a = Asobi.circle(2.1).colored(CATCHLIGHT)
                  .move(right: cx - 1.8 + 3.2 * glance, down: cy - 2.3 * open_scale)
      spark_b = Asobi.circle(0.9).colored(CATCHLIGHT)
                  .move(right: cx + 1.9 + 0.5 * glance, down: cy + 2.0 * open_scale)
      Studio.compose(iris, spark_a, spark_b)
    end

    def render_mouth(eye_y, mouth_open:, gaze_x:, glance:)
      mouth_y = eye_y + 8.5
      mx = gaze_x * 0.45

      if mouth_open <= 0.04
        return Geom.world_path(
          [
            [mx - (5.2 - 1.2 * glance), mouth_y + 0.7 * glance],
            [mx + 0.4 * glance, mouth_y + 3.8 - 1.0 * glance],
            [mx + (5.2 - 0.8 * glance), mouth_y - 0.9 * glance]
          ],
          smooth: true, closed: false
        ).outlined(INK, width: 2.4)
      end

      clamped = [mouth_open, 1.0].min
      mw = Ease.lerp(5.2, 6.8, clamped)
      top_y = mouth_y - 0.8 * clamped
      dip_y = top_y + 1.1
      bot_y = top_y + 9.4 * mouth_open

      cavity = Asobi::Path.build do |pen|
        pen.move(mx - mw, top_y)
        pen.curve(mx - mw * 0.4, dip_y, mx + mw * 0.4, dip_y, mx + mw, top_y)
        pen.curve(mx + mw * 1.05, top_y + (bot_y - top_y) * 0.85,
                  mx + mw * 0.55, bot_y,
                  mx, bot_y)
        pen.curve(mx - mw * 0.55, bot_y,
                  mx - mw * 1.05, top_y + (bot_y - top_y) * 0.85,
                  mx - mw, top_y)
        pen.close
      end

      fill = cavity.colored(MOUTH_DEEP)
      rim = cavity.outlined(INK, width: 2.0)
      return fill + rim unless mouth_open > 0.28

      tongue_r = 4.6 * [mouth_open, 1.05].min
      tongue = Asobi.ellipse(tongue_r * 2.15, tongue_r * 1.50)
                 .colored(TONGUE_PINK)
                 .move(right: mx, down: bot_y - tongue_r * 0.15)
                 .clipped_by(cavity)
      Studio.compose(fill, tongue, rim)
    end
  end

  # Little companion sprout beside the leek: wiggles playfully in Beat 2, then blooms into a 5-petal pastel flower.
  module CompanionSprout
    module_function

    def render(t:, sec:)
      wiggle_env = Ease.window(sec, start_s: 4.10, in_s: 0.25, hold_s: 1.45, out_s: 0.25,
                               ease_in: :in_out_sine, ease_out: :in_out_sine)
      bloom = Ease.window(sec, start_s: 6.00, in_s: 0.65, hold_s: 4.35, out_s: 0.65,
                          ease_in: :out_back, ease_out: :in_out_cubic)

      wiggle_deg = Math.sin(t * 16.0 * TAU) * 9.5 * wiggle_env
      sway_deg = Math.sin(t * 2.0 * TAU - 0.8) * 3.0 + wiggle_deg

      stem_top_y = -28.0 - 11.0 * [bloom, 0.0].max
      spine = Geom.cubic_bezier([0.0, 0.0], [-2.5, stem_top_y * 0.45], [3.0, stem_top_y * 0.78], [0.0, stem_top_y],
                                steps: 12)
      stem = Geom.world_path(Geom.tapered_ribbon(spine, start_hw: 3.0, end_hw: 2.0, caps: :end),
                             smooth: true, closed: true).colored(STEM_GREEN)

      leaf_l_spine = Geom.cubic_bezier([-1.0, -11.0], [-9.0, -15.0], [-14.0, -21.0], [-17.0, -17.0], steps: 10)
      leaf_r_spine = Geom.cubic_bezier([1.0, -13.0], [9.0, -18.0], [14.0, -24.0], [17.0, -20.0], steps: 10)
      leaf_l = Geom.world_path(Geom.tapered_ribbon(leaf_l_spine, start_hw: 2.6, end_hw: 1.6, caps: :end),
                               smooth: true, closed: true).colored(STALK_FRESH)
      leaf_r = Geom.world_path(Geom.tapered_ribbon(leaf_r_spine, start_hw: 2.4, end_hw: 1.5, caps: :end),
                               smooth: true, closed: true).colored(LEAF_MID)

      head = if bloom <= 0.14
               bud_r = 6.2 + bloom * 8.0
               Studio.compose(
                 Asobi.ellipse(bud_r * 1.6, bud_r * 2.0).colored(BUD_MID),
                 Asobi.ellipse(bud_r * 0.9, bud_r * 1.2).colored(BUD_LIGHT).move(right: -1.6, down: -1.4)
               ).move(down: stem_top_y - 4.0)
             else
               amt = bloom.clamp(0.0, 1.15)
               petal_dist = 8.4 * amt
               petal_r = 6.4 * (0.45 + 0.55 * amt.clamp(0.0, 1.0))
               petals = (0...5).map do |idx|
                 ang = idx * 72.0 - 90.0
                 px, py = Geom.polar_point(petal_dist, ang)
                 tone = idx.even? ? PETAL_PINK : PETAL_PEACH
                 Asobi.ellipse(petal_r * 1.85, petal_r * 2.15).colored(tone)
                      .rotate(ang + 90.0)
                      .move(right: px, down: py)
               end
               center = Asobi.circle(5.6 * amt.clamp(0.0, 1.05)).colored(FLOWER_GOLD) +
                        Asobi.circle(2.2 * amt.clamp(0.0, 1.0)).colored(SPARKLE_HI).move(right: -1.4, down: -1.4)
               Studio.compose(petals, center).move(down: stem_top_y - 3.0)
             end

      shadow = Asobi.ellipse(22.0, 6.0).colored(SOIL_SHADOW).opacity(0.28)
                 .move(right: SPROUT_X, down: SPROUT_GROUND_Y + 1.5)
      sprout = Studio.compose(stem, leaf_l, leaf_r, head)
                 .rotate(sway_deg)
                 .move(right: SPROUT_X, down: SPROUT_GROUND_Y)

      shadow + sprout
    end
  end

  # Smooth floating pastel hearts & twinkling golden sparkles celebrating Beat 3 inside Plane 3.
  module CelebrationFX
    module_function

    def render(t:, sec:)
      hearts = [
        { start_s: 6.05, life_s: 4.10, x: -78.0, y: -82.0, size: 12.2, rise: 38.0, sway: 6.5, color: HEART_COLORS[0] },
        { start_s: 6.45, life_s: 3.90, x: 26.0,  y: -74.0, size: 11.0, rise: 38.0, sway: -6.0, color: HEART_COLORS[1] },
        { start_s: 6.90, life_s: 3.80, x: -34.0, y: -96.0, size: 14.0, rise: 36.0, sway: 5.0, color: HEART_COLORS[2] },
        { start_s: 7.35, life_s: 3.45, x: 56.0,  y: -26.0, size: 9.8,  rise: 36.0, sway: -4.5, color: HEART_COLORS[3] }
      ].map do |ht|
        local = (sec - ht[:start_s]) / ht[:life_s]
        next Asobi.nothing if local <= 0.0 || local >= 1.0

        alpha = [Ease.clamp(local / 0.16), Ease.clamp((1.0 - local) / 0.28)].min
        next Asobi.nothing if alpha <= 0.02

        scale_pop = 0.45 + 0.55 * Ease.out_back(Ease.clamp(local / 0.22))
        rise_y = Ease.out_cubic(local) * ht[:rise]
        sway_x = Math.sin(t * 2.0 * TAU + ht[:start_s]) * ht[:sway]
        sz = ht[:size] * scale_pop

        heart_body = Asobi.heart(sz).colored(ht[:color])
        specular = Asobi.ellipse(sz * 0.18, sz * 0.11).colored(CATCHLIGHT).opacity(0.65)
                     .rotate(-28.0)
                     .move(right: -sz * 0.22, down: -sz * 0.21)

        Studio.compose(heart_body, specular)
              .opacity(alpha * 0.94)
              .move(right: ht[:x] + sway_x, down: ht[:y] - rise_y)
      end

      sparkles = [
        { x: 46.0,  y: 26.0,   center: 6.5 / LOOP_SECONDS, r: 6.0, color: FLOWER_GOLD },
        { x: 92.0,  y: 22.0,   center: 7.1 / LOOP_SECONDS, r: 5.2, color: SPARKLE_HI },
        { x: 68.0,  y: 8.0,    center: 7.8 / LOOP_SECONDS, r: 6.4, color: FLOWER_GOLD },
        { x: -98.0, y: -76.0,  center: 6.8 / LOOP_SECONDS, r: 5.4, color: FLOWER_GOLD },
        { x: 40.0,  y: -96.0,  center: 7.5 / LOOP_SECONDS, r: 5.0, color: SPARKLE_HI },
        { x: -58.0, y: -124.0, center: 8.4 / LOOP_SECONDS, r: 5.6, color: FLOWER_GOLD }
      ].map do |sp|
        pulse = Ease.periodic_pulse(t, sp[:center], 0.035, 0.055)
        next Asobi.nothing if pulse <= 0.02

        len = sp[:r] * (0.45 + 0.75 * pulse)
        thick = len * 0.34
        spike = Geom.star_spike(len, thick).colored(sp[:color]) +
                Geom.star_spike(len, thick).rotate(90.0).colored(sp[:color])
        spike.opacity(pulse * 0.95).move(right: sp[:x], down: sp[:y] - pulse * 3.0)
      end

      Studio.compose(hearts, sparkles)
    end
  end

  # Plane 4: soft shallow-DOF foreground grass/clover framing corners + drifting sunlit pollen & petals.
  module ForegroundPlane
    module_function

    def build_grass_corners
      [
        [-228.0, 165.0, -214.0, 82.0,  14.0, FG_DARK,  0.0, 2.5],
        [-204.0, 165.0, -182.0, 96.0,  12.5, FG_GRASS, 0.7, 2.8],
        [-182.0, 165.0, -162.0, 114.0, 10.5, FG_DARK,  1.4, 2.3],
        [-248.0, 165.0, -222.0, 62.0,  15.0, FG_GRASS, 2.1, 2.6],
        [228.0,  165.0, 212.0,  80.0,  14.0, FG_DARK,  0.4, 2.4],
        [204.0,  165.0, 180.0,  94.0,  12.5, FG_GRASS, 1.1, 2.7],
        [180.0,  165.0, 158.0,  112.0, 10.5, FG_DARK,  1.9, 2.2],
        [248.0,  165.0, 224.0,  64.0,  15.0, FG_GRASS, 2.6, 2.5]
      ].map do |x0, y0, x1, y1, hw, color, phase, amp|
        dx = x1 - x0
        dy = y1 - y0
        mid_x = dx * 0.5 + (x0.negative? ? 10.0 : -10.0)
        mid_y = dy * 0.5
        spine = Geom.cubic_bezier([0.0, 0.0], [mid_x, mid_y + 12.0], [mid_x, mid_y - 10.0], [dx, dy], steps: 14)
        art = Geom.world_path(Geom.tapered_ribbon(spine, start_hw: hw, end_hw: 2.2, caps: :end),
                              smooth: true, closed: true).colored(color)
        { art:, x0:, y0:, phase:, amp: }
      end
    end

    def render_grass_corners(grass_blades, t)
      grass_blades.map do |blade|
        sway_deg = Math.sin(t * 2.0 * TAU + blade[:phase]) * blade[:amp]
        blade[:art].rotate(sway_deg).move(right: blade[:x0], down: blade[:y0])
      end.reduce(Asobi.nothing, :+).blurred(1.6)
    end

    def build_motes(rng)
      pollen = Array.new(8) do
        {
          kind: :pollen,
          x0: rng.rand(-220.0..220.0),
          y0: rng.rand(-120.0..85.0),
          r: rng.rand(1.6..2.8),
          amp_x: rng.rand(10.0..22.0),
          amp_y: rng.rand(6.0..14.0),
          freq: rng.rand < 0.5 ? 1 : 2,
          phase: rng.rand(0.0..TAU),
          alpha: rng.rand(0.36..0.64),
          color: rng.rand < 0.65 ? SPARKLE_HI : FLOWER_GOLD
        }
      end

      petals = Array.new(3) do |idx|
        {
          kind: :petal,
          x0: rng.rand(-210.0..210.0),
          y0: rng.rand(0.0..340.0),
          cycles: 1,
          sway_amp: rng.rand(12.0..24.0),
          rot0: rng.rand(0.0..360.0),
          phase: idx * 2.1 + rng.rand(0.0..0.8),
          color: idx.even? ? PETAL_PINK : PETAL_PEACH
        }
      end

      pollen + petals
    end

    def render_motes(motes, t)
      motes.map do |mote|
        if mote[:kind] == :pollen
          ang = t * mote[:freq] * TAU + mote[:phase]
          mx = mote[:x0] + Math.sin(ang) * mote[:amp_x]
          my = mote[:y0] + Math.cos(ang) * mote[:amp_y]
          Asobi.circle(mote[:r]).colored(mote[:color])
               .opacity(mote[:alpha] * (0.7 + 0.3 * Math.sin(ang)))
               .move(right: mx, down: my)
        else
          wrap_h = 340.0
          my = ((mote[:y0] + t * mote[:cycles] * wrap_h) % wrap_h) - wrap_h * 0.5
          mx = mote[:x0] + Math.sin(t * 2.0 * TAU + mote[:phase]) * mote[:sway_amp]
          rot = mote[:rot0] + t * 360.0
          Asobi.ellipse(6.5, 3.8).colored(mote[:color])
               .opacity(0.76)
               .blurred(0.5)
               .rotate(rot)
               .move(right: mx, down: my)
        end
      end.reduce(Asobi.nothing, :+)
    end
  end
end

Studio.sketch(preset: :landscape, on: GardenLeekParallax::SKY_ZENITH, grain: false, seed: GardenLeekParallax::SEED) do
  rng = ::Random.new(GardenLeekParallax::SEED)

  sky_base = GardenLeekParallax::BackdropPlanes.build_sky_base
  clouds = GardenLeekParallax::BackdropPlanes.build_clouds(rng)
  hills = GardenLeekParallax::BackdropPlanes.build_hills_and_trees
  fence = GardenLeekParallax::BackdropPlanes.build_fence_and_shrubs(rng)
  furrow_back = GardenLeekParallax::GardenFurrow.build_back
  furrow_front = GardenLeekParallax::GardenFurrow.build_front(rng)
  leek_parts = GardenLeekParallax::HeroLeek.build_parts
  fg_grass = GardenLeekParallax::ForegroundPlane.build_grass_corners
  fg_motes = GardenLeekParallax::ForegroundPlane.build_motes(rng)

  nothing.animate(every: GardenLeekParallax::LOOP_SECONDS) do |_pic, t|
    sec = t * GardenLeekParallax::LOOP_SECONDS
    cam_x, cam_y = GardenLeekParallax::CameraParallax.offset(t)

    plane0 = GardenLeekParallax::CameraParallax.shift(
      Studio.compose(sky_base, GardenLeekParallax::BackdropPlanes.render_clouds(clouds, t)),
      0, cam_x, cam_y
    )
    plane1 = GardenLeekParallax::CameraParallax.shift(hills, 1, cam_x, cam_y)
    plane2 = GardenLeekParallax::CameraParallax.shift(fence, 2, cam_x, cam_y)

    hero_world = Studio.compose(
      furrow_back,
      GardenLeekParallax::HeroLeek.render(leek_parts, t:, sec:),
      GardenLeekParallax::CompanionSprout.render(t:, sec:),
      furrow_front,
      GardenLeekParallax::CelebrationFX.render(t:, sec:)
    )
    plane3 = GardenLeekParallax::CameraParallax.shift(hero_world, 3, cam_x, cam_y)

    plane4 = GardenLeekParallax::CameraParallax.shift(
      Studio.compose(
        GardenLeekParallax::ForegroundPlane.render_grass_corners(fg_grass, t),
        GardenLeekParallax::ForegroundPlane.render_motes(fg_motes, t)
      ),
      4, cam_x, cam_y
    )

    Studio.compose(plane0, plane1, plane2, plane3, plane4)
  end
end
