# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 1943
LOOP_SECONDS = 8.0

# Earthy cabin-morning risograph ink palette (matching 104-ceramic-coffee-mug)
INK_PAPER       = "#EFE7D6"
INK_CREAM       = "#F6F0E2"
INK_GREEN       = "#214E3D"
INK_GREEN_DEEP  = "#16362A"
INK_GREEN_SOFT  = "#3F6F5B"
INK_SIENNA      = "#B9522B"
INK_SIENNA_DEEP = "#8A3416"
INK_SIENNA_SOFT = "#D47A53"
INK_ESPRESSO    = "#2C241E"

POT_CX    = -4.0
POT_TOP_Y = 24.0
POT_BOT_Y = 128.0
TABLE_Y   = 82.0

# Precomputed halftone materials (Risograph screen-tone shading)
TABLE_HALFTONE = Studio::Materials.halftone(
  color:          INK_SIENNA_SOFT,
  bg_color:       "#E8DAC3",
  dot_size:       0.36,
  pitch:          6.5,
  angle:          22.5,
  edge_roughness: 0.0
)

SHADOW_HALFTONE = Studio::Materials.halftone(
  color:          INK_GREEN_DEEP,
  bg_color:       "#DFCEB3",
  dot_size:       0.42,
  pitch:          5.2,
  angle:          -18.0,
  edge_roughness: 0.0
)

POT_SHADE_HALFTONE = Studio::Materials.halftone(
  color:          INK_GREEN_DEEP,
  bg_color:       INK_GREEN,
  dot_size:       0.46,
  pitch:          4.5,
  angle:          32.0,
  edge_roughness: 0.0
)

BEAM_HALFTONE = Studio::Materials.halftone(
  color:          INK_CREAM,
  bg_color:       INK_PAPER,
  dot_size:       0.40,
  pitch:          7.0,
  angle:          15.0,
  edge_roughness: 0.0
)

def build_poster_frame
  border = rect(248, 458).outlined(INK_GREEN, width: 1.5).opacity(0.65)
  inner_line = rect(242, 452).outlined(INK_SIENNA, width: 0.6).opacity(0.45)

  ticks = [[-124, -229], [124, -229], [-124, 229], [124, 229]].map do |cx, cy|
    Studio.compose(
      line(8).rotate(90).outlined(INK_GREEN_DEEP, width: 0.8).move(right: cx, down: cy),
      line(8).outlined(INK_GREEN_DEEP, width: 0.8).move(right: cx, down: cy)
    ).opacity(0.55)
  end

  swatches = [
    square(6).colored(INK_GREEN).move(right: -110, down: 215),
    square(6).colored(INK_SIENNA).move(right: -101, down: 215),
    square(6).colored(INK_ESPRESSO).move(right: -92, down: 215)
  ]

  Studio.compose(border, inner_line, *ticks, *swatches)
end

def build_table_and_background
  table_h = 232.0 - TABLE_Y
  table_cy = TABLE_Y + table_h / 2.0

  wall_wash = rect(248, TABLE_Y + 230.0).colored(INK_PAPER)
                .move(down: (-230.0 + TABLE_Y) / 2.0)

  table_slab = rect(248, table_h).with_material(TABLE_HALFTONE)
                 .move(down: table_cy)

  table_edge = line(248).outlined(INK_GREEN, width: 2.0).move(down: TABLE_Y)
  table_lip = rect(248, 5).colored(INK_SIENNA).opacity(0.55).move(down: TABLE_Y + 2.5)
  wainscot = line(248).outlined(INK_SIENNA, width: 0.9).opacity(0.35).move(down: TABLE_Y - 12.0)

  Studio.compose(wall_wash, table_slab, table_lip, table_edge, wainscot)
end

