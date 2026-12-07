# frozen_string_literal: true

require_relative "../../lib/studio"

# 21 — Art Deco Traffic Cone
# Vintage New Yorker–style Art Deco nocturne (360x360 square editorial spot, 16.0s seamless loop):
# a finite line of five faceted geometric traffic cones recedes diagonally toward a 1930s skyline
# beneath tall brass streetlamp cones while slanted rain, drifting leaves, and shadow bands pass by,
# punctuated once per loop by a dramatic Art Deco lightning bolt illuminating the entire city and road.

module ArtDecoTrafficCone
  # Limited Deco Night Print Palette
  INK_NIGHT     = "#11131c"
  SKY_MID       = "#161b29"
  SKY_SLATE     = "#1e2538"
  SKYLINE_FAR   = "#141825"
  SKYLINE_NEAR  = "#1a2032"

  PAVEMENT_DARK = "#131724"
  PAVEMENT_MID  = "#1c2234"
  SIDEWALK      = "#242c40"
  CURB_EDGE     = "#38435e"
  STRIPE_CREAM  = "#cfc39d"

  BRASS_GOLD    = "#e0b354"
  BRASS_DIM     = "#8f6f36"
  CREAM         = "#f4e8c1"
  CREAM_SHADE   = "#b8ad8f"
  CREAM_FLASH   = "#fff8e4"
  STORM_SILVER  = "#dbe4f2"

  CONE_ORANGE   = "#d95626"
  CONE_BRIGHT   = "#f2783b"
  CONE_SHADE    = "#8c331c"
  CONE_BASE     = "#342024"
  SHADOW_INK    = "#090b12"

  LOOP_DURATION = 16.0
  SEED          = 2101
  FRAME_HALF    = 156.0
  HORIZON_Y     = -12.0
  VP_X          = 74.0
  VP_Y          = -12.0

  # Finite line of 5 traffic cones receding diagonally along a true perspective ray to [VP_X, VP_Y].
  CONES = [
    { x: -94.0, y: 124.0, scale: 1.00, lag: 0.000 },
    { x: -49.5, y: 88.0,  scale: 0.77, lag: 0.018 },
    { x: -12.5, y: 58.0,  scale: 0.58, lag: 0.036 },
    { x: 18.4,  y: 33.0,  scale: 0.43, lag: 0.054 },
    { x: 43.1,  y: 13.0,  scale: 0.31, lag: 0.072 }
  ].freeze

  # Static Art Deco skyline towers [x_left, x_right, top_y, step_inset, step_h, color]
  BUILDINGS = [
    [-158.0, -118.0, -78.0,  7.0, 14.0, SKYLINE_FAR],
    [-124.0, -82.0,  -102.0, 9.0, 18.0, SKYLINE_NEAR],
    [-86.0,  -46.0,  -66.0,  6.0, 12.0, SKYLINE_FAR],
    [-52.0,  -10.0,  -118.0, 8.0, 22.0, SKYLINE_NEAR],
    [-16.0,  22.0,   -74.0,  6.0, 12.0, SKYLINE_FAR],
    [18.0,   58.0,   -92.0,  9.0, 16.0, SKYLINE_NEAR],
    [54.0,   92.0,   -64.0,  6.0, 10.0, SKYLINE_FAR],
    [86.0,   126.0,  -108.0, 9.0, 20.0, SKYLINE_NEAR],
    [120.0,  160.0,  -72.0,  6.0, 14.0, SKYLINE_FAR]
  ].freeze

  # Receding Deco streetlamps along the left sidewalk [base_x, base_y, scale]
  LAMPS = [
    { x: -126.0, y: 72.0, scale: 1.00 },
    { x: -46.0,  y: 18.0, scale: 0.56 }
  ].freeze

  # Stylized geometric Art Deco lightning bolt spine and secondary fork behind the skyline.
  BOLT_MAIN = [
    [68.0, -158.0],
    [52.0, -124.0],
    [66.0, -116.0],
    [40.0, -78.0],
    [54.0, -72.0],
    [28.0, -28.0],
    [36.0, -10.0]
  ].freeze

  BOLT_FORK = [
    [52.0, -124.0],
    [30.0, -102.0],
    [38.0, -98.0],
    [18.0, -68.0]
  ].freeze

  Ease  = Studio::Ease
  Color = Studio::Color
  Geom  = Studio::Geometry

  module_function

  def deg_to_rad(deg)
    deg * Math::PI / 180.0
  end

  # Builds deterministic star, rain, and leaf tables once at load time.
  def build_particles
    rng = ::Random.new(SEED)

    stars = Array.new(12) do |idx|
      {
        x:     -144.0 + rng.rand * 288.0,
        y:     -146.0 + rng.rand * 62.0,
        size:  2.2 + rng.rand * 2.8,
        phase: rng.rand * Ease::TAU,
        freq:  (idx % 3) + 2
      }
    end

    rain = Array.new(22) do |idx|
      {
        x0:      -170.0 + rng.rand * 360.0,
        y0:      -165.0 + rng.rand * 330.0,
        len:     16.0 + rng.rand * 20.0,
        cycles:  4 + (idx % 3),
        opacity: 0.14 + rng.rand * 0.20,
        brass:   (idx % 5).zero?
      }
    end

    leaves = Array.new(10) do |idx|
      {
        start_x: -185.0,
        span_x:  370.0,
        base_y:  -6.0 + rng.rand * 144.0,
        amp_y:   8.0 + rng.rand * 16.0,
        phase:   rng.rand,
        cycles:  1 + (idx % 2),
        wobble:  2 + (idx % 3),
        size:    3.2 + rng.rand * 3.4,
        spin:    (idx.even? ? 1 : -1) * (1 + (idx % 2)),
        front:   idx >= 4,
        color:   [BRASS_GOLD, CONE_ORANGE, CREAM, BRASS_DIM][idx % 4]
      }
    end

    { stars:, rain:, leaves: }
  end

  # Stepped concentric Deco sky bands radiating softly from the vanishing point.
  def build_static_sky
    bands = [
      { r: 215.0, color: SKY_MID },
      { r: 158.0, color: SKY_SLATE },
      { r: 108.0, color: SKY_MID },
      { r: 66.0,  color: SKY_SLATE }
    ].map do |band|
      Asobi.circle(band[:r])
        .colored(band[:color])
        .opacity(0.42)
        .move(right: VP_X, down: VP_Y)
    end

    # Subtle Deco sunbeam rays behind the skyline.
    rays = [-155, -135, -112, -88, -64, -40, -18].map do |deg|
      a0 = deg_to_rad(deg)
      a1 = deg_to_rad(deg + 7.0)
      pts = [
        [VP_X, VP_Y],
        [VP_X + Math.cos(a0) * 230.0, VP_Y + Math.sin(a0) * 230.0],
        [VP_X + Math.cos(a1) * 230.0, VP_Y + Math.sin(a1) * 230.0]
      ]
      Geom.world_path(pts, closed: true).colored(BRASS_DIM).opacity(0.08)
    end

    Studio.compose(*bands, *rays)
  end

  # Geometric 1930s setback skyscraper silhouettes with warm lit Deco window slits.
  def build_static_skyline
    rng = ::Random.new(SEED + 7)
    towers = BUILDINGS.map do |x0, x1, top_y, inset, step_h, color|
      w = x1 - x0
      cx = (x0 + x1) / 2.0
      body = Geom.world_path(
        [
          [x0, HORIZON_Y + 4.0],
          [x0, top_y + step_h],
          [x0 + inset, top_y + step_h],
          [x0 + inset, top_y],
          [x1 - inset, top_y],
          [x1 - inset, top_y + step_h],
          [x1, top_y + step_h],
          [x1, HORIZON_Y + 4.0]
        ],
        closed: true
      ).colored(color)

      # Slender Deco spire on taller foreground towers.
      spire = if top_y < -95.0
                Geom.world_path(
                  [[cx - 2.2, top_y], [cx, top_y - 16.0], [cx + 2.2, top_y]],
                  closed: true
                ).colored(color)
              else
                Asobi.nothing
              end

      # Sparse warm brass/cream geometric window slits.
      windows = build_tower_windows(x0, x1, top_y + step_h + 7.0, rng)

      rim = Asobi.line(w - inset * 2.0)
              .stroke(BRASS_DIM, width: 0.7)
              .opacity(0.35)
              .move(right: cx, down: top_y)

      Studio.compose(body, spire, rim, *windows)
    end

    Studio.compose(*towers)
  end

  # Builds sparse warm brass and cream window slits for a single Art Deco tower.
  def build_tower_windows(x0, x1, start_y, rng)
    windows = []
    start_y.step(HORIZON_Y - 6.1, 9.5) do |row_y|
      (x0 + 6.0).step(x1 - 6.1, 7.5) do |col_x|
        next unless rng.rand < 0.24

        win_col = rng.rand < 0.65 ? BRASS_GOLD : CREAM
        windows << Asobi.rect(2.4, 4.2)
                     .colored(win_col)
                     .opacity(0.32 + rng.rand * 0.35)
                     .move(right: col_x, down: row_y)
      end
    end
    windows
  end

  # Wet asphalt avenue, diagonal sidewalk, curb, and perspective road stripes.
  def build_static_street
    asphalt = Geom.world_path(
      [[-160.0, HORIZON_Y], [160.0, HORIZON_Y], [160.0, 160.0], [-160.0, 160.0]],
      closed: true
    ).colored(PAVEMENT_DARK)

    # Diagonal wet road plane converging cleanly to vanishing point between left and right curbs.
    road = Geom.world_path(
      [[VP_X, VP_Y], [136.0, 160.0], [-156.0, 160.0], [-156.0, 128.0]],
      closed: true
    ).colored(PAVEMENT_MID)

    # Left and right sidewalk wedges flanking the diagonal avenue.
    sidewalk_left = Geom.world_path(
      [[-160.0, HORIZON_Y], [VP_X, VP_Y], [-156.0, 124.0], [-160.0, 124.0]],
      closed: true
    ).colored(SIDEWALK)

    sidewalk_right = Geom.world_path(
      [[VP_X, VP_Y], [160.0, HORIZON_Y], [160.0, 160.0], [136.0, 160.0]],
      closed: true
    ).colored(SIDEWALK)

    # Crisp perspective curb faces on both sides of the avenue.
    curb_left = Geom.world_path(
      [[-156.0, 122.0], [VP_X, VP_Y], [VP_X, VP_Y + 1.5], [-156.0, 130.0]],
      closed: true
    ).colored(CURB_EDGE)

    curb_right = Geom.world_path(
      [[VP_X, VP_Y], [139.0, 160.0], [133.0, 160.0], [VP_X, VP_Y + 1.5]],
      closed: true
    ).colored(CURB_EDGE)

    # Perspective sidewalk paving seams.
    seams = [0.22, 0.42, 0.64, 0.86].map do |u|
      cx = Ease.lerp(VP_X, -156.0, u)
      cy = Ease.lerp(VP_Y, 122.0, u)
      Geom.world_path([[-160.0, cy - 10.0 * u], [cx, cy]], closed: false)
        .stroke(INK_NIGHT, width: 0.9)
        .opacity(0.55)
    end

    # Dashed Deco center traffic line aligned with the avenue & cone perspective toward the city.
    dashes = [
      [0.14, 0.22],
      [0.32, 0.45],
      [0.58, 0.76],
      [0.90, 1.00]
    ].map do |u0, u1|
      x0 = Ease.lerp(VP_X, -43.0, u0)
      y0 = Ease.lerp(VP_Y, 160.0, u0)
      x1 = Ease.lerp(VP_X, -43.0, u1)
      y1 = Ease.lerp(VP_Y, 160.0, u1)
      w0 = 0.8 + 2.4 * u0
      w1 = 0.8 + 2.4 * u1
      Geom.world_path(
        [[x0 - w0, y0], [x0 + w0, y0], [x1 + w1, y1], [x1 - w1, y1]],
        closed: true
      ).colored(STRIPE_CREAM).opacity(0.35)
    end

    # Horizon hairline separating city from wet street.
    horizon_rule = Geom.world_path([[-160.0, HORIZON_Y], [160.0, HORIZON_Y]], closed: false)
                     .stroke(BRASS_DIM, width: 0.9)
                     .opacity(0.45)

    Studio.compose(asphalt, road, sidewalk_left, sidewalk_right, curb_left, curb_right, *seams, *dashes, horizon_rule)
  end

  # Two tall (1.5x) receding Art Deco brass streetlamps with translucent triangular light cones.
  def build_static_lamps
    LAMPS.map do |lamp|
      s = lamp[:scale]
      bx = lamp[:x]
      by = lamp[:y]
      top_y = by - 177.0 * s
      arm_x = bx + 24.0 * s

      # Translucent triangular light cone falling from the tall lamp onto sidewalk & avenue.
      light_cone = Geom.world_path(
        [
          [arm_x - 3.5 * s, top_y + 5.0 * s],
          [arm_x + 3.5 * s, top_y + 5.0 * s],
          [arm_x + 70.0 * s, by + 30.0 * s],
          [arm_x - 46.0 * s, by + 30.0 * s]
        ],
        closed: true
      ).colored(BRASS_GOLD).opacity(0.11)

      # Soft warm pool on the wet pavement.
      pool = Asobi.ellipse(52.0 * s, 12.0 * s)
               .colored(BRASS_GOLD)
               .opacity(0.10)
               .move(right: arm_x + 12.0 * s, down: by + 27.0 * s)

      # Tall fluted Deco pole + stepped base + angled lantern arm.
      pole = Geom.world_path(
        [[bx - 2.8 * s, by], [bx - 1.5 * s, top_y], [bx + 1.5 * s, top_y], [bx + 2.8 * s, by]],
        closed: true
      ).colored(BRASS_DIM)

      plinth = Asobi.rect(9.5 * s, 8.0 * s).colored(BRASS_DIM).move(right: bx, down: by - 3.0 * s)

      arm = Geom.world_path(
        [[bx, top_y + 2.5 * s], [arm_x, top_y - 2.5 * s], [arm_x, top_y + 4.0 * s]],
        closed: false
      ).stroke(BRASS_GOLD, width: 2.0 * s)

      hood = Geom.world_path(
        [[arm_x - 8.5 * s, top_y + 4.0 * s], [arm_x, top_y - 4.0 * s], [arm_x + 8.5 * s, top_y + 4.0 * s]],
        closed: true
      ).colored(BRASS_DIM)

      bulb = Asobi.circle(4.0 * s).colored(CREAM).move(right: arm_x, down: top_y + 5.5 * s)
      glow = Asobi.circle(10.0 * s).colored(BRASS_GOLD).opacity(0.28).move(right: arm_x, down: top_y + 5.5 * s)

      Studio.compose(light_cone, pool, pole, plinth, arm, glow, bulb, hood)
    end.sum(Asobi.nothing)
  end

  # Outer deep-ink editorial matte + stepped Art Deco double border (crops inner viewport).
  def build_deco_frame
    f = FRAME_HALF
    outer = 186.0

    # Four matte bars cleanly cropping any animated geometry outside [-156, 156].
    top_bar    = Geom.world_path([[-outer, -outer], [outer, -outer], [outer, -f], [-outer, -f]], closed: true)
    bottom_bar = Geom.world_path([[-outer, f], [outer, f], [outer, outer], [-outer, outer]], closed: true)
    left_bar   = Geom.world_path([[-outer, -f], [-f, -f], [-f, f], [-outer, f]], closed: true)
    right_bar  = Geom.world_path([[f, -f], [outer, -f], [outer, f], [f, f]], closed: true)
    matte = Studio.compose(top_bar, bottom_bar, left_bar, right_bar).colored(INK_NIGHT)

    # Outer brass Deco rule & inner cream hairline.
    brass_rect = Asobi.rect(f * 2.0 + 10.0, f * 2.0 + 10.0).outlined(BRASS_GOLD, width: 1.6)
    cream_rect = Asobi.rect(f * 2.0 + 2.0, f * 2.0 + 2.0).outlined(CREAM, width: 0.7).opacity(0.75)

    # Stepped Art Deco corner brackets in all four corners.
    corners = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map do |sx, sy|
      cx = sx * (f + 5.0)
      cy = sy * (f + 5.0)
      step_pts = [
        [cx - sx * 18.0, cy],
        [cx - sx * 18.0, cy - sy * 6.0],
        [cx - sx * 6.0,  cy - sy * 6.0],
        [cx - sx * 6.0,  cy - sy * 18.0],
        [cx,             cy - sy * 18.0]
      ]
      bracket = Geom.world_path(step_pts, closed: false).stroke(BRASS_GOLD, width: 1.5)
      pip = Geom.diamond(2.4).colored(CREAM).move(right: cx - sx * 10.0, down: cy - sy * 10.0)
      bracket + pip
    end

    Studio.compose(matte, brass_rect, cream_rect, *corners)
  end

  # Computes ambient wind gust intensity in [0, 1] with two varied gusts per 16s loop.
  def wind_gust(t)
    g1 = Ease.periodic_pulse(t, 0.19, 0.08, 0.12) * 0.72
    g2 = Ease.periodic_pulse(t, 0.45, 0.07, 0.14) * 1.00
    g1 + g2
  end

  # Once-per-loop double-flicker lightning flash envelope peaking at t = 0.6875 (11.0s).
  def lightning_flash(t)
    primary  = Ease.periodic_pulse(t, 0.6875, 0.008, 0.028)
    restrike = Ease.periodic_pulse(t, 0.722, 0.006, 0.024) * 0.68
    Ease.clamp(primary + restrike)
  end

  # Full-sky illumination + crisp geometric Art Deco lightning bolt behind the skyline.
  def render_lightning_sky(t)
    flash = lightning_flash(t)
    return Asobi.nothing if flash <= 0.005

    # Sheet-lightning sky wash lighting up the entire night sky above the horizon.
    sky_wash = Geom.world_path(
      [[-160.0, -160.0], [160.0, -160.0], [160.0, HORIZON_Y + 4.0], [-160.0, HORIZON_Y + 4.0]],
      closed: true
    ).colored(STORM_SILVER).opacity(0.62 * flash)

    # Radial burst centered near the bolt strike behind the skyline.
    sky_burst = Asobi.circle(135.0)
                  .colored(CREAM_FLASH)
                  .opacity(0.38 * flash)
                  .move(right: 46.0, down: -96.0)

    # Crisp geometric lightning bolt & secondary fork with bright halo.
    main_halo = Geom.world_path(BOLT_MAIN, closed: false)
                  .stroke(STORM_SILVER, width: 7.5)
                  .opacity(0.42 * flash)
    main_core = Geom.world_path(BOLT_MAIN, closed: false)
                  .stroke(CREAM_FLASH, width: 2.6)
                  .opacity(0.98 * flash)

    fork_halo = Geom.world_path(BOLT_FORK, closed: false)
                  .stroke(STORM_SILVER, width: 4.5)
                  .opacity(0.35 * flash)
    fork_core = Geom.world_path(BOLT_FORK, closed: false)
                  .stroke(CREAM_FLASH, width: 1.5)
                  .opacity(0.92 * flash)

    Studio.compose(sky_wash, sky_burst, main_halo, fork_halo, main_core, fork_core)
  end

  # City-wide and full-road illumination during the lightning flash (roof rims + wet street glare).
  def render_lightning_city_and_road(t)
    flash = lightning_flash(t)
    return Asobi.nothing if flash <= 0.005

    # Bright silver-cream rim highlights catching the tops and setbacks of every skyline tower.
    skyline_rims = BUILDINGS.map do |x0, x1, top_y, inset, step_h, _color|
      pts = [
        [x0, top_y + step_h],
        [x0 + inset, top_y + step_h],
        [x0 + inset, top_y],
        [x1 - inset, top_y],
        [x1 - inset, top_y + step_h],
        [x1, top_y + step_h]
      ]
      Geom.world_path(pts, closed: false)
        .stroke(CREAM_FLASH, width: 1.3)
        .opacity(0.75 * flash)
    end

    # Full wet road & sidewalk glare wash illuminating the entire avenue.
    road_glare = Geom.world_path(
      [[-160.0, HORIZON_Y], [160.0, HORIZON_Y], [160.0, 160.0], [-160.0, 160.0]],
      closed: true
    ).colored(STORM_SILVER).opacity(0.36 * flash)

    # Specular wet-asphalt reflection sheen down the center of the diagonal avenue.
    wet_sheen = Geom.world_path(
      [[VP_X - 8.0, VP_Y], [VP_X + 10.0, VP_Y], [72.0, 160.0], [-115.0, 160.0]],
      closed: true
    ).colored(CREAM_FLASH).opacity(0.24 * flash)

    # Bright curb glints catching the overhead flash on both sides of the avenue.
    curb_glint_left = Geom.world_path([[-156.0, 122.0], [VP_X, VP_Y]], closed: false)
                        .stroke(CREAM_FLASH, width: 1.8)
                        .opacity(0.72 * flash)
    curb_glint_right = Geom.world_path([[136.0, 160.0], [VP_X, VP_Y]], closed: false)
                         .stroke(CREAM_FLASH, width: 1.5)
                         .opacity(0.58 * flash)

    Studio.compose(*skyline_rims, road_glare, wet_sheen, curb_glint_left, curb_glint_right)
  end

  # Twinkling 4-point Deco stars in the night sky.
  def render_stars(stars, t)
    stars.map do |st|
      twinkle = 0.40 + 0.60 * (0.5 + 0.5 * Math.sin(t * Ease::TAU * st[:freq] + st[:phase]))
      len = st[:size] * (0.7 + 0.5 * twinkle)
      thick = len * 0.24
      horiz = Geom.star_spike(len, thick)
      vert = Geom.star_spike(len, thick).rotate(90)
      (horiz + vert).colored(CREAM).opacity(0.28 + 0.55 * twinkle).move(right: st[:x], down: st[:y])
    end.sum(Asobi.nothing)
  end

  # Slow sweeping diagonal chiaroscuro shadow bands across the wet avenue.
  def render_shadow_bands(t)
    [0, 1].map do |idx|
      u = (t * 2.0 + idx * 0.5) % 1.0
      offset = Ease.lerp(-230.0, 230.0, u)
      pts = [
        [offset - 42.0, HORIZON_Y],
        [offset + 18.0, HORIZON_Y],
        [offset - 68.0, 162.0],
        [offset - 128.0, 162.0]
      ]
      Geom.world_path(pts, closed: true).colored(SHADOW_INK).opacity(0.24)
    end.sum(Asobi.nothing)
  end

  # Renders one faceted Art Deco traffic cone + its dynamic cast shadow, anchored at [cone[:x], cone[:y]].
  def render_cone(cone, idx, t)
    s = cone[:scale]
    bx = cone[:x]
    by = cone[:y]

    # Ambient breeze + staggered gust sway + subtle thunder-gust shudder after lightning strike.
    t_local = (t - cone[:lag]) % 1.0
    breath = Math.sin(t_local * Ease::TAU * 2.0 + idx * 0.55) * 1.4
    gust = wind_gust(t_local) * (2.8 + 0.6 * Math.sin(t_local * Ease::TAU * 6.0))

    flash = lightning_flash(t)
    thunder_env = Ease.periodic_pulse(t, 0.72 + idx * 0.012, 0.015, 0.075)
    thunder_tremble = thunder_env * Math.sin((t - 0.69) * Ease::TAU * 16.0 + idx * 0.7) * 4.2

    tilt_deg = breath + gust + thunder_tremble

    # Angular cast shadow on the wet pavement (sharpens & stretches slightly during lightning flash).
    shadow_reach = (42.0 + 14.0 * flash) * s
    shadow_drop  = (14.0 + 2.0 * flash) * s
    shadow_pts = [
      [bx - 12.0 * s, by + 2.0 * s],
      [bx + 12.0 * s, by + 2.0 * s],
      [bx + shadow_reach, by + shadow_drop],
      [bx + shadow_reach * 0.65, by + shadow_drop + 7.5 * s]
    ]
    cast_shadow = Geom.world_path(shadow_pts, closed: true)
                    .colored(SHADOW_INK)
                    .opacity(0.58 + 0.28 * flash)

    # Local cone geometry centered at pivot [0, 0] (base bottom) extending upward into -y.
    h      = 58.0 * s
    bot_hw = 14.0 * s
    top_hw = 3.2 * s

    lit_col   = Color.lerp(CONE_ORANGE, CONE_BRIGHT, flash * 0.90)
    shade_col = Color.lerp(CONE_SHADE, CONE_ORANGE, flash * 0.50)
    band_lit  = Color.lerp(CREAM, CREAM_FLASH, flash)
    band_shd  = Color.lerp(CREAM_SHADE, CREAM_FLASH, flash * 0.85)

    # Weighted Art Deco trapezoidal rubber pedestal.
    base_pad = Geom.world_path(
      [[-20.0 * s, 3.0 * s], [-15.0 * s, -4.5 * s], [15.0 * s, -4.5 * s], [20.0 * s, 3.0 * s]],
      closed: true
    ).colored(CONE_BASE)
    base_rim = Geom.world_path(
      [[-15.0 * s, -4.5 * s], [15.0 * s, -4.5 * s], [14.0 * s, -2.5 * s], [-14.0 * s, -2.5 * s]],
      closed: true
    ).colored(BRASS_DIM).opacity(0.45 + 0.45 * flash)

    # Two-tone faceted body (left lit face + right shaded face).
    left_face = Geom.world_path(
      [[-bot_hw, -3.5 * s], [-top_hw, -h], [0.0, -h], [0.0, -3.5 * s]],
      closed: true
    ).colored(lit_col)

    right_face = Geom.world_path(
      [[0.0, -3.5 * s], [0.0, -h], [top_hw, -h], [bot_hw, -3.5 * s]],
      closed: true
    ).colored(shade_col)

    # Two reflective collars conforming to the trapezoid taper.
    collars = [[0.42, 0.56], [0.68, 0.79]].map do |f0, f1|
      y0 = -3.5 * s - (h - 3.5 * s) * f0
      y1 = -3.5 * s - (h - 3.5 * s) * f1
      w0 = Ease.lerp(bot_hw, top_hw, f0)
      w1 = Ease.lerp(bot_hw, top_hw, f1)

      c_left = Geom.world_path([[-w0, y0], [-w1, y1], [0.0, y1], [0.0, y0]], closed: true).colored(band_lit)
      c_right = Geom.world_path([[0.0, y0], [0.0, y1], [w1, y1], [w0, y0]], closed: true).colored(band_shd)
      c_left + c_right
    end

    # Crisp Deco center ridge highlight + top rim.
    ridge = Geom.world_path([[0.0, -3.5 * s], [0.0, -h]], closed: false)
              .stroke(CREAM_FLASH, width: 0.7 * s)
              .opacity(0.25 + 0.65 * flash)
    cap = Asobi.ellipse(top_hw, 1.3 * s).colored(CONE_BASE).move(up: h)

    # Pivot cone around its base center [0, 0] and place in world space.
    body = Studio.compose(left_face, right_face, *collars, ridge, cap)
             .rotate(tilt_deg)
             .move(right: bx, down: by)
    pedestal = (base_pad + base_rim).move(right: bx, down: by)

    Studio.compose(cast_shadow, pedestal, body)
  end

  # Renders all 5 traffic cones back-to-front for clean perspective occlusion.
  def render_cones(t)
    CONES.each_with_index.reverse_each.map do |cone, idx|
      render_cone(cone, idx, t)
    end.sum(Asobi.nothing)
  end

  # Passing slanted Art Deco rain streaks wrapping seamlessly on integer cycles.
  def render_rain(rain, t)
    gust = wind_gust(t)
    flash = lightning_flash(t)
    dx = -11.0 - 4.0 * gust
    dy = 28.0

    rain.map do |drop|
      u = (t * drop[:cycles]) % 1.0
      x = ((drop[:x0] + 180.0 - u * 120.0) % 360.0) - 180.0
      y = ((drop[:y0] + 170.0 + u * 340.0) % 340.0) - 170.0
      scale = drop[:len] / 28.0
      base_col = drop[:brass] ? BRASS_GOLD : CREAM
      color = flash > 0.05 ? Color.lerp(base_col, CREAM_FLASH, flash * 0.85) : base_col

      Geom.world_path([[x, y], [x + dx * scale, y + dy * scale]], closed: false)
        .stroke(color, width: 0.85 + 0.35 * flash)
        .opacity(Ease.clamp(drop[:opacity] + 0.08 * gust + 0.45 * flash, 0.0, 0.92))
    end.sum(Asobi.nothing)
  end

  # Drifting geometric Deco leaves & angular paper shards passing across the avenue.
  def render_leaves(leaves, t, front:)
    leaves.select { |leaf| leaf[:front] == front }.map do |leaf|
      u = (t * leaf[:cycles] + leaf[:phase]) % 1.0
      x = leaf[:start_x] + leaf[:span_x] * u
      y = leaf[:base_y] + Math.sin(u * Ease::TAU * leaf[:wobble]) * leaf[:amp_y] - u * 18.0
      rot = u * 360.0 * leaf[:spin]
      s = leaf[:size]

      # Crisp Art Deco kite/diamond leaf silhouette.
      Geom.world_path([[0.0, -s], [s * 0.55, 0.0], [0.0, s * 1.15], [-s * 0.55, 0.0]], closed: true)
        .colored(leaf[:color])
        .opacity(0.86)
        .rotate(rot)
        .move(right: x, down: y)
    end.sum(Asobi.nothing)
  end
