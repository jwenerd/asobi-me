# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 10_600
LOOP_SECONDS = 4.0

# Luminous urban-sketcher ink & watercolor palette (calibrated for paper multiply blend)
INK_DARK       = "#1C2328"
INK_SLATE      = "#5C6773"
INK_WARM       = "#473013"
INK_FOLIAGE    = "#6B4310"

PAPER_BASE     = "#F7F4EE"
SKY_TOP        = "#E4E8E9"
SKY_MID        = "#ECEEEB"
SKY_LOW        = "#F3F3EF"

MTN_FAR        = "#768595"
MTN_MID        = "#637384"
MTN_DEEP       = "#516272"
MTN_OLIVE      = "#6C7659"
MTN_OCHRE      = "#9F835C"
MTN_RUST       = "#8E6950"

APT_LIGHT      = "#EBE8E2"
APT_MID        = "#D8DCE1"
APT_COOL       = "#BDC6CF"
APT_SHADE      = "#9BA5B0"
APT_GLASS_DK   = "#55687A"
APT_GLASS_LT   = "#A4B2BF"
GALLERY_WHITE  = "#F5F5F2"

ROOF_HI        = "#B2CFDC"
ROOF_LIT       = "#7CA8B8"
ROOF_MID       = "#447282"
ROOF_SHADE     = "#234654"
ROOF_DARK      = "#142B35"
EAVE_SHADOW    = "#0E1619"
DANCHEONG_RED  = "#8C2A23"
DANCHEONG_DK   = "#541815"
DANCHEONG_OCH  = "#CFA75C"
DANCHEONG_JADE = "#487B6E"
PLASTER_WALL   = "#E6E1D7"

CONIFER_DARK   = "#101606"
CONIFER_MID    = "#222C0A"
CONIFER_LIT    = "#3E4822"
OLIVE_DARK     = "#1D280C"
OLIVE_MID      = "#334214"
OLIVE_LIT      = "#526026"

GINKGO_BR      = "#8B580A"
GINKGO_SHADE   = "#C96A08"
GINKGO_MID     = "#F09308"
GINKGO_GOLD    = "#FFAC0E"
GINKGO_BRIGHT  = "#FFC81C"
GINKGO_LEMON   = "#F7D938"
TRUNK_DARK     = "#2D2115"

STONE_LIGHT    = "#DBD8D2"
STONE_SHADE    = "#B5B1AA"
TANK_LIT       = "#D5D1C9"
TANK_MID       = "#BCB6AD"
TANK_SHADE     = "#9A948A"
DUCT_LIT       = "#B3C5D4"
DUCT_MID       = "#8BA0B2"
DUCT_SHADE     = "#5A6C7C"
PARAPET_TOP    = "#D4D7DA"
PARAPET_FACE   = "#A9ADB2"
RUST_COLOR     = "#8D5638"
TARP_BLUE      = "#3F87CE"

# Bugaksan ridgeline grounded in `ref_ridge.json` & matched to dense tree crest
RIDGE_CREST = [
  [-240.0, -49.0], [-226.0, -58.0], [-205.0, -61.0], [-184.0, -62.0], [-160.0, -60.0],
  [-142.0, -64.0], [-108.0, -67.0], [-75.0, -70.0], [-49.0, -78.0], [-31.0, -78.5],
  [-9.0, -86.0], [16.5, -88.0], [42.0, -90.5], [70.0, -93.0], [92.0, -95.5],
  [121.0, -99.0], [156.0, -97.0], [178.0, -94.0], [195.0, -90.0], [220.0, -90.0],
  [240.0, -90.5]
].freeze

# ---------------------------------------------------------------------------
# Compact urban-sketcher ink & watercolor primitives
# ---------------------------------------------------------------------------

def wp(points, smooth: false, closed: false)
  Studio::Geometry.world_path(points, smooth:, closed:)
end

def ink_line(points, width: 0.7, color: INK_DARK, opacity: 0.9, smooth: false, closed: false,
             overshoot: 0.0, rng: nil)
  pts = if overshoot.positive? && !closed && points.length >= 2
          dx0 = points[1][0] - points[0][0]
          dy0 = points[1][1] - points[0][1]
          l0 = Math.hypot(dx0, dy0)
          dx1 = points[-1][0] - points[-2][0]
          dy1 = points[-1][1] - points[-2][1]
          l1 = Math.hypot(dx1, dy1)
          j0 = rng ? overshoot * (0.7 + rng.rand * 0.6) : overshoot
          j1 = rng ? overshoot * (0.7 + rng.rand * 0.6) : overshoot
          p_start = l0 > 1e-3 ? [points[0][0] - dx0 / l0 * j0, points[0][1] - dy0 / l0 * j0] : points[0]
          p_end   = l1 > 1e-3 ? [points[-1][0] + dx1 / l1 * j1, points[-1][1] + dy1 / l1 * j1] : points[-1]
          [p_start, *points[1...-1], p_end]
        else
          points
        end
  wp(pts, smooth:, closed:).outlined(color, width:).opacity(opacity)
end

def wash_poly(points, fill:, opacity: 0.94, bleed: nil, shift: [0.8, 0.6], smooth: false)
  base = wp(points, smooth:, closed: true).colored(fill).opacity(opacity)
  return base unless bleed

  dx, dy = shift
  under = wp(points.map { |x, y| [x + dx, y + dy] }, smooth:, closed: true)
            .colored(bleed)
            .opacity(opacity * 0.36)
  Studio.compose(under, base)
end

def ink_poly(points, fill:, stroke: INK_DARK, width: 0.7, fill_opacity: 0.98,
             stroke_opacity: 0.92, smooth: false)
  shape = wp(points, smooth:, closed: true).colored(fill).opacity(fill_opacity)
  return shape if stroke.nil? || width <= 0

  Studio.compose(shape, wp(points, smooth:, closed: true).outlined(stroke, width:).opacity(stroke_opacity))
end

def fill_rect(x0, y0, x1, y1, fill:, opacity: 1.0)
  wp([[x0, y0], [x1, y0], [x1, y1], [x0, y1]], smooth: false, closed: true)
    .colored(fill)
    .opacity(opacity)
end

