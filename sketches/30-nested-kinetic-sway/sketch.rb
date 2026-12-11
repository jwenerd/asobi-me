# frozen_string_literal: true

require_relative "../../lib/studio"

# 30 — Nested Kinetic Sway
# Swiss-modernist kinetic study of nested squares gliding in phase-offset
# counter-sway and continuous drift around a stationary cobalt pivot
# (360x360 1:1, 24.0s seamless loop).

module NestedKineticSway
  PAPER_GROUND = "#F6F6F0"
  PLATE_FILL   = "#FFFFFF"
  OUTER_INK    = "#111111"
  ANCHOR_INK   = "#1C1C1C"
  COBALT       = "#204ED8"
  VERMILION    = "#D03B24"

  CANVAS_SIZE   = 360
  LOOP_DURATION = 24.0
  SEED          = 20_261_211
  TAU           = Studio::Ease::TAU

  OUTER_STROKE = 3.5
  INNER_STROKE = 3.0

  OUTER_SIZE  = 292.0
  ANCHOR_SIZE = 224.0
  BLUE_SIZE   = 162.0
  BLACK_SIZE  = 106.0
  RED_SIZE    = 60.0
  PIVOT_R     = 7.5

  module_function

  def static_frames
    plate_fill   = Asobi.square(OUTER_SIZE).colored(PLATE_FILL)
    plate_border = Asobi.square(OUTER_SIZE).outlined(OUTER_INK, width: OUTER_STROKE)

    Studio.compose(plate_fill, plate_border)
  end

  def kinetic_frames(u)
    wave         = Math.sin(TAU * u)
    second_angle = -6.5 * wave
    second_size  = ANCHOR_SIZE * (1.0 + (0.025 * (wave**2)))
    blue_angle   = 14.0 * wave
    black_angle  = -18.0 * Math.sin(2.0 * TAU * u)
    red_angle    = (180.0 * u) + (4.0 * wave)

    second_frame = Asobi.square(second_size).outlined(ANCHOR_INK, width: INNER_STROKE).rotate(second_angle)
    blue_frame   = Asobi.square(BLUE_SIZE).outlined(COBALT, width: INNER_STROKE).rotate(blue_angle)
    black_frame  = Asobi.square(BLACK_SIZE).outlined(ANCHOR_INK, width: INNER_STROKE).rotate(black_angle)
    red_frame    = Asobi.square(RED_SIZE).outlined(VERMILION, width: INNER_STROKE).rotate(red_angle)

    Studio.compose(second_frame, blue_frame, black_frame, red_frame)
  end

  def center_pivot
    Asobi.circle(PIVOT_R).colored(COBALT)
  end

  def render_frame(u)
    Studio.compose(
      static_frames,
      kinetic_frames(u),
      center_pivot
    )
  end

  def build_scene
    Asobi.nothing.animate(every: LOOP_DURATION) do |_picture, u|
      render_frame(u)
    end
  end
end

show NestedKineticSway.build_scene,
     on: NestedKineticSway::PAPER_GROUND,
     paper: [NestedKineticSway::CANVAS_SIZE, NestedKineticSway::CANVAS_SIZE],
     grain: false