def build_window_light(t)
  theta = Studio::Ease::TAU * t
  drift_x = 4.5 * Math.sin(theta)
  drift_y = 2.0 * Math.cos(theta)
  pulse_op = 0.24 + 0.04 * Math.sin(theta)

  pane_a = Studio::Geometry.world_path(
    [[-124, -185], [-20, -228], [124, 24], [124, 96], [-124, -84]],
    closed: true
  )
  pane_b = Studio::Geometry.world_path(
    [[-124, -64], [124, 118], [124, 196], [-124, 26]],
    closed: true
  )

  beam_a = pane_a.with_material(BEAM_HALFTONE, opacity: pulse_op + 0.10)
             .move(right: drift_x, down: drift_y)
  beam_b = pane_b.with_material(BEAM_HALFTONE, opacity: pulse_op)
             .move(right: drift_x * 0.7, down: drift_y * 0.7)

  Studio.compose(beam_a, beam_b)
end

def build_cast_shadow(t)
  theta = Studio::Ease::TAU * t
  stretch = 2.8 * Math.sin(theta)

  # Keep cast shadow strictly inside the poster border even with riso misregistration
  shadow_pts = [
    [POT_CX - 62, 136],
    [POT_CX + 66, 128],
    [108, 162 + stretch],
    [108, 198 + stretch],
    [POT_CX + 18, 178 + stretch * 0.5],
    [POT_CX - 54, 152]
  ]
  long_shadow = Studio::Geometry.world_path(shadow_pts, smooth: true, closed: true)
                  .with_material(SHADOW_HALFTONE, opacity: 0.56)

  # Subtle dappled fern-tip shadow suggestion extending softly on the lower-right table
  dapple_a = ellipse(42, 14).colored(INK_GREEN_DEEP).opacity(0.14)
               .rotate(18).move(right: 68 + stretch, down: 158)
  dapple_b = ellipse(30, 10).colored(INK_GREEN_DEEP).opacity(0.11)
               .rotate(26).move(right: 82 + stretch * 0.7, down: 174)

  # Crisp contact shadow directly under saucer (ellipse takes diameter [w, h])
  contact = ellipse(148, 28).colored(INK_GREEN_DEEP).opacity(0.26)
              .move(right: POT_CX + 5, down: 144)

  Studio.compose(long_shadow, dapple_a, dapple_b, contact)
end

def build_saucer
  outer = ellipse(156, 42).colored(INK_CREAM)
            .outlined(INK_GREEN_DEEP, width: 1.9)
            .move(right: POT_CX + 2, down: 134)

  under_lip = Studio::Geometry.world_path(
    Studio::Geometry.arc_points(77, 20.5, center: [POT_CX + 2, 136], start_deg: 10, end_deg: 170, steps: 32)
  ).outlined(INK_SIENNA, width: 4.0).opacity(0.78)

  rim_stripe = ellipse(134, 34).outlined(INK_GREEN, width: 1.6)
                 .opacity(0.80).move(right: POT_CX + 2, down: 133)

  well = ellipse(96, 24).colored(INK_PAPER)
           .outlined(INK_SIENNA_SOFT, width: 1.1)
           .opacity(0.88).move(right: POT_CX + 2, down: 132)

  well_shade = ellipse(86, 21).colored(INK_GREEN_DEEP)
                 .opacity(0.28).move(right: POT_CX + 3, down: 133)

  foot_ao_pts = Studio::Geometry.arc_points(
    42, 11.2, center: [POT_CX + 1, 132.5], start_deg: 12, end_deg: 168, steps: 26
  )
  foot_ao = Studio::Geometry.world_path(foot_ao_pts, smooth: true)
              .outlined(INK_GREEN_DEEP, width: 3.4).opacity(0.45)

  Studio.compose(outer, under_lip, rim_stripe, well, well_shade, foot_ao)
end

def build_pot_speckles(rng)
  dots = []
  36.times do
    sx = POT_CX + rng.rand(-52.0..52.0)
    sy = rng.rand(42.0..73.0)
    next if (sx - POT_CX).abs > 50.0

    r = rng.rand(0.9..2.0)
    color = rng.rand < 0.55 ? INK_SIENNA_DEEP : INK_GREEN_DEEP
    op = rng.rand(0.40..0.76)
    dots << circle(r).colored(color).opacity(op).move(right: sx, down: sy)
  end
  dots