def ink_box(x0, y0, x1, y1, fill:, stroke: INK_DARK, width: 0.7, fill_opacity: 0.98,
            stroke_opacity: 0.9, overshoot: 0.0, rng: nil)
  base = fill ? fill_rect(x0, y0, x1, y1, fill:, opacity: fill_opacity) : nothing
  return base if stroke.nil? || width <= 0

  if overshoot.positive?
    Studio.compose(
      base,
      ink_line([[x0, y0], [x1, y0]], width:, color: stroke, opacity: stroke_opacity, overshoot:, rng:),
      ink_line([[x1, y0], [x1, y1]], width:, color: stroke, opacity: stroke_opacity, overshoot:, rng:),
      ink_line([[x1, y1], [x0, y1]], width:, color: stroke, opacity: stroke_opacity, overshoot:, rng:),
      ink_line([[x0, y1], [x0, y0]], width:, color: stroke, opacity: stroke_opacity, overshoot:, rng:)
    )
  else
    Studio.compose(
      base,
      wp([[x0, y0], [x1, y0], [x1, y1], [x0, y1]], smooth: false, closed: true)
        .outlined(stroke, width:)
        .opacity(stroke_opacity)
    )
  end
end

# Diagonal ink hatching clipped mathematically inside a rectangle
def hatch_rect(x0, y0, x1, y1, step: 3.4, color: INK_DARK, width: 0.32, opacity: 0.34, slope: 0.85)
  lines = []
  span_y = y1 - y0
  x = x0 - span_y * slope
  while x < x1
    xa = x
    ya = y0
    xb = x + span_y * slope
    yb = y1
    if xa < x0
      ya = y0 + (x0 - xa) / slope
      xa = x0
    end
    if xb > x1
      yb = y0 + (x1 - x) / slope
      xb = x1
    end
    if xb > xa + 0.4 && yb > ya + 0.4 && ya < y1 && yb > y0
      lines << ink_line([[xa, ya], [xb, yb]], width:, color:, opacity:)
    end
    x += step
  end
  Studio.compose(lines)
end

# Crisp angular painterly dab/cluster polygon (compact SVG + lively hand-brushed feel)
def brush_dab(cx, cy, rx, ry, lobes:, rng:, jag: 0.28)
  (0...lobes).map do |i|
    ang = (i.to_f / lobes) * Studio::Ease::TAU
    r_mod = 1.0 + (rng.rand - 0.5) * 2.0 * jag
    [cx + Math.cos(ang) * rx * r_mod, cy + Math.sin(ang) * ry * r_mod]
  end
end

# ---------------------------------------------------------------------------
# Layer 0 — Overcast Sky Wash
# ---------------------------------------------------------------------------

def build_sky
  Studio.compose(
    fill_rect(-242, -137, 242, 137, fill: PAPER_BASE, opacity: 1.0),
    fill_rect(-242, -137, 242, -62, fill: SKY_TOP, opacity: 0.92),
    fill_rect(-242, -92, 242, -26, fill: SKY_MID, opacity: 0.72),
    fill_rect(-242, -48, 242, 28, fill: SKY_LOW, opacity: 0.48),
    ellipse(260, 42).colored("#D7DDDE").opacity(0.28).move(left: 110, up: 108),
    ellipse(240, 36).colored("#E7E8E3").opacity(0.26).move(right: 115, up: 112),
    # Midground warm atmospheric ground plane eliminates blank cutouts behind trees/rooftop
    fill_rect(-242, 18, 242, 137, fill: "#434636", opacity: 0.96),
    fill_rect(-242, 18, -40, 88, fill: "#8E8B7F", opacity: 0.90),
    fill_rect(-242, 68, 120, 137, fill: "#5A584F", opacity: 0.94),
    fill_rect(108, 24, 242, 137, fill: "#323522", opacity: 0.94)
  )
end

# ---------------------------------------------------------------------------
# Layer 1 — Bugaksan Forested Hillside (no hard outline)
# ---------------------------------------------------------------------------

def build_mountain(rng)
  upper = [*RIDGE_CREST, [240.0, 26.0], [-240.0, 26.0]]
  mid_slope = RIDGE_CREST.map { |x, y| [x, y + 13.0 + Math.sin(x * 0.05) * 2.8] }
  deep_slope = RIDGE_CREST.map { |x, y| [x, y + 27.0 + Math.cos(x * 0.04) * 3.0] }

  dabs = []
  48.times do
    px = -228.0 + rng.rand * 456.0
    ridge_y = -68.0 - ((px + 240.0) / 480.0) * 28.0
    py = ridge_y + 7.0 + rng.rand * 36.0
    next if py > -20.0

    r_pick = rng.rand
    color = if r_pick < 0.40
              MTN_OLIVE
            elsif r_pick < 0.65
              MTN_DEEP
            elsif r_pick < 0.85
              MTN_OCHRE
            else
              MTN_RUST
            end
    dabs << wp(brush_dab(px, py, 6.5 + rng.rand * 9.0, 3.0 + rng.rand * 4.5, lobes: 6, rng:, jag: 0.25),
               closed: true)
              .colored(color)
              .opacity(0.28 + rng.rand * 0.22)
  end

  Studio.compose(
    wash_poly(upper, fill: MTN_FAR, opacity: 0.84, bleed: "#94A0AC", shift: [0.0, -1.0], smooth: true),
    wash_poly([*mid_slope, [240.0, 26.0], [-240.0, 26.0]], fill: MTN_MID, opacity: 0.72, smooth: true),
    wash_poly([*deep_slope, [240.0, 26.0], [-240.0, 26.0]], fill: MTN_DEEP, opacity: 0.60, smooth: true),
    *dabs
  )
end

# ---------------------------------------------------------------------------
# Layer 2 — Mid-Far Seoul Urban Fabric (Crisp Receding Slate Ink)
# ---------------------------------------------------------------------------

