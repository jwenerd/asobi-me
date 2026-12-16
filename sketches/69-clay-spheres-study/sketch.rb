# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 6901
LOOP_SECONDS = 4.0

BACKDROP     = "#F6EFE6"
GROUND_BAND  = "#EAE0D2"
SHADOW_COLOR = "#3B2B22"
OUTLINE_INK  = "#2A1E1A"

CLAY_LEFT = Studio::Materials.clay(
  color:           "#C96A4B",
  seed:            101,
  edge_roughness:  0.25,
  boil_fps:        nil,
  grain:           0.50,
  speckle_density: 0.40
)

CLAY_CENTER = Studio::Materials.clay(
  color:           "#D99B38",
  seed:            202,
  edge_roughness:  0.40,
  boil_fps:        6,
  grain:           0.52,
  speckle_density: 0.42
)

CLAY_RIGHT = Studio::Materials.clay(
  color:           "#6F8F72",
  seed:            303,
  edge_roughness:  0.30,
  boil_fps:        6,
  grain:           0.48,
  speckle_density: 0.38
)

SPHERES = [
  { x: -102.0, phase: 0.0,  material: CLAY_LEFT,   stroke: nil },
  { x: 0.0,    phase: 0.33, material: CLAY_CENTER, stroke: nil },
  { x: 102.0,  phase: 0.66, material: CLAY_RIGHT,  stroke: OUTLINE_INK }
].freeze

def render_clay_sphere(stage, spec, t, sec)
  u = (t + spec[:phase]) % 1.0
  # Smooth bounce arc in [0, 1] -> peak height at 0.5, contact squash near 0.0/1.0
  bounce = Math.sin(u * Math::PI)**1.35
  squash_env = Math.exp(-((u < 0.5 ? u : 1.0 - u) * 7.5)**2)
  sx = 1.0 + 0.14 * squash_env - 0.05 * bounce
  sy = 1.0 / sx

  base_y = 38.0
  radius = 40.0
  cy = base_y - radius * sy - 58.0 * bounce

  shadow_w = radius * (0.95 - 0.32 * bounce) * sx
  shadow_op = 0.24 - 0.12 * bounce
  shadow = ellipse(shadow_w, 7.5).colored(SHADOW_COLOR).opacity(shadow_op)
             .move(right: spec[:x], down: base_y + 2.0)

  body = stage.circle(
    cx:           0.0,
    cy:           0.0,
    r:            radius,
    fill:         spec[:material],
    stroke:       spec[:stroke],
    stroke_width: 2.6,
    stroke_mode:  :separate,
    time:         sec
  )
  highlight = ellipse(11.0, 5.5).colored("#FFF7EB").opacity(0.22)
                .rotate(-28).move(left: 13.0, up: 14.0)

  sphere = (body + highlight).scale(width: sx, height: sy).move(right: spec[:x], down: cy)
  Studio.compose(shadow, sphere)
end

Studio.sketch(
  preset:   :square,
  on:       BACKDROP,
  seed:     SEED,
  controls: false
) do |stage|
  ground = rect(stage.width, 132).colored(GROUND_BAND).move(down: stage.half_h - 66.0)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    spheres = SPHERES.map { |spec| render_clay_sphere(stage, spec, t, sec) }
    Studio.compose(ground, *spheres)
  end
end
