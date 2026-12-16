# frozen_string_literal: true

require_relative "../../lib/studio"

# 83 — Lavender Cylinder Sway
# Minimalist 3x3 grid of anchored pale-lavender circles over three stepped,
# tapered lavender under-discs swaying in unison along an 8.0s figure-8 loop.

module LavenderCylinderSway
  CANVAS_SIZE   = 360
  LOOP_DURATION = 8.0
  GRID_COLS     = 3
  GRID_ROWS     = 3
  GRID_MARGIN   = 84.0
  CAP_RADIUS    = 27.0
  SWAY_X_STEP   = 6.5
  SWAY_Y_STEP   = 5.2
  PHASE_OFFSET  = Math::PI / 3.0
  TAU           = Studio::Ease::TAU

  # Ordered back-to-front: deepest cylinder slice (depth 3) up to anchored top cap (depth 0).
  LAYERS = [
    { depth: 3, radius: CAP_RADIUS * 0.88, color: "#5f4b8b" },
    { depth: 2, radius: CAP_RADIUS * 0.92, color: "#957ec9" },
    { depth: 1, radius: CAP_RADIUS * 0.96, color: "#c5b4e8" },
    { depth: 0, radius: CAP_RADIUS * 1.00, color: "#ece6f8" }
  ].freeze

  module_function

  def sway_step(u)
    theta = (TAU * u) + PHASE_OFFSET
    [SWAY_X_STEP * Math.sin(theta), SWAY_Y_STEP * Math.sin(2.0 * theta)]
  end

  def render_layer(points, layer, dx_step, dy_step)
    depth = layer[:depth]
    ox = dx_step * depth
    oy = dy_step * depth
    disc = Asobi.circle(layer[:radius]).colored(layer[:color])

    Studio.compose(*points.map { |pt| disc.move(right: pt.x + ox, down: pt.y + oy) })
  end

  def render_frame(points, u)
    dx_step, dy_step = sway_step(u)
    Studio.compose(*LAYERS.map { |layer| render_layer(points, layer, dx_step, dy_step) })
  end
end

Studio.sketch(
  preset: :square,
  paper:  [LavenderCylinderSway::CANVAS_SIZE, LavenderCylinderSway::CANVAS_SIZE],
  on:     Studio::Palettes.bg(:ink),
  grain:  false
) do |stage|
  points = stage.grid(
    cols:     LavenderCylinderSway::GRID_COLS,
    rows:     LavenderCylinderSway::GRID_ROWS,
    margin_x: LavenderCylinderSway::GRID_MARGIN,
    margin_y: LavenderCylinderSway::GRID_MARGIN
  )

  Asobi.nothing.animate(every: LavenderCylinderSway::LOOP_DURATION) do |_picture, u|
    LavenderCylinderSway.render_frame(points, u)
  end
end
