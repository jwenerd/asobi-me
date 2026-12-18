# frozen_string_literal: true

require_relative "../../lib/studio"

# 91 Fried Chicken Leg — Golden-age New Yorker & Hirschfeld ink-and-wash still life
# A crispy diagonal drumstick with pleated paper frill, tucked parsley sprig, and rising aroma wisps.

SEED           = 9101
LOOP_SECONDS   = 8.0
TAU            = Studio::Ease::TAU
BASE_TILT_DEG  = 26.0
DRUMSTICK_PIVOT = [0.0, 0.0].freeze
PARSLEY_PIVOT   = [-10.0, 56.0].freeze

# Monochrome ink-and-wash palette with single warm-brass accent
INDIA_INK   = "#141619"
SLATE_DEEP  = "#636c75"
SLATE_LIGHT = "#9aa3ad"
CRISP_WHITE = "#f7f5f0"
BRASS       = "#cfa649"
BRASS_HI    = "#e6c87a"
BG_CREAM    = "#f2ede4"

# Shared geometry and ink-and-wash layering helpers for 91-fried-chicken-leg.
module DrumstickArt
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

# Calligraphic "FRITURE" Art Deco header with sweeping Hirschfeld flourish below.
class FritureTitle
  include Asobi::Art

  def to_art
    title = Studio::Typography.text(
      "FRITURE",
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
    flourish = DrumstickArt.ribbon_path(
      flourish_pts,
      start_hw:  0.45,
      end_hw:    0.35,
      root_hw:   1.15,
      root_span: 0.42,
      caps:      :both
    ).colored(INDIA_INK).move(up: 25)

    title + flourish
  end
end

# Sinuous Hirschfeld aroma/steam curl drifting upward from the hot crispy crust.
class AromaWisp
  include Asobi::Art

  def initialize(t:, phase:, origin_x:, y_start:, y_end:, span:, max_alpha:)
    @t = t
    @phase = phase
    @origin_x = origin_x
    @y_start = y_start
    @y_end = y_end
    @span = span
    @max_alpha = max_alpha
  end

  def to_art
    u = (@t + @phase) % 1.0
    fade_in = Studio::Ease.apply(:smoothstep, Studio::Ease.remap(u, 0.0, 0.2, 0.0, 1.0))
    fade_out = 1.0 - Studio::Ease.apply(:smoothstep, Studio::Ease.remap(u, 0.72, 1.0, 0.0, 1.0))
    alpha = @max_alpha * fade_in * fade_out
    return Asobi.nothing if alpha <= 0.02

    y_head = Studio::Ease.lerp(@y_start, @y_end, u)
    pts = Array.new(14) do |i|
      s = i / 13.0
      py = y_head + ((1.0 - s) * @span)
      wave = Math.sin((TAU * @t) + (s * 4.2) + (@phase * TAU)) * (4.5 + (s * 4.0))
      px = @origin_x + (s * 14.0) + wave
      [px, py]
    end

    DrumstickArt.ribbon_path(
      pts,
      start_hw:  0.42,
      end_hw:    0.14,
      root_hw:   0.36,
      root_span: 0.4,
      caps:      :both
    ).colored(SLATE_DEEP).opacity(alpha)
  end
end

# Sculptural fried chicken drumstick in ink-and-wash with paper frill, parsley sprig, and brass glint.
class FriedDrumstickFigure
  include Asobi::Art

  def initialize(sway_deg:, bob_y:, parsley_deg:, glint_amount:)
    @sway_deg = sway_deg
    @bob_y = bob_y
    @parsley_deg = parsley_deg
    @glint_amount = glint_amount
  end

  def to_art
    assembly = Studio.compose(
      build_parsley_sprig,
      build_bone_shaft,
      build_crispy_meat,
      build_paper_frill,
      build_crust_glint
    )

    DrumstickArt.rotate_around(
      assembly,
      BASE_TILT_DEG + @sway_deg,
      DRUMSTICK_PIVOT
    ).move(down: 16.0 + @bob_y)
  end

  private

  def build_parsley_sprig
    main_stem_pts = Studio::Geometry.cubic_bezier(
      [-10.0, 56.0], [-22.0, 48.0], [-30.0, 34.0], [-38.0, 18.0],
      steps: 12
    )
    main_stem = DrumstickArt.ribbon_path(
      main_stem_pts,
      start_hw:  0.85,
      end_hw:    0.3,
      root_hw:   0.65,
      root_span: 0.4,
      caps:      :both
    ).colored(INDIA_INK)

    side_stem_pts = Studio::Geometry.cubic_bezier(
      [-23.0, 43.0], [-32.0, 42.0], [-40.0, 41.0], [-45.0, 37.0],
      steps: 8
    )
    side_stem = DrumstickArt.ribbon_path(
      side_stem_pts,
      start_hw:  0.55,
      end_hw:    0.25,
      root_hw:   0.45,
      root_span: 0.4,
      caps:      :both
    ).colored(INDIA_INK)

    upper_stem_pts = Studio::Geometry.cubic_bezier(
      [-28.0, 36.0], [-26.0, 27.0], [-24.0, 20.0], [-22.0, 14.0],
      steps: 8
    )
    upper_stem = DrumstickArt.ribbon_path(
      upper_stem_pts,
      start_hw:  0.5,
      end_hw:    0.25,
      root_hw:   0.4,
      root_span: 0.4,
      caps:      :both
    ).colored(INDIA_INK)

    back_leaf = build_parsley_leaflet(
      [
        [-38.0, 40.0], [-44.0, 46.0], [-51.0, 43.0], [-50.0, 37.0],
        [-55.0, 34.0], [-50.0, 28.0], [-44.0, 31.0], [-41.0, 27.0],
        [-35.0, 32.0]
      ],
      vein:      [[-39.0, 39.0], [-48.0, 36.0]],
      highlight: nil
    )

    top_leaf = build_parsley_leaflet(
      [
        [-22.0, 22.0], [-29.0, 19.0], [-30.0, 12.0], [-24.0, 10.0],
        [-23.0, 4.0], [-16.0, 7.0], [-14.0, 13.0], [-11.0, 11.0],
        [-12.0, 18.0], [-17.0, 21.0]
      ],
      vein:      [[-21.0, 20.0], [-21.0, 10.0]],
      highlight: [[-20.0, 18.0], [-15.0, 14.0], [-16.0, 9.0], [-21.0, 12.0]]
    )

    crown_leaf = build_parsley_leaflet(
      [
        [-34.0, 24.0], [-42.0, 24.0], [-46.0, 18.0], [-41.0, 14.0],
        [-45.0, 8.0], [-38.0, 6.0], [-34.0, 11.0], [-30.0, 7.0],
        [-27.0, 14.0], [-30.0, 20.0]
      ],
      vein:      [[-34.0, 22.0], [-38.0, 12.0]],
      highlight: [[-34.0, 20.0], [-30.0, 15.0], [-32.0, 10.0], [-36.0, 13.0]]
    )

    sprig = Studio.compose(main_stem, side_stem, upper_stem, back_leaf, top_leaf, crown_leaf)
    DrumstickArt.rotate_around(sprig, @parsley_deg, PARSLEY_PIVOT)
  end

  def build_parsley_leaflet(pts, vein:, highlight:)
    leaf_shape = Studio::Geometry.world_path(pts, smooth: true, closed: true)
    base = leaf_shape.colored(SLATE_DEEP)

    plane = if highlight
              Studio::Geometry.world_path(highlight, smooth: true, closed: true)
                .colored(SLATE_LIGHT).opacity(0.65)
            else
              Asobi.nothing
            end

    outline = leaf_shape.outlined(INDIA_INK, width: 1.3)
    vein_line = Studio::Geometry.world_path(vein, smooth: false, closed: false)
                  .stroke(INDIA_INK, width: 0.95)

    Studio.compose(base, plane, outline, vein_line)
  end

  def build_bone_shaft
    bone_pts = [
      [-7.5, 14.0],
      [7.5, 14.0],
      [6.4, 38.0],
      [7.4, 62.0],
      [-7.4, 62.0],
      [-6.4, 38.0]
    ]
    bone_path = Studio::Geometry.world_path(bone_pts, smooth: true, closed: true)

    left_shadow = Studio::Geometry.world_path(
      [[-6.8, 16.0], [-2.4, 16.0], [-2.2, 58.0], [-6.5, 58.0]],
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT).opacity(0.45)

    grain_a = Studio::Geometry.world_path(
      [[2.2, 22.0], [1.9, 36.0], [2.4, 51.0]],
      smooth: true,
      closed: false
    ).stroke(INDIA_INK, width: 0.9).opacity(0.65)

    grain_b = Studio::Geometry.world_path(
      [[-3.2, 28.0], [-3.0, 44.0]],
      smooth: true,
      closed: false
    ).stroke(INDIA_INK, width: 0.85).opacity(0.55)

    Studio.compose(
      bone_path.colored(CRISP_WHITE),
      left_shadow,
      bone_path.outlined(INDIA_INK, width: 1.8),
      grain_a,
      grain_b
    )
  end

  def build_crispy_meat
    # Craggy scalloped drumstick silhouette: bulbous battered crown tapering to jagged skin cuff
    meat_pts = [
      [-6.0, -93.0],
      [8.0, -94.0],
      [18.0, -88.0],
      [28.0, -83.0],
      [35.0, -72.0],
      [43.0, -61.0],
      [45.0, -48.0],
      [47.0, -35.0],
      [41.0, -23.0],
      [37.0, -10.0],
      [29.0, 1.0],
      [23.0, 11.0],
      [15.0, 18.0],
      [11.0, 23.0],
      [4.0, 20.0],
      [-2.0, 24.0],
      [-10.0, 20.0],
      [-14.0, 13.0],
      [-21.0, 4.0],
      [-29.0, -8.0],
      [-37.0, -19.0],
      [-43.0, -33.0],
      [-45.0, -48.0],
      [-41.0, -62.0],
      [-34.0, -74.0],
      [-24.0, -83.0],
      [-15.0, -90.0]
    ]
    meat_path = Studio::Geometry.world_path(meat_pts, smooth: true, closed: true)

    # Editorial right-side light slate highlight plane sculpted along craggy crest
    right_plane = Studio::Geometry.world_path(
      [
        [-2.0, -88.0],
        [15.0, -84.0],
        [26.0, -78.0],
        [33.0, -67.0],
        [40.0, -56.0],
        [41.0, -43.0],
        [42.0, -32.0],
        [34.0, -19.0],
        [27.0, -4.0],
        [17.0, 11.0],
        [8.0, 16.0],
        [4.0, -8.0],
        [10.0, -38.0],
        [6.0, -65.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT).opacity(0.68)

    # Layered foreground crispy batter flaps/islands for authentic fried crust texture
    crust_flaps = build_crust_flaps
    crunch_strokes = build_crunch_strokes
    crispy_flecks = build_crispy_flecks

    Studio.compose(
      meat_path.colored(SLATE_DEEP),
      right_plane,
      crust_flaps,
      meat_path.outlined(INDIA_INK, width: 2.2),
      crunch_strokes,
      crispy_flecks
    )
  end

  def build_crust_flaps
    upper_flap = DrumstickArt.fill_and_ink(
      Studio::Geometry.world_path(
        [
          [-18.0, -68.0], [-4.0, -76.0], [11.0, -70.0], [18.0, -58.0],
          [12.0, -46.0], [-3.0, -44.0], [-16.0, -50.0], [-22.0, -60.0]
        ],
        smooth: true,
        closed: true
      ),
      fill:  SLATE_LIGHT,
      width: 1.4
    )

    mid_flap = DrumstickArt.fill_and_ink(
      Studio::Geometry.world_path(
        [
          [-32.0, -38.0], [-20.0, -44.0], [-8.0, -37.0], [-4.0, -24.0],
          [-14.0, -15.0], [-28.0, -18.0], [-35.0, -28.0]
        ],
        smooth: true,
        closed: true
      ),
      fill:  SLATE_DEEP,
      width: 1.45
    )

    lower_flap = DrumstickArt.fill_and_ink(
      Studio::Geometry.world_path(
        [
          [4.0, -22.0], [18.0, -27.0], [28.0, -18.0], [24.0, -5.0],
          [11.0, 2.0], [2.0, -7.0]
        ],
        smooth: true,
        closed: true
      ),
      fill:  SLATE_LIGHT,
      width: 1.35
    )

    Studio.compose(upper_flap, mid_flap, lower_flap)
  end

  def build_crunch_strokes
    ridges = [
      [[-28.0, -68.0], [-18.0, -80.0], [-2.0, -84.0], [12.0, -80.0]],
      [[19.0, -58.0], [31.0, -52.0], [35.0, -39.0], [30.0, -28.0]],
      [[-36.0, -54.0], [-38.0, -41.0], [-33.0, -29.0], [-25.0, -23.0]],
      [[-18.0, -12.0], [-9.0, -2.0], [2.0, 5.0], [12.0, 8.0]],
      [[16.0, -42.0], [11.0, -34.0], [18.0, -29.0], [27.0, -31.0]]
    ]

    ridges.each_with_index.map do |ctrl, idx|
      pts = Studio::Geometry.cubic_bezier(*ctrl, steps: 12)
      DrumstickArt.ribbon_path(
        pts,
        start_hw:  0.35,
        end_hw:    0.35,
        root_hw:   idx.even? ? 1.15 : 0.9,
        root_span: 0.45,
        caps:      :both
      ).colored(INDIA_INK)
    end.sum(Asobi.nothing)
  end

  def build_crispy_flecks
    rng = ::Random.new(SEED)

    curated_flakes = [
      { pos: [21.0, -64.0], r: 2.3, color: BRASS_HI, rot: 18 },
      { pos: [29.0, -43.0], r: 2.0, color: BRASS, rot: -25 },
      { pos: [-8.0, -62.0], r: 2.2, color: CRISP_WHITE, rot: 12 },
      { pos: [14.0, -14.0], r: 1.9, color: BRASS_HI, rot: 40 },
      { pos: [-22.0, -29.0], r: 1.8, color: CRISP_WHITE, rot: -15 }
    ]

    curated_art = curated_flakes.map do |flake|
      px, py = flake[:pos]
      r = flake[:r]
      chip = Studio::Geometry.world_path(
        [[-r, 0.0], [-r * 0.3, -r * 0.7], [r, -r * 0.2], [r * 0.4, r * 0.75]],
        smooth: false,
        closed: true
      )
      DrumstickArt.fill_and_ink(chip, fill: flake[:color], width: 0.9)
        .rotate(flake[:rot])
        .move(right: px, down: py)
    end.sum(Asobi.nothing)

    # Deterministic subtle batter crumbs/dots within the meat dome
    crumb_spots = [
      [-16.0, -73.0], [2.0, -52.0], [24.0, -26.0], [-14.0, -4.0],
      [6.0, -34.0], [-28.0, -56.0], [18.0, -76.0], [-5.0, 10.0]
    ]
    crumb_art = crumb_spots.map do |cx, cy|
      r = 0.8 + (rng.rand * 0.65)
      color = rng.rand < 0.35 ? BRASS : INDIA_INK
      circle(r).colored(color).move(right: cx, down: cy)
    end.sum(Asobi.nothing)

    curated_art + crumb_art
  end

  def build_paper_frill
    # Hollow inner underside rim behind the flared paper teeth
    back_rim = DrumstickArt.fill_and_ink(
      ellipse(24.0, 5.2).move(down: 102.0),
      fill:  SLATE_DEEP,
      width: 1.5
    )

    # Flared pleated chef's papillote skirt with 7 serrated crown teeth
    skirt_pts = [
      [-10.5, 59.0],
      [10.5, 59.0],
      [25.5, 101.0],
      [20.5, 95.0],
      [15.5, 104.0],
      [10.0, 96.0],
      [5.0, 105.0],
      [0.0, 96.5],
      [-5.0, 105.0],
      [-10.0, 96.0],
      [-15.5, 104.0],
      [-20.5, 95.0],
      [-25.5, 101.0]
    ]
    skirt_path = Studio::Geometry.world_path(skirt_pts, smooth: false, closed: true)

    # Subtle alternating slate shadow wedges on the left and inner pleats
    shadow_wedges = [
      [[-10.2, 60.0], [-6.8, 60.0], [-15.5, 103.0], [-25.0, 100.5]],
      [[-3.4, 60.0], [0.0, 60.0], [0.0, 96.0], [-5.0, 104.0]],
      [[6.8, 60.0], [10.2, 60.0], [15.5, 103.0], [10.0, 96.0]]
    ].map do |wpts|
      Studio::Geometry.world_path(wpts, smooth: false, closed: true)
        .colored(SLATE_LIGHT).opacity(0.38)
    end.sum(Asobi.nothing)

    # Crisp radial pleat lines from collar to tooth valleys and peaks
    pleat_lines = [
      [[-7.2, 61.0], [-20.5, 95.0]],
      [[-4.8, 61.0], [-15.5, 103.5]],
      [[-2.4, 61.0], [-10.0, 96.0]],
      [[0.0, 61.0], [-5.0, 104.5]],
      [[2.4, 61.0], [0.0, 96.5]],
      [[4.8, 61.0], [5.0, 104.5]],
      [[7.2, 61.0], [10.0, 96.0]],
      [[8.8, 61.0], [15.5, 103.5]],
      [[9.8, 61.0], [20.5, 95.0]]
    ].map do |ppts|
      Studio::Geometry.world_path(ppts, smooth: false, closed: false)
        .stroke(INDIA_INK, width: 1.05)
    end.sum(Asobi.nothing)

    # Cinched warm-brass collar band wrapping the top of the frill
    collar_pts = [
      [-11.2, 54.5],
      [11.2, 54.5],
      [11.8, 62.5],
      [-11.8, 62.5]
    ]
    collar_band = DrumstickArt.fill_and_ink(
      Studio::Geometry.world_path(collar_pts, smooth: true, closed: true),
      fill:  BRASS,
      width: 1.5
    )
    collar_hi = Studio::Geometry.world_path(
      [[1.0, 56.2], [9.0, 56.2], [9.4, 60.5], [1.0, 60.5]],
      smooth: false,
      closed: true
    ).colored(BRASS_HI).opacity(0.8)

    collar_rib = Studio::Geometry.world_path(
      [[-10.5, 58.5], [10.5, 58.5]],
      smooth: false,
      closed: false
    ).stroke(INDIA_INK, width: 0.85).opacity(0.6)

    tie_tab = DrumstickArt.fill_and_ink(
      ellipse(3.4, 2.5).move(right: -11.5, down: 58.5),
      fill:  BRASS,
      width: 1.2
    )

    Studio.compose(
      back_rim,
      skirt_path.colored(CRISP_WHITE),
      shadow_wedges,
      pleat_lines,
      skirt_path.outlined(INDIA_INK, width: 1.7),
      collar_band,
      collar_hi,
      collar_rib,
      tie_tab
    )
  end

  def build_crust_glint
    return Asobi.nothing if @glint_amount <= 0.01

    star = Studio::Geometry.star_spike(9.0 * @glint_amount, 1.5 * @glint_amount)
    cross = (star + star.rotate(90)).colored(BRASS_HI).opacity(0.95 * @glint_amount)
    core = circle(1.6 * @glint_amount).colored(CRISP_WHITE).opacity(0.9 * @glint_amount)
    (cross + core).move(right: 26.0, down: -68.0)
  end
end

Studio.sketch(
  preset:        :reel,
  on:            BG_CREAM,
  seed:          SEED,
  canvas_effect: Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)
) do
  static_title = FritureTitle.new.to_art

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    sway_deg = 1.5 * Math.sin(TAU * t)
    bob_y = 2.5 * Math.sin((TAU * t) + 0.6)
    parsley_deg = 3.2 * Math.sin((2.0 * TAU * t) + 0.9)
    glint_amount = Studio::Ease.window(sec, start_s: 3.8, in_s: 0.35, hold_s: 0.25, out_s: 0.45)

    wisp_a = AromaWisp.new(
      t:,
      phase:     0.0,
      origin_x:  16.0,
      y_start:   -58.0,
      y_end:     -132.0,
      span:      38.0,
      max_alpha: 0.36
    ).to_art

    wisp_b = AromaWisp.new(
      t:,
      phase:     0.5,
      origin_x:  38.0,
      y_start:   -46.0,
      y_end:     -124.0,
      span:      34.0,
      max_alpha: 0.30
    ).to_art

    drumstick = FriedDrumstickFigure.new(
      sway_deg:,
      bob_y:,
      parsley_deg:,
      glint_amount:
    ).to_art

    Studio.compose(static_title, wisp_a, wisp_b, drumstick)
  end
end
