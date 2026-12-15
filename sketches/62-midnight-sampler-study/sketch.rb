# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 6201
LOOP_SECONDS = 6.0

BUTTER_GOLD = "#F7D560"
CORAL_ROSE  = "#E87A90"
SEAFOAM     = "#7CE0C3"
CREAM_FLOSS = "#F6F1E3"
LILAC       = "#B89CF2"

def build_crescent_moon(cx, cy, r_outer)
  # Explicit crescent polygon so inner cutout remains bare navy Aida cloth
  outer_arc = Studio::Geometry.arc_points(
    r_outer, r_outer,
    center: [cx, cy], start_deg: 56.0, end_deg: 304.0, steps: 28
  )
  inner_arc = Studio::Geometry.arc_points(
    r_outer * 0.72, r_outer * 0.72,
    center: [cx + r_outer * 0.46, cy],
    start_deg: 294.0, end_deg: 66.0, steps: 24
  )
  Studio::Geometry.world_path(outer_arc + inner_arc, closed: true).colored(BUTTER_GOLD)
end

def build_four_point_star(size, color)
  h = Studio::Geometry.star_spike(size, size * 0.48).colored(color)
  v = Studio::Geometry.star_spike(size, size * 0.48).colored(color).rotate(90.0)
  d = Studio::Geometry.star_spike(size, size * 0.48).colored(color).rotate(180.0)
  l = Studio::Geometry.star_spike(size, size * 0.48).colored(color).rotate(270.0)
  Studio.compose(h, v, d, l, circle(size * 0.28).colored(CREAM_FLOSS))
end

def build_celestial_border
  stars = [
    [-124, -124, 18.0, BUTTER_GOLD],
    [124, -124, 18.0, BUTTER_GOLD],
    [-124, 124, 18.0, SEAFOAM],
    [124, 124, 18.0, SEAFOAM],
    [0, -142, 16.0, CREAM_FLOSS],
    [0, 142, 16.0, CORAL_ROSE]
  ].map do |sx, sy, sz, col|
    build_four_point_star(sz, col).move(right: sx, down: sy)
  end

  dots = [[-136, 0], [136, 0], [-68, -142], [68, -142], [-68, 142], [68, 142]].map do |dx, dy|
    circle(5.5).colored(LILAC).move(right: dx, down: dy)
  end

  Studio.compose(*stars, *dots)
end

def build_celestial_moth_scene(t)
  theta = Studio::Ease::TAU * t
  flap = 0.72 + 0.28 * Math.cos(theta)
  hover_y = 6.0 * Math.sin(theta)
  moon_bob = 4.0 * Math.cos(theta)

  moon = build_crescent_moon(0, -76 + moon_bob, 40.0)

  # Twinkling flanking stars
  twinkle_a = 0.8 + 0.25 * Math.sin(theta)
  twinkle_b = 0.8 + 0.25 * Math.cos(theta)
  side_stars = Studio.compose(
    build_four_point_star(16.0 * twinkle_a, SEAFOAM).move(right: -82, down: -68),
    build_four_point_star(16.0 * twinkle_b, CORAL_ROSE).move(right: 82, down: -68),
    build_four_point_star(16.0 * twinkle_b, BUTTER_GOLD).move(right: -96, down: 86),
    build_four_point_star(16.0 * twinkle_a, LILAC).move(right: 96, down: 86)
  )

  # Folk-art lunar moth with flapping mirrored wings
  wings = [-1, 1].map do |dir|
    forewing = Studio::Geometry.world_path(
      [[0, -10], [dir * 86 * flap, -34], [dir * 96 * flap, 8], [dir * 26 * flap, 24]],
      smooth: true, closed: true
    ).colored(SEAFOAM)
    fore_band = ellipse(26 * flap, 13).colored(CORAL_ROSE).rotate(dir * -12)
                  .move(right: dir * 56 * flap, down: -6)
    fore_eye = circle(9 * [flap, 0.75].max).colored(BUTTER_GOLD)
                 .move(right: dir * 64 * flap, down: -10)

    hindwing = Studio::Geometry.world_path(
      [[0, 12], [dir * 66 * flap, 18], [dir * 54 * flap, 68], [dir * 12 * flap, 56]],
      smooth: true, closed: true
    ).colored(LILAC)
    hind_spot = circle(9 * [flap, 0.75].max).colored(CREAM_FLOSS)
                  .move(right: dir * 40 * flap, down: 42)

    Studio.compose(hindwing, hind_spot, forewing, fore_band, fore_eye)
  end

  body = Studio.compose(
    ellipse(13, 38).colored(CREAM_FLOSS).move(down: 18),
    ellipse(9, 14).colored(BUTTER_GOLD).move(down: 18),
    circle(10).colored(CREAM_FLOSS).move(down: -16)
  )
  antennae = [-1, 1].map do |dir|
    Studio::Geometry.world_path(
      [[dir * 4, -24], [dir * 14, -40], [dir * 24, -46]],
      smooth: true
    ).outlined(BUTTER_GOLD, width: 9.0)
  end

  moth = Studio.compose(*wings, body, *antennae).move(down: 34 + hover_y)

  Studio.compose(moon, side_stars, moth)
end

CELESTIAL_BORDER = build_celestial_border

Studio.sketch(
  preset:        :square,
  seed:          SEED,
  controls:      false,
  canvas_effect: :midnight_sampler
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(CELESTIAL_BORDER, build_celestial_moth_scene(t))
  end
end
