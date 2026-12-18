# frozen_string_literal: true

require_relative "../../lib/studio"

# 90 Pine Wreath — Golden-age New Yorker & Hirschfeld ink-and-wash still life
# A suspended winter pine wreath in monochrome ink-and-wash with a Venetian crimson bow.

SEED         = 9001
LOOP_SECONDS = 8.0
TAU          = Studio::Ease::TAU

# Monochrome ink-and-wash palette with single Venetian crimson accent
INDIA_INK   = "#141619"
SLATE_DEEP  = "#636c75"
SLATE_LIGHT = "#9aa3ad"
CRISP_WHITE = "#f7f5f0"
CRIMSON     = "#9e2a2b"
CRIMSON_DK  = "#6e1b1c"
BG_CREAM    = "#f2ede4"

HANG_PIVOT  = [0.0, -112.0].freeze
WREATH_CY   = 18.0
WREATH_R    = 72.0

# Shared geometry helpers for 90-pine-wreath.
module WreathArt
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

# Calligraphic "NOEL" Art Deco header with sweeping Hirschfeld flourish below.
class WreathTitle
  include Asobi::Art

  def to_art
    title = Studio::Typography.text(
      "NOEL",
      font:     :poiretoneregular,
      size:     34.0,
      tracking: 5.0,
      align:    :center,
      valign:   :center
    ).colored(INDIA_INK).move(up: 183)

    flourish_pts = Studio::Geometry.sample_beziers(
      [72.0, -142.0],
      [
        [[88.0, -133.0], [60.0, -124.0], [10.0, -129.0]],
        [[-34.0, -134.0], [-78.0, -139.0], [-88.0, -127.0]],
        [[-93.0, -120.0], [-80.0, -118.0], [-74.0, -124.0]]
      ],
      steps: 16
    )
    flourish = WreathArt.ribbon_path(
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

# Prebuilt static ink-and-wash pine boughs, pinecones, and needles on a circular armature.
class WreathBody
  include Asobi::Art

  def initialize(seed:)
    @rng = ::Random.new(seed)
  end

  def to_art
    base_ring = ring(WREATH_R)
                  .stroke(SLATE_DEEP, width: 24)
                  .move(down: WREATH_CY)

    outer_boughs = build_bough_ring(count: 18, radius: WREATH_R + 4.0, offset_deg: 0.0)
    inner_boughs = build_bough_ring(count: 14, radius: WREATH_R - 6.0, offset_deg: 12.0)
    cones = build_pinecones
    berries = build_holly_berries
    Studio.compose(base_ring, outer_boughs, inner_boughs, cones, berries)
  end

  private

  def build_bough_ring(count:, radius:, offset_deg:)
    Array.new(count) do |i|
      deg = ((360.0 / count) * i) + offset_deg
      cx, cy = Studio::Geometry.polar_point(radius, deg, origin: [0.0, WREATH_CY])
      tangent_deg = deg + 90.0 + @rng.rand(-10.0..10.0)
      fill = i.even? ? SLATE_DEEP : SLATE_LIGHT

      build_single_bough(fill:).rotate(tangent_deg).move(right: cx, down: cy)
    end.sum(Asobi.nothing)
  end

  def build_single_bough(fill:)
    fan_shape = Studio::Geometry.world_path(
      [
        [-14.0, 8.0],
        [-20.0, -2.0], [-11.0, -4.0],
        [-14.0, -14.0], [-5.0, -10.0],
        [0.0, -20.0],
        [5.0, -10.0], [14.0, -14.0],
        [11.0, -4.0], [20.0, -2.0],
        [14.0, 8.0],
        [0.0, 11.0]
      ],
      smooth: false,
      closed: true
    )
    fan = WreathArt.fill_and_ink(fan_shape, fill:, width: 1.35)

    needles = Array.new(7) do |k|
      ang = -66.0 + (k * 22.0) + @rng.rand(-4.0..4.0)
      len = 13.0 + @rng.rand(0.0..6.0)
      p0 = [(k * 2.8) - 8.4, 3.0]
      p1 = Studio::Geometry.polar_point(len, ang - 90.0, origin: p0)
      Studio::Geometry.world_path([p0, p1], smooth: false, closed: false)
        .stroke(INDIA_INK, width: 1.1)
    end.sum(Asobi.nothing)

    fan + needles
  end

  def build_pinecones
    angles = [38.0, 142.0, 224.0, 316.0]
    angles.map do |deg|
      cx, cy = Studio::Geometry.polar_point(WREATH_R + 2.0, deg, origin: [0.0, WREATH_CY])
      build_single_cone.rotate(deg + 25.0).move(right: cx, down: cy)
    end.sum(Asobi.nothing)
  end

  def build_single_cone
    body = WreathArt.fill_and_ink(ellipse(13, 19), fill: SLATE_DEEP, width: 1.5)
    scales = [-6.0, 0.0, 6.0].map do |sy|
      Studio::Geometry.world_path(
        [[-5.0, sy], [0.0, sy + 2.5], [5.0, sy]],
        smooth: true,
        closed: false
      ).stroke(CRISP_WHITE, width: 1.1).opacity(0.85)
    end.sum(Asobi.nothing)
    body + scales
  end

  def build_holly_berries
    cluster_angles = [48.0, 132.0, 234.0, 306.0]
    offsets = [[-3.5, -2.5], [3.5, -1.5], [0.0, 3.5]]

    cluster_angles.map do |deg|
      cx, cy = Studio::Geometry.polar_point(WREATH_R - 2.0, deg, origin: [0.0, WREATH_CY])
      offsets.map do |ox, oy|
        bx = cx + ox
        by = cy + oy
        berry = WreathArt.fill_and_ink(
          circle(2.8).move(right: bx, down: by),
          fill: CRIMSON,
          width: 1.1
        )
        dot = circle(0.8).colored(CRISP_WHITE).move(right: bx - 0.8, down: by - 0.8)
        berry + dot
      end.sum(Asobi.nothing)
    end.sum(Asobi.nothing)
  end
end

# Venetian crimson hanging ribbon, tailored bow, fluttering tails, and catchlight glint.
class CrimsonBow
  include Asobi::Art

  def initialize(tail_lag_deg:, glint_amount:)
    @tail_lag_deg = tail_lag_deg
    @glint_amount = glint_amount
  end

  def to_art
    bow_y = WREATH_CY - WREATH_R - 2.0

    # Vertical hanging ribbon from tack down to the bow with crisp ink borders
    hanger = Studio::Geometry.world_path(
      [[0.0, HANG_PIVOT[1]], [0.0, bow_y]],
      smooth: false,
      closed: false
    ).stroke(CRIMSON, width: 5.0)

    hanger_edges = [-2.5, 2.5].map do |ex|
      Studio::Geometry.world_path(
        [[ex, HANG_PIVOT[1]], [ex, bow_y]],
        smooth: false,
        closed: false
      ).stroke(INDIA_INK, width: 1.1)
    end.sum(Asobi.nothing)

    # Trailing ribbon tails with subtle phase-lagged sway
    left_tail_pts = Studio::Geometry.cubic_bezier(
      [-3.0, bow_y + 4.0], [-14.0, bow_y + 24.0], [-22.0, bow_y + 44.0], [-18.0, bow_y + 62.0],
      steps: 14
    )
    right_tail_pts = Studio::Geometry.cubic_bezier(
      [3.0, bow_y + 4.0], [14.0, bow_y + 24.0], [22.0, bow_y + 44.0], [18.0, bow_y + 62.0],
      steps: 14
    )
    left_tail_shape = WreathArt.ribbon_path(
      left_tail_pts,
      start_hw: 4.0, end_hw: 5.5, root_hw: 4.5, root_span: 0.3, caps: :none
    )
    right_tail_shape = WreathArt.ribbon_path(
      right_tail_pts,
      start_hw: 4.0, end_hw: 5.5, root_hw: 4.5, root_span: 0.3, caps: :none
    )

    left_tail = WreathArt.fill_and_ink(left_tail_shape, fill: CRIMSON, width: 1.5)
    right_tail = WreathArt.fill_and_ink(right_tail_shape, fill: CRIMSON, width: 1.5)
    tails = WreathArt.rotate_around(left_tail + right_tail, @tail_lag_deg, [0.0, bow_y + 2.0])

    # Left & right bow loops with inner fold shading
    left_loop_shape = Studio::Geometry.world_path(
      [[-4.0, bow_y], [-28.0, bow_y - 16.0], [-32.0, bow_y + 4.0], [-12.0, bow_y + 10.0]],
      smooth: true,
      closed: true
    )
    right_loop_shape = Studio::Geometry.world_path(
      [[4.0, bow_y], [28.0, bow_y - 16.0], [32.0, bow_y + 4.0], [12.0, bow_y + 10.0]],
      smooth: true,
      closed: true
    )

    left_fold = Studio::Geometry.world_path(
      [[-8.0, bow_y + 1.0], [-18.0, bow_y - 3.0], [-23.0, bow_y + 1.0]],
      smooth: true,
      closed: false
    ).stroke(CRIMSON_DK, width: 2.2)

    right_fold = Studio::Geometry.world_path(
      [[8.0, bow_y + 1.0], [18.0, bow_y - 3.0], [23.0, bow_y + 1.0]],
      smooth: true,
      closed: false
    ).stroke(CRIMSON_DK, width: 2.2)

    left_loop = Studio.compose(
      left_loop_shape.colored(CRIMSON),
      left_fold,
      left_loop_shape.outlined(INDIA_INK, width: 1.6)
    )
    right_loop = Studio.compose(
      right_loop_shape.colored(CRIMSON),
      right_fold,
      right_loop_shape.outlined(INDIA_INK, width: 1.6)
    )

    knot = WreathArt.fill_and_ink(
      rect(11, 11).move(down: bow_y + 1.0),
      fill: CRIMSON_DK,
      width: 1.6
    )

    glint = build_glint(bow_y)

    Studio.compose(hanger, hanger_edges, tails, left_loop, right_loop, knot, glint)
  end

  private

  def build_glint(bow_y)
    return Asobi.nothing if @glint_amount <= 0.01

    star = Studio::Geometry.star_spike(7.5 * @glint_amount, 1.3 * @glint_amount)
    cross = star + star.rotate(90)
    cross.colored(CRISP_WHITE).opacity(0.92 * @glint_amount).move(right: 16, down: bow_y - 8)
  end
end

Studio.sketch(
  preset:        :reel,
  on:            BG_CREAM,
  seed:          SEED,
  canvas_effect: Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)
) do
  static_title = WreathTitle.new.to_art
  static_wreath = WreathBody.new(seed: SEED).to_art
  tack = WreathArt.fill_and_ink(
    circle(3.4).move(down: HANG_PIVOT[1]),
    fill: INDIA_INK,
    stroke: CRISP_WHITE,
    width: 0.9
  )

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    sway_deg = 1.15 * Math.sin(TAU * t)
    tail_lag_deg = 1.8 * Math.sin((TAU * t) - 0.45)
    glint_amount = Studio::Ease.window(sec, start_s: 3.8, in_s: 0.35, hold_s: 0.25, out_s: 0.45)

    bow = CrimsonBow.new(tail_lag_deg:, glint_amount:).to_art
    hanging = WreathArt.rotate_around(Studio.compose(static_wreath, bow), sway_deg, HANG_PIVOT)

    Studio.compose(static_title, tack, hanging)
  end
end
