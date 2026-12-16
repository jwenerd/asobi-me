# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 7801
LOOP_SECONDS = 5.0

GALLERY_BG   = "#F7F3EC"
INK_DARK     = "#2C2520"
CREAM_STITCH = "#FAF5EC"

RECOLOR_DENIM = Studio::Materials.texture(
  :denim_twill,
  color:      "#D9467A",
  blend:      :soft_light,
  desaturate: true,
  tile_size:  110.0,
  angle:      -10.0,
  intensity:  0.90,
  seed:       781
)

RECOLOR_WOOD = Studio::Materials.texture(
  :wood_oak_grain,
  color:      "#2B8A8E",
  blend:      :soft_light,
  desaturate: true,
  tile_size:  125.0,
  angle:      12.0,
  intensity:  0.92,
  seed:       782
)

RECOLOR_MARBLE = Studio::Materials.texture(
  :marble_veined,
  color:      "#5B86D6",
  blend:      :multiply,
  desaturate: true,
  tile_size:  130.0,
  intensity:  0.88,
  seed:       783
)

RECOLOR_CORK = Studio::Materials.texture(
  :cork_fine,
  color:      "#7EA653",
  blend:      :soft_light,
  desaturate: true,
  tile_size:  105.0,
  intensity:  0.90,
  seed:       784
)

Studio.sketch(
  preset:   :square,
  on:       GALLERY_BG,
  seed:     SEED,
  controls: false
) do |stage|
  denim_tile = stage.rect(
    cx:               0.0,
    cy:               0.0,
    width:            116.0,
    height:           116.0,
    rx:               16.0,
    fill:             RECOLOR_DENIM,
    stroke:           CREAM_STITCH,
    stroke_width:     2.0,
    stroke_dasharray: "5 3",
    stroke_mode:      :separate
  )

  wood_tile = stage.rect(
    cx:           0.0,
    cy:           0.0,
    width:        116.0,
    height:       116.0,
    rx:           16.0,
    fill:         RECOLOR_WOOD,
    stroke:       INK_DARK,
    stroke_width: 1.8,
    stroke_mode:  :separate
  )

  marble_tile = stage.rect(
    cx:           0.0,
    cy:           0.0,
    width:        116.0,
    height:       116.0,
    rx:           16.0,
    fill:         RECOLOR_MARBLE,
    stroke:       INK_DARK,
    stroke_width: 1.8,
    stroke_mode:  :separate
  )

  cork_tile = stage.rect(
    cx:           0.0,
    cy:           0.0,
    width:        116.0,
    height:       116.0,
    rx:           16.0,
    fill:         RECOLOR_CORK,
    stroke:       INK_DARK,
    stroke_width: 1.8,
    stroke_mode:  :separate
  )

  swatches = [
    { art: denim_tile,  x: -74.0, y: -74.0, phase: 0.00 },
    { art: wood_tile,   x: 74.0,  y: -74.0, phase: 0.25 },
    { art: marble_tile, x: -74.0, y: 74.0,  phase: 0.50 },
    { art: cork_tile,   x: 74.0,  y: 74.0,  phase: 0.75 }
  ]

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    tiles = swatches.map do |sw|
      ang = Studio::Ease::TAU * (t + sw[:phase])
      sc = 1.0 + Math.sin(ang) * 0.055
      tilt = Math.cos(ang) * 4.5
      shadow = rect(116.0, 116.0).colored("#2C2520").opacity(0.10)
                 .scale(sc).rotate(tilt).move(right: sw[:x] + 4.0, down: sw[:y] + 6.0)
      card = sw[:art].scale(sc).rotate(tilt).move(right: sw[:x], down: sw[:y])
      Studio.compose(shadow, card)
    end
    Studio.compose(*tiles)
  end
end
