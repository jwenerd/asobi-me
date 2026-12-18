# frozen_string_literal: true

require_relative "../../lib/studio"

# 87 Eustace Prickly — Golden-age New Yorker & Hirschfeld ink-and-wash caricature
# A deadpan, faceless Sonoran saguaro in Jazz Age high-society regalia.

SEED         = 8701
LOOP_SECONDS = 8.0
FPS          = 30
TAU          = Studio::Ease::TAU

# Monochrome ink-and-wash palette with single warm-brass accent
INDIA_INK   = "#141619"
SLATE_DEEP  = "#636c75"
SLATE_LIGHT = "#9aa3ad"
CRISP_WHITE = "#f7f5f0"
BRASS       = "#cfa649"
BRASS_HI    = "#e6c87a"
BG_CREAM    = "#f2ede4"

TRUNK_PIVOT = [6.0, 148.0].freeze

# Shared geometry helpers for Eustace Prickly's classes.
module EustaceArt
  module_function

  # Rotate an Asobi::Art around an arbitrary 2D pivot.
  def rotate_around(art, deg, pivot)
    px, py = pivot
    art.move(right: -px, down: -py).rotate(deg).move(right: px, down: py)
  end

  # Convert a tapered_ribbon polygon point array into a closed smooth Asobi::Path.
  def ribbon_path(spine, **)
    pts = Studio::Geometry.tapered_ribbon(spine, **)
    Studio::Geometry.world_path(pts, smooth: true, closed: true)
  end
end

# Calligraphic "CACTUS" Art Deco header with sweeping Hirschfeld flourish below.
class CalligraphicTitle
  include Asobi::Art

  def to_art
    title = Studio::Typography.text(
      "CACTUS",
      font:     :poiretoneregular,
      size:     34.0,
      tracking: 4.2,
      align:    :center,
      valign:   :center
    ).colored(INDIA_INK).move(up: 183)

    # Sweeping ink loop trailing from the final "S" toward the left above the top hat.
    flourish_pts = Studio::Geometry.sample_beziers(
      [76.0, -142.0],
      [
        [[92.0, -133.0], [64.0, -124.0], [12.0, -129.0]],
        [[-36.0, -134.0], [-82.0, -139.0], [-92.0, -127.0]],
        [[-97.0, -120.0], [-84.0, -118.0], [-78.0, -124.0]]
      ],
      steps: 16
    )
    flourish = EustaceArt.ribbon_path(
      flourish_pts,
      start_hw: 0.45,
      end_hw: 0.35,
      root_hw: 1.15,
      root_span: 0.42,
      caps: :both
    ).colored(INDIA_INK).move(up: 25)

    title + flourish
  end
end

