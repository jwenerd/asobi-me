# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 5701
LOOP_SECONDS = 6.0

GOLD   = "#F4C95D"
IVORY  = "#F6F2E7"
CYAN   = "#6CE5FF"
CORAL  = "#FF7A6B"
MUTED       = "#4F5A73"
STRIPE_ROWS = [-1, 0, 1].freeze

def build_card_border
  outer = rect(264, 316).outlined(GOLD, width: 2.0).opacity(0.9)
  inner = rect(246, 298).outlined(IVORY, width: 1.0).opacity(0.75)

  dividers = [-108, 108].map do |y|
    Studio::Geometry.world_path([[-110, y], [110, y]]).outlined(GOLD, width: 1.0).opacity(0.65)
  end

  corner_pips = [[-123, -149], [123, -149], [-123, 149], [123, 149]].map do |cx, cy|
    circle(4.5).colored(GOLD).move(right: cx, down: cy)
  end

  orbit_track = ring(88, 1.0).colored(MUTED).opacity(0.55)

  Studio.compose(outer, inner, *dividers, orbit_track, *corner_pips)
end

def build_card_emblem(t)
  tau = Studio::Ease::TAU
  theta = tau * t

  # Horizontal gliding stripe bands emphasizing chunky 7.5 pitch parallax slicing
  stripe_dx = 34.0 * Math.sin(theta)
  stripes = [-128, 128].flat_map do |base_y|
    STRIPE_ROWS.map do |row|
      shift = stripe_dx * (row.zero? ? -1.0 : 1.0)
      color = row.zero? ? GOLD : IVORY
      rect(64, 4.5).colored(color).opacity(0.88).move(right: shift, down: base_y + row * 9.0)
    end
  end

  # Central layered compass-star crest rocking smoothly across ribs
  crest_rot = 15.0 * Math.sin(theta)
  crest_x = 14.0 * Math.sin(theta)

  spikes = Array.new(8) do |i|
    deg = i * 45.0
    len = i.even? ? 58.0 : 38.0
    thick = i.even? ? 11.0 : 7.5
    color = i.even? ? GOLD : IVORY
    Studio::Geometry.star_spike(len, thick).colored(color).rotate(deg)
  end

  center_seal = Studio.compose(
    circle(18).colored("#0B0E16"),
    ring(18, 2.0).colored(IVORY),
    Studio::Geometry.diamond(10).colored(GOLD)
  )

  crest = Studio.compose(*spikes, center_seal).rotate(crest_rot).move(right: crest_x)

  # Counter-orbiting twin moons
  p_cyan = Studio::Geometry.polar_point(88.0, -90.0 + 360.0 * t)
  p_coral = Studio::Geometry.polar_point(88.0, 90.0 + 360.0 * t)

  moon_a = Studio.compose(
    circle(9).colored(CYAN),
    ring(13, 1.1).colored(IVORY).opacity(0.8)
  ).move(right: p_cyan[0], down: p_cyan[1])

  moon_b = Studio.compose(
    circle(9).colored(CORAL),
    ring(13, 1.1).colored(IVORY).opacity(0.8)
  ).move(right: p_coral[0], down: p_coral[1])

  Studio.compose(*stripes, crest, moon_a, moon_b)
end

CARD_BORDER = build_card_border

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :lenticular_card
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(CARD_BORDER, build_card_emblem(t))
  end
end
