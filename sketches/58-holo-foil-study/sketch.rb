# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 5801
LOOP_SECONDS = 6.0

SILVER = "#F4F7FF"
MINT   = "#72F5D8"
VIOLET = "#C68BFF"
GOLD   = "#FFE07A"
STEEL  = "#566382"

def build_foil_backdrop
  outer_ring = ring(144, 1.2).colored(STEEL).opacity(0.6)
  mid_ring = ring(126, 0.9).colored(SILVER).opacity(0.45)

  ticks = Array.new(32) do |i|
    deg = i * (360.0 / 32.0)
    r0 = (i % 4).zero? ? 126.0 : 134.0
    p0 = Studio::Geometry.polar_point(r0, deg)
    p1 = Studio::Geometry.polar_point(144.0, deg)
    Studio::Geometry.world_path([p0, p1]).outlined(SILVER, width: (i % 4).zero? ? 1.2 : 0.7).opacity(0.65)
  end

  Studio.compose(outer_ring, mid_ring, *ticks)
end

def build_holo_medallion(t)
  tau = Studio::Ease::TAU
  theta = tau * t

  # Slow-breathing concentric holographic rings
  breath = 1.0 + 0.08 * Math.sin(theta)
  rings = Studio.compose(
    ring(96.0 * breath, 1.8).colored(MINT).opacity(0.85),
    ring(72.0 / breath, 1.5).colored(VIOLET).opacity(0.85),
    ring(46.0 * breath, 1.4).colored(GOLD).opacity(0.90)
  )

  # Crystalline 16-spike radial starburst rotating slowly
  starburst_spikes = Array.new(16) do |i|
    deg = i * 22.5 + 360.0 * t * 0.25
    len = i.even? ? 106.0 : 68.0
    thick = i.even? ? 7.0 : 4.5
    color = i.even? ? SILVER : MINT
    Studio::Geometry.star_spike(len, thick).colored(color).opacity(0.82).rotate(deg)
  end

  # Faceted polygonal shards counter-rotating inside the medallion
  shard_rot = -360.0 * t * 0.5
  shards = Array.new(6) do |i|
    deg = i * 60.0 + shard_rot
    pt = Studio::Geometry.polar_point(62.0, deg)
    color = [SILVER, GOLD, VIOLET][i % 3]
    Studio::Geometry.diamond(11).outlined(color, width: 1.8).rotate(deg).move(right: pt[0], down: pt[1])
  end

  # High-contrast faceted prism core
  core_shift = 10.0 * Math.sin(theta)
  core = Studio.compose(
    polygon(6, 26).outlined(SILVER, width: 2.2),
    polygon(6, 18).colored(VIOLET).opacity(0.85),
    Studio::Geometry.diamond(10).colored(GOLD),
    circle(4.5).colored(SILVER)
  ).rotate(360.0 * t * 0.5).move(right: core_shift)

  Studio.compose(rings, *starburst_spikes, *shards, core)
end

FOIL_BACKDROP = build_foil_backdrop

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :holo_foil
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(FOIL_BACKDROP, build_holo_medallion(t))
  end
end
