# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 7601
LOOP_SECONDS = 5.0

LINEN_DESK   = "#F5EFE7"
CORD_COLOR   = "#7A6655"
GOLD_STITCH  = "#E8B954"
CREAM_STITCH = "#FAF4EA"
DARK_STITCH  = "#3D2B22"

MAT_DENIM = Studio::Materials.texture(
  :denim_twill,
  tile_size: 110.0,
  angle:     -8.0,
  seed:      761
)

MAT_LINEN = Studio::Materials.texture(
  :linen_woven,
  color:     "#D97562",
  blend:     :soft_light,
  tile_size: 95.0,
  intensity: 0.90,
  seed:      762
)

MAT_KNIT = Studio::Materials.texture(
  :knit_yarn,
  color:     "#E2B14B",
  blend:     :multiply,
  tile_size: 85.0,
  intensity: 0.85,
  seed:      763
)

MAT_FELT = Studio::Materials.texture(
  :wool_felt,
  color:          "#4A7C59",
  blend:          :soft_light,
  tile_size:      90.0,
  edge_roughness: 0.30,
  intensity:      0.92,
  seed:           764
)

MAT_LEATHER = Studio::Materials.texture(
  :leather_pebbled,
  color:     "#8C5132",
  blend:     :soft_light,
  tile_size: 90.0,
  lighting:  0.30,
  intensity: 0.90,
  seed:      765
)

def leaf_points(width: 58.0, height: 102.0)
  [
    [0.0, -height * 0.5],
    [width * 0.45, -height * 0.14],
    [width * 0.42, height * 0.25],
    [0.0, height * 0.5],
    [-width * 0.42, height * 0.25],
    [-width * 0.45, -height * 0.14]
  ]
end

Studio.sketch(
  preset:   :square,
  on:       LINEN_DESK,
  seed:     SEED,
  controls: false
) do |stage|
  denim_pocket = stage.path(
    points:           [[-44.0, -44.0], [44.0, -44.0], [44.0, 24.0], [0.0, 50.0], [-44.0, 24.0]],
    closed:           true,
    fill:             MAT_DENIM,
    stroke:           GOLD_STITCH,
    stroke_width:     2.0,
    stroke_dasharray: "5 3",
    stroke_mode:      :separate
  )

  linen_swatch = stage.rect(
    cx:               0.0,
    cy:               0.0,
    width:            92.0,
    height:           92.0,
    rx:               12.0,
    fill:             MAT_LINEN,
    stroke:           CREAM_STITCH,
    stroke_width:     1.6,
    stroke_dasharray: "4 3",
    stroke_mode:      :separate
  )

  knit_diamond = stage.polygon(
    points:       [[0.0, -56.0], [50.0, 0.0], [0.0, 56.0], [-50.0, 0.0]],
    fill:         MAT_KNIT,
    stroke:       DARK_STITCH,
    stroke_width: 1.5,
    stroke_mode:  :separate
  )

  felt_leaf = stage.path(
    points:       leaf_points,
    smooth:       true,
    closed:       true,
    fill:         MAT_FELT,
    stroke:       CREAM_STITCH,
    stroke_width: 1.4,
    stroke_mode:  :separate
  )
  leaf_vein = Studio::Geometry.world_path([[0.0, -34.0], [0.0, 36.0]])
                .outlined(CREAM_STITCH, width: 1.4).opacity(0.75)

  leather_tag = stage.rect(
    cx:           0.0,
    cy:           0.0,
    width:        76.0,
    height:       46.0,
    rx:           10.0,
    fill:         MAT_LEATHER,
    stroke:       CREAM_STITCH,
    stroke_width: 1.6,
    stroke_mode:  :separate
  )
  tag_rivet = circle(4.0).colored("#D4B475").stroke(DARK_STITCH, width: 1.0).move(left: 24.0)

  clothesline = Studio::Geometry.world_path([[-172.0, -124.0], [0.0, -108.0], [172.0, -124.0]], smooth: true)
                  .outlined(CORD_COLOR, width: 2.0)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    theta = Studio::Ease::TAU * t

    s_denim = denim_pocket.rotate(Math.sin(theta) * 6.0).move(left: 88.0, up: 42.0)
    s_linen = linen_swatch.rotate(Math.sin(theta + 0.9) * 5.0).move(right: 6.0, up: 48.0)
    s_knit = knit_diamond.rotate(Math.sin(theta + 1.8) * 7.0).move(right: 98.0, up: 36.0)

    s_felt = (felt_leaf + leaf_vein).rotate(Math.sin(theta + 2.5) * 8.0 - 8.0).move(left: 62.0, down: 72.0)
    s_leather = (leather_tag + tag_rivet).rotate(Math.sin(theta + 3.4) * 5.0 + 6.0).move(right: 62.0, down: 72.0)

    Studio.compose(clothesline, s_denim, s_linen, s_knit, s_felt, s_leather)
  end
end