end

def build_pot_body(rng)
  base_top_y = POT_BOT_Y - 5.0
  foot_bot_y = POT_BOT_Y + 3.0
  base_arc = Studio::Geometry.arc_points(
    42.0, 11.2, center: [POT_CX, base_top_y], start_deg: 0, end_deg: 180, steps: 22
  )
  foot_bot_arc = Studio::Geometry.arc_points(
    39.0, 10.6, center: [POT_CX, foot_bot_y], start_deg: 0, end_deg: 180, steps: 22
  )
  foot_top_arc = Studio::Geometry.arc_points(
    41.5, 11.2, center: [POT_CX, base_top_y], start_deg: 180, end_deg: 0, steps: 22
  )

  # Smooth cubic-bezier lower belly transitions matching 104-ceramic-coffee-mug
  left_curve = (0..10).map do |i|
    Studio::Geometry.cubic_point(
      [POT_CX - 57.0, 82.0],
      [POT_CX - 56.0, 102.0],
      [POT_CX - 50.0, 117.0],
      [POT_CX - 42.0, base_top_y],
      Float(i) / 10.0
    )
  end
  right_curve = (0..10).map do |i|
    Studio::Geometry.cubic_point(
      [POT_CX + 42.0, base_top_y],
      [POT_CX + 50.0, 117.0],
      [POT_CX + 56.0, 102.0],
      [POT_CX + 57.0, 82.0],
      Float(i) / 10.0
    )
  end

  body_pts = [
    [POT_CX - 57, POT_TOP_Y],
    *left_curve,
    *base_arc.reverse,
    *right_curve,
    [POT_CX + 57, POT_TOP_Y]
  ]
  body_shape = Studio::Geometry.world_path(body_pts, smooth: false, closed: true)
                 .colored(INK_CREAM)

  dip_pts = [
    [POT_CX - 57, 73],
    [POT_CX - 28, 79],
    [POT_CX, 77],
    [POT_CX + 28, 80],
    [POT_CX + 57, 73]
  ]
  green_dip_pts = [
    *dip_pts,
    *right_curve.reverse,
    *base_arc,
    *left_curve.reverse
  ]
  green_dip = Studio::Geometry.world_path(green_dip_pts, smooth: false, closed: true)
                .colored(INK_GREEN)

  dip_edge = Studio::Geometry.world_path(dip_pts, smooth: true)
               .outlined(INK_SIENNA, width: 2.8).opacity(0.84)

  shade_base_arc = Studio::Geometry.arc_points(
    41.5, 11.0, center: [POT_CX, base_top_y - 0.5], start_deg: 0, end_deg: 76, steps: 14
  )
  shade_pts = [
    [POT_CX + 18, 79],
    [POT_CX + 56, 73],
    *right_curve[1..].reverse.map { |px, py| [px - 0.8, py] },
    *shade_base_arc,
    [POT_CX + 19, 104]
  ]
  glaze_shade = Studio::Geometry.world_path(shade_pts, smooth: false, closed: true)
                  .with_material(POT_SHADE_HALFTONE, opacity: 0.85)

  foot_pts = [*foot_top_arc, *foot_bot_arc]
  foot_ring = Studio::Geometry.world_path(foot_pts, smooth: false, closed: true)
                .colored(INK_SIENNA).outlined(INK_GREEN_DEEP, width: 1.6)

  ribs = [90, 100, 110].map do |ry|
    curve = Studio::Geometry.arc_points(51, 9.5, center: [POT_CX, ry], start_deg: 18, end_deg: 162, steps: 20)
    Studio::Geometry.world_path(curve, smooth: true)
      .outlined(INK_GREEN_SOFT, width: 0.9).opacity(0.55)
  end

  hl_top = Studio::Geometry.world_path(
    [[POT_CX - 42, 46], [POT_CX - 43, 62], [POT_CX - 42, 70]],
    smooth: true
  ).outlined(INK_CREAM, width: 4.5).opacity(0.84)
  hl_bot = Studio::Geometry.world_path(
    [[POT_CX - 40, 86], [POT_CX - 38, 100], [POT_CX - 34, 112]],
    smooth: true
  ).outlined(INK_CREAM, width: 3.6).opacity(0.62)

  outline = Studio::Geometry.world_path(body_pts, smooth: false)
              .outlined(INK_GREEN_DEEP, width: 2.0)

  speckles = build_pot_speckles(rng)

  Studio.compose(foot_ring, body_shape, green_dip, glaze_shade, dip_edge, *ribs, *speckles, hl_top, hl_bot, outline)
