# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 1942
LOOP_SECONDS = 8.0

# Earthy cabin-morning risograph ink palette (Forest Green, Burnt Sienna & Newsprint)
INK_PAPER       = "#EFE7D6"
INK_CREAM       = "#F6F0E2"
INK_GREEN       = "#214E3D"
INK_GREEN_DEEP  = "#16362A"
INK_GREEN_SOFT  = "#3F6F5B"
INK_SIENNA      = "#B9522B"
INK_SIENNA_DEEP = "#8A3416"
INK_SIENNA_SOFT = "#D47A53"
INK_ESPRESSO    = "#2C241E"

MUG_CX = -10.0
MUG_TOP_Y = 18.0
MUG_BOT_Y = 128.0
TABLE_Y = 82.0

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

MUG_SHADE_HALFTONE = Studio::Materials.halftone(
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

  # Subtle bottom zine crop note bars (pure graphic marks)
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

  # Subtle riso wall horizon accent
  wainscot = line(248).outlined(INK_SIENNA, width: 0.9).opacity(0.35).move(down: TABLE_Y - 12.0)

  Studio.compose(wall_wash, table_slab, table_lip, table_edge, wainscot)
end

def build_window_light(t)
  theta = Studio::Ease::TAU * t
  drift_x = 4.5 * Math.sin(theta)
  drift_y = 2.0 * Math.cos(theta)
  pulse_op = 0.24 + 0.04 * Math.sin(theta)

  # Two sunlit windowpanes slanting from upper-left to lower-right
  pane_a = Studio::Geometry.world_path(
    [[-124, -185], [-20, -228], [124, 24], [124, 96], [-124, -84]],
    closed: true
  )
  pane_b = Studio::Geometry.world_path(
    [[-124, -64], [124, 118], [124, 196], [-124, 26]],
    closed: true
  )

  # Subtle warm sunlit windowpanes (soft halftone, no sharp stray line)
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
    [MUG_CX - 62, 136],
    [MUG_CX + 66, 128],
    [108, 162 + stretch],
    [108, 198 + stretch],
    [MUG_CX + 18, 178 + stretch * 0.5],
    [MUG_CX - 54, 152]
  ]
  long_shadow = Studio::Geometry.world_path(shadow_pts, smooth: true, closed: true)
                  .with_material(SHADOW_HALFTONE, opacity: 0.56)

  # Crisp contact shadow directly under saucer (ellipse takes diameter [w, h])
  contact = ellipse(148, 28).colored(INK_GREEN_DEEP).opacity(0.26)
              .move(right: MUG_CX + 5, down: 144)

  Studio.compose(long_shadow, contact)
end

def build_saucer
  # Outer wide ceramic saucer in three-quarter view (ellipse takes diameter [w, h])
  outer = ellipse(156, 42).colored(INK_CREAM)
            .outlined(INK_GREEN_DEEP, width: 1.9)
            .move(right: MUG_CX + 2, down: 134)

  # Burnt sienna under-lip band hugging the front outer arc (arc_points uses radii)
  under_lip = Studio::Geometry.world_path(
    Studio::Geometry.arc_points(77, 20.5, center: [MUG_CX + 2, 136], start_deg: 10, end_deg: 170, steps: 32)
  ).outlined(INK_SIENNA, width: 4.0).opacity(0.78)

  # Forest green accent rim stripe
  rim_stripe = ellipse(134, 34).outlined(INK_GREEN, width: 1.6)
                 .opacity(0.80).move(right: MUG_CX + 2, down: 133)

  # Inner saucer well
  well = ellipse(96, 24).colored(INK_PAPER)
           .outlined(INK_SIENNA_SOFT, width: 1.1)
           .opacity(0.88).move(right: MUG_CX + 2, down: 132)

  # Mug contact shadow tucked tightly inside saucer well around curved foot
  well_shade = ellipse(86, 21).colored(INK_GREEN_DEEP)
                 .opacity(0.28).move(right: MUG_CX + 3, down: 133)

  foot_ao_pts = Studio::Geometry.arc_points(
    41, 11.2, center: [MUG_CX + 1, 132.5], start_deg: 12, end_deg: 168, steps: 26
  )
  foot_ao = Studio::Geometry.world_path(foot_ao_pts, smooth: true)
              .outlined(INK_GREEN_DEEP, width: 3.4).opacity(0.45)

  Studio.compose(outer, under_lip, rim_stripe, well, well_shade, foot_ao)
