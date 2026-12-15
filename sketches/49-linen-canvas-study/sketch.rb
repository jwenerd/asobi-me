# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 4901
LOOP_SECONDS = 6.0

CERULEAN   = "#3D6080"
TERRACOTTA = "#BE5A3E"
OLIVE      = "#5E734E"
OCHRE      = "#E0A838"
TABLETOP   = "#C7A984"
UMBER      = "#382A20"

def build_still_life_vessels
  table = rect(296, 86).colored(TABLETOP).move(down: 98)
  backdrop_plane = rect(296, 178).colored("#D9CEBC").opacity(0.65).move(down: -34)

  pitcher_body = Studio::Geometry.arch(86, 126).colored(CERULEAN).move(right: -52, down: 18)
  pitcher_neck = rect(34, 48).colored(CERULEAN).move(right: -52, down: -58)
  pitcher_handle = ring(22, 7.5).colored(CERULEAN).move(right: -96, down: -18)

  olive_vessel = Studio::Geometry.pill(66, 98).colored(OLIVE).move(right: 68, down: 24)
  terracotta_bowl = Studio::Geometry.world_path(
    [[-34, 42], [74, 42], [56, 84], [-16, 84]],
    closed: true
  ).colored(TERRACOTTA)

  lemon_a = ellipse(20, 14).colored(OCHRE).rotate(-12).move(right: 8, down: 42)
  lemon_b = ellipse(18, 12).colored(OCHRE).rotate(18).move(right: 36, down: 46)

  Studio.compose(backdrop_plane, table, pitcher_handle, pitcher_body, pitcher_neck, olive_vessel,
                 lemon_a, lemon_b, terracotta_bowl)
end

def build_sprig_and_light(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  sway = Math.sin(theta)

  sun_patch = ellipse(48 + 4.0 * sway, 22).colored("#F5E7C8").opacity(0.45)
                .rotate(-14).move(right: 78 + 8.0 * sway, down: -84 + 4.0 * Math.cos(theta))

  stem_pts = [
    [-52, -74],
    [-46 + 4.0 * sway, -102],
    [-36 + 7.5 * sway, -128]
  ]
  stem = Studio::Geometry.world_path(stem_pts, smooth: true).outlined(UMBER, width: 2.2)

  leaf_a = ellipse(20, 8).colored(OLIVE).rotate(-32 + 5.0 * sway)
             .move(right: -60 + 4.0 * sway, down: -102)
  leaf_b = ellipse(18, 7.5).colored(OLIVE).rotate(26 + 5.0 * sway)
             .move(right: -28 + 6.5 * sway, down: -118)
  blossom = circle(7.5).colored(OCHRE).move(right: -36 + 7.5 * sway, down: -128)

  Studio.compose(sun_patch, leaf_a, leaf_b, stem, blossom)
end

STILL_LIFE = build_still_life_vessels

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :linen_canvas
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(STILL_LIFE, build_sprig_and_light(t))
  end
end
