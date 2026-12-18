# frozen_string_literal: true

require_relative "../../lib/studio"

# 93 Christmas Tree — Golden-age New Yorker & Hirschfeld ink-and-wash editorial caricature
# A jaunty evergreen with classic Venetian crimson & warm-brass bulbs and a sparkling topper star.

SEED         = 9301
LOOP_SECONDS = 8.0
TAU          = Studio::Ease::TAU

# Monochrome ink-and-wash palette with Venetian crimson & warm-brass accents
INDIA_INK   = "#141619"
SLATE_DEEP  = "#636c75"
SLATE_LIGHT = "#9aa3ad"
CRISP_WHITE = "#f7f5f0"
CRIMSON     = "#9e2a2b"
CRIMSON_DK  = "#6e1b1c"
BRASS       = "#cfa649"
BRASS_HI    = "#e6c87a"
BG_CREAM    = "#f2ede4"

TREE_PIVOT = [0.0, 124.0].freeze
SPIRE_TIP  = [2.0, -94.0].freeze
STAR_POS   = [3.0, -108.0].freeze

# Shared geometry helpers for 93-christmas-tree.
module TreeArt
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

  # Layer an opaque fill beneath an ink outline (Asobi#outlined sets fill="none").
  def fill_and_ink(shape, fill:, stroke: INDIA_INK, width: 1.5)
    shape.colored(fill) + shape.outlined(stroke, width:)
  end
end

# Calligraphic "TANNENBAUM" Art Deco header with sweeping Hirschfeld flourish below.
class TannenbaumTitle
  include Asobi::Art

  def to_art
    title = Studio::Typography.text(
      "TANNENBAUM",
      font:     :poiretoneregular,
      size:     23.0,
      tracking: 2.6,
      align:    :center,
      valign:   :center
    ).colored(INDIA_INK).move(up: 185)

    flourish_pts = Studio::Geometry.sample_beziers(
      [88.0, -142.0],
      [
        [[102.0, -133.0], [72.0, -124.0], [14.0, -129.0]],
        [[-40.0, -134.0], [-88.0, -139.0], [-98.0, -127.0]],
        [[-103.0, -120.0], [-90.0, -118.0], [-83.0, -124.0]]
      ],
      steps: 16
    )
    flourish = TreeArt.ribbon_path(
      flourish_pts,
      start_hw: 0.42,
      end_hw: 0.32,
      root_hw: 1.1,
      root_span: 0.42,
      caps: :both
    ).colored(INDIA_INK).move(up: 26)

    finial = TreeArt.fill_and_ink(
      Studio::Geometry.diamond(2.6).move(right: -81, down: -151),
      fill: BRASS,
      width: 0.9
    )

    Studio.compose(title, flourish, finial)
  end
end

