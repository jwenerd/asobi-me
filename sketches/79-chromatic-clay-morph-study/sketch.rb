# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 7901
LOOP_SECONDS = 6.0

DARK_STAGE   = "#18181D"
OUTLINE_SOFT = "#F4EFE8"

PALETTE = %w[#D95F43 #E5A93B #5C9A6E #3D82B8 #9B5CA8 #D95F43].freeze

def morph_material(source, color, seed:, blend: :soft_light, edge_roughness: 0.22)
  Studio::Materials.texture(
    source,
    color:,
    blend:,
    desaturate:     true,
    tile_size:      105.0,
    lighting:       0.46,
    edge_roughness:,
    intensity:      0.88,
    seed:
  )
end

Studio.sketch(
  preset:   :square,
  on:       DARK_STAGE,
  seed:     SEED,
  controls: false
) do |stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    theta = Studio::Ease::TAU * t

    c_clay = Studio::Color.sample(PALETTE, t, space: :oklab)
    c_leather = Studio::Color.sample(PALETTE, (t + 0.33) % 1.0, space: :oklab)
    c_sponge = Studio::Color.sample(PALETTE, (t + 0.66) % 1.0, space: :oklab)

    mat_clay = morph_material(:clay_plaster, c_clay, seed: 791)
    mat_leather = morph_material(:leather_pebbled, c_leather, seed: 792)
    mat_sponge = morph_material(:sponge_porous, c_sponge, seed: 793, blend: :multiply, edge_roughness: 0.26)

    orb = stage.circle(
      cx:           Math.cos(theta) * 66.0,
      cy:           Math.sin(theta) * 58.0 - 12.0,
      r:            52.0,
      fill:         mat_clay,
      stroke:       OUTLINE_SOFT,
      stroke_width: 1.6,
      stroke_mode:  :separate
    )

    arch = stage.with_material(mat_leather, stroke: OUTLINE_SOFT, stroke_width: 1.6, stroke_mode: :separate) do
      Studio::Geometry.arch(78.0, 96.0)
    end.rotate(Math.sin(theta) * 14.0).move(
      right: Math.cos(theta + 2.094) * 70.0,
      down:  Math.sin(theta + 2.094) * 62.0 + 6.0
    )

    block = stage.rect(
      cx:           0.0,
      cy:           0.0,
      width:        86.0,
      height:       86.0,
      rx:           18.0,
      fill:         mat_sponge,
      stroke:       OUTLINE_SOFT,
      stroke_width: 1.6,
      stroke_mode:  :separate
    ).rotate(-theta * 30.0).move(
      right: Math.cos(theta + 4.188) * 66.0,
      down:  Math.sin(theta + 4.188) * 58.0 + 10.0
    )

    Studio.compose(block, arch, orb)
  end
end
