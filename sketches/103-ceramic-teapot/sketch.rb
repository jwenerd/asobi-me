# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 1944
LOOP_SECONDS = 8.0

# Earthy cabin-morning risograph ink palette (matching 104-ceramic-coffee-mug & 102-small-potted-fern)
INK_PAPER       = "#EFE7D6"
INK_CREAM       = "#F6F0E2"
INK_GREEN       = "#214E3D"
INK_GREEN_DEEP  = "#16362A"
INK_GREEN_SOFT  = "#3F6F5B"
INK_SIENNA      = "#B9522B"
INK_SIENNA_DEEP = "#8A3416"
INK_SIENNA_SOFT = "#D47A53"
INK_ESPRESSO    = "#2C241E"

POT_CX     = 4.0
POT_TOP_Y  = 36.0
POT_BOT_Y  = 128.0
TABLE_Y    = 82.0
SPOUT_TIP  = [POT_CX - 90.0, 38.0].freeze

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
  stretch = 2.5 * Math.sin(theta)

  # Keep cast shadow strictly inside the poster border even with riso misregistration
  shadow_pts = [
    [POT_CX - 48, 134],
    [POT_CX + 56, 128],
    [108, 162 + stretch],
    [108, 196 + stretch],
    [POT_CX + 26, 178 + stretch * 0.5],
    [POT_CX - 42, 150]
  ]
  long_shadow = Studio::Geometry.world_path(shadow_pts, smooth: true, closed: true)
                  .with_material(SHADOW_HALFTONE, opacity: 0.56)

  # Crisp ambient-occlusion contact shadow directly under the teapot's raw-clay foot ring
  contact = ellipse(94, 22).colored(INK_GREEN_DEEP).opacity(0.28)
              .move(right: POT_CX + 2, down: 134)

  foot_ao_pts = Studio::Geometry.arc_points(
    41, 11.2, center: [POT_CX + 1, 133.0], start_deg: 10, end_deg: 170, steps: 26
  )
  foot_ao = Studio::Geometry.world_path(foot_ao_pts, smooth: true)
              .outlined(INK_GREEN_DEEP, width: 3.6).opacity(0.48)

  Studio.compose(long_shadow, contact, foot_ao)
end

def build_handle
  # Slightly-above 3/4 ear profile matching 104-ceramic-coffee-mug (100% hollow loop)
  midline = (0..20).map do |i|
    Studio::Geometry.cubic_point(
      [POT_CX + 46.0, 52.0],
      [POT_CX + 98.0, 42.0],
      [POT_CX + 94.0, 92.0],
      [POT_CX + 44.0, 102.0],
      Float(i) / 20.0
    )
  end

  outer_ink = Studio::Geometry.world_path(midline, smooth: true)
                .outlined(INK_GREEN_DEEP, width: 17.5)
  ceramic_body = Studio::Geometry.world_path(midline, smooth: true)
                   .outlined(INK_CREAM, width: 13.8)

  top_flare = Studio::Geometry.world_path(midline[0..6], smooth: true)
                .outlined(INK_GREEN_DEEP, width: 20.0)
  top_flare_core = Studio::Geometry.world_path(midline[0..6], smooth: true)
                     .outlined(INK_CREAM, width: 16.0)

  shade_pts = midline[8..18].map { |px, py| [px - 1.2, py + 2.4] }
  under_warmth = Studio::Geometry.world_path(shade_pts, smooth: true)
                   .outlined(INK_SIENNA, width: 5.2).opacity(0.48)

  hi_pts = midline[1..9].map { |px, py| [px + 0.6, py - 3.8] }
  crest_hi = Studio::Geometry.world_path(hi_pts, smooth: true)
               .outlined(INK_CREAM, width: 3.4).opacity(0.90)

  inner_ao_pts = midline[6..17].map { |px, py| [px - 6.0, py + 2.2] }
  inner_ao = Studio::Geometry.world_path(inner_ao_pts, smooth: true)
               .outlined(INK_GREEN_DEEP, width: 2.0).opacity(0.26)

  Studio.compose(
    top_flare, outer_ink,
    top_flare_core, ceramic_body,
    under_warmth, crest_hi, inner_ao
  )
end