end

Studio.sketch(preset: :square, on: ArtDecoTrafficCone::INK_NIGHT, grain: false, seed: ArtDecoTrafficCone::SEED) do |_s|
  particles      = ArtDecoTrafficCone.build_particles
  static_sky     = ArtDecoTrafficCone.build_static_sky
  static_skyline = ArtDecoTrafficCone.build_static_skyline
  static_street  = ArtDecoTrafficCone.build_static_street
  static_lamps   = ArtDecoTrafficCone.build_static_lamps
  deco_frame     = ArtDecoTrafficCone.build_deco_frame

  nothing.animate(every: ArtDecoTrafficCone::LOOP_DURATION) do |_picture, t|
    Studio.compose(
      static_sky,
      ArtDecoTrafficCone.render_stars(particles[:stars], t),
      ArtDecoTrafficCone.render_lightning_sky(t),
      static_skyline,
      static_street,
      ArtDecoTrafficCone.render_shadow_bands(t),
      ArtDecoTrafficCone.render_lightning_city_and_road(t),
      static_lamps,
      ArtDecoTrafficCone.render_leaves(particles[:leaves], t, front: false),
      ArtDecoTrafficCone.render_cones(t),
      ArtDecoTrafficCone.render_rain(particles[:rain], t),
      ArtDecoTrafficCone.render_leaves(particles[:leaves], t, front: true),
      deco_frame
    )
  end
end