def apartment_block(x0:, y0:, x1:, y1:, fill:, side_fill:, cols:, rows:, rng:,
                    win_color: "#5C6874", win_opacity: 0.50, stroke_w: 0.34, penthouse: true)
  parts = [ink_box(x0, y0, x1, y1, fill:, stroke: INK_SLATE, width: stroke_w, stroke_opacity: 0.58)]
  w = x1 - x0
  h = y1 - y0
  side_w = [w * 0.22, 6.5].min
  parts << fill_rect(x1 - side_w, y0 + 0.3, x1 - 0.2, y1 - 0.2, fill: side_fill, opacity: 0.52)

  if penthouse && w > 12
    pw = w * 0.42
    ph = 3.2 + rng.rand * 2.2
    px = x0 + (w - pw) * (0.25 + rng.rand * 0.4)
    parts << ink_box(px, y0 - ph, px + pw, y0, fill: APT_COOL, stroke: INK_SLATE, width: 0.28, stroke_opacity: 0.50)
  end

  # Compact horizontal window-band dashes keep SVG lean & read like urban-sketcher shorthand
  margin_x = 1.8
  margin_y = 2.4
  cell_w = (w - side_w - margin_x * 2) / [cols, 1].max
  cell_h = (h - margin_y * 2) / [rows, 1].max
  row_step = h > 34 ? 1 : 2
  r = 0
  while r < rows
    wy = y0 + margin_y + r * cell_h + cell_h * 0.46
    if wy < y1 - 1.5
      cols.times do |c|
        wx0 = x0 + margin_x + c * cell_w + cell_w * 0.16
        wx1 = wx0 + [cell_w * 0.58, 1.4].max
        parts << ink_line([[wx0, wy], [wx1, wy]], width: [cell_h * 0.42, 0.9].max,
                                                  color: win_color, opacity: win_opacity * (0.72 + rng.rand * 0.30))
      end
    end
    r += row_step
  end
  Studio.compose(parts)
end

def build_left_skyline(rng)
  back_towers = [
    [-236, -64, -214, -36, APT_COOL,  APT_SHADE, 3, 4],
    [-212, -62, -192, -32, APT_MID,   APT_SHADE, 3, 4],
    [-184, -70, -162, -34, APT_MID,   APT_SHADE, 3, 5],
    [-156, -66, -133, -34, APT_LIGHT, APT_COOL,  3, 5],
    [-112, -70, -86,  -30, APT_LIGHT, APT_COOL,  3, 5],
    [-82,  -66, -54,  -28, APT_MID,   APT_SHADE, 3, 5],
    [-52,  -56, -26,  -22, APT_LIGHT, APT_COOL,  3, 4]
  ].map do |x0, y0, x1, y1, f, sf, cols, rows|
    apartment_block(x0:, y0:, x1:, y1:, fill: f, side_fill: sf, cols:, rows:, rng:,
                    win_opacity: 0.36, stroke_w: 0.28)
  end

  front_blocks = [
    apartment_block(x0: -236, y0: -48, x1: -196, y1: 20, fill: APT_LIGHT, side_fill: APT_MID,
                    cols: 4, rows: 8, rng:, win_opacity: 0.50, stroke_w: 0.36),
    apartment_block(x0: -196, y0: -44, x1: -182, y1: 20, fill: APT_MID, side_fill: APT_SHADE,
                    cols: 2, rows: 7, rng:, win_opacity: 0.44, stroke_w: 0.34),
    apartment_block(x0: -185, y0: -32, x1: -156, y1: 22, fill: APT_GLASS_LT, side_fill: APT_GLASS_DK,
                    cols: 3, rows: 9, rng:, win_color: "#324352", win_opacity: 0.58, stroke_w: 0.42,
                    penthouse: false),
    apartment_block(x0: -154, y0: -40, x1: -102, y1: 22, fill: APT_LIGHT, side_fill: APT_COOL,
                    cols: 5, rows: 8, rng:, win_opacity: 0.46, stroke_w: 0.36),
    apartment_block(x0: -104, y0: -22, x1: -84, y1: 22, fill: "#EFECE6", side_fill: APT_COOL,
                    cols: 2, rows: 6, rng:, win_opacity: 0.38, stroke_w: 0.34),
    apartment_block(x0: -86, y0: -26, x1: -36, y1: 20, fill: "#9AA7B3", side_fill: "#677785",
                    cols: 5, rows: 6, rng:, win_color: "#2E3C48", win_opacity: 0.56, stroke_w: 0.38)
  ]

  glass_mullions = (0..3).map do |i|
    gx = -182.0 + i * 6.8
    ink_line([[gx, -31.5], [gx, 21.5]], width: 0.34, color: "#324352", opacity: 0.52)
  end

  Studio.compose(*back_towers, *front_blocks, *glass_mullions)
end

def build_right_skyline(rng)
  parts = [
    [76, -62, 102, -40, APT_COOL],
    [104, -56, 134, -36, APT_MID],
    [164, -52, 192, -32, APT_SHADE],
    [142, -30, 178, -12, "#9A938D"],
    [170, -24, 212, -2, "#D2CFC8"],
    [168, 4, 214, 28, "#A0A4A7"]
  ].map do |x0, y0, x1, y1, col|
    apartment_block(x0:, y0:, x1:, y1:, fill: col, side_fill: APT_SHADE,
                    cols: 2, rows: 3, rng:, win_opacity: 0.36, stroke_w: 0.30, penthouse: false)
  end

  # Corrugated shed roof peeking right of the tall right ginkgo (visible in source photo)
  parts << ink_poly([[192, 62], [242, 58], [242, 92], [192, 94]], fill: "#5C635A", stroke: INK_DARK, width: 0.5)
  parts << ink_line([[194, 65], [202, 56], [210, 65], [218, 56], [226, 65], [234, 56], [242, 64]],
                    width: 0.55, color: "#D4D6CE", opacity: 0.85)

  14.times do
    px = 96.0 + rng.rand * 130.0
    py = -66.0 + rng.rand * 70.0
    r_col = rng.rand
    col = if r_col < 0.45
            "#B1875A"
          elsif r_col < 0.78
            "#676D50"
          else
            "#8A5140"
          end
    parts << wp(brush_dab(px, py, 6.0 + rng.rand * 5.5, 3.2 + rng.rand * 2.8, lobes: 6, rng:, jag: 0.26),
                closed: true)
               .colored(col)
               .opacity(0.48)
  end

  # Iconic curved white modern gallery/hall (x: 82..166, y: -41..-22)
  gallery_pts = [[84, -38], [134, -40], [156, -39], [164, -34], [165, -24], [84, -22]]
  parts << ink_poly(gallery_pts, fill: GALLERY_WHITE, stroke: INK_SLATE, width: 0.46, stroke_opacity: 0.70)
  parts << fill_rect(86, -36, 152, -31.5, fill: "#6D8598", opacity: 0.52)
  parts << fill_rect(86, -29.5, 146, -26.5, fill: "#5A6E80", opacity: 0.42)
  parts << ink_line([[156, -38], [159, -31], [159, -23]], width: 0.35, color: INK_SLATE, opacity: 0.65)
  parts << fill_rect(126, -44, 142, -39.5, fill: "#86A8C0", opacity: 0.56)

  # Distant slender white steeple (right of gallery)
  parts << ink_poly([[189.2, -16], [193.8, -16], [192.4, -34], [191.5, -42], [190.6, -34]],
                    fill: GALLERY_WHITE, stroke: INK_SLATE, width: 0.38, stroke_opacity: 0.72)
  parts << ink_line([[191.5, -42], [191.5, -45.5]], width: 0.35, color: INK_SLATE, opacity: 0.72)

  # Far-right dark olive tree canopy framing the edge
  olive_pts = [[206, -42], [224, -44], [242, -46], [242, 92], [198, 86], [196, 56], [202, 26], [198, -2], [204, -22]]
  parts << wash_poly(olive_pts, fill: OLIVE_DARK, opacity: 0.96, bleed: OLIVE_MID, shift: [-1.0, 0.6])
  18.times do
    ox = 201.0 + rng.rand * 40.0
    oy = -36.0 + rng.rand * 112.0
    r_ol = rng.rand
    col = if r_ol < 0.48
            OLIVE_MID
          elsif r_ol < 0.78
            OLIVE_LIT
          else
            "#151D07"
          end
    parts << wp(brush_dab(ox, oy, 6.5 + rng.rand * 6.0, 5.0 + rng.rand * 4.5, lobes: 6, rng:, jag: 0.28),
                closed: true)
               .colored(col)
               .opacity(0.78)
  end
  Studio.compose(parts)
