# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 4801
LOOP_SECONDS = 6.0

BAR_COLORS = %w[
  #E8E8E8
  #E5D238
  #36D6E5
  #44D458
  #D642C6
  #DF3B3B
  #3B5CE0
].freeze

WHITE = "#F2F4F8"
GRID  = "#5C6878"

def build_test_card_frame
  bar_w = 40.0
  bars = BAR_COLORS.each_with_index.map do |hex, idx|
    x = -120.0 + idx * bar_w
    rect(bar_w - 2.0, 112).colored(hex).opacity(0.88).move(right: x, down: -66)
  end

  sub_bars = [
    rect(54, 24).colored("#2244AA").move(right: -112, down: 8),
    rect(54, 24).colored("#1C1F26").move(right: -56, down: 8),
    rect(54, 24).colored("#CC33AA").move(right: 0, down: 8),
    rect(54, 24).colored("#1C1F26").move(right: 56, down: 8),
    rect(54, 24).colored("#33CCDD").move(right: 112, down: 8)
  ]

  step_wedge = Array.new(7) do |i|
    shade = format("#%02X%02X%02X", 32 + i * 34, 32 + i * 34, 36 + i * 34)
    rect(38, 22).colored(shade).move(right: -114 + i * 38, down: 42)
  end

  bezel = square(312).outlined(WHITE, width: 1.2).opacity(0.65)
  grid_lines = [-120, -60, 0, 60, 120].flat_map do |pos|
    [
      Studio::Geometry.world_path([[-156, pos], [156, pos]]).outlined(GRID, width: 0.55).opacity(0.5),
      Studio::Geometry.world_path([[pos, -156], [pos, 156]]).outlined(GRID, width: 0.55).opacity(0.5)
    ]
  end

  circle_target = Studio.compose(
    ring(56, 1.4).colored(WHITE),
    ring(28, 0.9).colored(WHITE).opacity(0.75),
    Studio::Geometry.world_path([[-64, 0], [64, 0]]).outlined(WHITE, width: 0.9),
    Studio::Geometry.world_path([[0, -64], [0, 64]]).outlined(WHITE, width: 0.9)
  ).move(down: 94)

  Studio.compose(*bars, *sub_bars, *step_wedge, bezel, *grid_lines, circle_target)
end

def build_sync_motion(t)
  tau = Studio::Ease::TAU
  theta = tau * t
  x_sweep = 136.0 * Math.sin(theta)

  sync_bar = rect(6, 14).colored(WHITE).move(right: x_sweep, down: -140)
  sync_ring = Studio.compose(
    ring(12, 1.4).colored("#36D6E5"),
    circle(4).colored(WHITE)
  ).move(right: 36.0 * Math.cos(theta), down: 94.0 + 18.0 * Math.sin(theta * 2.0))

  Studio.compose(sync_bar, sync_ring)
end

TEST_CARD = build_test_card_frame

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :crt_pvm
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(TEST_CARD, build_sync_motion(t))
  end
end
