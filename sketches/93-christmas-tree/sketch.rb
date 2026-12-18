# frozen_string_literal: true

require_relative "../../lib/studio"

# 93 Christmas Tree — Golden-age New Yorker & Hirschfeld ink-and-wash editorial caricature
# A jaunty evergreen built from varied-width brush & dip-pen strokes with classic bulbs and a sparkling star.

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

# Painterly ink-and-wash evergreen composed entirely of varied-size and shaded brush & pen strokes.
class EvergreenBody
  include Asobi::Art

  # Six tiered bough bands (top to bottom) defining the jaunty Hirschfeld silhouette.
  # Each tier generates broad translucent wash strokes, mid-weight shaded brush sweeps,
  # and crisp fine dip-pen needle flicks—leaving cream paper breathing through the foliage.
  BOUGH_TIERS = [
    { y: -76.0, cx: 1.5,  span: 22.0, drop: 14.0, wash_n: 2, pen_n: 3, needle_n: 5 },
    { y: -48.0, cx: 0.5,  span: 39.0, drop: 18.0, wash_n: 3, pen_n: 5, needle_n: 7 },
    { y: -18.0, cx: -0.5, span: 54.0, drop: 21.0, wash_n: 4, pen_n: 6, needle_n: 8 },
    { y: 14.0,  cx: -1.0, span: 68.0, drop: 24.0, wash_n: 4, pen_n: 6, needle_n: 9 },
    { y: 46.0,  cx: 0.0,  span: 80.0, drop: 26.0, wash_n: 5, pen_n: 7, needle_n: 10 },
    { y: 76.0,  cx: 0.5,  span: 88.0, drop: 24.0, wash_n: 5, pen_n: 7, needle_n: 10 }
  ].freeze

  GARLANDS = [
    [[-34.0, -24.0], [-10.0, -9.0], [16.0, -11.0], [35.0, -25.0]],
    [[-50.0, 12.0], [-18.0, 31.0], [18.0, 29.0], [49.0, 9.0]],
    [[-65.0, 48.0], [-22.0, 71.0], [22.0, 69.0], [63.0, 45.0]]
  ].freeze

  def initialize(seed:)
    @rng = ::Random.new(seed)
  end

  def to_art
    Studio.compose(
      build_broad_wash_strokes,
      build_trunk_and_stand,
      build_mid_brush_strokes,
      build_pen_needles_and_contours,
      build_garlands
    )
  end

  private

  # Broad, airy ink-wash brush sweeps (loaded wet brush) giving translucent tonal volume.
  def build_broad_wash_strokes
    BOUGH_TIERS.each_with_index.map do |tier, idx|
      Array.new(tier[:wash_n]) do |k|
        frac = tier[:wash_n] == 1 ? 0.0 : ((k.to_f / (tier[:wash_n] - 1)) * 2.0) - 1.0
        side = frac.negative? ? -1.0 : 1.0
        reach = tier[:span] * (0.55 + (0.45 * frac.abs)) * @rng.rand(0.88..1.08)
        y0 = tier[:y] + @rng.rand(-5.0..4.0)
        y_end = y0 + (tier[:drop] * (0.65 + (0.35 * frac.abs))) + @rng.rand(-3.5..3.5)

        p0 = [tier[:cx] + (frac * 8.0), y0]
        p1 = [tier[:cx] + (side * reach * 0.42), y0 + (tier[:drop] * 0.45)]
        p2 = [tier[:cx] + (side * reach * 0.82), y_end + 3.5]
        p3 = [tier[:cx] + (side * reach), y_end - @rng.rand(2.0..6.5)]

        pts = Studio::Geometry.cubic_bezier(p0, p1, p2, p3, steps: 6)
        # Shadow side (left) leans deeper slate; sunlit right side leans lighter wash
        color = frac < 0.15 ? SLATE_DEEP : SLATE_LIGHT
        alpha = frac < 0.15 ? @rng.rand(0.28..0.44) : @rng.rand(0.26..0.42)
        hw_base = (3.8 + (idx * 0.6)) * @rng.rand(0.82..1.18)

        TreeArt.ribbon_path(
          pts,
          start_hw:  hw_base * 0.72,
          end_hw:    @rng.rand(0.7..1.4),
          root_hw:   hw_base * 1.15,
          root_span: 0.38,
          caps:      :end
        ).colored(color).opacity(alpha)
      end.sum(Asobi.nothing)
    end.sum(Asobi.nothing)
  end

  # Expressive medium-weight dry-brush & calligraphy bough strokes in mixed slate and ink.
  def build_mid_brush_strokes
    BOUGH_TIERS.each_with_index.map do |tier, idx|
      Array.new(tier[:pen_n]) do |k|
        frac = ((k.to_f / (tier[:pen_n] - 1)) * 2.0) - 1.0
        jitter_x = @rng.rand(-4.5..4.5)
        y0 = tier[:y] + @rng.rand(-4.5..5.5)
        reach_x = (frac * tier[:span] * @rng.rand(0.86..1.08)) + jitter_x
        drop_y = tier[:drop] * (0.55 + (0.48 * frac.abs)) * @rng.rand(0.85..1.15)
        flick_up = @rng.rand(3.0..8.0) * (0.4 + (0.6 * frac.abs))

        p0 = [tier[:cx] + (frac * 6.0), y0]
        p1 = [tier[:cx] + (reach_x * 0.38), y0 + (drop_y * 0.52)]
        p2 = [tier[:cx] + (reach_x * 0.78), y0 + drop_y + 2.5]
        p3 = [tier[:cx] + reach_x, y0 + drop_y - flick_up]

        pts = Studio::Geometry.cubic_bezier(p0, p1, p2, p3, steps: 6)

        # Alternate shades: deeper India ink accents on underside/left, rich slate washes elsewhere
        tone = pick_stroke_tone(frac, k)
        hw = (1.2 + (idx * 0.16)) * @rng.rand(0.72..1.32)

        TreeArt.ribbon_path(
          pts,
          start_hw:  hw * 0.9,
          end_hw:    0.18,
          root_hw:   hw * 1.25,
          root_span: 0.34,
          caps:      :end
        ).colored(tone[:color]).opacity(tone[:opacity])
      end.sum(Asobi.nothing)
    end.sum(Asobi.nothing)
  end

  def pick_stroke_tone(frac, index)
    if (frac < -0.15 && index.even?) || (index % 3).zero?
      { color: INDIA_INK, opacity: @rng.rand(0.76..0.94) }
    elsif frac < 0.25
      { color: SLATE_DEEP, opacity: @rng.rand(0.62..0.84) }
    else
      { color: SLATE_LIGHT, opacity: @rng.rand(0.58..0.80) }
    end
  end

  # Crisp fine dip-pen needle flicks, spire leader, and signature Hirschfeld calligraphic swoops.
  def build_pen_needles_and_contours
    # Jaunty S-curve spire & inner trunk peeks
    spire_pts = Studio::Geometry.cubic_bezier(
      [2.0, -94.0], [1.0, -68.0], [-1.0, -42.0], [0.5, -18.0],
      steps: 10
    )
    spire = TreeArt.ribbon_path(
      spire_pts,
      start_hw: 0.35, end_hw: 1.4, root_hw: 1.0, root_span: 0.6, caps: :both
    ).colored(INDIA_INK).opacity(0.88)

    # Fine needle flicks radiating along each bough tier
    needles = BOUGH_TIERS.map do |tier|
      Array.new(tier[:needle_n]) do |k|
        frac = ((k.to_f / (tier[:needle_n] - 1)) * 2.0) - 1.0
        bx = tier[:cx] + (frac * tier[:span] * @rng.rand(0.28..0.98))
        by = tier[:y] + (tier[:drop] * (0.35 + (0.62 * frac.abs))) + @rng.rand(-5.0..6.0)
        len = @rng.rand(6.0..13.5)
        base_ang = frac.negative? ? @rng.rand(135.0..205.0) : @rng.rand(-25.0..45.0)
        base_ang = @rng.rand(65.0..115.0) if frac.abs < 0.18
        p1 = Studio::Geometry.polar_point(len, base_ang, origin: [bx, by])

        color = k.even? ? INDIA_INK : SLATE_DEEP
        width = @rng.rand(0.65..1.25)
        alpha = frac < 0.1 ? @rng.rand(0.68..0.92) : @rng.rand(0.45..0.78)

        Studio::Geometry.world_path([[bx, by], p1], smooth: false, closed: false)
          .stroke(color, width:)
          .opacity(alpha)
      end.sum(Asobi.nothing)
    end.sum(Asobi.nothing)

    # Signature sweeping Hirschfeld ink contour strokes framing the silhouette
    contour_specs = [
      [[2.0, -92.0], [-16.0, -64.0], [-36.0, -32.0], [-56.0, 2.0]],
      [[-32.0, 6.0], [-56.0, 32.0], [-74.0, 62.0], [-88.0, 86.0]],
      [[3.0, -90.0], [18.0, -62.0], [38.0, -30.0], [54.0, 2.0]],
      [[34.0, 8.0], [56.0, 34.0], [74.0, 60.0], [87.0, 83.0]]
    ]
    contours = contour_specs.map do |ctrl|
      pts = Studio::Geometry.cubic_bezier(*ctrl, steps: 14)
      TreeArt.ribbon_path(
        pts,
        start_hw: 0.32, end_hw: 0.45, root_hw: 1.35, root_span: 0.48, caps: :both
      ).colored(INDIA_INK).opacity(0.86)
    end.sum(Asobi.nothing)

    Studio.compose(spire, needles, contours)
  end

  # Airy sketched trunk and floating wooden cross-stand in matching brush & pen strokes (no floor line).
  def build_trunk_and_stand
    # Soft vertical wash strokes for the short trunk
    trunk_wash_l = TreeArt.ribbon_path(
      [[-4.0, 86.0], [-5.0, 104.0], [-5.5, 121.0]],
      start_hw: 3.2, end_hw: 4.2, root_hw: 3.8, root_span: 0.5, caps: :both
    ).colored(SLATE_DEEP).opacity(0.42)

    trunk_wash_r = TreeArt.ribbon_path(
      [[3.5, 88.0], [4.5, 105.0], [4.5, 120.0]],
      start_hw: 2.4, end_hw: 3.0, root_hw: 2.8, root_span: 0.5, caps: :both
    ).colored(SLATE_LIGHT).opacity(0.38)

    # Crisp dip-pen trunk contours & bark hatching
    trunk_strokes = [
      [[-7.5, 88.0], [-8.5, 106.0], [-9.5, 121.0]],
      [[7.5, 88.0], [8.0, 105.0], [9.0, 121.0]],
      [[-3.5, 94.0], [-4.0, 113.0]],
      [[0.5, 96.0], [0.0, 115.0]],
      [[4.0, 95.0], [4.5, 112.0]]
    ].each_with_index.map do |pts, idx|
      Studio::Geometry.world_path(pts, smooth: true, closed: false)
        .stroke(INDIA_INK, width: idx < 2 ? 1.55 : 0.9)
        .opacity(idx < 2 ? 0.92 : 0.65)
    end.sum(Asobi.nothing)

    # Compact sketched wooden cross-stand: wash strokes + crisp pen lines, floating with no floor line
    stand_washes = [
      { pts: [[-26.0, 118.0], [0.0, 117.0], [26.0, 118.0]], hw: 2.4, color: SLATE_DEEP, alpha: 0.34 },
      { pts: [[-6.0, 118.0], [-18.0, 124.0], [-27.0, 128.0]], hw: 2.2, color: SLATE_LIGHT, alpha: 0.42 },
      { pts: [[6.0, 118.0], [18.0, 124.0], [27.0, 128.0]], hw: 2.2, color: SLATE_LIGHT, alpha: 0.42 }
    ].map do |w|
      TreeArt.ribbon_path(
        w[:pts],
        start_hw: w[:hw], end_hw: w[:hw] * 0.75, root_hw: w[:hw], root_span: 0.5, caps: :both
      ).colored(w[:color]).opacity(w[:alpha])
    end.sum(Asobi.nothing)

    stand_pens = [
      [[-27.0, 116.5], [27.0, 116.5]],
      [[-25.0, 120.0], [25.0, 120.0]],
      [[-8.0, 117.5], [-28.0, 126.5]],
      [[-4.0, 121.5], [-24.5, 130.0]],
      [[8.0, 117.5], [28.0, 126.5]],
      [[4.0, 121.5], [24.5, 130.0]],
      [[-10.5, 114.5], [10.5, 114.5], [11.0, 122.0], [-11.0, 122.0], [-10.5, 114.5]]
    ].each_with_index.map do |pts, idx|
      Studio::Geometry.world_path(pts, smooth: false, closed: false)
        .stroke(INDIA_INK, width: idx == 6 ? 1.35 : 1.2)
        .opacity(0.88)
    end.sum(Asobi.nothing)

    Studio.compose(trunk_wash_l, trunk_wash_r, trunk_strokes, stand_washes, stand_pens)
  end

  def build_garlands
    GARLANDS.map do |ctrl|
      pts = Studio::Geometry.cubic_bezier(*ctrl, steps: 16)
      TreeArt.ribbon_path(
        pts,
        start_hw: 0.28,
        end_hw: 0.28,
        root_hw: 0.65,
        root_span: 0.5,
        caps: :both
      ).colored(INDIA_INK).opacity(0.48)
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
