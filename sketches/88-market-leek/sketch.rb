# frozen_string_literal: true

require_relative "../../lib/studio"

# 88 Market Leek — Golden-age New Yorker & Hirschfeld ink-and-wash still life
# A plump market leek in monochrome ink-and-wash with a swinging brass-eyeletted tag.

SEED         = 8801
LOOP_SECONDS = 8.0
TAU          = Studio::Ease::TAU

# Monochrome ink-and-wash palette with single warm-brass accent
INDIA_INK   = "#141619"
SLATE_DEEP  = "#636c75"
SLATE_LIGHT = "#9aa3ad"
CRISP_WHITE = "#f7f5f0"
BRASS       = "#cfa649"
BRASS_HI    = "#e6c87a"
BG_CREAM    = "#f2ede4"

BULB_PIVOT  = [0.0, 122.0].freeze
COLLAR_Y    = 14.0
TAG_PIVOT   = [20.0, 48.0].freeze

# Shared geometry helpers for 88-market-leek.
module LeekArt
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
  def fill_and_ink(shape, fill:, stroke: INDIA_INK, width: 1.6)
    shape.colored(fill) + shape.outlined(stroke, width:)
  end
end

# Calligraphic "POIREAU" Art Deco header with sweeping Hirschfeld flourish below.
class LeekTitle
  include Asobi::Art

  def to_art
    title = Studio::Typography.text(
      "POIREAU",
      font:     :poiretoneregular,
      size:     32.0,
      tracking: 4.0,
      align:    :center,
      valign:   :center
    ).colored(INDIA_INK).move(up: 183)

    flourish_pts = Studio::Geometry.sample_beziers(
      [82.0, -142.0],
      [
        [[96.0, -133.0], [68.0, -124.0], [14.0, -129.0]],
        [[-38.0, -134.0], [-84.0, -139.0], [-94.0, -127.0]],
        [[-99.0, -120.0], [-86.0, -118.0], [-80.0, -124.0]]
      ],
      steps: 16
    )
    flourish = LeekArt.ribbon_path(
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

# Plump ink-and-wash leek body, rootlets, fanned leaf blades, and swinging market tag.
class MarketLeekFigure
  include Asobi::Art

  def initialize(t:, sway_deg:, tag_swing_deg:, glint_amount:)
    @t = t
    @sway_deg = sway_deg
    @tag_swing_deg = tag_swing_deg
    @glint_amount = glint_amount
  end

  def to_art
    rootlets = build_rootlets
    leaves = build_fanned_leaves
    stalk = build_stalk_and_bulb
    twine_and_tag = build_twine_and_tag

    LeekArt.rotate_around(
      Studio.compose(rootlets, leaves, stalk, twine_and_tag),
      @sway_deg,
      BULB_PIVOT
    )
  end

  private

  def build_rootlets
    specs = [
      [[-14.0, 122.0], [-24.0, 134.0], [-36.0, 142.0], [-42.0, 146.0]],
      [[-8.0, 124.0], [-14.0, 136.0], [-19.0, 144.0], [-23.0, 149.0]],
      [[-2.0, 125.0], [-4.0, 138.0], [-5.0, 145.0], [-6.0, 151.0]],
      [[4.0, 125.0], [6.0, 137.0], [8.0, 145.0], [10.0, 150.0]],
      [[10.0, 124.0], [17.0, 136.0], [24.0, 143.0], [30.0, 148.0]],
      [[16.0, 121.0], [26.0, 132.0], [36.0, 140.0], [44.0, 144.0]]
    ]
    specs.each_with_index.map do |ctrl, idx|
      pts = Studio::Geometry.cubic_bezier(*ctrl, steps: 10)
      hw = idx.even? ? 0.65 : 0.5
      LeekArt.ribbon_path(
        pts,
        start_hw: hw,
        end_hw: 0.14,
        root_hw: hw,
        root_span: 0.25,
        caps: :end
      ).colored(INDIA_INK)
    end.sum(Asobi.nothing)
  end

  def build_fanned_leaves
    stem_y = COLLAR_Y + 6.0
    blade_specs = [
      {
        spine: [[0.0, stem_y], [-12.0, -32.0], [-36.0, -76.0], [-58.0, -104.0]],
        start_hw: 10.5, end_hw: 1.4,
        phase: 0.0, amp: 2.6, fill: SLATE_DEEP, highlight: SLATE_LIGHT
      },
      {
        spine: [[0.0, stem_y], [4.0, -40.0], [2.0, -88.0], [-6.0, -124.0]],
        start_hw: 12.0, end_hw: 1.6,
        phase: 0.85, amp: 2.1, fill: SLATE_DEEP, highlight: SLATE_LIGHT
      },
      {
        spine: [[2.0, stem_y], [18.0, -28.0], [42.0, -68.0], [62.0, -96.0]],
        start_hw: 10.0, end_hw: 1.4,
        phase: 1.7, amp: 2.8, fill: SLATE_LIGHT, highlight: CRISP_WHITE
      }
    ]

    blade_specs.map do |spec|
      pts = Studio::Geometry.cubic_bezier(*spec[:spine], steps: 18)
      blade_shape = LeekArt.ribbon_path(
        pts,
        start_hw: spec[:start_hw],
        end_hw: spec[:end_hw],
        root_hw: spec[:start_hw],
        root_span: 0.01,
        caps: :end
      )

      rib_pts = pts[2..14]
      rib = LeekArt.ribbon_path(
        rib_pts,
        start_hw: 1.2,
        end_hw: 0.25,
        root_hw: 1.2,
        root_span: 0.3,
        caps: :both
      ).colored(spec[:highlight]).opacity(0.65)

      blade = Studio.compose(
        blade_shape.colored(spec[:fill]),
        rib,
        blade_shape.outlined(INDIA_INK, width: 1.7)
      )
      blade_sway = spec[:amp] * Math.sin((TAU * @t) + spec[:phase])
      LeekArt.rotate_around(blade, blade_sway, [0.0, COLLAR_Y])
    end.sum(Asobi.nothing)
  end

  def build_stalk_and_bulb
    # Plump lower bulb + cylindrical stalk silhouette
    silhouette_path = Studio::Geometry.world_path(
      [
        [-22.0, 12.0],
        [-24.0, 44.0],
        [-27.0, 74.0],
        [-31.0, 98.0],
        [-24.0, 118.0],
        [0.0, 126.0],
        [24.0, 118.0],
        [31.0, 98.0],
        [27.0, 74.0],
        [24.0, 44.0],
        [22.0, 12.0],
        [8.0, 6.0],
        [-8.0, 6.0]
      ],
      smooth: true,
      closed: true
    )

    # Cool slate wash shading on the right side of the bulb & stalk
    right_wash = Studio::Geometry.world_path(
      [
        [4.0, 10.0],
        [20.0, 14.0],
        [23.0, 48.0],
        [29.0, 96.0],
        [22.0, 116.0],
        [2.0, 124.0],
        [10.0, 96.0],
        [8.0, 44.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT).opacity(0.55)

    # Botanical sheath collar wash near top of stalk
    collar_wash = Studio::Geometry.world_path(
      [
        [-21.0, 12.0],
        [-22.0, 32.0],
        [-6.0, 26.0],
        [8.0, 32.0],
        [22.0, 24.0],
        [21.0, 12.0],
        [6.0, 6.0],
        [-8.0, 6.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_DEEP).opacity(0.48)

    # Vertical calligraphic rib lines
    ribs = [-11.0, -2.0, 9.0].map do |rx|
      pts = Studio::Geometry.cubic_bezier(
        [rx, 16.0],
        [rx * 1.05, 52.0],
        [rx * 1.2, 86.0],
        [rx * 0.9, 116.0],
        steps: 14
      )
      LeekArt.ribbon_path(
        pts,
        start_hw: 0.45,
        end_hw: 0.25,
        root_hw: 0.55,
        root_span: 0.4,
        caps: :both
      ).colored(INDIA_INK).opacity(0.65)
    end.sum(Asobi.nothing)

    # Crisp collar V-fold lines
    collar_fold = Studio::Geometry.world_path(
      [[-20.0, 16.0], [-4.0, 25.0], [18.0, 14.0]],
      smooth: true,
      closed: false
    ).stroke(INDIA_INK, width: 1.5)

    Studio.compose(
      silhouette_path.colored(CRISP_WHITE),
      right_wash,
      collar_wash,
      ribs,
      collar_fold,
      silhouette_path.outlined(INDIA_INK, width: 2.0)
    )
  end

  def build_twine_and_tag
    # Butcher's twine wrapped twice around the stalk waist
    twine_a = Studio::Geometry.world_path(
      [[-24.5, 42.0], [-6.0, 48.0], [14.0, 48.0], [24.5, 43.0]],
      smooth: true,
      closed: false
    ).stroke(INDIA_INK, width: 1.8)

    twine_b = Studio::Geometry.world_path(
      [[-24.8, 46.0], [-4.0, 52.0], [16.0, 51.0], [24.6, 46.5]],
      smooth: true,
      closed: false
    ).stroke(INDIA_INK, width: 1.4)

    knot = circle(2.4).colored(INDIA_INK).move(right: 20, down: 48)

    # Swinging market tag with brass eyelet
    tag_card = LeekArt.fill_and_ink(
      rect(18, 28).move(right: 20, down: 66),
      fill: CRISP_WHITE,
      width: 1.5
    )

    tag_shadow = rect(16, 4)
                   .colored(SLATE_LIGHT)
                   .opacity(0.45)
                   .move(right: 20, down: 76)

    tag_line_a = line(12).colored(INDIA_INK).stroke(INDIA_INK, width: 1.1).move(right: 20, down: 64)
    tag_line_b = line(9).colored(INDIA_INK).stroke(INDIA_INK, width: 1.0).move(right: 20, down: 69)

    eyelet = LeekArt.fill_and_ink(
      circle(2.8).move(right: 20, down: 56),
      fill: BRASS,
      width: 1.1
    )
    eyelet_hole = circle(1.1).colored(BG_CREAM).move(right: 20, down: 56)

    cord = Studio::Geometry.world_path(
      [[20.0, 48.0], [20.0, 56.0]],
      smooth: false,
      closed: false
    ).stroke(INDIA_INK, width: 1.1)

    glint = build_eyelet_glint

    tag_assembly = Studio.compose(cord, tag_card, tag_shadow, tag_line_a, tag_line_b, eyelet, eyelet_hole, glint)
    rotated_tag = LeekArt.rotate_around(tag_assembly, @tag_swing_deg, TAG_PIVOT)

    Studio.compose(twine_a, twine_b, knot, rotated_tag)
  end

  def build_eyelet_glint
    return Asobi.nothing if @glint_amount <= 0.01

    star = Studio::Geometry.star_spike(7.5 * @glint_amount, 1.3 * @glint_amount)
    cross = star + star.rotate(90)
    cross.colored(BRASS_HI).opacity(0.95 * @glint_amount).move(right: 22, down: 54)
  end
end

Studio.sketch(
  preset:        :reel,
  on:            BG_CREAM,
  seed:          SEED,
  canvas_effect: Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)
) do
  static_title = LeekTitle.new.to_art

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    sway_deg = 1.4 * Math.sin(TAU * t)
    tag_swing_deg = 5.5 * Math.sin((2.0 * TAU * t) + 0.35)
    glint_amount = Studio::Ease.window(sec, start_s: 3.6, in_s: 0.35, hold_s: 0.25, out_s: 0.45)

    leek = MarketLeekFigure.new(
      t:,
      sway_deg:,
      tag_swing_deg:,
      glint_amount:
    ).to_art.move(down: 12)

    Studio.compose(static_title, leek)
  end
end
