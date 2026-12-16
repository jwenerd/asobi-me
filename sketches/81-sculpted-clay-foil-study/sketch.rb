# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 8101
LOOP_SECONDS = 5.0

STUDIO_DARK  = "#1C1B20"
INK_EDGE     = "#EDE6DC"
SHADOW_INK   = "#0E0D11"

MAT_CONCRETE = Studio::Materials.texture(
  :concrete_smooth,
  color:     "#C6C4BE",
  blend:     :multiply,
  tile_size: 145.0,
  intensity: 0.85,
  seed:      811
)

MAT_CONCRETE_ARCH = Studio::Materials.texture(
  :concrete_smooth,
  color:     "#8D8B86",
  blend:     :multiply,
  tile_size: 135.0,
  intensity: 0.85,
  seed:      812
)

MAT_CLAY_TERRA = Studio::Materials.texture(
  :clay_raw_sculpt,
  color:          "#C86446",
  blend:          :soft_light,
  tile_size:      105.0,
  lighting:       0.48,
  edge_roughness: 0.25,
  intensity:      0.92,
  seed:           813
)

MAT_CLAY_SAGE = Studio::Materials.texture(
  :clay_raw_sculpt,
  color:          "#6A8E70",
  blend:          :soft_light,
  tile_size:      105.0,
  lighting:       0.48,
  edge_roughness: 0.28,
  boil_fps:       6,
  intensity:      0.92,
  seed:           814
)

MAT_CLAY_SLATE = Studio::Materials.texture(
  :clay_raw_sculpt,
  color:          "#5278A8",
  blend:          :soft_light,
  tile_size:      110.0,
  lighting:       0.48,
  edge_roughness: 0.25,
  intensity:      0.92,
  seed:           815
)

MAT_FOIL_GOLD = Studio::Materials.texture(
  :foil_crumpled,
  color:     "#E6BC58",
  blend:     :hard_light,
  tile_size: 90.0,
  lighting:  0.35,
  boil_fps:  4,
  intensity: 0.90,
  seed:      816
)

MAT_FOIL_SILVER = Studio::Materials.texture(
  :foil_crumpled,
  color:     "#C8D6E5",
  blend:     :overlay,
  tile_size: 90.0,
  lighting:  0.35,
  intensity: 0.88,
  seed:      817
)

def crest_points(outer_r:, inner_r:)
  Array.new(8) do |idx|
    r = idx.even? ? outer_r : inner_r
    ang = idx * Math::PI * 0.25 - Math::PI * 0.5
    [Math.cos(ang) * r, Math.sin(ang) * r]
  end
end

Studio.sketch(
  preset:   :square,
  on:       STUDIO_DARK,
  seed:     SEED,
  controls: false
) do |stage|
  concrete_arch = stage.with_material(MAT_CONCRETE_ARCH, stroke: "#484744", stroke_width: 1.5) do
    Studio::Geometry.arch(188.0, 224.0)
  end.move(up: 14.0)

  plinth = stage.rect(
    cx:           0.0,
    cy:           106.0,
    width:        298.0,
    height:       52.0,
    rx:           6.0,
    fill:         MAT_CONCRETE,
    stroke:       "#484744",
    stroke_width: 1.5
  )

  sculpt_terra = stage.circle(cx: 0.0, cy: 0.0, r: 40.0, fill: MAT_CLAY_TERRA, stroke: INK_EDGE, stroke_width: 1.5,
                              stroke_mode: :separate)
  sculpt_slate = stage.with_material(MAT_CLAY_SLATE, stroke: INK_EDGE, stroke_width: 1.5, stroke_mode: :separate) do
    Studio::Geometry.pill(62.0, 92.0)
  end

  silver_crest = stage.polygon(
    points:       crest_points(outer_r: 34.0, inner_r: 13.0),
    fill:         MAT_FOIL_SILVER,
    stroke:       "#FFFFFF",
    stroke_width: 1.4,
    stroke_mode:  :separate
  )

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    theta = Studio::Ease::TAU * t

    sculpt_sage = stage.with_material(
      MAT_CLAY_SAGE,
      stroke:       INK_EDGE,
      stroke_width: 1.5,
      stroke_mode:  :separate,
      time:         sec
    ) do
      Studio::Geometry.arch(68.0, 88.0)
    end

    gold_crest = stage.polygon(
      points:       crest_points(outer_r: 38.0, inner_r: 14.0),
      fill:         MAT_FOIL_GOLD,
      stroke:       "#FFF3CE",
      stroke_width: 1.5,
      stroke_mode:  :separate,
      time:         sec
    )

    c1 = sculpt_terra.move(left: 82.0, down: 38.0 + Math.sin(theta) * 5.0)
    c2 = sculpt_sage.move(down: 34.0 + Math.sin(theta + 1.4) * 5.0)
    c3 = sculpt_slate.move(right: 84.0, down: 32.0 + Math.sin(theta + 2.8) * 5.0)

    f1 = gold_crest.rotate(t * 72.0).move(right: Math.cos(theta) * 62.0, up: 76.0 + Math.sin(theta) * 14.0)
    f2 = silver_crest.rotate(-t * 72.0).move(right: Math.cos(theta + Math::PI) * 74.0,
                                             up:    62.0 + Math.sin(theta + Math::PI) * 12.0)

    sh1 = ellipse(34.0, 5.5).colored(SHADOW_INK).opacity(0.45).move(left: 82.0, down: 81.0)
    sh2 = ellipse(34.0, 5.5).colored(SHADOW_INK).opacity(0.45).move(down: 81.0)
    sh3 = ellipse(30.0, 5.5).colored(SHADOW_INK).opacity(0.45).move(right: 84.0, down: 81.0)

    Studio.compose(concrete_arch, plinth, sh1, sh2, sh3, c1, c2, c3, f1, f2)
  end
end
