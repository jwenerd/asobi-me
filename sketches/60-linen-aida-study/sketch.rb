# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 6001
LOOP_SECONDS = 6.0

CRIMSON    = "#B83636"
VERMILION  = "#D95843"
OCHRE      = "#DFA233"
PINE       = "#2E5E4E"
SAGE_LEAF  = "#4C8268"
SLATE_BIRD = "#3A5878"
BIRD_BELLY = "#D8C8AE"
CHARCOAL   = "#242220"

def build_nordic_frame
  corners = [[-136, -136], [136, -136], [-136, 136], [136, 136]].map do |cx, cy|
    Studio.compose(
      Studio::Geometry.diamond(20).colored(PINE),
      Studio::Geometry.diamond(11).colored(OCHRE)
    ).move(right: cx, down: cy)
  end

  edge_pips = [-68, 0, 68].flat_map do |pos|
    c = pos.zero? ? CRIMSON : SLATE_BIRD
    [
      Studio::Geometry.diamond(11).colored(c).move(right: pos, down: -146),
      Studio::Geometry.diamond(11).colored(c).move(right: pos, down: 146),
      Studio::Geometry.diamond(11).colored(c).move(right: -146, down: pos),
      Studio::Geometry.diamond(11).colored(c).move(right: 146, down: pos)
    ]
  end

  ground_bar = rect(220, 14).colored(PINE).move(down: 112)

  Studio.compose(ground_bar, *corners, *edge_pips)
end

def build_tulip_and_bird(t)
  theta = Studio::Ease::TAU * t
  sway = 11.0 * Math.sin(theta)
  bob = 5.0 * Math.cos(theta)

  # Chunky Nordic tulip (sized cleanly for 9.5px linen Aida stitches)
  stem_pts = [
    [-44, 108],
    [-46 + sway * 0.4, 42],
    [-40 + sway, -30]
  ]
  stem = Studio::Geometry.world_path(stem_pts, smooth: true).outlined(PINE, width: 13.0)

  leaf_l = ellipse(46, 18).colored(PINE).rotate(-38 + sway * 0.6)
             .move(right: -68 + sway * 0.3, down: 52)
  leaf_r = ellipse(44, 17).colored(SAGE_LEAF).rotate(34 + sway * 0.6)
             .move(right: -12 + sway * 0.4, down: 56)

  petal_l = ellipse(26, 44).colored(CRIMSON).rotate(-22).move(right: -22, down: -18)
  petal_r = ellipse(26, 44).colored(CRIMSON).rotate(22).move(right: 22, down: -18)
  petal_c = ellipse(24, 48).colored(VERMILION).move(down: -24)
  crown = Studio::Geometry.world_path(
    [[-14, -56], [0, -78], [14, -56]],
    closed: true
  ).colored(OCHRE)
  blossom = Studio.compose(petal_l, petal_r, petal_c, crown)
              .rotate(sway * 0.7).move(right: -40 + sway, down: -38)

  # Perch branch & bobbing Scandinavian songbird
  perch_pts = [[-40 + sway * 0.4, 34], [24, 38], [84, 36]]
  perch = Studio::Geometry.world_path(perch_pts, smooth: true).outlined(PINE, width: 12.0)

  bird_tilt = 7.0 * Math.sin(theta)
  tail = Studio::Geometry.world_path(
    [[8, -6], [58, -22], [58, 4], [8, 12]],
    closed: true
  ).colored(SLATE_BIRD)
  bird_body = ellipse(38, 26).colored(SLATE_BIRD)
  belly = ellipse(24, 15).colored(BIRD_BELLY).move(right: -4, down: 8)
  wing = ellipse(24, 14).colored(CRIMSON).rotate(-14).move(right: 4, down: -4)
  head = circle(19).colored(SLATE_BIRD).move(right: -24, down: -18)
  eye = circle(6).colored(OCHRE).move(right: -29, down: -21)
  beak = Studio::Geometry.world_path(
    [[-40, -24], [-58, -16], [-40, -10]],
    closed: true
  ).colored(OCHRE)

  songbird = Studio.compose(tail, bird_body, belly, wing, head, eye, beak)
               .rotate(bird_tilt).move(right: 54, down: 6 + bob)

  # Accent folk blossom above bird
  star_bloom = Studio.compose(
    Studio::Geometry.diamond(15).colored(OCHRE),
    circle(7).colored(CRIMSON)
  ).move(right: 68, down: -76 + 6.0 * Math.sin(theta))

  Studio.compose(stem, leaf_l, leaf_r, perch, blossom, songbird, star_bloom)
end

NORDIC_FRAME = build_nordic_frame

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :linen_aida
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(NORDIC_FRAME, build_tulip_and_bird(t))
  end
end