end

# ---------------------------------------------------------------------------
# Layer 3 — Hero 5-Tier National Folk Museum Pagoda (cx = 31.0)
# ---------------------------------------------------------------------------

def build_pagoda_tier(cx:, top_y:, bot_y:, top_w:, bot_w:, eave_lift:, rib_count:, rng:,
                      wall_h: 0.0, wall_w: 0.0, gable: false, lattice: false)
  parts = []
  hw_t = top_w * 0.5
  hw_b = bot_w * 0.5
  roof_h = bot_y - top_y

  if wall_h.positive? && wall_w.positive?
    wx0 = cx - wall_w * 0.5
    wx1 = cx + wall_w * 0.5
    wy0 = bot_y - 1.5
    wy1 = bot_y + wall_h
    parts << ink_box(wx0, wy0, wx1, wy1, fill: PLASTER_WALL, stroke: INK_DARK, width: 0.55)
    parts << fill_rect(wx0, wy0, wx1, wy0 + wall_h * 0.44, fill: EAVE_SHADOW, opacity: 0.90)

    bracket_step = 5.4
    bx = wx0 + 2.2
    while bx < wx1 - 1.8
      b_col = case ((bx - wx0) / bracket_step).round % 4
              when 0 then DANCHEONG_OCH
              when 1 then DANCHEONG_JADE
              when 2 then DANCHEONG_RED
              else "#C8BDA8"
              end
      parts << fill_rect(bx, wy0 + 1.2, bx + 2.4, wy0 + wall_h * 0.36, fill: b_col, opacity: 0.84)
      bx += bracket_step
    end

    pillar_count = if wall_w > 110
                     7
                   elsif wall_w > 60
                     5
                   else
                     4
                   end
    (0...pillar_count).each do |i|
      px = wx0 + 2.0 + (wall_w - 4.0) * (i.to_f / (pillar_count - 1))
      pw = wall_w > 110 ? 3.2 : 2.1
      parts << ink_box(px - pw * 0.5, wy0 + wall_h * 0.34, px + pw * 0.5, wy1,
                       fill: DANCHEONG_RED, stroke: DANCHEONG_DK, width: 0.35)
    end

    if lattice
      lx0 = cx + 46.0
      lx1 = cx + 80.0
      ly0 = wy0 + wall_h * 0.44
      ly1 = wy1 - 2.0
      parts << ink_box(lx0, ly0, lx1, ly1, fill: DANCHEONG_DK, stroke: INK_DARK, width: 0.55)
      parts << ink_box(lx0 + 3.0, ly0 + 2.0, lx0 + 15.0, ly1 - 2.0, fill: "#9B3F34", stroke: "#E9DCCA", width: 0.45)
      parts << ink_box(lx0 + 19.0, ly0 + 2.0, lx0 + 31.0, ly1 - 2.0, fill: "#9B3F34", stroke: "#E9DCCA", width: 0.45)
    end
  end

  p_top_l = [cx - hw_t, top_y]
  p_top_r = [cx + hw_t, top_y]
  p_tip_l = [cx - hw_b, bot_y - eave_lift]
  p_tip_r = [cx + hw_b, bot_y - eave_lift]

  left_slope = Studio::Geometry.cubic_bezier(
    p_top_l,
    [cx - hw_t - (hw_b - hw_t) * 0.28, top_y + roof_h * 0.58],
    [cx - hw_b * 0.72, bot_y - eave_lift * 0.35],
    p_tip_l,
    steps: 8
  )
  right_slope = Studio::Geometry.cubic_bezier(
    p_top_r,
    [cx + hw_t + (hw_b - hw_t) * 0.28, top_y + roof_h * 0.58],
    [cx + hw_b * 0.72, bot_y - eave_lift * 0.35],
    p_tip_r,
    steps: 8
  )
  eave_curve = Studio::Geometry.cubic_bezier(
    p_tip_r,
    [cx + hw_b * 0.48, bot_y + 1.8],
    [cx - hw_b * 0.48, bot_y + 1.8],
    p_tip_l,
    steps: 10
  )

  roof_poly = [*left_slope, *eave_curve.reverse[1..], *right_slope.reverse[1...]]
  parts << wash_poly(roof_poly, fill: ROOF_LIT, opacity: 0.98, bleed: ROOF_MID, shift: [0.0, 0.9])
  parts << wp([
    [cx - hw_b * 0.92, bot_y - roof_h * 0.34],
    [cx + hw_b * 0.92, bot_y - roof_h * 0.34],
    *eave_curve
  ], closed: true).colored(ROOF_SHADE).opacity(0.68)
  parts << wp([
    *left_slope[0..4],
    [cx + hw_t + (hw_b - hw_t) * 0.35, top_y + roof_h * 0.42],
    *right_slope[0..3].reverse
  ], closed: true).colored(ROOF_HI).opacity(0.48)

  parts << ink_line(eave_curve, width: 1.45, color: ROOF_DARK, opacity: 0.96)
  parts << ink_line(eave_curve.map { |x, y| [x, y + 1.1] }, width: 0.9, color: EAVE_SHADOW, opacity: 0.85)

  (1...rib_count).each do |i|
    u = i.to_f / rib_count
    rx0 = cx - hw_t + top_w * u
    rx1 = cx - hw_b * 0.96 + bot_w * 0.96 * u
    mid_x = rx0 + (rx1 - rx0) * 0.48
    mid_y = top_y + roof_h * 0.62
    end_y = bot_y - (u - 0.5).abs * eave_lift * 1.4
    parts << ink_line([[rx0, top_y + 0.6], [mid_x, mid_y], [rx1, end_y]],
                      width: 0.34, color: "#1C3B48", opacity: 0.52 + rng.rand * 0.20, smooth: true)
  end

  # Upturned chuma corner ridges with crisp light ceramic sheen
  parts << ink_line(left_slope, width: 1.15, color: INK_DARK, opacity: 0.92, overshoot: 0.8, rng:)
  parts << ink_line(right_slope, width: 1.15, color: INK_DARK, opacity: 0.92, overshoot: 0.8, rng:)
  parts << ink_line(left_slope, width: 0.55, color: "#C4DAE4", opacity: 0.66)
  parts << ink_line(right_slope, width: 0.55, color: "#C4DAE4", opacity: 0.66)
  parts << ink_line([p_top_l, p_top_r], width: 1.4, color: "#DCE6EA", opacity: 0.90)
  parts << ink_line([p_top_l, p_top_r], width: 0.65, color: INK_DARK, opacity: 0.94)

  if gable
    gx = cx + 31.0
    parts << ink_poly([[gx, top_y + 3.0], [gx + 19.5, top_y + 23.0], [gx - 18.0, top_y + 23.0]],
                      fill: DANCHEONG_RED, stroke: INK_DARK, width: 0.72)
    parts << ink_poly([[gx, top_y + 5.5], [gx + 15.5, top_y + 22.0], [gx - 14.5, top_y + 22.0]],
                      fill: DANCHEONG_DK, stroke: DANCHEONG_OCH, width: 0.44)
    parts << ink_line([[gx - 19.5, top_y + 23.5], [gx, top_y + 1.5], [gx + 21.0, top_y + 23.5]],
                      width: 1.45, color: "#D6E2E8", opacity: 0.92)
    parts << ink_line([[gx - 19.5, top_y + 23.5], [gx, top_y + 1.5], [gx + 21.0, top_y + 23.5]],
                      width: 0.62, color: INK_DARK, opacity: 0.95)
  end

  Studio.compose(parts)