def build_spout
  # Classic curved S-spout emerging from the lower-left belly and flaring up
  midline = (0..22).map do |i|
    Studio::Geometry.cubic_point(
      [POT_CX - 46.0, 96.0],
      [POT_CX - 78.0, 88.0],
      [POT_CX - 74.0, 52.0],
      SPOUT_TIP,
      Float(i) / 22.0
    )
  end

  # Layered thick-root to slimmer-tip strokes for classic stoneware spout taper
  root_ink = Studio::Geometry.world_path(midline[0..9], smooth: true)
               .outlined(INK_GREEN_DEEP, width: 25.0)
  mid_ink = Studio::Geometry.world_path(midline[6..16], smooth: true)
              .outlined(INK_GREEN_DEEP, width: 18.5)
  tip_ink = Studio::Geometry.world_path(midline[13..], smooth: true)
              .outlined(INK_GREEN_DEEP, width: 13.5)

  root_core = Studio::Geometry.world_path(midline[0..9], smooth: true)
                .outlined(INK_GREEN, width: 21.0)
  mid_core = Studio::Geometry.world_path(midline[6..16], smooth: true)
               .outlined(INK_CREAM, width: 14.5)
  tip_core = Studio::Geometry.world_path(midline[13..], smooth: true)
               .outlined(INK_CREAM, width: 9.8)

  # Subtle burnt-sienna glaze break band aligned smoothly with the belly dip at y = 77
  dip_break = Studio::Geometry.world_path(
    [[POT_CX - 70, 76], [POT_CX - 59, 77]],
    smooth: true
  ).outlined(INK_SIENNA, width: 2.8).opacity(0.86)

  # Sunlit cream highlight along the upper outer spout curve
  hi_pts = midline[8..20].map { |px, py| [px - 1.5, py - 2.6] }
  spout_hi = Studio::Geometry.world_path(hi_pts, smooth: true)
               .outlined(INK_CREAM, width: 2.6).opacity(0.82)

  # Warm burnt-sienna shadow underside along the lower spout curve
  shade_pts = midline[2..16].map { |px, py| [px + 2.5, py + 3.0] }
  spout_shade = Studio::Geometry.world_path(shade_pts, smooth: true)
                  .outlined(INK_SIENNA, width: 3.4).opacity(0.45)

  # Flared oval spout mouth opening in 3/4 view with a warm burnt-sienna rim accent
  mouth_lip = ellipse(14.5, 9.2).colored(INK_SIENNA_SOFT)
                .outlined(INK_GREEN_DEEP, width: 1.6)
                .rotate(-34).move(right: SPOUT_TIP[0] - 1.5, down: SPOUT_TIP[1] - 1.5)
  mouth_inner = ellipse(10, 5.5).colored(INK_ESPRESSO)
                  .outlined(INK_SIENNA_DEEP, width: 0.9)
                  .rotate(-34).move(right: SPOUT_TIP[0] - 1.5, down: SPOUT_TIP[1] - 1.6)

  Studio.compose(
    root_ink, mid_ink, tip_ink,
    root_core, mid_core, tip_core,
    dip_break, spout_shade, spout_hi,
    mouth_lip, mouth_inner
  )
end

def build_body_speckles(rng)
  dots = []
  38.times do
    sx = POT_CX + rng.rand(-52.0..52.0)
    sy = rng.rand(42.0..75.0)
    # Keep speckles inside the rounded shoulder dome horizontally
    ratio = (sy - 40.0) / 36.0
    max_half_w = 38.0 + 20.0 * Math.sin(ratio.clamp(0.0, 1.0) * Math::PI * 0.55)
    next if (sx - POT_CX).abs > max_half_w - 4.0

    r = rng.rand(0.9..2.0)
    color = rng.rand < 0.55 ? INK_SIENNA_DEEP : INK_GREEN_DEEP
    op = rng.rand(0.40..0.76)
    dots << circle(r).colored(color).opacity(op).move(right: sx, down: sy)
  end
  dots
end

