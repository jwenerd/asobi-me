# frozen_string_literal: true

require_relative "../../lib/studio"

# 89 Upright Bass — Golden-age New Yorker & Hirschfeld ink-and-wash still life
# A towering double bass on its endpin with a plucked low string and brass tuning pegs.

SEED         = 8901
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

ENDPIN_PIVOT = [0.0, 148.0].freeze

# Shared geometry helpers for 89-upright-bass.
module BassArt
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

# Calligraphic "CONTRA" Art Deco header with sweeping Hirschfeld flourish below.
class BassTitle
  include Asobi::Art

  def to_art
    title = Studio::Typography.text(
      "CONTRA",
      font:     :poiretoneregular,
      size:     32.0,
      tracking: 4.2,
      align:    :center,
      valign:   :center
    ).colored(INDIA_INK).move(up: 183)

    flourish_pts = Studio::Geometry.sample_beziers(
      [78.0, -142.0],
      [
        [[94.0, -133.0], [66.0, -124.0], [12.0, -129.0]],
        [[-36.0, -134.0], [-82.0, -139.0], [-92.0, -127.0]],
        [[-97.0, -120.0], [-84.0, -118.0], [-78.0, -124.0]]
      ],
      steps: 16
    )
    flourish = BassArt.ribbon_path(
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

# Sinuous Hirschfeld rosin/smoke curl drifting upward past the f-hole.
class RosinWisp
  include Asobi::Art

  def initialize(t:, phase:)
    @t = t
    @phase = phase
  end

  def to_art
    u = (@t + @phase) % 1.0
    fade_in = Studio::Ease.apply(:smoothstep, Studio::Ease.remap(u, 0.0, 0.2, 0.0, 1.0))
    fade_out = 1.0 - Studio::Ease.apply(:smoothstep, Studio::Ease.remap(u, 0.72, 1.0, 0.0, 1.0))
    alpha = 0.36 * fade_in * fade_out
    return Asobi.nothing if alpha <= 0.02

    y_head = Studio::Ease.lerp(42.0, -108.0, u)
    span = 46.0
    pts = Array.new(14) do |i|
      s = i / 13.0
      py = y_head + ((1.0 - s) * span)
      wave = Math.sin((TAU * @t) + (s * 4.0) + (@phase * TAU)) * (5.5 + (s * 4.5))
      px = 32.0 + (s * 18.0) + wave
      [px, py]
    end

    BassArt.ribbon_path(
      pts,
      start_hw: 0.42,
      end_hw: 0.14,
      root_hw: 0.36,
      root_span: 0.4,
      caps: :both
    ).colored(SLATE_DEEP).opacity(alpha)
  end
end

# Sculptural double bass in monochrome ink-and-wash with warm-brass pegs and plucked string.
class UprightBassFigure
  include Asobi::Art

  def initialize(t:, sway_deg:, pluck_amp:, glint_amount:)
    @t = t
    @sway_deg = sway_deg
    @pluck_amp = pluck_amp
    @glint_amount = glint_amount
  end

  def to_art
    ground = build_ground_stroke
    bass = Studio.compose(
      build_endpin,
      build_body,
      build_f_holes,
      build_neck_and_scroll,
      build_tailpiece_and_bridge,
      build_strings,
      build_peg_glint
    )
    rotated = BassArt.rotate_around(bass, @sway_deg, ENDPIN_PIVOT)
    ground + rotated
  end

  private

  def build_ground_stroke
    pts = Studio::Geometry.cubic_bezier(
      [-58.0, 150.0], [-18.0, 145.0], [22.0, 146.0], [62.0, 151.0],
      steps: 18
    )
    BassArt.ribbon_path(
      pts,
      start_hw: 0.4,
      end_hw: 0.4,
      root_hw: 1.5,
      root_span: 0.5,
      caps: :both
    ).colored(INDIA_INK)
  end

  def build_endpin
    pin = Studio::Geometry.world_path(
      [[0.0, 114.0], [0.0, 148.0]],
      smooth: false,
      closed: false
    ).stroke(INDIA_INK, width: 2.4)

    collar = BassArt.fill_and_ink(
      rect(8, 5).move(down: 115),
      fill: BRASS,
      width: 1.3
    )

    foot = circle(2.4).colored(INDIA_INK).move(down: 148)
    Studio.compose(pin, collar, foot)
  end

  def build_body
    # Classic double-bass silhouette: sloped shoulders, upper bout, pinched waist, wide lower bout
    body_pts = [
      [-10.0, -34.0],
      [-28.0, -24.0],
      [-38.0, -4.0],
      [-34.0, 16.0],
      [-23.0, 28.0],
      [-24.0, 42.0],
      [-46.0, 62.0],
      [-52.0, 92.0],
      [-36.0, 112.0],
      [0.0, 116.0],
      [36.0, 112.0],
      [52.0, 92.0],
      [46.0, 62.0],
      [24.0, 42.0],
      [23.0, 28.0],
      [34.0, 16.0],
      [38.0, -4.0],
      [28.0, -24.0],
      [10.0, -34.0]
    ]
    body_path = Studio::Geometry.world_path(body_pts, smooth: true, closed: true)

    # Editorial right-side light slate wash plane
    right_plane = Studio::Geometry.world_path(
      [
        [4.0, -30.0],
        [24.0, -21.0],
        [33.0, -2.0],
        [20.0, 28.0],
        [21.0, 42.0],
        [42.0, 62.0],
        [47.0, 90.0],
        [32.0, 108.0],
        [4.0, 112.0],
        [10.0, 74.0],
        [8.0, 24.0]
      ],
      smooth: true,
      closed: true
    ).colored(SLATE_LIGHT).opacity(0.65)

    # Subtle inner purfling line along the left shoulder & lower bout
    purfling_left = Studio::Geometry.world_path(
      [[-24.0, -18.0], [-32.0, -2.0], [-20.0, 28.0], [-42.0, 64.0], [-44.0, 92.0]],
      smooth: true,
      closed: false
    ).stroke(CRISP_WHITE, width: 1.0).opacity(0.45)

    Studio.compose(
      body_path.colored(SLATE_DEEP),
      right_plane,
      purfling_left,
      body_path.outlined(INDIA_INK, width: 2.2)
    )
  end

  def build_f_holes
    [-1.0, 1.0].map do |side|
      pts = Studio::Geometry.sample_beziers(
        [side * 16.0, 22.0],
        [
          [[side * 22.0, 20.0], [side * 24.0, 32.0], [side * 21.0, 44.0]],
          [[side * 18.0, 56.0], [side * 22.0, 66.0], [side * 27.0, 64.0]]
        ],
        steps: 10
      )
      stem = BassArt.ribbon_path(
        pts,
        start_hw: 1.2,
        end_hw: 1.2,
        root_hw: 2.1,
        root_span: 0.5,
        caps: :both
      ).colored(INDIA_INK)

      top_dot = circle(2.3).colored(INDIA_INK).move(right: side * 15.0, down: 22.0)
      bot_dot = circle(2.6).colored(INDIA_INK).move(right: side * 27.5, down: 63.5)
      notch = line(6).stroke(INDIA_INK, width: 1.3).move(right: side * 20.5, down: 43.0)

      Studio.compose(stem, top_dot, bot_dot, notch)
    end.sum(Asobi.nothing)
  end

  def build_neck_and_scroll
    # Neck & fingerboard extending down onto the upper bout
    fingerboard = Studio::Geometry.world_path(
      [[-4.5, -102.0], [4.5, -102.0], [7.5, 24.0], [-7.5, 24.0]],
      smooth: false,
      closed: true
    ).colored(INDIA_INK)

    fb_highlight = Studio::Geometry.world_path(
      [[1.5, -98.0], [3.5, -98.0], [5.5, 20.0], [2.5, 20.0]],
      smooth: false,
      closed: true
    ).colored(SLATE_DEEP).opacity(0.55)

    # Pegbox & carved Hirschfeld spiral scroll
    pegbox = BassArt.fill_and_ink(
      Studio::Geometry.world_path(
        [[-6.0, -124.0], [6.0, -124.0], [5.0, -102.0], [-5.0, -102.0]],
        smooth: false,
        closed: true
      ),
      fill: SLATE_DEEP,
      width: 1.8
    )

    scroll_coil = BassArt.fill_and_ink(circle(7.5).move(up: 130), fill: SLATE_DEEP, width: 2.0)
    scroll_inner = BassArt.fill_and_ink(circle(3.2).move(up: 130), fill: CRISP_WHITE, width: 1.5)

    # Four warm-brass tuning pegs (2 left, 2 right)
    pegs = [
      [-12.0, -118.0], [-12.0, -108.0],
      [12.0, -115.0], [12.0, -105.0]
    ].map do |px, py|
      stem = Studio::Geometry.world_path(
        [[px * 0.45, py], [px, py]],
        smooth: false,
        closed: false
      ).stroke(INDIA_INK, width: 1.6)
      knob = BassArt.fill_and_ink(
        ellipse(5.5, 3.6).move(right: px, down: py),
        fill: BRASS,
        width: 1.2
      )
      stem + knob
    end.sum(Asobi.nothing)

    Studio.compose(pegbox, scroll_coil, scroll_inner, pegs, fingerboard, fb_highlight)
  end

  def build_tailpiece_and_bridge
    bridge = BassArt.fill_and_ink(
      Studio::Geometry.world_path(
        [[-12.0, 44.0], [-6.0, 41.0], [6.0, 41.0], [12.0, 44.0], [10.0, 48.0], [-10.0, 48.0]],
        smooth: false,
        closed: true
      ),
      fill: CRISP_WHITE,
      width: 1.5
    )

    tailpiece = Studio::Geometry.world_path(
      [[-8.5, 66.0], [8.5, 66.0], [4.5, 108.0], [-4.5, 108.0]],
      smooth: false,
      closed: true
    ).colored(INDIA_INK)

    tail_cord = Studio::Geometry.world_path(
      [[-2.0, 108.0], [0.0, 115.0], [2.0, 108.0]],
      smooth: false,
      closed: false
    ).stroke(INDIA_INK, width: 1.4)

    Studio.compose(bridge, tailpiece, tail_cord)
  end

  def build_strings
    xs = [-3.6, -1.2, 1.2, 3.6]
    xs.each_with_index.map do |sx, idx|
      top_x = sx * 0.85
      bot_x = sx * 1.65
      if idx.zero? && @pluck_amp > 0.01
        vib = Math.sin(@t * 26.0 * TAU) * (2.8 * @pluck_amp)
        pts = Studio::Geometry.cubic_bezier(
          [top_x, -102.0],
          [top_x + vib, -36.0],
          [bot_x + vib, 12.0],
          [bot_x, 66.0],
          steps: 14
        )
        Studio::Geometry.world_path(pts, smooth: true, closed: false)
          .stroke(BRASS_HI, width: 1.25)
      else
        Studio::Geometry.world_path(
          [[top_x, -102.0], [bot_x, 66.0]],
          smooth: false,
          closed: false
        ).stroke(CRISP_WHITE, width: 0.9).opacity(0.85)
      end
    end.sum(Asobi.nothing)
  end

  def build_peg_glint
    return Asobi.nothing if @glint_amount <= 0.01

    star = Studio::Geometry.star_spike(8.0 * @glint_amount, 1.4 * @glint_amount)
    cross = star + star.rotate(90)
    cross.colored(BRASS_HI).opacity(0.95 * @glint_amount).move(right: 13.5, down: -116.5)
  end
end

Studio.sketch(
  preset:        :reel,
  on:            BG_CREAM,
  seed:          SEED,
  canvas_effect: Studio::Effects.paper(stock: :cream, grain: 0.35, discoloration: 0.12, crumple: 0.15)
) do
  static_title = BassTitle.new.to_art

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    sway_deg = 0.85 * Math.sin(TAU * t)
    pluck_amp = Studio::Ease.window(sec, start_s: 2.0, in_s: 0.12, hold_s: 0.18, out_s: 1.6, ease_out: :out_cubic)
    glint_amount = Studio::Ease.window(sec, start_s: 4.1, in_s: 0.35, hold_s: 0.25, out_s: 0.45)

    wisp = RosinWisp.new(t:, phase: 0.0).to_art
    bass = UprightBassFigure.new(
      t:,
      sway_deg:,
      pluck_amp:,
      glint_amount:
    ).to_art

    Studio.compose(static_title, Studio.compose(wisp, bass).move(down: 12))
  end
end