end

def build_handle
  # Slightly-above 3/4 ear profile: flatter top shoulder extending out from near the rim,
  # steeper lower return sloping inward to the tapering belly (keeps loop 100% hollow).
  midline = (0..20).map do |i|
    Studio::Geometry.cubic_point(
      [MUG_CX + 48.0, 39.0],
      [MUG_CX + 102.0, 31.0],
      [MUG_CX + 97.0, 81.0],
      [MUG_CX + 42.0, 91.0],
      Float(i) / 20.0
    )
  end

  outer_ink = Studio::Geometry.world_path(midline, smooth: true)
                .outlined(INK_GREEN_DEEP, width: 17.5)

  ceramic_body = Studio::Geometry.world_path(midline, smooth: true)
                   .outlined(INK_CREAM, width: 13.8)

  # Slightly fuller ceramic flare near top shoulder (faces up toward viewer)
  top_flare = Studio::Geometry.world_path(midline[0..6], smooth: true)
                .outlined(INK_GREEN_DEEP, width: 20.0)
  top_flare_core = Studio::Geometry.world_path(midline[0..6], smooth: true)
                     .outlined(INK_CREAM, width: 16.0)

  # Subtle burnt-sienna glaze warmth along the steeper lower underside curve
  shade_pts = midline[8..18].map { |px, py| [px - 1.2, py + 2.4] }
  under_warmth = Studio::Geometry.world_path(shade_pts, smooth: true)
                   .outlined(INK_SIENNA, width: 5.2).opacity(0.48)

  # Sunlit cream highlight along the flatter top crest facing the window light
  hi_pts = midline[1..9].map { |px, py| [px + 0.6, py - 3.8] }
  crest_hi = Studio::Geometry.world_path(hi_pts, smooth: true)
               .outlined(INK_CREAM, width: 3.4).opacity(0.90)

  # Subtle recessed shadow arc along the inner underside of the loop
  inner_ao_pts = midline[6..17].map { |px, py| [px - 6.0, py + 2.2] }
  inner_ao = Studio::Geometry.world_path(inner_ao_pts, smooth: true)
               .outlined(INK_GREEN_DEEP, width: 2.0).opacity(0.26)

  Studio.compose(
    top_flare, outer_ink,
    top_flare_core, ceramic_body,
    under_warmth, crest_hi, inner_ao
  )
end

def build_handle_attachments
  # Subtle curved glaze/shadow fillets on the mug's right wall where the handle roots fuse in 3D
  top_shadow = Studio::Geometry.world_path(
    [[MUG_CX + 50, 48], [MUG_CX + 53, 52], [MUG_CX + 55, 51]],
    smooth: true
  ).outlined(INK_GREEN_DEEP, width: 2.4).opacity(0.24)

  top_blend = Studio::Geometry.world_path(
    [[MUG_CX + 48, 36], [MUG_CX + 56, 37], [MUG_CX + 55, 48]],
    smooth: true
  ).outlined(INK_CREAM, width: 3.6).opacity(0.65)

  bot_shadow = Studio::Geometry.world_path(
    [[MUG_CX + 47, 94], [MUG_CX + 52, 96], [MUG_CX + 54, 92]],
    smooth: true
  ).outlined(INK_GREEN_DEEP, width: 2.8).opacity(0.32)

  Studio.compose(top_blend, top_shadow, bot_shadow)
end

def build_mug_speckles(rng)
  # Organic ceramic stoneware speckles concentrated on the upper cream band
  dots = []
  36.times do
    sx = MUG_CX + rng.rand(-50.0..50.0)
    sy = rng.rand(36.0..73.0)
    next if (sx - MUG_CX).abs > 49.0

    r = rng.rand(0.9..2.0)
    color = rng.rand < 0.55 ? INK_SIENNA_DEEP : INK_GREEN_DEEP
    op = rng.rand(0.40..0.76)
    dots << circle(r).colored(color).opacity(op).move(right: sx, down: sy)
  end
  dots
