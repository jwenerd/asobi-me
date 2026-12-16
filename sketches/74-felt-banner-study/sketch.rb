# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 7401
LOOP_SECONDS = 5.0

LINEN_BG     = "#F2ECE4"
STRING_COLOR = "#6E5A49"
STITCH_CREAM = "#FAF5EB"

PENNANT_SPECS = [
  { x: -116.0, color: "#4A7C59", fiber: "#6B9E78", seed: 741 },
  { x: -58.0,  color: "#D49B35", fiber: "#E6B95E", seed: 742 },
  { x: 0.0,    color: "#C65D47", fiber: "#DF826D", seed: 743 },
  { x: 58.0,   color: "#C27B86", fiber: "#DB9DA7", seed: 744 },
  { x: 116.0,  color: "#4D6B8A", fiber: "#718FAD", seed: 745 }
].freeze

FELT_CLOUD = Studio::Materials.felt(
  color:          "#F9F6F0",
  fiber_color:    "#DDD4C7",
  fiber_density:  0.42,
  edge_roughness: 0.35,
  seed:           749
)

def string_y_at(x)
  -118.0 + 26.0 * (1.0 - (x / 168.0)**2)
end

def build_pennant(stage, spec, tilt_deg)
  felt = Studio::Materials.felt(
    color:          spec[:color],
    fiber_color:    spec[:fiber],
    fiber_density:  0.55,
    edge_roughness: 0.35,
    seed:           spec[:seed]
  )
  pts = [[-24.0, 0.0], [24.0, 0.0], [0.0, 74.0]]
  # Inner embroidery stitch border slightly inset so dashed thread stays crisp inside fuzzy felt edge
  stitch_pts = [[-19.0, 5.0], [19.0, 5.0], [0.0, 65.0]]

  felt_tri = stage.polygon(
    points:           pts,
    fill:             felt,
    stroke:           STITCH_CREAM,
    stroke_width:     1.0,
    stroke_opacity:   0.35,
    stroke_dasharray: "3 3",
    stroke_mode:      :separate
  )
  stitches = build_dashed_triangle_stitches(stitch_pts, dash: 4.5, gap: 3.5)

  anchor_y = string_y_at(spec[:x])
  (felt_tri + stitches).rotate(tilt_deg).move(right: spec[:x], down: anchor_y)
end

def build_dashed_triangle_stitches(pts, dash: 4.5, gap: 3.5)
  segs = []
  pts.each_with_index do |p0, idx|
    p1 = pts[(idx + 1) % pts.size]
    dx = p1[0] - p0[0]
    dy = p1[1] - p0[1]
    len = Math.hypot(dx, dy)
    ux = dx / len
    uy = dy / len
    pos = 0.0
    while pos < len
      e = [pos + dash, len].min
      s_pt = [p0[0] + ux * pos, p0[1] + uy * pos]
      e_pt = [p0[0] + ux * e, p0[1] + uy * e]
      segs << Studio::Geometry.world_path([s_pt, e_pt]).outlined(STITCH_CREAM, width: 1.4).opacity(0.92)
      pos += dash + gap
    end
  end
  Studio.compose(*segs)
end

def build_felt_cloud(stage, cx, cy, scale_f)
  cloud = stage.with_material(FELT_CLOUD, stroke_mode: :separate) do |g|
    g.circle(cx: -26.0 * scale_f, cy: 6.0 * scale_f,  r: 22.0 * scale_f, stroke: "#CFC5B6", stroke_width: 1.5)
    g.circle(cx: 0.0,             cy: -6.0 * scale_f, r: 28.0 * scale_f, stroke: "#CFC5B6", stroke_width: 1.5)
    g.circle(cx: 28.0 * scale_f,  cy: 6.0 * scale_f,  r: 21.0 * scale_f, stroke: "#CFC5B6", stroke_width: 1.5)
    g.rect(cx: 0.0, cy: 14.0 * scale_f, width: 62.0 * scale_f, height: 26.0 * scale_f, rx: 10.0 * scale_f)
  end
  cloud.move(right: cx, down: cy)
end

Studio.sketch(
  preset:   :square,
  on:       LINEN_BG,
  seed:     SEED,
  controls: false
) do |stage|
  cord_pts = (-14..14).map do |i|
    x = Float(i) * 12.0
    [x, string_y_at(x)]
  end
  cord = Studio::Geometry.world_path(cord_pts, smooth: true).outlined(STRING_COLOR, width: 2.0)

  cloud_left = build_felt_cloud(stage, -78.0, 64.0, 1.0)
  cloud_right = build_felt_cloud(stage, 76.0, 92.0, 0.85)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    theta = Studio::Ease::TAU * t

    pennants = PENNANT_SPECS.each_with_index.map do |spec, idx|
      breeze = Math.sin(theta - idx * 0.72) * 8.5 + Math.sin(theta * 2.0 - idx * 1.1) * 2.2
      build_pennant(stage, spec, breeze)
    end

    c1 = cloud_left.move(right: Math.sin(theta) * 8.0, down: Math.cos(theta) * 5.0)
    c2 = cloud_right.move(left: Math.sin(theta + 1.2) * 7.0, down: Math.sin(theta) * 4.5)

    Studio.compose(c1, c2, cord, *pennants)
  end
end
