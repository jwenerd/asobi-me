# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 6101
LOOP_SECONDS = 6.0

WILLIAMS_BLUE = "#2C4F7C"
CRANBERRY     = "#A93A52"
SAGE_THREAD   = "#537A5A"
ANTIQUE_GOLD  = "#D4A238"
DEEP_NAVY     = "#1D2C42"

def build_quilt_border
  outer_frame = square(304).outlined(WILLIAMS_BLUE, width: 7.0)
  inner_frame = square(274).outlined(ANTIQUE_GOLD, width: 6.0)

  corner_rosettes = [[-132, -132], [132, -132], [-132, 132], [132, 132]].map do |cx, cy|
    Studio.compose(
      circle(16).colored(CRANBERRY),
      Studio::Geometry.diamond(11).colored(ANTIQUE_GOLD),
      circle(5).colored(DEEP_NAVY)
    ).move(right: cx, down: cy)
  end

  edge_scallops = [-76, 0, 76].flat_map do |pos|
    c = pos.zero? ? CRANBERRY : SAGE_THREAD
    [
      Studio::Geometry.diamond(10).colored(c).move(right: pos, down: -138),
      Studio::Geometry.diamond(10).colored(c).move(right: pos, down: 138),
      Studio::Geometry.diamond(10).colored(c).move(right: -138, down: pos),
      Studio::Geometry.diamond(10).colored(c).move(right: 138, down: pos)
    ]
  end

  Studio.compose(outer_frame, inner_frame, *corner_rosettes, *edge_scallops)
end

def build_compass_medallion(t)
  theta = Studio::Ease::TAU * t
  spin_slow = 45.0 * Math.sin(theta)
  spin_fast = -360.0 * t * 0.25
  pulse = 1.0 + 0.06 * Math.sin(theta)

  # Outer stepped octagon / diamond frame
  frame_a = square(164.0 * pulse).outlined(SAGE_THREAD, width: 7.0).rotate(45.0)
  frame_b = square(152.0 * pulse).outlined(WILLIAMS_BLUE, width: 6.5)

  # Counter-rotating 8-point cardinal compass star
  cardinal_spikes = Array.new(8) do |i|
    deg = i * 45.0 + spin_slow * 0.5
    len = i.even? ? 94.0 : 66.0
    thick = i.even? ? 20.0 : 14.0
    color = i.even? ? WILLIAMS_BLUE : CRANBERRY
    Studio::Geometry.star_spike(len, thick).colored(color).rotate(deg)
  end

  # Inner counter-rotating gold star
  inner_spikes = Array.new(8) do |i|
    deg = i * 45.0 + spin_fast
    len = i.even? ? 50.0 : 34.0
    thick = i.even? ? 13.0 : 9.0
    color = i.even? ? ANTIQUE_GOLD : SAGE_THREAD
    Studio::Geometry.star_spike(len, thick).colored(color).rotate(deg)
  end

  # Orbiting medallion pips
  pips = Array.new(8) do |i|
    deg = i * 45.0 + 22.5 - spin_slow * 0.4
    pt = Studio::Geometry.polar_point(96.0, deg)
    color = i.even? ? ANTIQUE_GOLD : CRANBERRY
    circle(7.0).colored(color).move(right: pt[0], down: pt[1])
  end

  center_seal = Studio.compose(
    circle(20).colored(DEEP_NAVY),
    ring(16, 6.0).colored(ANTIQUE_GOLD),
    Studio::Geometry.diamond(9).colored(CRANBERRY)
  )

  Studio.compose(frame_a, frame_b, *cardinal_spikes, *inner_spikes, *pips, center_seal)
end

QUILT_BORDER = build_quilt_border

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :fine_needlepoint
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(QUILT_BORDER, build_compass_medallion(t))
  end
end