end

def build_mug_body(rng)
  # Front-facing elliptical base arcs matching the 3/4 perspective of the rim (0.30) and saucer (0.27)
  base_top_y = MUG_BOT_Y - 5.0
  foot_bot_y = MUG_BOT_Y + 3.0
  base_arc = Studio::Geometry.arc_points(
    42.0, 11.2, center: [MUG_CX, base_top_y], start_deg: 0, end_deg: 180, steps: 22
  )
  foot_bot_arc = Studio::Geometry.arc_points(
    39.0, 10.6, center: [MUG_CX, foot_bot_y], start_deg: 0, end_deg: 180, steps: 22
  )
  foot_top_arc = Studio::Geometry.arc_points(
    41.5, 11.2, center: [MUG_CX, base_top_y], start_deg: 180, end_deg: 0, steps: 22
  )

  # Smooth cubic-bezier lower belly transitions so walls flow into the curved 3/4 base
  left_curve = (0..10).map do |i|
    Studio::Geometry.cubic_point(
      [MUG_CX - 55.0, 82.0],
      [MUG_CX - 55.0, 102.0],
      [MUG_CX - 50.0, 117.0],
      [MUG_CX - 42.0, base_top_y],
      Float(i) / 10.0
    )
  end
  right_curve = (0..10).map do |i|
    Studio::Geometry.cubic_point(
      [MUG_CX + 42.0, base_top_y],
      [MUG_CX + 50.0, 117.0],
      [MUG_CX + 55.0, 102.0],
      [MUG_CX + 55.0, 82.0],
      Float(i) / 10.0
    )
  end

  # Classic traditional stoneware mug silhouette with wheel-thrown rounded lower curve
  body_pts = [
    [MUG_CX - 55, MUG_TOP_Y],
    *left_curve,
    *base_arc.reverse,
    *right_curve,
    [MUG_CX + 55, MUG_TOP_Y]
  ]

  body_shape = Studio::Geometry.world_path(body_pts, smooth: false, closed: true)
                 .colored(INK_CREAM)

  # Lower dipped forest-green glaze wrapping gently around the round 3/4 mug front
  dip_pts = [
    [MUG_CX - 55, 72],
    [MUG_CX - 28, 79],
    [MUG_CX, 77],
    [MUG_CX + 28, 80],
    [MUG_CX + 55, 72]
  ]
  green_dip_pts = [
    *dip_pts,
    *right_curve.reverse,
    *base_arc,
    *left_curve.reverse
  ]
  green_dip = Studio::Geometry.world_path(green_dip_pts, smooth: false, closed: true)
                .colored(INK_GREEN)

  # Subtle burnt sienna glaze-break line where cream meets green
  dip_edge = Studio::Geometry.world_path(dip_pts, smooth: true)
               .outlined(INK_SIENNA, width: 2.8).opacity(0.84)

  # Halftone shadow band on the right side of the dipped glaze (follows the curved base)
  shade_base_arc = Studio::Geometry.arc_points(
    41.5, 11.0, center: [MUG_CX, base_top_y - 0.5], start_deg: 0, end_deg: 76, steps: 14
  )
  shade_pts = [
    [MUG_CX + 18, 79],
    [MUG_CX + 54, 72],
    *right_curve[1..].reverse.map { |px, py| [px - 0.8, py] },
    *shade_base_arc,
    [MUG_CX + 19, 104]
  ]
  glaze_shade = Studio::Geometry.world_path(shade_pts, smooth: false, closed: true)
                  .with_material(MUG_SHADE_HALFTONE, opacity: 0.85)

  # Curved unglazed raw burnt-sienna stoneware foot ring seated inside the saucer well
  foot_pts = [*foot_top_arc, *foot_bot_arc]
  foot_ring = Studio::Geometry.world_path(foot_pts, smooth: false, closed: true)
                .colored(INK_SIENNA).outlined(INK_GREEN_DEEP, width: 1.6)

  # Wheel-throwing horizontal rib lines wrapping gently around the lower belly
  ribs = [90, 100, 110].map do |ry|
    curve = Studio::Geometry.arc_points(50, 9.5, center: [MUG_CX, ry], start_deg: 18, end_deg: 162, steps: 20)
    Studio::Geometry.world_path(curve, smooth: true)
      .outlined(INK_GREEN_SOFT, width: 0.9).opacity(0.55)
  end

  # Sunlit riso highlight slashes on the left cheek of the mug
  hl_top = Studio::Geometry.world_path(
    [[MUG_CX - 40, 42], [MUG_CX - 41, 60], [MUG_CX - 40, 69]],
    smooth: true
  ).outlined(INK_CREAM, width: 4.5).opacity(0.84)
  hl_bot = Studio::Geometry.world_path(
    [[MUG_CX - 39, 85], [MUG_CX - 37, 99], [MUG_CX - 33, 111]],
    smooth: true
  ).outlined(INK_CREAM, width: 3.6).opacity(0.62)

  # Clean hand-inked outer side & curved bottom contour (top hidden by rim ellipse)
  outline_pts = [
    [MUG_CX - 55, MUG_TOP_Y],
    *left_curve,
    *base_arc.reverse,
    *right_curve,
    [MUG_CX + 55, MUG_TOP_Y]
  ]
  outline = Studio::Geometry.world_path(outline_pts, smooth: false)
              .outlined(INK_GREEN_DEEP, width: 2.0)

  speckles = build_mug_speckles(rng)

  # Draw foot_ring behind the green body/base seam so the glazed edge overlaps cleanly
  Studio.compose(foot_ring, body_shape, green_dip, glaze_shade, dip_edge, *ribs, *speckles, hl_top, hl_bot, outline)
