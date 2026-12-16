# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 7701
LOOP_SECONDS = 5.0

STUDIO_BG    = "#EFECE6"
INK_DARK     = "#332C26"

MAT_OAK_H = Studio::Materials.texture(
  :wood_oak_grain,
  tile_size: 130.0,
  angle:     0.0,
  seed:      771
)

MAT_OAK_V = Studio::Materials.texture(
  :wood_oak_grain,
  tile_size: 130.0,
  angle:     90.0,
  seed:      772
)

MAT_CORK = Studio::Materials.texture(
  :cork_fine,
  tile_size: 120.0,
  seed:      773
)

MAT_SPONGE = Studio::Materials.texture(
  :sponge_porous,
  color:          "#F2C94C",
  blend:          :multiply,
  tile_size:      95.0,
  edge_roughness: 0.25,
  intensity:      0.85,
  seed:           774
)

MAT_ICE = Studio::Materials.texture(
  :ice_crystal,
  color:     "#9ED9F7",
  blend:     :overlay,
  tile_size: 100.0,
  lighting:  0.28,
  boil_fps:  4,
  intensity: 0.90,
  seed:      775
)

MAT_PAPER_KRAFT = Studio::Materials.texture(
  :paper_kraft_fibrous,
  tile_size: 150.0,
  seed:      776
)

MAT_PAPER_HANDMADE = Studio::Materials.texture(
  :paper_handmade_beige,
  tile_size: 140.0,
  seed:      777
)

MAT_PAPER_COARSE = Studio::Materials.texture(
  :paper_drawing_coarse,
  color:     "#D96B52",
  blend:     :multiply,
  tile_size: 120.0,
  intensity: 0.85,
  seed:      778
)

Studio.sketch(
  preset:   :square,
  on:       STUDIO_BG,
  seed:     SEED,
  controls: false
) do |stage|
  # Layered paper cutouts in the background
  kraft_card = stage.rect(cx: -54.0, cy: -54.0, width: 176.0, height: 156.0, rx: 10.0,
                          fill: MAT_PAPER_KRAFT, stroke: INK_DARK, stroke_width: 1.4).rotate(-5)
  handmade_card = stage.rect(cx: 66.0, cy: -42.0, width: 150.0, height: 142.0, rx: 10.0,
                             fill: MAT_PAPER_HANDMADE, stroke: INK_DARK, stroke_width: 1.4).rotate(6)
  coarse_banner = stage.polygon(
    points:       [[-145.0, 96.0], [145.0, 96.0], [130.0, 146.0], [-130.0, 146.0]],
    fill:         MAT_PAPER_COARSE,
    stroke:       INK_DARK,
    stroke_width: 1.5
  )

  oak_plank = stage.rect(cx: 0.0, cy: 0.0, width: 150.0, height: 30.0, rx: 4.0,
                         fill: MAT_OAK_H, stroke: INK_DARK, stroke_width: 1.6)
  oak_pillar = stage.rect(cx: 0.0, cy: 0.0, width: 32.0, height: 64.0, rx: 4.0,
                          fill: MAT_OAK_V, stroke: INK_DARK, stroke_width: 1.6)
  cork_disc = stage.circle(cx: 0.0, cy: 0.0, r: 38.0, fill: MAT_CORK, stroke: INK_DARK, stroke_width: 1.6)
  sponge_cube = stage.rect(cx: 0.0, cy: 0.0, width: 58.0, height: 48.0, rx: 8.0,
                           fill: MAT_SPONGE, stroke: INK_DARK, stroke_width: 1.6, stroke_mode: :separate)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    theta = Studio::Ease::TAU * t

    ice_prism = stage.polygon(
      points:       [[0.0, -46.0], [38.0, 0.0], [0.0, 46.0], [-38.0, 0.0]],
      fill:         MAT_ICE,
      stroke:       "#FFFFFF",
      stroke_width: 1.8,
      stroke_mode:  :separate,
      time:         sec
    ).rotate(Math.sin(theta) * 8.0).move(right: 84.0, up: 62.0)

    cork_art = cork_disc.rotate(theta * 36.0).move(left: 74.0, up: 64.0)
    sponge_art = sponge_cube.rotate(Math.sin(theta + 1.1) * 6.0).move(right: 6.0, up: 44.0)

    plank_art = oak_plank.move(down: 68.0 + Math.sin(theta) * 3.0)
    pillar_l = oak_pillar.move(left: 44.0, down: 21.0 + Math.sin(theta + 0.5) * 3.0)
    pillar_r = oak_pillar.move(right: 44.0, down: 21.0 + Math.sin(theta + 0.5) * 3.0)

    Studio.compose(kraft_card, handmade_card, coarse_banner, cork_art, sponge_art, ice_prism, plank_art, pillar_l,
                   pillar_r)
  end
end