def build_teapot_body(rng)
  base_top_y = POT_BOT_Y - 5.0
  foot_bot_y = POT_BOT_Y + 3.0
  base_arc = Studio::Geometry.arc_points(
    40.0, 10.6, center: [POT_CX, base_top_y], start_deg: 0, end_deg: 180, steps: 22
  )
  foot_bot_arc = Studio::Geometry.arc_points(
    37.5, 10.0, center: [POT_CX, foot_bot_y], start_deg: 0, end_deg: 180, steps: 22
  )
  foot_top_arc = Studio::Geometry.arc_points(
    39.5, 10.6, center: [POT_CX, base_top_y], start_deg: 180, end_deg: 0, steps: 22
  )

  # Plump classic rounded teapot belly using smooth cubic Bézier side profiles
  left_upper = (0..10).map do |i|
    Studio::Geometry.cubic_point(
      [POT_CX - 36.0, POT_TOP_Y],
      [POT_CX - 54.0, 48.0],
      [POT_CX - 62.0, 68.0],
      [POT_CX - 60.0, 86.0],
      Float(i) / 10.0
    )
  end
  left_lower = (1..10).map do |i|
    Studio::Geometry.cubic_point(
      [POT_CX - 60.0, 86.0],
      [POT_CX - 58.0, 104.0],
      [POT_CX - 50.0, 117.0],
      [POT_CX - 40.0, base_top_y],
      Float(i) / 10.0
    )
  end
  right_lower = (0..10).map do |i|
    Studio::Geometry.cubic_point(
      [POT_CX + 40.0, base_top_y],
      [POT_CX + 50.0, 117.0],
      [POT_CX + 58.0, 104.0],
      [POT_CX + 60.0, 86.0],
      Float(i) / 10.0
    )
  end
  right_upper = (1..10).map do |i|
    Studio::Geometry.cubic_point(
      [POT_CX + 60.0, 86.0],
      [POT_CX + 62.0, 68.0],
      [POT_CX + 54.0, 48.0],
      [POT_CX + 36.0, POT_TOP_Y],
      Float(i) / 10.0
    )
  end

  left_side = [*left_upper, *left_lower]
  right_side = [*right_lower, *right_upper]

  body_pts = [
    *left_side,
    *base_arc.reverse,
    *right_side
  ]
  body_shape = Studio::Geometry.world_path(body_pts, smooth: false, closed: true)
                 .colored(INK_CREAM)

  # Lower dipped forest-green glaze wrapping gently around the plump 3/4 belly
  dip_pts = [
    [POT_CX - 60, 77],
    [POT_CX - 28, 83],
    [POT_CX, 80],
    [POT_CX + 28, 83],
    [POT_CX + 60, 77]
  ]
  green_dip_pts = [
    *dip_pts,
    [POT_CX + 60, 86],
    *right_lower.reverse,
    *base_arc,
    *left_lower.reverse,
    [POT_CX - 60, 86]
  ]
  green_dip = Studio::Geometry.world_path(green_dip_pts, smooth: false, closed: true)
                .colored(INK_GREEN)

  dip_edge = Studio::Geometry.world_path(dip_pts, smooth: true)
               .outlined(INK_SIENNA, width: 2.8).opacity(0.84)

  shade_base_arc = Studio::Geometry.arc_points(
    39.5, 10.4, center: [POT_CX, base_top_y - 0.5], start_deg: 0, end_deg: 76, steps: 14
  )
  shade_pts = [
    [POT_CX + 20, 82],
    [POT_CX + 59, 77],
    [POT_CX + 59, 86],
    *right_lower[1..].reverse.map { |px, py| [px - 0.8, py] },
    *shade_base_arc,
    [POT_CX + 21, 104]
  ]
  glaze_shade = Studio::Geometry.world_path(shade_pts, smooth: false, closed: true)
                  .with_material(POT_SHADE_HALFTONE, opacity: 0.85)

  foot_pts = [*foot_top_arc, *foot_bot_arc]
  foot_ring = Studio::Geometry.world_path(foot_pts, smooth: false, closed: true)
                .colored(INK_SIENNA).outlined(INK_GREEN_DEEP, width: 1.6)

  ribs = [92, 102, 111].map do |ry|
    curve = Studio::Geometry.arc_points(52, 9.5, center: [POT_CX, ry], start_deg: 20, end_deg: 160, steps: 20)
    Studio::Geometry.world_path(curve, smooth: true)
      .outlined(INK_GREEN_SOFT, width: 0.9).opacity(0.55)
  end

  hl_top = Studio::Geometry.world_path(
    [[POT_CX - 34, 49], [POT_CX - 43, 62], [POT_CX - 45, 73]],
    smooth: true
  ).outlined(INK_CREAM, width: 4.5).opacity(0.84)
  hl_bot = Studio::Geometry.world_path(
    [[POT_CX - 46, 88], [POT_CX - 42, 101], [POT_CX - 36, 112]],
    smooth: true
  ).outlined(INK_CREAM, width: 3.6).opacity(0.62)

  outline = Studio::Geometry.world_path(body_pts, smooth: false)
              .outlined(INK_GREEN_DEEP, width: 2.0)

  speckles = build_body_speckles(rng)

  Studio.compose(foot_ring, body_shape, green_dip, glaze_shade, dip_edge, *ribs, *speckles, hl_top, hl_bot, outline)
end