end

def build_pagoda(rng)
  cx = 31.0
  finial = Studio.compose(
    ink_line([[cx, -125.0], [cx - 29.0, -90.0]], width: 0.28, color: "#3A444D", opacity: 0.48),
    ink_line([[cx, -125.0], [cx + 29.0, -90.0]], width: 0.28, color: "#3A444D", opacity: 0.48),
    ink_line([[cx, -125.0], [cx, -98.0]], width: 1.15, color: "#23282C", opacity: 0.96),
    ink_poly([[cx - 2.2, -98.0], [cx + 2.2, -98.0], [cx + 1.0, -116.0], [cx - 1.0, -116.0]],
             fill: "#2A3036", stroke: INK_DARK, width: 0.45),
    ink_line([[cx - 2.8, -104.0], [cx + 2.8, -104.0]], width: 0.55, color: INK_DARK),
    ink_line([[cx - 2.4, -109.0], [cx + 2.4, -109.0]], width: 0.50, color: INK_DARK),
    ink_line([[cx - 1.9, -113.5], [cx + 1.9, -113.5]], width: 0.45, color: INK_DARK)
  )

  t5 = build_pagoda_tier(cx:, top_y: -98.0, bot_y: -80.0, top_w: 15.0, bot_w: 69.0,
                         eave_lift: 3.8, rib_count: 14, wall_h: 9.0, wall_w: 36.0, rng:)
  t4 = build_pagoda_tier(cx:, top_y: -74.5, bot_y: -59.0, top_w: 22.0, bot_w: 88.0,
                         eave_lift: 3.6, rib_count: 16, wall_h: 9.0, wall_w: 48.0, rng:)
  t3 = build_pagoda_tier(cx:, top_y: -56.0, bot_y: -16.5, top_w: 58.0, bot_w: 174.0,
                         eave_lift: 6.2, rib_count: 26, wall_h: 20.0, wall_w: 112.0, gable: true, rng:)
  t2 = build_pagoda_tier(cx:, top_y: -4.0, bot_y: 18.0, top_w: 118.0, bot_w: 214.0,
                         eave_lift: 5.5, rib_count: 30, wall_h: 18.0, wall_w: 142.0, rng:)
  t1 = build_pagoda_tier(cx: cx - 1.5, top_y: 26.0, bot_y: 49.0, top_w: 146.0, bot_w: 242.0,
                         eave_lift: 4.4, rib_count: 32, wall_h: 42.0, wall_w: 156.0, lattice: true, rng:)

  Studio.compose(finial, t5, t4, t3, t2, t1)
end

# ---------------------------------------------------------------------------
# Layer 4 — Courtyard Stone Wall, Dark Conifer Anchor & Luminous Ginkgos
# ---------------------------------------------------------------------------

def build_courtyard_walls
  Studio.compose(
    ink_box(-88, 12, -52, 54, fill: STONE_LIGHT, stroke: INK_SLATE, width: 0.50),
    fill_rect(-88, 12, -52, 16, fill: "#EAE7E1", opacity: 0.92),
    fill_rect(-80, 22, -62, 30, fill: "#4B5964", opacity: 0.72),
    ink_box(-157, 44, -66, 78, fill: STONE_LIGHT, stroke: INK_SLATE, width: 0.54),
    ink_line([[-157, 49], [-66, 49]], width: 0.45, color: STONE_SHADE),
    ink_box(106, 12, 136, 38, fill: STONE_LIGHT, stroke: INK_SLATE, width: 0.48),
    fill_rect(106, 12, 136, 15.5, fill: "#EAE7E1", opacity: 0.90)
  )
end

