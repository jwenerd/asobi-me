# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 7501
LOOP_SECONDS = 5.0

GALLERY_BG   = "#F3EFE8"
INK_EDGE     = "#3A312B"
SHADOW_INK   = "#2B221C"

MAT_TERRA = Studio::Materials.texture(
  :terracotta_raw,
  tile_size:      115.0,
  lighting:       0.48,
  edge_roughness: 0.14,
  seed:           751
)

MAT_PORCELAIN = Studio::Materials.texture(
  :ceramic_porcelain,
  color:     "#B6CCB8",
  blend:     :multiply,
  tile_size: 130.0,
  lighting:  0.38,
  intensity: 0.85,
  seed:      752
)

MAT_MARBLE = Studio::Materials.texture(
  :marble_veined,
  space:     :world,
  tile_size: 150.0,
  lighting:  0.0,
  seed:      753
)

MAT_PLASTER = Studio::Materials.texture(
  :plaster_matte,
  color:     "#EFE6D8",
  blend:     :multiply,
  tile_size: 140.0,
  intensity: 0.85,
  seed:      754
)

MAT_TERRAZZO = Studio::Materials.texture(
  :terrazzo_speckled,
  tile_size: 110.0,
  seed:      755
)

def build_amphora(stage)
  pts = [
    [-16.0, -56.0], [16.0, -56.0], [12.0, -40.0],
    [32.0, -10.0],  [28.0, 32.0],  [16.0, 56.0],
    [-16.0, 56.0],  [-28.0, 32.0], [-32.0, -10.0], [-12.0, -40.0]
  ]
  stage.path(
    points:       pts,
    smooth:       true,
    closed:       true,
    fill:         MAT_TERRA,
    stroke:       INK_EDGE,
    stroke_width: 1.8
  )
end

def build_bowl(stage)
  pts = [
    [-46.0, -14.0], [46.0, -14.0], [36.0, 14.0],
    [18.0, 24.0],   [-18.0, 24.0], [-36.0, 14.0]
  ]
  stage.path(
    points:       pts,
    smooth:       true,
    closed:       true,
    fill:         MAT_PORCELAIN,
    stroke:       INK_EDGE,
    stroke_width: 1.8
  )
end

Studio.sketch(
  preset:   :square,
  on:       GALLERY_BG,
  seed:     SEED,
  controls: false
) do |stage|
  plaster_arch = stage.with_material(MAT_PLASTER, stroke: INK_EDGE, stroke_width: 1.4) do
    Studio::Geometry.arch(136.0, 184.0)
  end.move(right: -28.0, down: -18.0)

  plinth = stage.rect(
    cx:           0.0,
    cy:           104.0,
    width:        296.0,
    height:       52.0,
    rx:           8.0,
    fill:         MAT_TERRAZZO,
    stroke:       INK_EDGE,
    stroke_width: 1.8
  )

  amphora = build_amphora(stage)
  bowl = build_bowl(stage)
  marble_glaze = ellipse(10.0, 6.0).colored("#FFFFFF").opacity(0.32).rotate(-30).move(left: 11.0, up: 12.0)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    theta = Studio::Ease::TAU * t

    # Gentle breath on amphora & bowl, rolling figure-8 / arc on :world-space marble sphere
    amphora_art = amphora.rotate(Math.sin(theta) * 2.5).move(left: 62.0, down: 22.0 + Math.sin(theta) * 2.5)
    bowl_art = bowl.move(right: 68.0, down: 54.0 + Math.cos(theta) * 2.0)

    mx = 66.0 + Math.sin(theta) * 44.0
    my = -32.0 + Math.sin(theta * 2.0) * 14.0
    marble_sphere = stage.circle(
      cx:           mx,
      cy:           my,
      r:            30.0,
      fill:         MAT_MARBLE,
      stroke:       INK_EDGE,
      stroke_width: 1.8,
      stroke_mode:  :separate
    )
    marble_art = marble_sphere + marble_glaze.move(right: mx, down: my)

    shadow_a = ellipse(36.0, 6.0).colored(SHADOW_INK).opacity(0.18).move(left: 62.0, down: 79.0)
    shadow_b = ellipse(40.0, 6.0).colored(SHADOW_INK).opacity(0.16).move(right: 68.0, down: 78.0)

    Studio.compose(plaster_arch, plinth, shadow_a, shadow_b, amphora_art, bowl_art, marble_art)
  end
end