end

def build_pot_rim_and_soil(rng)
  # Wide three-quarter stoneware rim (ellipse takes diameter [w, h])
  rim_outer = ellipse(116, 32).colored(INK_CREAM)
                .outlined(INK_GREEN_DEEP, width: 2.0)
                .move(right: POT_CX, down: POT_TOP_Y + 1)

  rim_inner = ellipse(102, 25).colored(INK_SIENNA_SOFT)
                .outlined(INK_SIENNA_DEEP, width: 1.2)
                .move(right: POT_CX, down: POT_TOP_Y + 1.5)

  soil = ellipse(96, 21).colored(INK_ESPRESSO)
           .move(right: POT_CX, down: POT_TOP_Y + 2.8)

  # Subtle organic potting soil pebbles / vermiculite flecks
  pebbles = Array.new(14) do
    ang = rng.rand(0.0..Studio::Ease::TAU)
    dist = Math.sqrt(rng.rand(0.0..0.78))
    px = POT_CX + Math.cos(ang) * 42.0 * dist
    py = POT_TOP_Y + 3.0 + Math.sin(ang) * 8.2 * dist
    color = rng.rand < 0.65 ? INK_SIENNA_SOFT : INK_CREAM
    circle(rng.rand(0.9..1.9)).colored(color).opacity(rng.rand(0.35..0.68))
      .move(right: px, down: py)
  end

  Studio.compose(rim_outer, rim_inner, soil, *pebbles)
end

def leaflet_shape(origin:, angle_deg:, length:, width:, color:, opacity:)
  tip = Studio::Geometry.polar_point(length, angle_deg, origin:)
  mid = Studio::Geometry.polar_point(length * 0.48, angle_deg, origin:)
  perp_a = Studio::Geometry.polar_point(width * 0.52, angle_deg - 90.0, origin: mid)
  perp_b = Studio::Geometry.polar_point(width * 0.52, angle_deg + 90.0, origin: mid)

  pts = [origin, perp_a, tip, perp_b]
  Studio::Geometry.world_path(pts, smooth: true, closed: true)
    .colored(color).opacity(opacity)
end