def build_attachments
  # Subtle curved glaze/shadow fillets fusing the handle (right) & spout (left) to the curved 3/4 belly
  handle_top_blend = Studio::Geometry.world_path(
    [[POT_CX + 46, 48], [POT_CX + 54, 52], [POT_CX + 54, 62]],
    smooth: true
  ).outlined(INK_CREAM, width: 3.6).opacity(0.65)
  handle_top_ao = Studio::Geometry.world_path(
    [[POT_CX + 49, 60], [POT_CX + 53, 64], [POT_CX + 56, 62]],
    smooth: true
  ).outlined(INK_GREEN_DEEP, width: 2.4).opacity(0.24)
  handle_bot_ao = Studio::Geometry.world_path(
    [[POT_CX + 48, 105], [POT_CX + 52, 107], [POT_CX + 55, 102]],
    smooth: true
  ).outlined(INK_GREEN_DEEP, width: 2.8).opacity(0.32)

  spout_ao = Studio::Geometry.world_path(
    [[POT_CX - 54, 104], [POT_CX - 49, 108], [POT_CX - 44, 106]],
    smooth: true
  ).outlined(INK_GREEN_DEEP, width: 2.6).opacity(0.28)

  Studio.compose(handle_top_blend, handle_top_ao, handle_bot_ao, spout_ao)
end

def build_lid_and_knob
  # Draw ONLY visible front-facing arcs so Studio::Effects.risograph multiply blending
  # never X-rays hidden back curves through the cream dome or knob.
  neck_front_pts = Studio::Geometry.arc_points(
    38, 11, center: [POT_CX, POT_TOP_Y + 2], start_deg: -8, end_deg: 188, steps: 26
  )
  neck_rim = Studio::Geometry.world_path(neck_front_pts, smooth: true)
               .outlined(INK_GREEN_DEEP, width: 2.0)

  # Subtle burnt-sienna inner lip band along the visible front groove
  groove_band_pts = Studio::Geometry.arc_points(
    33, 8.8, center: [POT_CX, POT_TOP_Y + 2.0], start_deg: 6, end_deg: 174, steps: 24
  )
  lid_groove = Studio::Geometry.world_path(groove_band_pts, smooth: true)
                 .outlined(INK_SIENNA_SOFT, width: 3.2).opacity(0.75)

  # Deeper recessed shadow line tucked directly under the front rim of the domed lid
  lid_ao = Studio::Geometry.world_path(
    Studio::Geometry.arc_points(32, 8.6, center: [POT_CX, POT_TOP_Y + 2.4], start_deg: 12, end_deg: 168, steps: 22),
    smooth: true
  ).outlined(INK_GREEN_DEEP, width: 2.2).opacity(0.48)

  # Dome outline split at the knob (256..284 deg gap) so no hidden line crosses behind the knob
  dome_left = Studio::Geometry.arc_points(
    33, 18, center: [POT_CX, POT_TOP_Y + 1], start_deg: 180, end_deg: 256, steps: 14
  )
  dome_right = Studio::Geometry.arc_points(
    33, 18, center: [POT_CX, POT_TOP_Y + 1], start_deg: 284, end_deg: 360, steps: 14
  )
  dome_bot = Studio::Geometry.arc_points(
    33, 8.5, center: [POT_CX, POT_TOP_Y + 1], start_deg: 0, end_deg: 180, steps: 22
  )
  dome_full = Studio::Geometry.world_path(
    [*Studio::Geometry.arc_points(33, 18, center: [POT_CX, POT_TOP_Y + 1], start_deg: 180, end_deg: 360, steps: 24),
     *dome_bot],
    smooth: false, closed: true
  ).colored(INK_CREAM)

  dome_outline_left = Studio::Geometry.world_path(dome_left, smooth: true)
                        .outlined(INK_GREEN_DEEP, width: 1.9)
  dome_outline_right = Studio::Geometry.world_path(dome_right, smooth: true)
                         .outlined(INK_GREEN_DEEP, width: 1.9)
  dome_outline_bot = Studio::Geometry.world_path(dome_bot, smooth: true)
                       .outlined(INK_GREEN_DEEP, width: 1.8)

  # Subtle curved highlight on the sunlit left dome
  dome_hi = Studio::Geometry.world_path(
    Studio::Geometry.arc_points(24, 12, center: [POT_CX, POT_TOP_Y + 1], start_deg: 205, end_deg: 252, steps: 10),
    smooth: true
  ).outlined(INK_CREAM, width: 3.4).opacity(0.85)

  # Front-only collar shadow crescent beneath the knob (no hidden back arc)
  knob_collar_pts = Studio::Geometry.arc_points(
    7.0, 2.8, center: [POT_CX, POT_TOP_Y - 15.6], start_deg: 15, end_deg: 165, steps: 12
  )
  knob_collar = Studio::Geometry.world_path(knob_collar_pts, smooth: true)
                  .outlined(INK_GREEN_DEEP, width: 2.0).opacity(0.36)

  knob = circle(7.5).colored(INK_SIENNA)
           .outlined(INK_GREEN_DEEP, width: 1.7)
           .move(right: POT_CX, down: POT_TOP_Y - 22.0)
  knob_hi = circle(2.2).colored(INK_CREAM).opacity(0.80)
              .move(right: POT_CX - 2.4, down: POT_TOP_Y - 24.4)

  Studio.compose(
    dome_full, lid_groove, lid_ao,
    neck_rim, dome_outline_left, dome_outline_right, dome_outline_bot,
    dome_hi, knob_collar, knob, knob_hi
  )
