# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 5601
LOOP_SECONDS = 6.0

GROUND = "#0A0B12"
WHITE  = "#F5F7FA"
SILVER = "#B8C2D4"
VIOLET = "#B07CFF"
AQUA   = "#5EEAD4"

def build_calibration_grid
  outer = square(312).outlined(SILVER, width: 1.0).opacity(0.65)
  inner = square(286).outlined(WHITE, width: 1.2).opacity(0.85)

  slits = (-120..120).step(24).map do |x|
    h = (x % 48).zero? ? 24.0 : 12.0
    Studio.compose(
      Studio::Geometry.world_path([[x, -143], [x, -143 + h]]).outlined(WHITE, width: 1.1).opacity(0.75),
      Studio::Geometry.world_path([[x, 143 - h], [x, 143]]).outlined(WHITE, width: 1.1).opacity(0.75)
    )
  end

  cross = Studio.compose(
    Studio::Geometry.world_path([[-143, 0], [143, 0]]).outlined(SILVER, width: 0.6).opacity(0.35),
    Studio::Geometry.world_path([[0, -143], [0, 143]]).outlined(SILVER, width: 0.6).opacity(0.35)
  )

  Studio.compose(outer, inner, cross, *slits)
end

def build_prismatic_motion(t)
  tau = Studio::Ease::TAU
  theta = tau * t

  # High-contrast vertical optical bars gliding slowly horizontally across fine 3.6 pitch ribs
  bar_sweep = 48.0 * Math.sin(theta)
  bars = (-3..3).map do |idx|
    x_pos = idx * 30.0 + bar_sweep * (idx.even? ? 1.0 : -0.75)
    bar_h = 156.0 - idx.abs * 18.0
    color = if idx.zero?
              WHITE
            elsif idx.odd?
              AQUA
            else
              SILVER
            end
    rect(4.5, bar_h).colored(color).opacity(0.90).move(right: x_pos)
  end

  # Nested rotating diamond frames crossing ribs at shallow angles
  rot_a = 45.0 + 18.0 * Math.sin(theta)
  rot_b = 45.0 - 18.0 * Math.sin(theta)
  diamonds = Studio.compose(
    square(128).outlined(WHITE, width: 2.2).rotate(rot_a),
    square(94).outlined(VIOLET, width: 1.8).rotate(rot_b),
    square(60).outlined(AQUA, width: 1.6).rotate(rot_a * 0.5)
  )

  # Gliding horizontal chevrons top and bottom
  chev_x = 56.0 * Math.sin(theta)
  top_chev = Studio::Geometry.world_path([[-36, -12], [0, 4], [36, -12]]).outlined(WHITE, width: 2.4)
               .move(right: chev_x, down: -102)
  bot_chev = Studio::Geometry.world_path([[-36, 12], [0, -4], [36, 12]]).outlined(WHITE, width: 2.4)
               .move(right: -chev_x, down: 102)

  core = Studio::Geometry.diamond(12).colored(WHITE)

  Studio.compose(*bars, diamonds, top_chev, bot_chev, core)
end

CALIBRATION_GRID = build_calibration_grid

Studio.sketch(
  preset:        :square,
  on:            GROUND,
  seed:          SEED,
  controls:      false,
  canvas_effect: :prismatic_sheet
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(CALIBRATION_GRID, build_prismatic_motion(t))
  end
end