def build_fern_frond(spec, t)
  theta = Studio::Ease::TAU * t + spec[:phase]
  sway_tip = Math.sin(theta) * spec[:sway_amp]
  sway_mid = Math.sin(theta - 0.55) * spec[:sway_amp] * 0.45
  lift = Math.cos(theta * 2.0) * 2.2

  p0 = spec[:p0]
  p1 = [spec[:p1][0] + sway_mid * 0.5, spec[:p1][1]]
  p2 = [spec[:p2][0] + sway_mid, spec[:p2][1] + lift * 0.5]
  p3 = [spec[:p3][0] + sway_tip, spec[:p3][1] + lift]

  # Smooth arching rachis stem
  spine = (0..18).map { |i| Studio::Geometry.cubic_point(p0, p1, p2, p3, Float(i) / 18.0) }
  stem = Studio::Geometry.world_path(spine, smooth: true)
           .outlined(spec[:stem_color], width: spec[:stem_w]).opacity(spec[:opacity])

  # Paired Boston-style pinnae leaflets tapering gracefully toward the tip
  leaflets = []
  pairs = spec[:pairs]
  pairs.times do |idx|
    u = 0.14 + 0.80 * (Float(idx) / [pairs - 1, 1].max)
    pt = Studio::Geometry.cubic_point(p0, p1, p2, p3, u)
    tx, ty = Studio::Geometry.cubic_tangent(p0, p1, p2, p3, u)
    tan_deg = Math.atan2(ty, tx) * 180.0 / Math::PI

    # Natural lance-shaped fern envelope: fullest near lower-middle, tapering to tiny tip
    env = Math.sin(((u - 0.08) / 0.90).clamp(0.0, 1.0) * Math::PI)**0.72
    len = spec[:leaf_len] * (0.34 + 0.66 * env)
    wid = spec[:leaf_w] * (0.42 + 0.58 * env)

    # Alternate leaflet slight forward sweep toward the frond tip
    sweep = 62.0 - 16.0 * u
    leaflets << leaflet_shape(
      origin: pt, angle_deg: tan_deg - sweep, length: len, width: wid,
      color: spec[:leaf_color], opacity: spec[:opacity]
    )
    leaflets << leaflet_shape(
      origin: pt, angle_deg: tan_deg + sweep, length: len, width: wid,
      color: spec[:leaf_color_alt], opacity: spec[:opacity]
    )
  end

  # Delicate terminal tip leaflet aligned with the stem end
  tx, ty = Studio::Geometry.cubic_tangent(p0, p1, p2, p3, 0.98)
  tip_deg = Math.atan2(ty, tx) * 180.0 / Math::PI
  leaflets << leaflet_shape(
    origin: p3, angle_deg: tip_deg, length: spec[:leaf_len] * 0.34, width: spec[:leaf_w] * 0.44,
    color: spec[:leaf_color], opacity: spec[:opacity]
  )

  Studio.compose(stem, *leaflets)
end

def fern_specs
  back = [
    {
      p0: [POT_CX - 14, POT_TOP_Y + 4], p1: [POT_CX - 28, -42], p2: [-68, -118], p3: [-96, -86],
      pairs: 12, leaf_len: 21.0, leaf_w: 6.4, stem_w: 1.5,
      stem_color: INK_GREEN_SOFT, leaf_color: INK_GREEN_SOFT, leaf_color_alt: INK_SIENNA_SOFT,
      opacity: 0.76, sway_amp: 7.5, phase: 0.8
    },
    {
      p0: [POT_CX + 10, POT_TOP_Y + 4], p1: [POT_CX + 26, -54], p2: [66, -138], p3: [98, -108],
      pairs: 13, leaf_len: 22.0, leaf_w: 6.5, stem_w: 1.5,
      stem_color: INK_GREEN_SOFT, leaf_color: INK_SIENNA, leaf_color_alt: INK_SIENNA_SOFT,
      opacity: 0.68, sway_amp: 8.5, phase: 2.3
    },
    {
      p0: [POT_CX - 4, POT_TOP_Y + 4], p1: [POT_CX - 10, -78], p2: [-16, -162], p3: [24, -184],
      pairs: 14, leaf_len: 22.0, leaf_w: 6.6, stem_w: 1.6,
      stem_color: INK_GREEN_SOFT, leaf_color: INK_GREEN_SOFT, leaf_color_alt: INK_GREEN,
      opacity: 0.78, sway_amp: 9.0, phase: 4.1
    }
  ]

  front = [
    {
      p0: [POT_CX - 8, POT_TOP_Y + 5], p1: [POT_CX - 22, -62], p2: [-44, -142], p3: [-82, -164],
      pairs: 14, leaf_len: 23.0, leaf_w: 6.8, stem_w: 1.9,
      stem_color: INK_GREEN_DEEP, leaf_color: INK_GREEN, leaf_color_alt: INK_GREEN_DEEP,
      opacity: 0.94, sway_amp: 8.0, phase: 0.0
    },
    {
      p0: [POT_CX + 2, POT_TOP_Y + 5], p1: [POT_CX - 6, -68], p2: [22, -148], p3: [62, -168],
      pairs: 14, leaf_len: 23.0, leaf_w: 6.8, stem_w: 1.9,
      stem_color: INK_GREEN_DEEP, leaf_color: INK_GREEN, leaf_color_alt: INK_GREEN_SOFT,
      opacity: 0.95, sway_amp: 8.8, phase: 1.6
    },
    {
      p0: [POT_CX - 20, POT_TOP_Y + 5], p1: [-48, -12], p2: [-82, -32], p3: [-104, -10],
      pairs: 10, leaf_len: 19.0, leaf_w: 6.0, stem_w: 1.7,
      stem_color: INK_GREEN_DEEP, leaf_color: INK_GREEN, leaf_color_alt: INK_GREEN_DEEP,
      opacity: 0.92, sway_amp: 6.2, phase: 3.1
    },
    {
      p0: [POT_CX + 18, POT_TOP_Y + 5], p1: [44, -18], p2: [80, -34], p3: [104, -12],
      pairs: 10, leaf_len: 19.0, leaf_w: 6.0, stem_w: 1.7,
      stem_color: INK_GREEN_DEEP, leaf_color: INK_GREEN, leaf_color_alt: INK_SIENNA,
      opacity: 0.90, sway_amp: 6.8, phase: 4.9
    }
  ]

  [back, front]