def build_conifer_anchor(rng)
  # Deep evergreen conifer mass grounded down to rooftop edge (critical notan anchor in front of Tier 1 wall)
  conifer_base = brush_dab(34.0, 92.0, 33.0, 34.0, lobes: 14, rng:, jag: 0.26)
  conifer_parts = [wp(conifer_base, smooth: true, closed: true).colored(CONIFER_DARK).opacity(0.98)]
  22.times do
    cx = 4.0 + rng.rand * 56.0
    cy = 58.0 + rng.rand * 58.0
    r_cf = rng.rand
    col = if r_cf < 0.52
            CONIFER_MID
          elsif r_cf < 0.84
            CONIFER_LIT
          else
            CONIFER_DARK
          end
    conifer_parts << wp(brush_dab(cx, cy, 5.2 + rng.rand * 4.8, 4.6 + rng.rand * 4.2, lobes: 8, rng:, jag: 0.32),
                        smooth: true, closed: true)
                       .colored(col)
                       .opacity(0.90)
  end

  Studio.compose(conifer_parts)
end

def build_ginkgo_cluster(cx:, cy:, rx:, ry:, count:, rng:, bright_bias: 0.0, trunks: true)
  parts = []
  if trunks
    parts << ink_line([[cx, cy + ry * 0.95], [cx - rx * 0.14, cy + ry * 0.1], [cx - rx * 0.32, cy - ry * 0.32]],
                      width: 1.5, color: TRUNK_DARK, opacity: 0.72)
    parts << ink_line([[cx - rx * 0.08, cy + ry * 0.35], [cx + rx * 0.28, cy - ry * 0.25]],
                      width: 1.15, color: TRUNK_DARK, opacity: 0.65)
  end

  # Solid warm burnt-amber silhouette base prevents muddy double-multiply grayness
  parts << wp(brush_dab(cx, cy + ry * 0.06, rx * 0.95, ry * 0.92, lobes: 14, rng:, jag: 0.28),
              smooth: true, closed: true)
             .colored(GINKGO_BR)
             .opacity(0.94)

  # Crisp, luminous layered fan/tuft dabs (opaque highs sing against cool overcast sky)
  count.times do
    ang = rng.rand * Studio::Ease::TAU
    dist = Math.sqrt(rng.rand) * 0.88
    lx = cx + Math.cos(ang) * rx * dist
    ly = cy + Math.sin(ang) * ry * dist
    norm_y = (ly - (cy - ry)) / [ry * 2.0, 1.0].max
    pick = rng.rand - norm_y * 0.36 + bright_bias
    col = if pick > 0.64
            GINKGO_LEMON
          elsif pick > 0.40
            GINKGO_BRIGHT
          elsif pick > 0.18
            GINKGO_GOLD
          elsif pick > 0.0
            GINKGO_MID
          else
            GINKGO_SHADE
          end
    tuft_r = (3.6 + rng.rand * 6.0) * (0.85 + 0.22 * (1.0 - dist))
    parts << wp(brush_dab(lx, ly, tuft_r, tuft_r * (0.76 + rng.rand * 0.34), lobes: 8, rng:, jag: 0.34),
                smooth: true, closed: true)
               .colored(col)
               .opacity(0.94)
  end

  8.times do
    ang = -Math::PI * 0.92 + rng.rand * Math::PI * 1.45
    ex = cx + Math.cos(ang) * rx * (0.76 + rng.rand * 0.22)
    ey = cy + Math.sin(ang) * ry * (0.76 + rng.rand * 0.22)
    parts << ink_line([[ex - 2.8, ey + 1.0], [ex - 0.6, ey - 1.6], [ex + 1.6, ey + 0.8], [ex + 3.2, ey - 1.2]],
                      width: 0.40, color: INK_FOLIAGE, opacity: 0.62)
  end

  Studio.compose(parts)
end

def build_ginkgos(rng)
  Studio.compose(
    build_ginkgo_cluster(cx: -182, cy: 52, rx: 32, ry: 34, count: 24, rng:, bright_bias: 0.04),
    build_ginkgo_cluster(cx: -124, cy: 48, rx: 34, ry: 32, count: 22, rng:, bright_bias: 0.08),
    build_ginkgo_cluster(cx: -18, cy: 76, rx: 36, ry: 34, count: 24, rng:, bright_bias: 0.12),
    build_ginkgo_cluster(cx: 56, cy: 50, rx: 30, ry: 30, count: 24, rng:, bright_bias: 0.20),
    build_ginkgo_cluster(cx: 164, cy: 82, rx: 48, ry: 60, count: 40, rng:, bright_bias: 0.14)
  )
end

# ---------------------------------------------------------------------------
# Layer 5 — Full Edge-to-Edge Foreground Korean Rooftop Anchor
# ---------------------------------------------------------------------------