end

def build_rim_and_coffee(t)
  theta = Studio::Ease::TAU * t

  # Full-width traditional ceramic mug rim (ellipse takes diameter [w, h] -> 110px wide!)
  rim_outer = ellipse(112, 34).colored(INK_CREAM)
                .outlined(INK_GREEN_DEEP, width: 2.0)
                .move(right: MUG_CX, down: MUG_TOP_Y + 1)

  # Warm burnt-sienna inner lip bevel
  rim_inner = ellipse(98, 27).colored(INK_SIENNA_SOFT)
                .outlined(INK_SIENNA_DEEP, width: 1.2)
                .move(right: MUG_CX, down: MUG_TOP_Y + 1.5)

  # Wide, inviting rich dark espresso surface inside the mug
  coffee = ellipse(92, 22).colored(INK_ESPRESSO)
             .move(right: MUG_CX, down: MUG_TOP_Y + 3.2)

  # Burnt-sienna crema crescent hugging the back/left curve (arc_points uses radii)
  crema_pts = Studio::Geometry.arc_points(
    40, 8.2, center: [MUG_CX, MUG_TOP_Y + 3.5], start_deg: 192, end_deg: 344, steps: 24
  )
  crema = Studio::Geometry.world_path(crema_pts, smooth: true)
            .outlined(INK_SIENNA_SOFT, width: 2.8).opacity(0.76)

  # Animated coffee shimmer — two gentle drifting/breathing surface highlights
  shim_shift = 4.0 * Math.sin(theta)
  shim_op = 0.44 + 0.24 * Math.sin(theta * 2.0)
  shimmer_a_pts = Studio::Geometry.arc_points(
    29, 5.8, center: [MUG_CX - 6 + shim_shift, MUG_TOP_Y + 4.2], start_deg: 204, end_deg: 274, steps: 16
  )
  shimmer_a = Studio::Geometry.world_path(shimmer_a_pts, smooth: true)
                .outlined(INK_CREAM, width: 2.0).opacity(shim_op)

  shimmer_b_pts = Studio::Geometry.arc_points(
    21, 4.0, center: [MUG_CX + 12 - shim_shift * 0.7, MUG_TOP_Y + 5.2], start_deg: 26, end_deg: 108, steps: 12
  )
  shimmer_b = Studio::Geometry.world_path(shimmer_b_pts, smooth: true)
                .outlined(INK_SIENNA_SOFT, width: 1.6).opacity(0.34 + 0.16 * Math.cos(theta * 2.0))

  Studio.compose(rim_outer, rim_inner, coffee, crema, shimmer_a, shimmer_b)
