# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 5501
LOOP_SECONDS = 6.0

OBSIDIAN = "#0B0D14"
IVORY    = "#F7F5EE"
GOLD     = "#F4C95D"
CORAL    = "#FF6B6B"
ICE_CYAN = "#6CE5FF"
SLATE    = "#48526B"

def build_card_frame
  outer_frame = rect(286, 324).outlined(SLATE, width: 1.1).opacity(0.75)
  inner_frame = rect(270, 308).outlined(IVORY, width: 1.35).opacity(0.88)

  corner_coords = [[-135, -154], [135, -154], [-135, 154], [135, 154]]
  corners = corner_coords.map do |cx, cy|
    Studio.compose(
      Studio::Geometry.diamond(6.5).colored(OBSIDIAN),
      Studio::Geometry.diamond(6.5).outlined(GOLD, width: 1.25)
    ).move(right: cx, down: cy)
  end

  ticks = (-100..100).step(20).flat_map do |pos|
    [
      Studio::Geometry.world_path([[pos, -154], [pos, -148]]).outlined(IVORY, width: 0.85).opacity(0.6),
      Studio::Geometry.world_path([[pos, 148], [pos, 154]]).outlined(IVORY, width: 0.85).opacity(0.6)
    ]
  end

  side_bars = [-96, -48, 0, 48, 96].flat_map do |y_pos|
    len = y_pos.zero? ? 10.0 : 5.5
    [
      Studio::Geometry.world_path([[-135, y_pos], [-135 + len, y_pos]]).outlined(ICE_CYAN, width: 0.9).opacity(0.65),
      Studio::Geometry.world_path([[135 - len, y_pos], [135, y_pos]]).outlined(ICE_CYAN, width: 0.9).opacity(0.65)
    ]
  end

  rings = Studio.compose(
    ring(112, 0.9).colored(SLATE).opacity(0.55),
    ring(86, 1.1).colored(IVORY).opacity(0.45)
  )

  Studio.compose(outer_frame, inner_frame, *ticks, *side_bars, rings, *corners)
end

def build_faceted_relic(t)
  tau = Studio::Ease::TAU
  theta = tau * t

  # Slow-drifting background geometric pills moving horizontally across vertical ribs
  pill_shift_a = 44.0 * Math.sin(theta)
  pill_shift_b = -44.0 * Math.sin(theta)

  gliders = Studio.compose(
    Studio::Geometry.pill(66, 12).colored(CORAL).opacity(0.88).move(right: pill_shift_a, down: -96),
    Studio::Geometry.pill(52, 10).outlined(IVORY, width: 1.4).move(right: pill_shift_b, down: -96),
    Studio::Geometry.pill(66, 12).colored(ICE_CYAN).opacity(0.88).move(right: pill_shift_b, down: 96),
    Studio::Geometry.pill(52, 10).outlined(IVORY, width: 1.4).move(right: pill_shift_a, down: 96)
  )

  # Central rotating faceted diamond monolith
  spin_deg = 360.0 * t
  tilt_x = 12.0 * Math.sin(theta)

  outer_diamond = Studio::Geometry.world_path([[0, -68], [52, 0], [0, 68], [-52, 0]], closed: true)
                    .outlined(IVORY, width: 2.2)
  upper_left_facet = Studio::Geometry.world_path([[0, -64], [0, 0], [-48, 0]], closed: true)
                       .colored(IVORY).opacity(0.92)
  upper_right_facet = Studio::Geometry.world_path([[0, -64], [48, 0], [0, 0]], closed: true)
                        .colored(GOLD).opacity(0.92)
  lower_left_facet = Studio::Geometry.world_path([[-48, 0], [0, 0], [0, 64]], closed: true)
                       .colored(ICE_CYAN).opacity(0.86)
  lower_right_facet = Studio::Geometry.world_path([[0, 0], [48, 0], [0, 64]], closed: true)
                        .colored(CORAL).opacity(0.90)

  core_cut = Studio::Geometry.diamond(18).colored(OBSIDIAN) +
             Studio::Geometry.diamond(18).outlined(IVORY, width: 1.6) +
             Studio::Geometry.diamond(8).colored(GOLD)

  monolith = Studio.compose(
    upper_left_facet, upper_right_facet, lower_left_facet, lower_right_facet, outer_diamond, core_cut
  ).rotate(spin_deg * 0.25).move(right: tilt_x)

  # Counter-orbiting calibration markers along the inner & outer rings
  pt_outer = Studio::Geometry.polar_point(112.0, -90.0 + 360.0 * t)
  pt_inner = Studio::Geometry.polar_point(86.0, 90.0 - 360.0 * t)

  marker_outer = Studio.compose(
    circle(5.5).colored(GOLD),
    ring(9.5, 1.0).colored(IVORY).opacity(0.85)
  ).move(right: pt_outer[0], down: pt_outer[1])

  marker_inner = Studio.compose(
    Studio::Geometry.diamond(6.0).colored(ICE_CYAN),
    Studio::Geometry.diamond(9.5).outlined(IVORY, width: 0.9).opacity(0.8)
  ).move(right: pt_inner[0], down: pt_inner[1])

  # Subtle horizontal parallax bars flanking the monolith
  flanks = [-1, 1].map do |dir|
    y_off = dir * 16.0 * Math.cos(theta)
    x_pos = dir * (82.0 + 8.0 * Math.sin(theta))
    Studio.compose(
      rect(6, 44).colored(IVORY),
      rect(6, 44).outlined(GOLD, width: 0.9)
    ).move(right: x_pos, down: y_off)
  end

  Studio.compose(gliders, monolith, *flanks, marker_outer, marker_inner)
end

CARD_FRAME = build_card_frame

Studio.sketch(
  preset:        :square,
  on:            OBSIDIAN,
  seed:          SEED,
  controls:      false,
  canvas_effect: :lenticular
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(CARD_FRAME, build_faceted_relic(t))
  end
end
