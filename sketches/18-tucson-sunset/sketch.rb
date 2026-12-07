# frozen_string_literal: true

require_relative "../../lib/studio"

# 18 — Tucson Sunset
# Southwest flat silkscreen poster (480x270 widescreen, 12.0s seamless loop):
# a low autumn sun tucked behind a Tucson mountain saddle radiates frameless
# solid-color stained-glass wedges across the sky while a static ascending line
# of dark sage-charcoal saguaro cacti stands rooted behind a faceted 2D rock ridge.

module TucsonSunset
  # Dry Autumn Southwest Sky Palette (solid flat silkscreen wedges)
  SKY_CREAM     = "#FBF0D9"
  SKY_MARIGOLD  = "#F2B84B"
  SKY_APRICOT   = "#E88D4F"
  SKY_CORAL     = "#D95D39"
  SKY_ROSE      = "#C76B6B"
  SKY_SLATE     = "#5C7A82"

  # Distant Mountain Atmospheric Planes (sun-washed haze for silhouette separation)
  FAR_BASE        = "#D68A6E"
  FAR_SUN         = "#E2A673"
  FAR_SHADOW      = "#A86458"

  # 2D Rock Mountain Planes
  ROCK_OCHRE      = "#C97A40"
  ROCK_TERRACOTTA = "#B55239"
  ROCK_RUST       = "#6E2E26"
  ROCK_UMBER      = "#442220"

  # Saguaro Silhouettes
  SAGUARO_INK     = "#2A3B2C"

  LOOP_DURATION   = 12.0
  SUN_X           = -96.0
  SUN_Y           = 20.0
  SUN_BASE_R      = 34.0

  WEDGE_COUNT     = 32
  WEDGE_DEG       = 360.0 / WEDGE_COUNT
  WEDGE_CYCLE     = 4
  ROTATION_SPAN   = WEDGE_DEG * WEDGE_CYCLE # 45.0 deg = exact 4-wedge symmetry period
  WEDGE_PAD_DEG   = 0.28                    # tiny overlap prevents SVG hairline seams

  SKY_TIERS = [
    {
      r_in:   214.0,
      r_out:  435.0,
      amp:    6.5,
      colors: [SKY_SLATE, SKY_ROSE, SKY_SLATE, SKY_CORAL].freeze
    },
    {
      r_in:   142.0,
      r_out:  220.0,
      amp:    5.2,
      colors: [SKY_ROSE, SKY_CORAL, SKY_APRICOT, SKY_ROSE].freeze
    },
    {
      r_in:   82.0,
      r_out:  148.0,
      amp:    4.0,
      colors: [SKY_CORAL, SKY_APRICOT, SKY_MARIGOLD, SKY_APRICOT].freeze
    },
    {
      r_in:   32.0,
      r_out:  88.0,
      amp:    2.6,
      colors: [SKY_APRICOT, SKY_MARIGOLD, SKY_CREAM, SKY_MARIGOLD].freeze
    }
  ].freeze

  # Piecewise-linear hero mountain ridge climbing diagonally from lower-left to upper-right.
  HERO_RIDGE_PTS = [
    [-245.0, 106.0],
    [-188.0, 90.0],
    [-132.0, 79.0],
    [-74.0, 58.0],
    [-18.0, 42.0],
    [42.0, 18.0],
    [102.0, -4.0],
    [162.0, -24.0],
    [206.0, -34.0],
    [245.0, -22.0]
  ].freeze

  # Thirteen classic saguaro arm silhouettes for the ascending ridge line.
  # Each arm entry is [side (-1 left / +1 right), attach_frac, reach_ratio, rise_ratio].
  SAGUARO_PROFILES = [
    { h: 37.5, w: 4.3, arms: [[-1, 0.46, 0.26, 0.30], [1, 0.58, 0.24, 0.24]] },
    { h: 35.0, w: 4.0, arms: [[1, 0.44, 0.25, 0.32]] },
    { h: 36.0, w: 4.1, arms: [[-1, 0.56, 0.24, 0.26], [1, 0.42, 0.27, 0.34]] },
    { h: 31.0, w: 3.7, arms: [[-1, 0.48, 0.25, 0.28]] },
    { h: 33.5, w: 3.8, arms: [[-1, 0.40, 0.26, 0.35], [1, 0.55, 0.23, 0.25]] },
    { h: 28.0, w: 3.4, arms: [] },
    { h: 32.0, w: 3.6, arms: [[-1, 0.54, 0.25, 0.27], [1, 0.45, 0.26, 0.31]] },
    { h: 29.0, w: 3.4, arms: [[1, 0.50, 0.25, 0.29]] },
    { h: 27.5, w: 3.2, arms: [[-1, 0.44, 0.26, 0.32], [1, 0.60, 0.22, 0.22]] },
    { h: 23.5, w: 2.9, arms: [[-1, 0.50, 0.24, 0.26]] },
    { h: 24.0, w: 2.9, arms: [[-1, 0.56, 0.24, 0.24], [1, 0.43, 0.26, 0.31]] },
    { h: 20.0, w: 2.6, arms: [[1, 0.48, 0.24, 0.27]] },
    { h: 18.0, w: 2.4, arms: [[-1, 0.46, 0.25, 0.30], [1, 0.58, 0.23, 0.23]] }
  ].freeze

  Ease = Studio::Ease
  Geom = Studio::Geometry

  module_function

  def deg_to_rad(deg)
    deg * Math::PI / 180.0
  end

  def polar_pt(radius, deg)
    rad = deg_to_rad(deg)
    [SUN_X + Math.cos(rad) * radius, SUN_Y + Math.sin(rad) * radius]
  end

  # Evaluates the exact hero ridge elevation `y` at horizontal coordinate `x`.
  def ridge_y(x)
    fx = Float(x)
    return HERO_RIDGE_PTS.first[1] if fx <= HERO_RIDGE_PTS.first[0]
    return HERO_RIDGE_PTS.last[1] if fx >= HERO_RIDGE_PTS.last[0]

    HERO_RIDGE_PTS.each_cons(2) do |(x0, y0), (x1, y1)|
      next unless fx.between?(x0, x1)

      u = (fx - x0) / (x1 - x0)
      return y0 + (y1 - y0) * u
    end

    HERO_RIDGE_PTS.last[1]
  end

  # Frameless flat silkscreen stained-glass sky: four concentric faceted rings of
  # solid color wedges rotating smoothly by one 4-wedge symmetry period (45 deg)
  # with gentle outward-traveling radial breath.
  def render_stained_glass_sky(t)
    rot_deg = t * ROTATION_SPAN
    phase = t * Ease::TAU

    tiers = SKY_TIERS.each_with_index.map do |tier, tier_idx|
      # Outward-traveling subtle radial pulse (innermost tier leads).
      wave_idx = SKY_TIERS.length - 1 - tier_idx
      breath = Math.sin(phase - wave_idx * 0.95) * tier[:amp]
      r_in = tier[:r_in] + breath
      r_out = tier_idx.zero? ? tier[:r_out] : tier[:r_out] + breath + 2.0

      Array.new(WEDGE_COUNT) do |idx|
        a0 = idx * WEDGE_DEG + rot_deg
        a1 = a0 + WEDGE_DEG + WEDGE_PAD_DEG
        color = tier[:colors][idx % WEDGE_CYCLE]
        quad = [
          polar_pt(r_in, a0),
          polar_pt(r_out, a0),
          polar_pt(r_out, a1),
          polar_pt(r_in, a1)
        ]
        next Asobi.nothing if quad.all? { |_qx, qy| qy > 42.0 }

        Geom.world_path(quad, smooth: false, closed: true).colored(color)
      end.sum(Asobi.nothing)
    end.sum(Asobi.nothing)

    sun_r = SUN_BASE_R + Math.sin(phase) * 1.4
    sun_disc = Asobi.circle(sun_r).colored(SKY_CREAM).move(right: SUN_X, down: SUN_Y)

    tiers + sun_disc
  end

  # Distant western saddle and Santa Catalina background range behind the hero ridge.
  def render_far_mountains
    base_pts = [
      [-245.0, 26.0],
      [-208.0, 14.0],
      [-164.0, 24.0],
      [-126.0, 34.0],
      [-96.0, 36.0],
      [-64.0, 30.0],
      [-24.0, 10.0],
      [22.0, -14.0],
      [68.0, -26.0],
      [114.0, -56.0],
      [152.0, -68.0],
      [194.0, -48.0],
      [224.0, -54.0],
      [245.0, -44.0],
      [245.0, 140.0],
      [-245.0, 140.0]
    ]
    base = Geom.world_path(base_pts, smooth: false, closed: true).colored(FAR_BASE)

    # Sun-facing ochre planes catching the low sunset from the left saddle.
    sunlit_left = Geom.world_path(
      [[-245.0, 26.0], [-208.0, 14.0], [-194.0, 56.0], [-245.0, 68.0]],
      closed: true
    ).colored(FAR_SUN)

    sunlit_mid = Geom.world_path(
      [[-64.0, 30.0], [-24.0, 10.0], [22.0, -14.0], [68.0, -26.0], [42.0, 24.0], [-52.0, 54.0]],
      closed: true
    ).colored(FAR_SUN)

    sunlit_peak = Geom.world_path(
      [[68.0, -26.0], [114.0, -56.0], [152.0, -68.0], [134.0, -12.0], [82.0, 8.0]],
      closed: true
    ).colored(FAR_SUN)

    # Shadow-facing canyon-rust slopes on the far-right faces of the distant peaks.
    shadow_left = Geom.world_path(
      [[-208.0, 14.0], [-164.0, 24.0], [-146.0, 64.0], [-194.0, 56.0]],
      closed: true
    ).colored(FAR_SHADOW)

    shadow_peak = Geom.world_path(
      [[152.0, -68.0], [194.0, -48.0], [224.0, -54.0], [245.0, -44.0], [245.0, 18.0], [134.0, -12.0]],
      closed: true
    ).colored(FAR_SHADOW)

    Studio.compose(base, sunlit_left, sunlit_mid, sunlit_peak, shadow_left, shadow_peak)
  end

  # Hero diagonal 2D rock mountain formation carrying the ascending saguaro line.
  def render_hero_mountain
    base_pts = HERO_RIDGE_PTS + [[245.0, 140.0], [-245.0, 140.0]]
    base = Geom.world_path(base_pts, smooth: false, closed: true).colored(ROCK_RUST)

    # Upper sun-baked ochre & adobe terracotta rock facets along the climbing ridge.
    facet_lower = Geom.world_path(
      [[-245.0, 106.0], [-188.0, 90.0], [-132.0, 79.0], [-152.0, 118.0], [-245.0, 126.0]],
      closed: true
    ).colored(ROCK_TERRACOTTA)

    facet_mid_sun = Geom.world_path(
      [[-132.0, 79.0], [-74.0, 58.0], [-18.0, 42.0], [-42.0, 94.0], [-112.0, 106.0]],
      closed: true
    ).colored(ROCK_OCHRE)

    facet_upper_sun = Geom.world_path(
      [[-18.0, 42.0], [42.0, 18.0], [102.0, -4.0], [72.0, 56.0], [-6.0, 82.0]],
      closed: true
    ).colored(ROCK_TERRACOTTA)

    facet_crest_sun = Geom.world_path(
      [[102.0, -4.0], [162.0, -24.0], [206.0, -34.0], [186.0, 24.0], [122.0, 46.0]],
      closed: true
    ).colored(ROCK_OCHRE)

    # Crisp angular shadow planes carving flat Southwest cliff architecture.
    shadow_mid = Geom.world_path(
      [[-42.0, 94.0], [-18.0, 42.0], [-6.0, 82.0], [38.0, 126.0], [-68.0, 126.0]],
      closed: true
    ).colored(ROCK_UMBER)

    shadow_right = Geom.world_path(
      [[206.0, -34.0], [245.0, -22.0], [245.0, 118.0], [148.0, 118.0], [186.0, 24.0]],
      closed: true
    ).colored(ROCK_UMBER)

    shadow_ledge = Geom.world_path(
      [[72.0, 56.0], [122.0, 46.0], [156.0, 96.0], [64.0, 114.0]],
      closed: true
    ).colored(ROCK_UMBER)

    Studio.compose(
      base,
      facet_lower,
      facet_mid_sun,
      facet_upper_sun,
      facet_crest_sun,
      shadow_mid,
      shadow_right,
      shadow_ledge
    )
  end

  # Deep-umber foreground rocky anchor across the bottom edge of the frame.
  def render_foreground_ridge
    shelf = Geom.world_path(
      [
        [-245.0, 124.0],
        [-168.0, 116.0],
        [-94.0, 122.0],
        [-22.0, 112.0],
        [68.0, 118.0],
        [154.0, 104.0],
        [245.0, 112.0],
        [245.0, 142.0],
        [-245.0, 142.0]
      ],
      closed: true
    ).colored(ROCK_UMBER)

    sunlit_lip = Geom.world_path(
      [[-22.0, 112.0], [34.0, 115.0], [12.0, 128.0], [-46.0, 126.0]],
      closed: true
    ).colored(ROCK_RUST)

    shelf + sunlit_lip
  end

  # Builds a flat silhouette saguaro anchored with its root at `[0, 0]` (extending up into -y)
  # so it can be planted cleanly behind the hero rock ridge.
  def build_saguaro_silhouette(profile)
    h = profile[:h]
    w = profile[:w]
    trunk = Geom.arch(w, h).move(up: h / 2.0)

    arm_w = w * 0.72
    arm_r = arm_w / 2.0
    arms = profile[:arms].map do |side, attach_frac, reach_ratio, rise_ratio|
      attach_y = -h * attach_frac
      reach = h * reach_ratio
      rise = h * rise_ratio
      elbow_x = side * reach

      horiz = Asobi.rect(reach, arm_w).move(right: elbow_x / 2.0, down: attach_y)
      elbow = Asobi.circle(arm_r).move(right: elbow_x, down: attach_y)
      vert = Asobi.rect(arm_w, rise).move(right: elbow_x, down: attach_y - rise / 2.0)
      tip = Asobi.circle(arm_r).move(right: elbow_x, down: attach_y - rise)

      horiz + elbow + vert + tip
    end.sum(Asobi.nothing)

    (trunk + arms).colored(SAGUARO_INK)
  end

  # Static ascending line of 13 saguaros rooted behind the diagonal hero mountain ridge.
  def render_saguaros
    count = SAGUARO_PROFILES.length
    SAGUARO_PROFILES.each_with_index.map do |profile, idx|
      u = Float(idx) / (count - 1)
      # Mild perspective compression as the line climbs toward the distant crest.
      x = -208.0 + 392.0 * (u**0.90)
      sink = 2.0 + (1.0 - u) * 3.5
      y = ridge_y(x) + sink
      build_saguaro_silhouette(profile).move(right: x, down: y)
    end.sum(Asobi.nothing)
  end
end

Studio.sketch(preset: :widescreen, on: TucsonSunset::SKY_SLATE, grain: false, seed: 1801) do |_stage|
  far_mountains = TucsonSunset.render_far_mountains
  hero_mountain = TucsonSunset.render_hero_mountain
  foreground_ridge = TucsonSunset.render_foreground_ridge
  saguaros = TucsonSunset.render_saguaros

  nothing.animate(every: TucsonSunset::LOOP_DURATION) do |_picture, t|
    Studio.compose(
      TucsonSunset.render_stained_glass_sky(t),
      far_mountains,
      saguaros,
      hero_mountain,
      foreground_ridge
    )
  end
end