end

def steam_wisp(t:, phase:, origin_x:, origin_y:, height:, amp:, freq:, max_hw:, color:, base_op:, spout_kick: 0.0)
  u = (t + phase) % 1.0
  fade = Math.sin(u * Math::PI)**0.85
  op = base_op * fade
  return Asobi.nothing if op < 0.02

  start_y = origin_y - u * 34.0
  seg_h = height * (0.65 + 0.35 * Math.sin(u * Math::PI))
  steps = 20

  spine = Array.new(steps + 1) do |i|
    s = Float(i) / steps
    y = start_y - s * seg_h
    sway = Math.sin(s * Math::PI * freq - Studio::Ease::TAU * (t + phase)) * amp * (0.28 + 0.72 * s)
    # Subtle initial leftward puff matching the angled spout opening before curling upward
    kick = -spout_kick * s * (1.0 - s * 0.7)
    drift = (s**1.3) * 18.0
    [origin_x + kick + sway + drift, y]
  end

  hw_root = max_hw * 0.50
  ribbon_pts = Studio::Geometry.tapered_ribbon(
    spine,
    start_hw:  hw_root,
    end_hw:    1.1,
    root_hw:   hw_root * 0.50,
    root_span: 0.16,
    caps:      :both
  )
  Studio::Geometry.world_path(ribbon_pts, smooth: true, closed: true).colored(color).opacity(op)
end

def build_steam(t)
  ox = SPOUT_TIP[0] - 1.5
  oy = SPOUT_TIP[1] - 1.5
  configs = [
    { phase: 0.00, origin_x: ox, origin_y: oy, height: 162.0, amp: 12.0, freq: 2.3, max_hw: 5.8,
      color: INK_GREEN, base_op: 0.62, spout_kick: 18.0 },
    { phase: 0.33, origin_x: ox + 2, origin_y: oy, height: 180.0, amp: 14.0, freq: 2.6, max_hw: 6.4,
      color: INK_SIENNA, base_op: 0.56, spout_kick: 20.0 },
    { phase: 0.66, origin_x: ox - 1, origin_y: oy, height: 144.0, amp: 10.5, freq: 2.1, max_hw: 5.0,
      color: INK_GREEN_SOFT, base_op: 0.50, spout_kick: 15.0 },
    { phase: 0.18, origin_x: ox + 1, origin_y: oy, height: 128.0, amp: 9.5, freq: 2.0, max_hw: 4.2,
      color: INK_SIENNA_SOFT, base_op: 0.42, spout_kick: 14.0 }
  ]

  Studio.compose(*configs.map { |cfg| steam_wisp(t:, **cfg) })
end

def build_dust_spec(rng)
  colors = [INK_CREAM, INK_SIENNA_SOFT, INK_GREEN_SOFT]
  # Keep sunlit dust motes gracefully near the rising spout steam beam
  Array.new(8) do |i|
    u = Float(i) / 7.0
    beam_x = -88.0 + u * 86.0
    beam_y = -165.0 + u * 125.0
    {
      x:     beam_x + rng.rand(-18.0..18.0),
      y:     beam_y + rng.rand(-22.0..22.0),
      rx:    rng.rand(3.0..8.0),
      ry:    rng.rand(2.5..6.5),
      r:     rng.rand(1.2..2.2),
      phase: u * Studio::Ease::TAU,
      op:    rng.rand(0.36..0.60),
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
  handle = build_handle
  spout = build_spout
  teapot_body = build_teapot_body(rng)
  attachments = build_attachments
  lid_and_knob = build_lid_and_knob
  dust_spec = build_dust_spec(rng)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(
      table_bg,
      build_window_light(t),
      build_cast_shadow(t),
      handle,
      spout,
      teapot_body,
      attachments,
      lid_and_knob,
      build_steam(t),
      build_dust_motes(dust_spec, t),
      poster_frame
    )
  end
end