# Jaunty five-tier ink-and-wash evergreen with sketched cross-stand, needle ticks, and garlands.
class EvergreenBody
  include Asobi::Art

  TIERS = [
    {
      fill: SLATE_DEEP,
      hi_fill: SLATE_LIGHT,
      pts: [
        [-24.0, 44.0], [-52.0, 62.0], [-84.0, 82.0], [-64.0, 86.0],
        [-70.0, 96.0], [-36.0, 92.0], [-14.0, 100.0], [10.0, 94.0],
        [34.0, 99.0], [64.0, 92.0], [56.0, 84.0], [82.0, 78.0],
        [48.0, 58.0], [22.0, 42.0]
      ],
      hi_pts: [
        [6.0, 46.0], [22.0, 44.0], [48.0, 60.0], [76.0, 77.0],
        [52.0, 83.0], [58.0, 90.0], [32.0, 95.0], [12.0, 90.0]
      ],
      needles: [
        [[-72.0, 81.0], [-83.0, 77.0]], [[-58.0, 91.0], [-68.0, 98.0]],
        [[-22.0, 95.0], [-26.0, 102.0]], [[20.0, 95.0], [25.0, 102.0]],
        [[64.0, 86.0], [75.0, 89.0]], [[68.0, 76.0], [80.0, 72.0]],
        [[-38.0, 68.0], [-50.0, 65.0]], [[36.0, 66.0], [49.0, 63.0]]
      ]
    },
    {
      fill: SLATE_LIGHT,
      hi_fill: CRISP_WHITE,
      pts: [
        [-20.0, 8.0], [-44.0, 26.0], [-70.0, 46.0], [-50.0, 50.0],
        [-56.0, 60.0], [-26.0, 56.0], [-4.0, 64.0], [18.0, 58.0],
        [46.0, 62.0], [42.0, 52.0], [68.0, 44.0], [40.0, 24.0],
        [18.0, 6.0]
      ],
      hi_pts: [
        [8.0, 10.0], [18.0, 8.0], [40.0, 26.0], [62.0, 43.0],
        [40.0, 50.0], [42.0, 58.0], [18.0, 54.0]
      ],
      needles: [
        [[-58.0, 46.0], [-69.0, 41.0]], [[-42.0, 56.0], [-50.0, 62.0]],
        [[-8.0, 60.0], [-10.0, 67.0]], [[34.0, 58.0], [42.0, 64.0]],
        [[56.0, 44.0], [67.0, 40.0]], [[-30.0, 34.0], [-40.0, 31.0]],
        [[28.0, 32.0], [38.0, 29.0]]
      ]
    },
    {
      fill: SLATE_DEEP,
      hi_fill: SLATE_LIGHT,
      pts: [
        [-16.0, -26.0], [-36.0, -8.0], [-56.0, 12.0], [-38.0, 16.0],
        [-42.0, 26.0], [-16.0, 22.0], [4.0, 29.0], [26.0, 23.0],
        [44.0, 26.0], [36.0, 16.0], [54.0, 10.0], [32.0, -10.0],
        [15.0, -28.0]
      ],
      hi_pts: [
        [6.0, -24.0], [15.0, -26.0], [32.0, -8.0], [49.0, 9.0],
        [33.0, 15.0], [38.0, 23.0], [18.0, 20.0]
      ],
      needles: [
        [[-46.0, 12.0], [-56.0, 8.0]], [[-30.0, 22.0], [-37.0, 28.0]],
        [[8.0, 25.0], [11.0, 31.0]], [[44.0, 12.0], [54.0, 8.0]],
        [[-22.0, 0.0], [-32.0, -3.0]], [[22.0, -2.0], [32.0, -5.0]]
      ]
    },
    {
      fill: SLATE_LIGHT,
      hi_fill: CRISP_WHITE,
      pts: [
        [-11.0, -58.0], [-26.0, -40.0], [-40.0, -22.0], [-24.0, -18.0],
        [-28.0, -10.0], [-6.0, -14.0], [12.0, -8.0], [32.0, -12.0],
        [24.0, -20.0], [40.0, -24.0], [24.0, -42.0], [12.0, -60.0]
      ],
      hi_pts: [
        [4.0, -56.0], [12.0, -58.0], [24.0, -40.0], [35.0, -24.0],
        [22.0, -19.0], [26.0, -13.0], [10.0, -12.0]
      ],
      needles: [
        [[-31.0, -22.0], [-40.0, -26.0]], [[-16.0, -12.0], [-21.0, -6.0]],
        [[28.0, -23.0], [38.0, -27.0]], [[18.0, -36.0], [26.0, -39.0]],
        [[-16.0, -36.0], [-24.0, -39.0]]
      ]
    },
    {
      fill: SLATE_DEEP,
      hi_fill: SLATE_LIGHT,
      pts: [
        [2.0, -95.0], [-6.0, -76.0], [-23.0, -54.0], [-12.0, -50.0],
        [-15.0, -43.0], [2.0, -47.0], [18.0, -44.0], [14.0, -52.0],
        [25.0, -56.0], [10.0, -76.0]
      ],
      hi_pts: [
        [2.0, -90.0], [10.0, -74.0], [21.0, -56.0], [11.0, -51.0],
        [14.0, -46.0], [3.0, -49.0]
      ],
      needles: [
        [[-16.0, -54.0], [-23.0, -57.0]], [[18.0, -56.0], [25.0, -59.0]],
        [[-4.0, -72.0], [-11.0, -75.0]], [[9.0, -74.0], [16.0, -77.0]]
      ]
    }
  ].freeze

  GARLANDS = [
    [[-34.0, -22.0], [-12.0, -8.0], [14.0, -10.0], [34.0, -24.0]],
    [[-48.0, 12.0], [-18.0, 30.0], [18.0, 28.0], [48.0, 10.0]],
    [[-62.0, 48.0], [-22.0, 70.0], [22.0, 68.0], [60.0, 45.0]]
  ].freeze

  def initialize(seed:)
    @rng = ::Random.new(seed)
  end

  def to_art
    Studio.compose(
      build_wash_bleed,
      build_trunk_and_stand,
      build_tiers,
      build_garlands
    )
  end

  private

  def build_wash_bleed
    puddle_a = Studio::Geometry.world_path(
      [
        [-58.0, 56.0], [-74.0, 88.0], [-24.0, 102.0], [36.0, 98.0],
        [72.0, 82.0], [52.0, 42.0], [24.0, -18.0], [-22.0, -14.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT).opacity(0.22)

    puddle_b = Studio::Geometry.world_path(
      [
        [-28.0, -52.0], [-42.0, -16.0], [2.0, -4.0], [38.0, -20.0],
        [20.0, -60.0], [2.0, -88.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_DEEP).opacity(0.14)

    puddle_a + puddle_b
  end

  def build_trunk_and_stand
    # Short hand-inked trunk emerging beneath the lowest boughs
    trunk_shape = Studio::Geometry.world_path(
      [[-8.0, 90.0], [-10.0, 122.0], [10.0, 122.0], [8.0, 90.0]],
      smooth: false,
      closed: true
    )
    trunk_hi = Studio::Geometry.world_path(
      [[1.0, 92.0], [2.0, 120.0], [8.0, 120.0], [6.5, 92.0]],
      smooth: false,
      closed: true
    ).colored(SLATE_LIGHT).opacity(0.75)

    bark_ticks = [-4.5, -1.0, 3.0].map do |bx|
      Studio::Geometry.world_path(
        [[bx, 96.0], [bx - 0.5, 114.0]],
        smooth: false,
        closed: false
      ).stroke(INDIA_INK, width: 0.9).opacity(0.7)
    end.sum(Asobi.nothing)

    trunk = Studio.compose(
      trunk_shape.colored(SLATE_DEEP),
      trunk_hi,
      bark_ticks,
      trunk_shape.outlined(INDIA_INK, width: 1.6)
    )

    # Compact sketched wooden cross-stand floating cleanly with no floor line
    back_bar = Studio::Geometry.world_path(
      [[-24.0, 115.0], [24.0, 115.0], [28.0, 120.0], [-28.0, 120.0]],
      smooth: false,
      closed: true
    )
    front_leg_l = Studio::Geometry.world_path(
      [[-9.0, 117.0], [-28.0, 126.0], [-25.0, 130.0], [-4.0, 122.0]],
      smooth: false,
      closed: true
    )
    front_leg_r = Studio::Geometry.world_path(
      [[9.0, 117.0], [28.0, 126.0], [25.0, 130.0], [4.0, 122.0]],
      smooth: false,
      closed: true
    )
    center_block = Studio::Geometry.world_path(
      [[-11.0, 114.0], [11.0, 114.0], [12.0, 123.0], [-12.0, 123.0]],
      smooth: false,
      closed: true
    )

    stand = Studio.compose(
      TreeArt.fill_and_ink(back_bar, fill: SLATE_DEEP, width: 1.4),
      TreeArt.fill_and_ink(front_leg_l, fill: SLATE_LIGHT, width: 1.45),
      TreeArt.fill_and_ink(front_leg_r, fill: SLATE_LIGHT, width: 1.45),
      TreeArt.fill_and_ink(center_block, fill: CRISP_WHITE, width: 1.5),
      Studio::Geometry.world_path([[-8.0, 118.5], [8.0, 118.5]], smooth: false, closed: false)
        .stroke(INDIA_INK, width: 0.9).opacity(0.65)
    )

    trunk + stand
  end

  def build_tiers
    TIERS.map do |tier|
      body = Studio::Geometry.world_path(tier[:pts], smooth: false, closed: true)
      hi = Studio::Geometry.world_path(tier[:hi_pts], smooth: true, closed: true)
             .colored(tier[:hi_fill])
             .opacity(tier[:hi_fill] == CRISP_WHITE ? 0.34 : 0.62)

      needles = tier[:needles].map do |p0, p1|
        jitter = @rng.rand(-0.8..0.8)
        end_pt = [p1[0] + jitter, p1[1] + (jitter * 0.5)]
        Studio::Geometry.world_path([p0, end_pt], smooth: false, closed: false)
          .stroke(INDIA_INK, width: 1.15)
      end.sum(Asobi.nothing)

      # Loose calligraphic branch-underside shadow ticks
      hatch = build_tier_hatching(tier[:pts])

      Studio.compose(
        body.colored(tier[:fill]),
        hi,
        hatch,
        body.outlined(INDIA_INK, width: 1.65),
        needles
      )
    end.sum(Asobi.nothing)
  end

  def build_tier_hatching(pts)
    mid_idx = pts.length / 2
    anchor = pts[mid_idx]
    Array.new(3) do |k|
      ox = (k - 1) * 7.5
      p0 = [anchor[0] + ox - 4.0, anchor[1] - 11.0]
      p1 = [anchor[0] + ox + 1.0, anchor[1] - 4.5]
      Studio::Geometry.world_path([p0, p1], smooth: false, closed: false)
        .stroke(INDIA_INK, width: 0.85)
        .opacity(0.45)
    end.sum(Asobi.nothing)
  end

  def build_garlands
    GARLANDS.map do |ctrl|
      pts = Studio::Geometry.cubic_bezier(*ctrl, steps: 16)
      TreeArt.ribbon_path(
        pts,
        start_hw: 0.35,
        end_hw: 0.35,
        root_hw: 0.72,
        root_span: 0.5,
        caps: :both
      ).colored(INDIA_INK).opacity(0.58)
    end.sum(Asobi.nothing)
  end
end

# Seven classic round glass ornaments in Venetian crimson & warm brass with phase-lagged swings.
class ClassicOrnaments
  include Asobi::Art

  BULBS = [
    { hook: [-10.0, -45.0], r: 6.0, fill: CRIMSON, shade: CRIMSON_DK, phase: 0.2,  amp: 2.6, glint: false },
    { hook: [18.0, -21.0],  r: 6.4, fill: BRASS,   shade: SLATE_DEEP, phase: 1.1,  amp: 3.0, glint: false },
    { hook: [-28.0, 10.0],  r: 7.0, fill: BRASS,   shade: SLATE_DEEP, phase: 2.0,  amp: 2.8, glint: false },
    { hook: [14.0, 18.0],   r: 7.2, fill: CRIMSON, shade: CRIMSON_DK, phase: 0.6,  amp: 3.3, glint: true  },
    { hook: [-44.0, 51.0],  r: 7.4, fill: CRIMSON, shade: CRIMSON_DK, phase: 2.7,  amp: 3.2, glint: false },
    { hook: [42.0, 49.0],   r: 7.1, fill: BRASS,   shade: SLATE_DEEP, phase: 1.6,  amp: 2.9, glint: false },
    { hook: [-4.0, 74.0],   r: 7.8, fill: CRIMSON, shade: CRIMSON_DK, phase: 3.4,  amp: 2.5, glint: false }
  ].freeze

  def initialize(t:, bulb_glint:)
    @t = t
    @bulb_glint = bulb_glint
  end

  def to_art
    BULBS.map { |spec| build_bulb(spec) }.sum(Asobi.nothing)
  end

  private

  def build_bulb(spec)
    hx, hy = spec[:hook]
    r = spec[:r]
    cy = hy + 3.8 + r

    wire = Studio::Geometry.world_path(
      [[hx, hy - 1.0], [hx, hy + 3.2]],
      smooth: false,
      closed: false
    ).stroke(INDIA_INK, width: 1.05)

    cap = TreeArt.fill_and_ink(
      rect(4.4, 3.0).move(right: hx, down: hy + 3.8),
      fill: BRASS,
      width: 1.0
    )

    ball = circle(r).move(right: hx, down: cy)

    # Lower-left crescent shading inside the glass bulb
    shade = circle(r * 0.78)
              .colored(spec[:shade])
              .opacity(spec[:fill] == CRIMSON ? 0.55 : 0.25)
              .move(right: hx - (r * 0.18), down: cy + (r * 0.18))
              .clipped_by(ball)

    # Crisp glass specular crescent + pinpoint catchlight on upper-right
    spec_pts = Studio::Geometry.arc_points(
      r * 0.64,
      r * 0.64,
      center: [hx, cy],
      start_deg: -68.0,
      end_deg: -16.0,
      steps: 8
    )
    specular = Studio::Geometry.world_path(spec_pts, smooth: true, closed: false)
                 .stroke(CRISP_WHITE, width: 1.6)
                 .opacity(0.92)

    dot = circle(1.15)
            .colored(CRISP_WHITE)
            .move(right: hx + (r * 0.28), down: cy - (r * 0.42))

    glint = spec[:glint] ? build_bulb_glint(hx + (r * 0.42), cy - (r * 0.42)) : Asobi.nothing

    assembly = Studio.compose(
      wire,
      ball.colored(spec[:fill]),
      shade,
      specular,
      dot,
      ball.outlined(INDIA_INK, width: 1.45),
      cap,
      glint
    )

    swing_deg = spec[:amp] * Math.sin((TAU * @t) - spec[:phase])
    TreeArt.rotate_around(assembly, swing_deg, spec[:hook])
  end

  def build_bulb_glint(gx, gy)
    return Asobi.nothing if @bulb_glint <= 0.01

    spike = Studio::Geometry.star_spike(6.0 * @bulb_glint, 1.05 * @bulb_glint)
    cross = spike + spike.rotate(90)
    cross.colored(CRISP_WHITE).opacity(0.92 * @bulb_glint).move(right: gx, down: gy)
  end
end

# Hand-inked five-pointed warm-brass topper star with a delicate multi-sparkle animation.
class TopperStar
  include Asobi::Art

  SPARKLES = [
    { offset: [11.0, -10.0], size: 10.5, start_s: 1.4, in_s: 0.30, hold_s: 0.22, out_s: 0.48, color: BRASS_HI },
    { offset: [-14.0, -4.0], size: 6.8,  start_s: 2.0, in_s: 0.24, hold_s: 0.16, out_s: 0.38, color: CRISP_WHITE },
    { offset: [15.0, 5.0],   size: 6.2,  start_s: 4.5, in_s: 0.24, hold_s: 0.15, out_s: 0.36, color: CRISP_WHITE },
    { offset: [11.0, -10.0], size: 9.8,  start_s: 5.0, in_s: 0.28, hold_s: 0.20, out_s: 0.46, color: BRASS_HI },
    { offset: [-9.0, -14.0], size: 5.6,  start_s: 5.5, in_s: 0.22, hold_s: 0.14, out_s: 0.34, color: BRASS_HI }
  ].freeze

  def initialize(sec:, nod_deg:)
    @sec = sec
    @nod_deg = nod_deg
  end

  def to_art
    star_body = build_star_body
    sparkles = build_sparkles
    TreeArt.rotate_around(Studio.compose(star_body, sparkles), @nod_deg, SPIRE_TIP)
  end

  private

  def build_star_body
    cx, cy = STAR_POS
    pts = Array.new(10) do |i|
      rad = i.even? ? 15.5 : 6.4
      ang = -90.0 + (i * 36.0)
      Studio::Geometry.polar_point(rad, ang, origin: [cx, cy])
    end

    outer = Studio::Geometry.world_path(pts, smooth: false, closed: true)

    # Warm-brass highlight facet across the upper-right star arms
    hi_facet = Studio::Geometry.world_path(
      [pts[0], pts[1], pts[2], pts[3], [cx, cy]],
      smooth: false,
      closed: true
    ).colored(BRASS_HI).opacity(0.85)

    # Crisp editorial facet ribs meeting at the star center
    ribs = [0, 2, 4, 6, 8].map do |i|
      Studio::Geometry.world_path([[cx, cy], pts[i]], smooth: false, closed: false)
        .stroke(INDIA_INK, width: 0.75)
        .opacity(0.42)
    end.sum(Asobi.nothing)

    # Subtle tilted brass star sitting jauntily on the spire
    assembled = Studio.compose(
      outer.colored(BRASS),
      hi_facet,
      ribs,
      outer.outlined(INDIA_INK, width: 1.55)
    )
    TreeArt.rotate_around(assembled, -4.0, STAR_POS)
  end

  def build_sparkles
    cx, cy = STAR_POS
    SPARKLES.map do |sp|
      amt = Studio::Ease.window(
        @sec,
        start_s: sp[:start_s],
        in_s:    sp[:in_s],
        hold_s:  sp[:hold_s],
        out_s:   sp[:out_s]
      )
      next Asobi.nothing if amt <= 0.01

      px = cx + sp[:offset][0]
      py = cy + sp[:offset][1]

      outer_spike = Studio::Geometry.star_spike(sp[:size] * amt, (sp[:size] * 0.16) * amt)
      outer_cross = (outer_spike + outer_spike.rotate(90))
                      .colored(sp[:color])
                      .opacity(0.95 * amt)

      core_spike = Studio::Geometry.star_spike((sp[:size] * 0.55) * amt, (sp[:size] * 0.10) * amt)
      core_cross = (core_spike + core_spike.rotate(90))
                     .colored(CRISP_WHITE)
                     .opacity(0.98 * amt)

      dot = circle(1.2 * amt).colored(CRISP_WHITE).opacity(amt)

      Studio.compose(outer_cross, core_cross, dot).move(right: px, down: py)
    end.sum(Asobi.nothing)
  end
end

Studio.sketch(
  preset:        :reel,
  on:            BG_CREAM,
  seed:          SEED,
  canvas_effect: Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)
) do
  static_title = TannenbaumTitle.new.to_art
  static_tree = EvergreenBody.new(seed: SEED).to_art

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    sway_deg = 1.15 * Math.sin(TAU * t)
    star_nod_deg = 0.9 * Math.sin((TAU * t) - 0.55)
    bulb_glint = Studio::Ease.window(sec, start_s: 3.4, in_s: 0.32, hold_s: 0.20, out_s: 0.42)

    ornaments = ClassicOrnaments.new(t:, bulb_glint:).to_art
    topper = TopperStar.new(sec:, nod_deg: star_nod_deg).to_art

    tree_assembly = TreeArt.rotate_around(
      Studio.compose(static_tree, ornaments, topper),
      sway_deg,
      TREE_PIVOT
    )

    Studio.compose(static_title, tree_assembly)
  end
end