def build_foreground_rooftop(rng)
  parts = []

  # Rooftop deck ground band prevents blank background showing between left equipment & parapet
  parts << fill_rect(-242, 96, 102, 134, fill: "#D4D1CA", opacity: 0.96)
  parts << fill_rect(-242, 114, 102, 128, fill: "#B8B4AC", opacity: 0.92)

  # 1. Left-edge metal signboard / panel frame
  parts << ink_box(-242, 66, -218, 132, fill: "#F1ECE4", stroke: INK_DARK, width: 1.15, overshoot: 1.0, rng:)
  parts << ink_line([[-222, 67], [-222, 132]], width: 0.9, color: INK_DARK)
  parts << fill_rect(-242, 66, -218, 70, fill: "#7A6052", opacity: 0.78)

  # 2. Galvanized HVAC ducts, mechanical housing & curved elbow
  parts << ink_box(-218, 98, -172, 122, fill: "#9B9890", stroke: INK_DARK, width: 0.85)
  parts << ink_box(-218, 78, -162, 104, fill: DUCT_MID, stroke: INK_DARK, width: 0.95, overshoot: 0.8, rng:)
  parts << fill_rect(-218, 78, -162, 84, fill: DUCT_LIT, opacity: 0.78)
  parts << fill_rect(-218, 96, -162, 104, fill: DUCT_SHADE, opacity: 0.65)
  parts << hatch_rect(-218, 97, -162, 104, step: 3.4, color: INK_DARK, width: 0.32, opacity: 0.38, slope: 0.7)

  elbow = Studio::Geometry.cubic_bezier([-154, 110], [-152, 68], [-134, 66], [-128, 106], steps: 9)
  parts << ink_line(elbow, width: 9.0, color: DUCT_MID, opacity: 0.98, smooth: true)
  parts << ink_line(elbow.map { |x, y| [x - 1.4, y - 1.2] }, width: 3.2, color: DUCT_LIT, opacity: 0.72, smooth: true)
  parts << ink_line(elbow.map { |x, y| [x + 1.8, y + 1.0] }, width: 2.2, color: DUCT_SHADE, opacity: 0.56, smooth: true)
  parts << ink_line(elbow, width: 0.92, color: INK_DARK, opacity: 0.86, smooth: true)

  # Mushroom exhaust vent hood
  parts << ink_box(-167, 102, -141, 118, fill: "#C9CFD3", stroke: INK_DARK, width: 1.0, overshoot: 0.7, rng:)
  parts << ink_poly([[-171, 102], [-162, 92], [-146, 92], [-137, 102]],
                    fill: "#DFE3E6", stroke: INK_DARK, width: 1.05)
  parts << hatch_rect(-166, 108, -142, 118, step: 3.2, color: INK_DARK, width: 0.32, opacity: 0.32, slope: 0.75)

  # 3. Hero 2-face angled bolted SMC modular fiberglass water tank
  parts << ink_poly([[-117, 67], [-91, 63], [-91, 126], [-117, 124]],
                    fill: TANK_SHADE, stroke: INK_DARK, width: 1.05)
  parts << ink_poly([[-91, 63], [-50, 65], [-50, 127], [-91, 126]],
                    fill: TANK_MID, stroke: INK_DARK, width: 1.15)
  parts << ink_poly([[-117, 67], [-84, 59], [-50, 65], [-91, 63]],
                    fill: "#DFDBD4", stroke: INK_DARK, width: 0.95)

  [
    [-81.5, 79.0, 7.8, 11.4], [-61.5, 79.5, 7.8, 11.4],
    [-81.5, 110.5, 7.8, 11.4], [-61.5, 110.5, 7.8, 11.4]
  ].each do |px, py, rx, ry|
    parts << ellipse(rx * 2, ry * 2).colored(TANK_LIT).opacity(0.84).move(right: px, down: py)
    parts << ellipse(rx * 2, ry * 2).outlined("#787268", width: 0.42).opacity(0.60).move(right: px, down: py)
  end
  [[-104.0, 80.5, 9.2, 11.0], [-104.0, 109.5, 9.2, 11.0]].each do |px, py, rx, ry|
    parts << ellipse(rx * 2, ry * 2).colored("#B2ABA2").opacity(0.66).move(right: px, down: py)
  end

  parts << ink_line([[-91, 95], [-50, 96]], width: 0.80, color: INK_DARK, opacity: 0.88)
  parts << ink_line([[-70.5, 64], [-70.5, 126.5]], width: 0.80, color: INK_DARK, opacity: 0.88)
  parts << ink_line([[-117, 96], [-91, 95]], width: 0.65, color: INK_DARK, opacity: 0.80)
  parts << hatch_rect(-117, 114, -91, 124, step: 3.4, color: INK_DARK, width: 0.30, opacity: 0.32, slope: 0.85)

  # Vertical steel access ladder + twin curved safety hoops rising to y = 38
  lx0 = -85.0
  lx1 = -76.5
  parts << ink_line([[lx0, 128], [lx0, 44]], width: 0.92, color: "#4D5358", opacity: 0.94)
  parts << ink_line([[lx1, 128], [lx1, 44]], width: 0.92, color: "#4D5358", opacity: 0.94)
  hoop_l = Studio::Geometry.cubic_bezier([lx0, 44], [lx0, 36], [lx0 + 6.0, 36], [lx0 + 6.0, 45], steps: 6)
  hoop_r = Studio::Geometry.cubic_bezier([lx1, 44], [lx1, 36], [lx1 + 6.0, 36], [lx1 + 6.0, 45], steps: 6)
  parts << ink_line(hoop_l, width: 0.82, color: "#3A4046", opacity: 0.92, smooth: true)
  parts << ink_line(hoop_r, width: 0.82, color: "#3A4046", opacity: 0.92, smooth: true)
  (0..9).each do |r|
    ry = 66.0 + r * 6.4
    parts << ink_line([[lx0, ry], [lx1, ry]], width: 0.68, color: "#3A4046", opacity: 0.9)
  end

  # 4. Mid-foreground rooftop clutter (curved vent, blue tarp, AC box)
  gooseneck = Studio::Geometry.cubic_bezier([-33, 114], [-33, 98], [-25, 98], [-25, 108], steps: 6)
  parts << ink_line(gooseneck, width: 3.4, color: "#DDD9D1", opacity: 0.96, smooth: true)
  parts << ink_line(gooseneck, width: 0.72, color: INK_DARK, opacity: 0.86, smooth: true)
  parts << fill_rect(34, 111, 86, 122, fill: TARP_BLUE, opacity: 0.86)
  parts << ink_box(50, 104, 62, 116, fill: "#E2DFD8", stroke: INK_DARK, width: 0.75)

  # 5. Concrete parapet wall & horizontal rusted pipe
  parts << ink_poly([[-242, 129], [102, 120], [102, 137], [-242, 137]],
                    fill: PARAPET_FACE, stroke: INK_DARK, width: 1.2)
  parts << ink_poly([[-242, 129], [102, 120], [102, 125], [-242, 133]],
                    fill: PARAPET_TOP, stroke: INK_DARK, width: 0.9)
  parts << hatch_rect(-240, 128, 98, 135, step: 4.8, color: INK_DARK, width: 0.34, opacity: 0.24, slope: 0.9)

  parts << ink_box(-50, 120, 22, 125, fill: "#C9BFB4", stroke: INK_DARK, width: 0.88, overshoot: 0.6, rng:)
  parts << fill_rect(-42, 120, -24, 125, fill: RUST_COLOR, opacity: 0.60)
  parts << fill_rect(10, 118, 18, 127, fill: RUST_COLOR, opacity: 0.76)
  parts << ink_box(-36, 117, -30, 126, fill: "#9B6E52", stroke: INK_DARK, width: 0.7)

  # 6. Dark lamp posts & bottom-right white slatted railing
  parts << ink_line([[108, 132], [108, 86]], width: 1.15, color: "#191E20", opacity: 0.94)
  parts << ink_line([[209, 130], [209, 76]], width: 1.15, color: "#191E20", opacity: 0.94)
  parts << ink_line([[209, 78], [219, 76]], width: 0.85, color: "#191E20", opacity: 0.92)
  parts << ink_box(118, 123, 242, 137, fill: "#F0EDE6", stroke: INK_DARK, width: 0.95)
  x = 122.0
  while x < 240.0
    parts << fill_rect(x, 126, x + 2.8, 137, fill: "#28261E", opacity: 0.84)
    x += 7.2
  end

  Studio.compose(parts)