# Faceless botanical saguaro with upturned monocle-bearing left arm and poised right arm.
class SaguaroBody
  include Asobi::Art

  def initialize(sway_deg:)
    @sway_deg = sway_deg
  end

  def to_art
    ground = build_ground_stroke
    body = EustaceArt.rotate_around(build_saguaro_figure, @sway_deg, TRUNK_PIVOT)
    ground + body
  end

  private

  def build_ground_stroke
    pts = Studio::Geometry.cubic_bezier(
      [-58.0, 150.0], [-22.0, 145.0], [26.0, 146.0], [64.0, 151.0],
      steps: 18
    )
    EustaceArt.ribbon_path(
      pts,
      start_hw: 0.4,
      end_hw: 0.4,
      root_hw: 1.5,
      root_span: 0.5,
      caps: :both
    ).colored(INDIA_INK).move(up: 25)
  end

  def build_saguaro_figure
    trunk_spine = Studio::Geometry.cubic_bezier(
      [6.0, 148.0], [5.0, 76.0], [6.0, -4.0], [6.0, -68.0],
      steps: 24
    )
    left_arm_spine = Studio::Geometry.sample_beziers(
      [-8.0, 18.0],
      [
        [[-36.0, 20.0], [-56.0, 12.0], [-58.0, -10.0]],
        [[-59.0, -26.0], [-58.0, -35.0], [-58.0, -42.0]]
      ],
      steps: 14
    )
    right_arm_spine = Studio::Geometry.sample_beziers(
      [20.0, 26.0],
      [
        [[44.0, 27.0], [58.0, 18.0], [61.0, 2.0]],
        [[63.0, -8.0], [62.0, -13.0], [62.0, -16.0]]
      ],
      steps: 12
    )

    trunk_fill = EustaceArt.ribbon_path(
      trunk_spine, start_hw: 18.5, end_hw: 17.5, root_hw: 22.0, root_span: 0.48, caps: :end
    ).colored(SLATE_DEEP)

    left_fill = EustaceArt.ribbon_path(
      left_arm_spine, start_hw: 12.0, end_hw: 10.5, root_hw: 12.5, root_span: 0.4, caps: :end
    ).colored(SLATE_DEEP)

    right_fill = EustaceArt.ribbon_path(
      right_arm_spine, start_hw: 11.0, end_hw: 9.8, root_hw: 11.5, root_span: 0.4, caps: :end
    ).colored(SLATE_DEEP)

    # Secondary cool light slate rib planes for flat editorial dimensionality
    trunk_plane = Studio::Geometry.world_path(
      [
        [7.0, -82.0], [18.0, -76.0], [24.0, -40.0], [24.0, 28.0],
        [22.0, 146.0], [8.0, 146.0], [10.0, 24.0], [9.0, -52.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT)

    left_plane = Studio::Geometry.world_path(
      [
        [-58.0, -51.0], [-51.0, -48.0], [-48.0, -12.0], [-46.0, 12.0],
        [-14.0, 22.0], [-14.0, 14.0], [-49.0, 4.0], [-54.0, -34.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT)

    right_plane = Studio::Geometry.world_path(
      [
        [62.0, -25.0], [69.0, -21.0], [71.0, 4.0], [62.0, 26.0],
        [24.0, 32.0], [24.0, 23.0], [56.0, 16.0], [58.0, -12.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT)

    # Bold India ink silhouettes
    trunk_ink = trunk_fill.outlined(INDIA_INK, width: 2.1)
    left_ink = left_fill.outlined(INDIA_INK, width: 2.0)
    right_ink = right_fill.outlined(INDIA_INK, width: 2.0)

    ribs = build_flute_ribs
    spines = build_botanical_spines

    Studio.compose(
      left_fill, left_plane, left_ink,
      right_fill, right_plane, right_ink,
      trunk_fill, trunk_plane, trunk_ink,
      ribs, spines
    )
  end

  def build_flute_ribs
    rib_specs = [
      { pts: [[-6.0, -76.0], [-8.0, 0.0], [-7.0, 142.0]], color: INDIA_INK, width: 1.3, op: 0.85 },
      { pts: [[6.0, -82.0], [7.0, 10.0], [6.0, 144.0]], color: INDIA_INK, width: 1.4, op: 0.9 },
      { pts: [[15.0, -74.0], [16.0, 16.0], [14.0, 142.0]], color: CRISP_WHITE, width: 1.1, op: 0.55 },
      { pts: [[-58.0, -45.0], [-57.0, -4.0], [-42.0, 13.0], [-14.0, 18.0]], color: INDIA_INK, width: 1.1, op: 0.75 },
      { pts: [[62.0, -19.0], [60.0, 8.0], [46.0, 21.0], [22.0, 25.0]], color: INDIA_INK, width: 1.1, op: 0.75 }
    ]

    rib_specs.map do |spec|
      Studio::Geometry.world_path(spec[:pts], smooth: true)
        .stroke(spec[:color], width: spec[:width])
        .opacity(spec[:op])
    end.reduce(:+)
  end

  def build_botanical_spines
    # Sparse calligraphic ink ticks only — strictly botanical, zero face features
    ticks = [
      [[-16.0, -46.0], [-21.0, -49.0]],
      [[-16.0, -16.0], [-21.0, -18.0]],
      [[27.0, -52.0], [32.0, -55.0]],
      [[27.0, -18.0], [32.0, -20.0]],
      [[25.0, 96.0], [30.0, 94.0]],
      [[-15.0, 108.0], [-20.0, 106.0]],
      [[-68.0, -24.0], [-73.0, -26.0]],
      [[-66.0, 2.0], [-71.0, 3.0]],
      [[71.0, -4.0], [76.0, -6.0]],
      [[68.0, 14.0], [73.0, 16.0]]
    ]
    ticks.map do |p0, p1|
      Studio::Geometry.world_path([p0, p1]).stroke(INDIA_INK, width: 1.15)
    end.reduce(:+)
  end
end

# Cocked Jazz Age silk top hat with flat sheen band and curved brim.
class TopHat
  include Asobi::Art

  HAT_PIVOT = [8.0, -78.0].freeze

  def initialize(sway_deg:, lag_deg:)
    @sway_deg = sway_deg
    @lag_deg = lag_deg
  end

  def to_art
    crown_body = Studio::Geometry.world_path(
      [
        [-17.0, -77.0], [-22.0, -124.0], [0.0, -127.0], [22.0, -124.0],
        [17.0, -77.0], [0.0, -75.0]
      ],
      smooth: false,
      closed: true
    ).colored(INDIA_INK)

    sheen_band = Studio::Geometry.world_path(
      [
        [-11.0, -80.0], [-14.0, -123.0], [-6.0, -124.0], [-5.0, -80.0]
      ],
      smooth: false,
      closed: true
    ).colored(SLATE_LIGHT).opacity(0.72)

    # Downward-curved hatband wrapping around the front of the crown
    silk_ribbon = Studio::Geometry.world_path(
      [
        [-17.5, -78.0], [-18.2, -85.5], [0.0, -83.5], [18.2, -85.5],
        [17.5, -78.0], [0.0, -76.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_DEEP)

    # Solid India ink curled brim occluding the saguaro dome behind it
    brim = Studio::Geometry.world_path(
      [
        [-32.0, -80.0], [-18.0, -75.0], [0.0, -74.0], [18.0, -75.0], [32.0, -80.0],
        [20.0, -78.0], [0.0, -77.5], [-20.0, -78.0]
      ],
      smooth: true,
      closed: true
    ).colored(INDIA_INK).stroke(INDIA_INK, width: 1.4)

    brim_gloss = Studio::Geometry.world_path(
      [[-30.0, -79.5], [-16.0, -77.5], [0.0, -77.0], [16.0, -77.5], [30.0, -79.5]],
      smooth: true
    ).stroke(SLATE_LIGHT, width: 1.1).opacity(0.7)

    hat = EustaceArt.rotate_around(
      Studio.compose(crown_body, sheen_band, silk_ribbon, brim, brim_gloss)
            .move(right: HAT_PIVOT[0]),
      10.0 + @lag_deg,
      HAT_PIVOT
    )

    EustaceArt.rotate_around(hat, @sway_deg, TRUNK_PIVOT)
  end
end

# Starched wing collar, billowing pleated ascot, lapel shadow, and Eustace Tilley pin-stitches.
class CollarAndAscot
  include Asobi::Art

  def initialize(sway_deg:)
    @sway_deg = sway_deg
  end

  def to_art
    lapel_shadow = Studio::Geometry.world_path(
      [
        [-21.0, 26.0], [-25.0, 56.0], [-11.0, 82.0], [6.0, 84.0],
        [23.0, 82.0], [35.0, 56.0], [31.0, 26.0], [18.0, 34.0],
        [6.0, 44.0], [-8.0, 34.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_DEEP).stroke(INDIA_INK, width: 1.9)

    left_wing = Studio::Geometry.world_path(
      [[-17.0, 22.0], [-25.0, 32.0], [-12.0, 42.0], [2.0, 35.0]],
      smooth: false,
      closed: true
    ).colored(CRISP_WHITE).stroke(INDIA_INK, width: 1.8)

    right_wing = Studio::Geometry.world_path(
      [[29.0, 22.0], [37.0, 32.0], [24.0, 42.0], [10.0, 35.0]],
      smooth: false,
      closed: true
    ).colored(CRISP_WHITE).stroke(INDIA_INK, width: 1.8)

    ascot_drape = Studio::Geometry.world_path(
      [
        [-6.0, 34.0], [18.0, 34.0], [21.0, 62.0], [11.0, 79.0],
        [-2.0, 78.0], [-10.0, 60.0]
      ],
      smooth: true,
      closed: true
    ).colored(CRISP_WHITE).stroke(INDIA_INK, width: 1.8)

    ascot_knot = Studio::Geometry.world_path(
      [[-5.0, 33.0], [17.0, 33.0], [13.0, 45.0], [-1.0, 45.0]],
      smooth: true,
      closed: true
    ).colored(CRISP_WHITE).stroke(INDIA_INK, width: 1.7)

    pleats = [
      Studio::Geometry.world_path([[4.0, 46.0], [2.0, 72.0]]).stroke(INDIA_INK, width: 1.1),
      Studio::Geometry.world_path([[10.0, 46.0], [11.0, 70.0]]).stroke(INDIA_INK, width: 1.1)
    ].reduce(:+)

    # Signature Eustace Tilley diagonal pin-stitches across the chest swell
    stitches = [
      [[-15.0, 56.0], [-11.0, 60.0]],
      [[-16.0, 64.0], [-12.0, 68.0]],
      [[24.0, 55.0], [20.0, 59.0]],
      [[25.0, 63.0], [21.0, 67.0]]
    ].map do |p0, p1|
      Studio::Geometry.world_path([p0, p1]).stroke(INDIA_INK, width: 1.3)
    end.reduce(:+)

    regalia = Studio.compose(
      lapel_shadow, left_wing, right_wing, ascot_drape, ascot_knot, pleats, stitches
    )
    EustaceArt.rotate_around(regalia, @sway_deg, TRUNK_PIVOT)
  end
end

# Swinging brass monocle with silk cord and once-per-loop clipped lens glint.
class MonocleAssembly
  include Asobi::Art

  CLASP_REST       = [-52.0, -46.0].freeze
  COLLAR_TUCK_REST = [-12.0, 34.0].freeze
  HANG_LENGTH      = 26.0
  LENS_RADIUS      = 13.0

  def initialize(sway_deg:, swing_deg:, glint_amount:)
    @sway_deg = sway_deg
    @swing_deg = swing_deg
    @glint_amount = glint_amount
  end

  def to_art
    clasp = Studio::Geometry.rotate_point(CLASP_REST, @sway_deg, pivot: TRUNK_PIVOT)
    collar_tuck = Studio::Geometry.rotate_point(COLLAR_TUCK_REST, @sway_deg, pivot: TRUNK_PIVOT)

    # Pendulum angle hangs straight down (90 deg in screen coords where +y is down)
    pendulum_deg = 90.0 + @swing_deg
    lens_center = Studio::Geometry.polar_point(HANG_LENGTH, pendulum_deg, origin: clasp)
    bail_pt = Studio::Geometry.polar_point(HANG_LENGTH - LENS_RADIUS - 1.5, pendulum_deg, origin: clasp)

    clasp_stud = circle(2.4).colored(BRASS).outlined(INDIA_INK, width: 1.0).move(right: clasp[0], down: clasp[1])
    stem = Studio::Geometry.world_path([clasp, bail_pt]).stroke(INDIA_INK, width: 1.3)

    # Continuous curved silk cord looping smoothly from monocle bail down behind the collar
    cx, cy = bail_pt
    tx, ty = collar_tuck
    cord_pts = Studio::Geometry.cubic_bezier(
      [cx, cy],
      [cx - 6.0, cy + 36.0],
      [tx - 24.0, ty + 16.0],
      [tx, ty],
      steps: 20
    )
    silk_cord = Studio::Geometry.world_path(cord_pts, smooth: true).stroke(INDIA_INK, width: 1.3)

    lx, ly = lens_center
    glass = circle(LENS_RADIUS - 1.0).colored(SLATE_LIGHT).opacity(0.22).move(right: lx, down: ly)
    brass_rim = ring(LENS_RADIUS, 2.3).colored(BRASS).move(right: lx, down: ly)
    ink_rim = ring(LENS_RADIUS + 1.1, 0.85).colored(INDIA_INK).move(right: lx, down: ly)
    bail_ring = ring(2.2, 1.1).colored(BRASS).move(right: bail_pt[0], down: bail_pt[1])

    glint = build_glint(lx, ly)

    Studio.compose(silk_cord, stem, clasp_stud, glass, glint, brass_rim, ink_rim, bail_ring)
  end

  private

  def build_glint(lx, ly)
    return Asobi.nothing if @glint_amount <= 0.01

    sweep_x = lx + Studio::Ease.lerp(-14.0, 14.0, @glint_amount)
    streak = rect(5.5, LENS_RADIUS * 2.4)
               .colored(BRASS_HI)
               .opacity(0.68 * @glint_amount)
               .rotate(32)
               .move(right: sweep_x, down: ly)
               .clipped_by(circle(LENS_RADIUS - 1.3).move(right: lx, down: ly))

    core_star = star(4, 5.5 * @glint_amount)
                  .colored(CRISP_WHITE)
                  .opacity(0.9 * @glint_amount)
                  .move(right: lx + 6.5, down: ly - 6.5)

    streak + core_star
  end
end

# Sinuous Hirschfeld calligraphic smoke ribbon rising smoothly past the monocle.
class SmokeRibbon
  include Asobi::Art

  def initialize(t:, phase:, x_shift:)
    @t = t
    @phase = phase
    @x_shift = x_shift
  end

  def to_art
    u = (@t + @phase) % 1.0
    fade_in = Studio::Ease.apply(:smoothstep, Studio::Ease.remap(u, 0.0, 0.18, 0.0, 1.0))
    fade_out = 1.0 - Studio::Ease.apply(:smoothstep, Studio::Ease.remap(u, 0.72, 1.0, 0.0, 1.0))
    alpha = 0.42 * fade_in * fade_out
    return Asobi.nothing if alpha <= 0.02

    # Drifts from implied cafe-society rest [-76, 86] past the monocle up toward y = -118
    y_head = Studio::Ease.lerp(86.0, -118.0, u)
    span = 52.0
    pts = Array.new(15) do |i|
      s = i / 14.0
      py = y_head + ((1.0 - s) * span)
      wave = Math.sin((TAU * @t) + (s * 4.2) + (@phase * TAU)) * (6.5 + (s * 5.5))
      px = -72.0 + @x_shift + (s * 24.0) + wave
      [px, py]
    end

    EustaceArt.ribbon_path(
      pts,
      start_hw: 0.45,
      end_hw: 0.14,
      root_hw: 0.38,
      root_span: 0.4,
      caps: :both
    ).colored(SLATE_DEEP).opacity(alpha)
  end
end

Studio.sketch(
  preset:        :reel,
  on:            BG_CREAM,
  seed:          SEED,
  canvas_effect: Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)
) do
  static_title = CalligraphicTitle.new.to_art

  motion = nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS

    # 1 cycle / loop desert breeze sway + phase-lagged top hat poise
    sway_deg = 1.8 * Math.sin(TAU * t)
    hat_lag_deg = 1.2 * Math.sin((TAU * t) - 0.35)

    # 2 cycles / loop gentle monocle pendulum swing
    swing_deg = 7.0 * Math.sin((2.0 * TAU * t) + 0.3)

    # Once-per-loop crisp brass lens glint as smoke drifts past the glass
    glint_amount = Studio::Ease.window(sec, start_s: 3.4, in_s: 0.35, hold_s: 0.25, out_s: 0.45)

    saguaro = SaguaroBody.new(sway_deg:).to_art
    hat = TopHat.new(sway_deg:, lag_deg: hat_lag_deg).to_art
    collar = CollarAndAscot.new(sway_deg:).to_art
    monocle = MonocleAssembly.new(sway_deg:, swing_deg:, glint_amount:).to_art

    smoke_a = SmokeRibbon.new(t:, phase: 0.0, x_shift: 0.0).to_art
    smoke_b = SmokeRibbon.new(t:, phase: 0.5, x_shift: 8.0).to_art

    figure = Studio.compose(smoke_a, smoke_b, saguaro, hat, collar, monocle).move(down: 8)
    Studio.compose(static_title, figure)
  end

  motion
end
