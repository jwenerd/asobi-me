# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 8001
LOOP_SECONDS = 5.0

CREAM_PAPER  = "#FAF6F0"
INK_EDGE     = "#332B26"

WHEEL_HUES   = %w[#E05A47 #E89F3C #5B9A68 #3B7EA1 #7E5BA6 #D46B8E].freeze
WHEEL_CYCLE  = (WHEEL_HUES + [WHEEL_HUES.first]).freeze

def petal_art(stage, material, length: 68.0, width: 34.0)
  pts = [
    [0.0, 0.0],
    [width * 0.52, -length * 0.42],
    [0.0, -length],
    [-width * 0.52, -length * 0.42]
  ]
  stage.path(points: pts, smooth: true, closed: true, fill: material, stroke: INK_EDGE, stroke_width: 1.5)
end

Studio.sketch(
  preset:   :square,
  on:       CREAM_PAPER,
  seed:     SEED,
  controls: false
) do |stage|
  outer_petals = WHEEL_HUES.each_with_index.map do |hex, idx|
    mat = Studio::Materials.texture(
      :linen_woven,
      color:     hex,
      blend:     :soft_light,
      tile_size: 90.0,
      intensity: 0.90,
      seed:      800 + idx
    )
    petal_art(stage, mat, length: 92.0, width: 48.0).move(up: 46.0).rotate(idx * 60.0)
  end
  outer_wheel = Studio.compose(*outer_petals)

  inner_capsules = WHEEL_HUES.each_with_index.map do |hex, idx|
    pastel = Studio::Color.tint(hex, 0.25)
    mat = Studio::Materials.texture(
      :knit_yarn,
      color:     pastel,
      blend:     :multiply,
      tile_size: 80.0,
      intensity: 0.85,
      seed:      820 + idx
    )
    stage.with_material(mat, stroke: INK_EDGE, stroke_width: 1.4) do
      Studio::Geometry.pill(28.0, 56.0)
    end.move(up: 54.0).rotate(idx * 60.0 + 30.0)
  end
  inner_wheel = Studio.compose(*inner_capsules)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    theta = Studio::Ease::TAU * t
    center_hex = Studio::Color.sample(WHEEL_CYCLE, t, space: :oklab)
    center_mat = Studio::Materials.texture(
      :wool_felt,
      color:          center_hex,
      blend:          :soft_light,
      tile_size:      85.0,
      lighting:       0.32,
      edge_roughness: 0.28,
      intensity:      0.92,
      seed:           840
    )

    center_medallion = stage.circle(
      cx:           0.0,
      cy:           0.0,
      r:            34.0 + Math.sin(theta * 2.0) * 2.5,
      fill:         center_mat,
      stroke:       INK_EDGE,
      stroke_width: 1.8,
      stroke_mode:  :separate
    )

    Studio.compose(
      outer_wheel.rotate(t * 60.0),
      inner_wheel.rotate(-t * 60.0),
      center_medallion
    )
  end
end
