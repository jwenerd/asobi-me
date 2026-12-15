# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 5001
LOOP_SECONDS = 6.0

CHARCOAL = "#262320"
SIENNA   = "#B55A38"
CHALK    = "#F2ECE0"
INDIGO   = "#2D3F5E"

def build_pigment_slabs
  indigo_arch = Studio::Geometry.arch(148, 206).colored(INDIGO).move(right: -46, down: 24)
  sienna_slab = Studio::Geometry.pill(122, 168).colored(SIENNA).rotate(-6).move(right: 58, down: -12)
  chalk_block = rect(144, 72).colored(CHALK).move(right: 26, down: 88)
  charcoal_bar = rect(34, 198).colored(CHARCOAL).move(right: -88, down: -14)

  Studio.compose(indigo_arch, sienna_slab, chalk_block, charcoal_bar)
end

def build_abstract_motion(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  dx = 14.0 * Math.sin(theta)
  dy = 8.0 * Math.cos(theta)

  chalk_orb = circle(38).colored(CHALK).move(right: 52 + dx, down: -76 + dy)
  sienna_dot = circle(16).colored(SIENNA).move(right: -52 - dx * 0.7, down: 72 + dy * 0.6)

  orbit_pt = Studio::Geometry.polar_point(86.0, -90.0 + 360.0 * t)
  accent_ring = ring(22, 3.2).colored(CHARCOAL).move(right: orbit_pt[0] * 0.35, down: orbit_pt[1] * 0.35)

  brush_arc_pts = Studio::Geometry.arc_points(68.0, 68.0, start_deg: -140.0 + 18.0 * Math.sin(theta),
                                                          end_deg: -25.0 + 18.0 * Math.sin(theta), steps: 24)
  brush_arc = Studio::Geometry.world_path(brush_arc_pts, smooth: true).outlined(CHARCOAL, width: 4.5)

  Studio.compose(chalk_orb, sienna_dot, accent_ring, brush_arc)
end

SLABS = build_pigment_slabs

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :raw_canvas
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(SLABS, build_abstract_motion(t))
  end
end
