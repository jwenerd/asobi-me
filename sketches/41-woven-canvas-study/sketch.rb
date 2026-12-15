# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 4101
LOOP_SECONDS = 6.0

COBALT   = "#2E5283"
OCHRE    = "#DDA13B"
SIENNA   = "#B94E35"
SAGE     = "#5B7A5E"
UMBER    = "#33261D"

def build_color_fields
  cobalt_arch = Studio::Geometry.arch(136, 184).colored(COBALT).move(right: -48, down: 24)
  sage_block  = Studio::Geometry.pill(116, 152).colored(SAGE).rotate(8).move(right: 68, down: -18)
  ochre_slab  = rect(184, 68).colored(OCHRE).move(right: -24, down: 92)
  sienna_form = Studio::Geometry.arch(92, 118).colored(SIENNA).move(right: 48, down: 68)

  Studio.compose(cobalt_arch, sage_block, ochre_slab, sienna_form)
end

def build_botanical_motion(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  sway = Math.sin(theta)
  drift_x = 12.0 * Math.sin(theta)
  drift_y = 6.0 * Math.cos(theta)

  sun_disc = circle(34).colored(OCHRE).move(right: -76 + drift_x, down: -84 + drift_y)

  stem_pts = [
    [-12, 118],
    [-16 + 3.0 * sway, 58],
    [-6 + 7.5 * sway, -4],
    [10 + 13.0 * sway, -68]
  ]
  stem = Studio::Geometry.world_path(stem_pts, smooth: true).outlined(UMBER, width: 3.4)

  leaf_a = ellipse(34, 15).colored(SAGE).rotate(-34 + 5.0 * sway)
             .move(right: -34 + 5.5 * sway, down: 18)
  leaf_b = ellipse(30, 13).colored(OCHRE).rotate(26 + 6.0 * sway)
             .move(right: 20 + 8.5 * sway, down: -20)
  bud = circle(10).colored(SIENNA).move(right: 10 + 13.0 * sway, down: -68)

  accent_ring = ring(18, 2.2).colored(UMBER).move(right: 78, down: -86 + 4.0 * sway)

  Studio.compose(sun_disc, leaf_a, leaf_b, stem, bud, accent_ring)
end

COLOR_FIELDS = build_color_fields

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: Studio::Effects.canvas(
    fabric: :linen,
    weave: 0.6,
    tooth: 0.5,
    frame: :stretcher,
    aging: 0.2,
    seed: SEED
  )
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(COLOR_FIELDS, build_botanical_motion(t))
  end
end
