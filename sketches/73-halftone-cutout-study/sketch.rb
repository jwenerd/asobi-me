# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 7301
LOOP_SECONDS = 4.0

NEWSPRINT_BG = "#F8F1E5"
INK_DARK     = "#1A1918"

HALFTONE_RED = Studio::Materials.halftone(
  color:          "#E63946",
  bg_color:       "#FFF5E4",
  dot_size:       0.46,
  pitch:          9.0,
  angle:          15.0,
  space:          :world,
  edge_roughness: 0.08,
  seed:           731
)

HALFTONE_NAVY = Studio::Materials.halftone(
  color:          "#1D3557",
  bg_color:       "#F4EDE0",
  dot_size:       0.42,
  pitch:          10.0,
  angle:          45.0,
  space:          :world,
  edge_roughness: 0.08,
  seed:           732
)

HALFTONE_GOLD = Studio::Materials.halftone(
  color:          "#E88D2A",
  bg_color:       "#FFF7E8",
  dot_size:       0.48,
  pitch:          11.0,
  angle:          75.0,
  space:          :world,
  edge_roughness: 0.08,
  seed:           733
)

def star_points(outer_r:, inner_r:, points: 5)
  Array.new(points * 2) do |idx|
    r = idx.even? ? outer_r : inner_r
    ang = idx * Math::PI / points - Math::PI * 0.5
    [Math.cos(ang) * r, Math.sin(ang) * r]
  end
end

def wave_band_points(width: 240.0, height: 48.0, steps: 28)
  top_pts = (0..steps).map do |i|
    u = Float(i) / steps
    x = -width * 0.5 + width * u
    y = -height * 0.5 + Math.sin(u * Math::PI * 2.0) * 16.0
    [x, y]
  end
  bot_pts = (0..steps).reverse_each.map do |i|
    u = Float(i) / steps
    x = -width * 0.5 + width * u
    y = height * 0.5 + Math.sin(u * Math::PI * 2.0) * 16.0
    [x, y]
  end
  top_pts + bot_pts
end

Studio.sketch(
  preset:        :square,
  on:            NEWSPRINT_BG,
  seed:          SEED,
  controls:      false,
  canvas_effect: :paper
) do |stage|
  base_circle = stage.circle(cx: 0.0, cy: 0.0, r: 68.0, fill: HALFTONE_RED, stroke: INK_DARK, stroke_width: 2.2)
  base_star = stage.polygon(
    points:       star_points(outer_r: 72.0, inner_r: 32.0, points: 5),
    fill:         HALFTONE_NAVY,
    stroke:       INK_DARK,
    stroke_width: 2.2
  )
  base_wave = stage.path(
    points:       wave_band_points(width: 250.0, height: 46.0),
    smooth:       true,
    closed:       true,
    fill:         HALFTONE_GOLD,
    stroke:       INK_DARK,
    stroke_width: 2.2
  )

  frame_border = rect(328.0, 328.0).outlined(INK_DARK, width: 1.8).opacity(0.45)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    theta = Studio::Ease::TAU * t

    s_circle = base_circle.move(right: Math.cos(theta) * 58.0, down: Math.sin(theta) * 44.0 - 16.0)
    s_star = base_star.rotate(t * 72.0).move(right: Math.cos(theta + 2.1) * 66.0, down: Math.sin(theta + 2.1) * 54.0)
    s_wave = base_wave.rotate(Math.sin(theta) * 18.0).move(down: 44.0 + Math.cos(theta) * 32.0)

    Studio.compose(s_circle, s_wave, s_star, frame_border)
  end
end