end

def build_dust_spec(rng)
  colors = [INK_CREAM, INK_SIENNA_SOFT, INK_GREEN_SOFT]
  Array.new(10) do |i|
    u = Float(i) / 9.0
    beam_x = -88.0 + u * 155.0
    beam_y = -155.0 + u * 125.0
    {
      x:     beam_x + rng.rand(-22.0..22.0),
      y:     beam_y + rng.rand(-28.0..28.0),
      rx:    rng.rand(3.5..9.0),
      ry:    rng.rand(2.5..7.0),
      r:     rng.rand(1.3..2.5),
      phase: u * Studio::Ease::TAU,
      op:    rng.rand(0.48..0.78),
      color: colors[i % colors.length]
    }
  end
end

def build_dust_motes(motes, t)
  theta = Studio::Ease::TAU * t
  items = motes.map do |mote|
    mx = mote[:x] + mote[:rx] * Math.sin(theta + mote[:phase])
    my = mote[:y] + mote[:ry] * Math.cos(theta + mote[:phase])
    op = mote[:op] * (0.65 + 0.35 * Math.sin(theta * 2.0 + mote[:phase]))
    circle(mote[:r]).colored(mote[:color]).opacity(op).move(right: mx, down: my)
  end
  Studio.compose(*items)
end

Studio.sketch(
  preset:        :reel,
  seed:          SEED,
  controls:      false,
  canvas_effect: Studio::Effects.risograph(
    misregistration: 0.45,
    grain:           0.65,
    ink_bleed:       0.30,
    stock:           :newsprint,
    paper_aging:     0.26,
    boil:            3
  )
) do |_stage|
  rng = ::Random.new(SEED)
  table_bg = build_table_and_background
  poster_frame = build_poster_frame
  saucer = build_saucer
  pot_body = build_pot_body(rng)
  rim_and_soil = build_pot_rim_and_soil(rng)
  back_specs, front_specs = fern_specs
  dust_spec = build_dust_spec(rng)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    back_fronds = back_specs.map { |spec| build_fern_frond(spec, t) }
    front_fronds = front_specs.map { |spec| build_fern_frond(spec, t) }

    Studio.compose(
      table_bg,
      build_window_light(t),
      build_cast_shadow(t),
      saucer,
      *back_fronds,
      pot_body,
      rim_and_soil,
      *front_fronds,
      build_dust_motes(dust_spec, t),
      poster_frame
    )
  end
end