end

# ---------------------------------------------------------------------------
# Subtly Alive 5.0s Ambient Life Specs
# ---------------------------------------------------------------------------

def build_leaf_specs(rng)
  Array.new(14) do
    {
      start_x: -60.0 + rng.rand * 280.0,
      start_y: -25.0 + rng.rand * 115.0,
      drift_x: -55.0 - rng.rand * 65.0,
      drift_y: 45.0 + rng.rand * 48.0,
      sway_amp: 4.5 + rng.rand * 5.0,
      phase: rng.rand * Studio::Ease::TAU,
      offset: rng.rand,
      scale: 0.78 + rng.rand * 0.56,
      color: rng.rand < 0.55 ? GINKGO_BRIGHT : GINKGO_GOLD
    }
  end
end

def render_ginkgo_leaf(scale:, rot_deg:, color:, opacity:)
  wp([[0.0, 2.0], [-2.2, -0.8], [-1.2, -2.0], [0.0, -1.2], [1.2, -2.0], [2.2, -0.8]], closed: true)
    .colored(color)
    .outlined(INK_WARM, width: 0.25)
    .scale(scale)
    .rotate(rot_deg)
    .opacity(opacity)
end

def build_sway_clusters(rng)
  [
    { cx: -194, cy: 36, r: 8.5, phase: 0.4, amp: 1.1, col: GINKGO_GOLD },
    { cx: -136, cy: 30, r: 8.0, phase: 1.7, amp: 1.0, col: GINKGO_BRIGHT },
    { cx: -28, cy: 52, r: 7.5, phase: 2.9, amp: 0.9, col: GINKGO_LEMON },
    { cx: 52, cy: 30, r: 8.5, phase: 4.1, amp: 1.2, col: GINKGO_LEMON },
    { cx: 146, cy: 40, r: 10.0, phase: 0.9, amp: 1.3, col: GINKGO_BRIGHT },
    { cx: 186, cy: 62, r: 10.5, phase: 2.3, amp: 1.4, col: GINKGO_GOLD },
    { cx: 162, cy: 110, r: 9.5, phase: 5.0, amp: 1.0, col: GINKGO_MID }
  ].map do |spec|
    spec.merge(shape: wp(brush_dab(0.0, 0.0, spec[:r], spec[:r] * 0.76, lobes: 8, rng:, jag: 0.32),
                         smooth: true, closed: true)
                        .colored(spec[:col])
                        .opacity(0.86))
  end
end

def render_ambient_layer(t:, sec:, theta:, leaf_specs:, sway_clusters:)
  parts = []

  mist_op = 0.06 + 0.04 * Math.sin(theta)
  parts << ellipse(280, 42).colored("#F3F4F0").opacity(mist_op).move(right: 45 + 6.0 * Math.sin(theta), up: 82)

  sway_clusters.each do |c|
    dx = Math.sin(theta + c[:phase]) * c[:amp]
    dy = Math.cos(theta * 2.0 + c[:phase]) * (c[:amp] * 0.25)
    parts << c[:shape].move(right: c[:cx] + dx, down: c[:cy] + dy)
  end

  leaf_specs.each do |leaf|
    u = (t + leaf[:offset]) % 1.0
    fade = Math.sin(u * Math::PI)
    lx = leaf[:start_x] + leaf[:drift_x] * u + Math.sin(theta * 2.0 + leaf[:phase]) * leaf[:sway_amp]
    ly = leaf[:start_y] + leaf[:drift_y] * u
    rot = Math.sin(theta * 3.0 + leaf[:phase]) * 38.0 + u * 80.0
    parts << render_ginkgo_leaf(scale: leaf[:scale], rot_deg: rot, color: leaf[:color],
                                opacity: Studio::Ease.clamp(fade * 0.94, 0.0, 0.94))
               .move(right: lx, down: ly)
  end

  5.times do |i|
    u = (t + i * 0.2) % 1.0
    vx = -154.0 + Math.sin(u * Studio::Ease::TAU + i) * (2.5 + u * 4.5) + u * 6.0
    vy = 91.0 - u * 34.0
    op = Math.sin(u * Math::PI) * 0.14
    parts << ellipse(5.0 + u * 11.0, 3.2 + u * 5.2).colored("#F7F8F5").opacity(op).move(right: vx, down: vy)
  end

  bird_vis = Studio::Ease.window(sec, start_s: 0.8, in_s: 0.4, hold_s: 2.5, out_s: 0.5)
  if bird_vis > 0.02
    prog = Studio::Ease.clamp((sec - 0.8) / 3.4, 0.0, 1.0)
    base_bx = -225.0 + prog * 155.0
    base_by = -112.0 + Math.sin(prog * Math::PI) * -8.0
    [[0.0, 0.0, 1.0], [-9.0, 5.5, 0.85], [-16.0, -3.5, 0.78]].each_with_index do |(ox, oy, sc), idx|
      flap = Math.sin(theta * 5.0 + idx * 1.4) * 1.6
      bird = [[-3.2 * sc, -flap], [0.0, 0.6], [3.2 * sc, -flap]]
      parts << ink_line(bird, width: 0.55, color: "#2D363E", opacity: bird_vis * 0.78)
                 .move(right: base_bx + ox, down: base_by + oy)
    end
  end

  Studio.compose(parts)
end

Studio.sketch(
  preset:        :widescreen,
  on:            PAPER_BASE,
  seed:          SEED,
  canvas_effect: Studio::Effects.paper(stock: :cream, grain: 0.14, discoloration: 0.05, crumple: 0.02)
) do |stage|
  rng = stage.rng(:seoul)

  static_scene = Studio.compose(
    build_sky,
    build_mountain(rng),
    build_left_skyline(rng),
    build_right_skyline(rng),
    build_courtyard_walls,
    build_pagoda(rng),
    build_conifer_anchor(rng),
    build_ginkgos(rng),
    build_foreground_rooftop(rng)
  )

  leaf_specs = build_leaf_specs(rng)
  sway_clusters = build_sway_clusters(rng)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    sec = t * LOOP_SECONDS
    theta = Studio::Ease::TAU * t
    Studio.compose(static_scene, render_ambient_layer(t:, sec:, theta:, leaf_specs:, sway_clusters:))
  end
end