end

def steam_wisp(t:, phase:, base_x:, height:, amp:, freq:, max_hw:, color:, base_op:)
  u = (t + phase) % 1.0
  # Smooth envelope: rise from rim, hold gently, dissolve before top poster border
  fade = Math.sin(u * Math::PI)**0.85
  op = base_op * fade
  return Asobi.nothing if op < 0.02

  start_y = MUG_TOP_Y - 2.0 - u * 44.0
  seg_h = height * (0.65 + 0.35 * Math.sin(u * Math::PI))
  steps = 20

  spine = Array.new(steps + 1) do |i|
    s = Float(i) / steps
    y = start_y - s * seg_h
    sway = Math.sin(s * Math::PI * freq - Studio::Ease::TAU * (t + phase)) * amp * (0.35 + 0.65 * s)
    drift = (s**1.3) * 14.0 * Math.cos(Studio::Ease::TAU * phase)
    [base_x + sway + drift, y]
  end

  hw_root = max_hw * 0.55
  hw_end = 1.2
  ribbon_pts = Studio::Geometry.tapered_ribbon(
    spine,
    start_hw: hw_root,
    end_hw: hw_end,
    root_hw: hw_root * 0.6,
    root_span: 0.18,
    caps: :both
  )
  Studio::Geometry.world_path(ribbon_pts, smooth: true, closed: true).colored(color).opacity(op)
end

def build_steam(t)
  configs = [
    { phase: 0.00, base_x: MUG_CX - 18, height: 155.0, amp: 13.0, freq: 2.3, max_hw: 6.2,
      color: INK_GREEN, base_op: 0.62 },
    { phase: 0.33, base_x: MUG_CX + 4, height: 175.0, amp: 15.0, freq: 2.6, max_hw: 7.0,
      color: INK_SIENNA, base_op: 0.58 },
    { phase: 0.66, base_x: MUG_CX + 18, height: 145.0, amp: 11.5, freq: 2.1, max_hw: 5.6,
      color: INK_GREEN_SOFT, base_op: 0.52 },
    # Secondary soft overprint wisps for fuller zine atmosphere
    { phase: 0.18, base_x: MUG_CX - 6, height: 132.0, amp: 10.0, freq: 2.0, max_hw: 4.5,
      color: INK_SIENNA_SOFT, base_op: 0.42 },
    { phase: 0.52, base_x: MUG_CX - 26, height: 120.0, amp: 9.5, freq: 1.9, max_hw: 4.0,
      color: INK_GREEN_DEEP, base_op: 0.38 },
    { phase: 0.84, base_x: MUG_CX + 12, height: 150.0, amp: 12.5, freq: 2.4, max_hw: 4.8,
      color: INK_SIENNA, base_op: 0.40 }
  ]

  Studio.compose(*configs.map { |cfg| steam_wisp(t:, **cfg) })
end

def build_dust_motes(motes, t)
  theta = Studio::Ease::TAU * t
  items = motes.map do |mote|
    mx = mote[:x] + mote[:rx] * Math.sin(theta + mote[:phase])
    my = mote[:y] + mote[:ry] * Math.cos(theta + mote[:phase] * 1.0)
    op = mote[:op] * (0.65 + 0.35 * Math.sin(theta * 2.0 + mote[:phase]))
    circle(mote[:r]).colored(mote[:color]).opacity(op).move(right: mx, down: my)
  end
  Studio.compose(*items)
end

def build_dust_spec(rng)
  colors = [INK_CREAM, INK_SIENNA_SOFT, INK_GREEN_SOFT]
  # Cluster drifting motes along the diagonal sunlit beam so they read as warm morning dust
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
  handle = build_handle
  handle_attachments = build_handle_attachments
  mug_body = build_mug_body(rng)
  dust_spec = build_dust_spec(rng)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    Studio.compose(
      table_bg,
      build_window_light(t),
      build_cast_shadow(t),
      saucer,
      handle,
      mug_body,
      handle_attachments,
      build_rim_and_coffee(t),
      build_steam(t),
      build_dust_motes(dust_spec, t),
      poster_frame
    )
  end
end
