# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 8201
LOOP_SECONDS = 5.0

CRAFT_BG     = "#F4EFE6"
INK_EDGE     = "#3A2D22"
WICKER_RIM   = "#9C6D3E"
SHADOW_COLOR = "#3B2B22"

MAT_CARDBOARD_H = Studio::Materials.texture(
  :cardboard_fluted,
  tile_size: 135.0,
  angle:     0.0,
  seed:      821
)

MAT_CARDBOARD_V = Studio::Materials.texture(
  :cardboard_fluted,
  tile_size: 135.0,
  angle:     90.0,
  seed:      822
)

MAT_WICKER = Studio::Materials.texture(
  :wicker_woven,
  color:     "#C6935B",
  blend:     :soft_light,
  tile_size: 85.0,
  lighting:  0.34,
  intensity: 0.92,
  seed:      823
)

MAT_MOSS = Studio::Materials.texture(
  :moss_botanical,
  tile_size:      115.0,
  edge_roughness: 0.30,
  seed:           824
)

Studio.sketch(
  preset:   :square,
  on:       CRAFT_BG,
  seed:     SEED,
  controls: false
) do |stage|
  card_back = stage.rect(
    cx:           -34.0,
    cy:           -14.0,
    width:        206.0,
    height:       236.0,
    rx:           12.0,
    fill:         MAT_CARDBOARD_H,
    stroke:       INK_EDGE,
    stroke_width: 1.5
  ).rotate(-4)

  card_front = stage.rect(
    cx:           52.0,
    cy:           -6.0,
    width:        168.0,
    height:       202.0,
    rx:           12.0,
    fill:         MAT_CARDBOARD_V,
    stroke:       INK_EDGE,
    stroke_width: 1.5
  ).rotate(5)

  basket_pts = [
    [-68.0, -4.0], [68.0, -4.0],
    [54.0, 68.0],  [32.0, 78.0], [-32.0, 78.0], [-54.0, 68.0]
  ]
  basket_body = stage.path(
    points:       basket_pts,
    smooth:       true,
    closed:       true,
    fill:         MAT_WICKER,
    stroke:       INK_EDGE,
    stroke_width: 1.8,
    stroke_mode:  :separate
  )
  basket_rim = Studio::Geometry.pill(144.0, 20.0).colored(WICKER_RIM)
                 .stroke(INK_EDGE, width: 1.8).move(up: 4.0)

  moss_mound = stage.with_material(MAT_MOSS, stroke: "#283B22", stroke_width: 1.5, stroke_mode: :separate) do |g|
    g.circle(cx: -42.0, cy: -14.0, r: 34.0)
    g.circle(cx: 0.0,   cy: -34.0, r: 44.0)
    g.circle(cx: 42.0,  cy: -14.0, r: 34.0)
    g.circle(cx: -20.0, cy: -8.0,  r: 32.0)
    g.circle(cx: 22.0,  cy: -8.0,  r: 32.0)
  end

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    theta = Studio::Ease::TAU * t
    sway = Math.sin(theta) * 3.5
    bob = Math.cos(theta) * 3.0

    shadow = ellipse(62.0, 8.0).colored(SHADOW_COLOR).opacity(0.18).move(down: 124.0)
    planter = Studio.compose(moss_mound.move(down: bob * 0.4), basket_body, basket_rim)
                .rotate(sway)
                .move(down: 42.0 + bob)

    Studio.compose(card_back, card_front, shadow, planter)
  end
end
