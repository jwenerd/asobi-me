# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 8601
LOOP_SECONDS = 6.0
FPS          = 30

# Vintage Krampuslauf spot-ink palette
INK_PLATE    = "#171822"
INK_BLACK    = "#0E0D13"
FUR_DARK     = "#1D1922"
FUR_MID      = "#2B2532"
FUR_LIGHT    = "#3E3647"
CRIMSON      = "#C9382B"
CRIMSON_DEEP = "#6E1F24"
CRIMSON_HI   = "#EC6B5E"
AMBER_GLOW   = "#F4B83A"
AMBER_DEEP   = "#D67A22"
BRASS_MAIN   = "#E2A83B"
BRASS_SHADE  = "#9A661A"
BRASS_HI     = "#F7DC8C"
BONE_MAIN    = "#DFD1B5"
BONE_SHADE   = "#9C8B6E"
BONE_BRIGHT  = "#F4ECDC"
MOUTH_DARK   = "#260B10"

# Samples a closed contour from chained cubic Bezier segments `[p0, p1, p2, p3]`.
def sample_closed_beziers(segments, steps_per_segment: 12)
  segments.flat_map do |p0, p1, p2, p3|
    Studio::Geometry.cubic_bezier(p0, p1, p2, p3, steps: steps_per_segment)[0...-1]
  end
end

# Precomputed deterministic minimal background specks (very sparse snow/ash).
SPECK_DATA = begin
  rng = ::Random.new(SEED + 17)
  Array.new(7) do |i|
    {
      x:       -106.0 + (i * 35.0) + rng.rand(-10.0..10.0),
      y0:      rng.rand(-210.0..210.0),
      radius:  rng.rand(1.2..2.2),
      sway:    rng.rand(3.0..7.0),
      phase:   rng.rand(0.0..Studio::Ease::TAU),
      speed:   i.even? ? 1 : 2,
      color:   i == 2 || i == 5 ? BRASS_HI : BONE_BRIGHT,
      opacity: rng.rand(0.28..0.52)
    }
  end
end.freeze

# Static print plate, subtle hairline border, and crimson-plum backdrop aura.
STATIC_BACKDROP = begin
  plate = rect(246, 456).colored(INK_PLATE)
  hairline = rect(234, 444).outlined(BONE_MAIN, width: 1.1).opacity(0.26)
  halo_outer = circle(96).colored(CRIMSON_DEEP).opacity(0.22).move(up: 18)
  halo_inner = circle(64).colored(CRIMSON).opacity(0.11).move(up: 22)
  Studio.compose(plate, halo_outer, halo_inner, hairline)
end

# Hunched cartoon shoulders & shaggy fur mantle.
SHOULDER_POINTS = sample_closed_beziers(
  [
    [[-102.0, 178.0], [-108.0, 128.0], [-82.0, 92.0], [-42.0, 82.0]],
    [[-42.0, 82.0], [-14.0, 76.0], [14.0, 76.0], [42.0, 82.0]],
    [[42.0, 82.0], [84.0, 92.0], [108.0, 128.0], [102.0, 178.0]],
    [[102.0, 178.0], [74.0, 166.0], [46.0, 186.0], [18.0, 172.0]],
    [[18.0, 172.0], [-2.0, 190.0], [-24.0, 188.0], [-44.0, 172.0]],
    [[-44.0, 172.0], [-68.0, 184.0], [-86.0, 168.0], [-102.0, 178.0]]
  ],
  steps_per_segment: 10
).freeze

SHOULDER_RIM_POINTS = Studio::Geometry.cubic_bezier(
  [-96.0, 164.0], [-100.0, 126.0], [-78.0, 96.0], [-42.0, 86.0], steps: 14
).freeze

STATIC_SHOULDERS = begin
  body = Studio::Geometry.world_path(SHOULDER_POINTS, smooth: false, closed: true)
                         .colored(FUR_DARK)
                         .outlined(INK_BLACK, width: 3.4)
  chest_fur = Studio::Geometry.world_path(
    [
      [-56.0, 118.0], [-36.0, 146.0], [-20.0, 128.0], [0.0, 154.0],
      [22.0, 128.0], [38.0, 146.0], [56.0, 118.0], [40.0, 102.0], [-40.0, 102.0]
    ],
    smooth: false, closed: true
  ).colored(FUR_MID).opacity(0.65)
  rim = Studio::Geometry.world_path(SHOULDER_RIM_POINTS).stroke(CRIMSON, width: 2.6).opacity(0.75)
  Studio.compose(body, chest_fur, rim)
end

# Builds one sweeping spiral ram horn (`side` = -1 for left, +1 for right).
def build_horn(side)
  s = Float(side)
  spine_lower = Studio::Geometry.cubic_bezier(
    [s * 24.0, -70.0],
    [s * 76.0, -96.0],
    [s * 108.0, -142.0],
    [s * 82.0, -184.0],
    steps: 16
  )
  spine_curl = Studio::Geometry.cubic_bezier(
    [s * 82.0, -184.0],
    [s * 62.0, -210.0],
    [s * 22.0, -196.0],
    [s * 34.0, -162.0],
    steps: 14
  )
  spine = spine_lower + spine_curl[1..]

  horn_pts = Studio::Geometry.tapered_ribbon(
    spine,
    start_hw: 17.5,
    end_hw:   2.6,
    caps:     :end
  )
  horn_fill = Studio::Geometry.world_path(horn_pts, smooth: false, closed: true)
                              .colored(BONE_MAIN)
                              .outlined(INK_BLACK, width: 3.0)

  # Inner shadow ribbon along the underside of the horn
  inner_pts = Studio::Geometry.tapered_ribbon(
    spine[0..20],
    start_hw: 7.5,
    end_hw:   1.5
  )
  horn_shade = Studio::Geometry.world_path(inner_pts, smooth: false, closed: true)
                               .colored(BONE_SHADE)
                               .opacity(0.45)

  # Curved horn ridge bands
  ridges = [4, 8, 12, 16, 20, 24].map do |idx|
    pt = spine[idx]
    prev_pt = spine[[idx - 1, 0].max]
    next_pt = spine[[idx + 1, spine.length - 1].min]
    tx = next_pt[0] - prev_pt[0]
    ty = next_pt[1] - prev_pt[1]
    len = Math.hypot(tx, ty)
    nx = -ty / len
    ny = tx / len
    frac = idx.to_f / (spine.length - 1)
    hw = Studio::Ease.lerp(15.0, 4.5, frac)
    Studio::Geometry.world_path(
      [[pt[0] - nx * hw, pt[1] - ny * hw], [pt[0] + nx * hw, pt[1] + ny * hw]]
    ).stroke(INK_BLACK, width: 2.2).opacity(0.75)
  end

  Studio.compose(horn_fill, horn_shade, *ridges)
end

STATIC_HORNS = Studio.compose(build_horn(-1), build_horn(1))

# Builds a pointed tufted goat ear (`side` = -1 left, +1 right), pivoted at its root.
def build_ear(side, twitch_deg: 0.0)
  s = Float(side)
  pivot = [s * 54.0, -40.0]
  raw_pts = sample_closed_beziers(
    [
      [[s * 52.0, -48.0], [s * 84.0, -56.0], [s * 108.0, -34.0], [s * 102.0, -10.0]],
      [[s * 102.0, -10.0], [s * 86.0, -18.0], [s * 74.0, -16.0], [s * 54.0, -24.0]],
      [[s * 54.0, -24.0], [s * 50.0, -32.0], [s * 50.0, -40.0], [s * 52.0, -48.0]]
    ],
    steps_per_segment: 8
  )
  inner_pts = [
    [s * 60.0, -38.0], [s * 88.0, -36.0], [s * 94.0, -20.0], [s * 66.0, -28.0]
  ]

  pts = twitch_deg.zero? ? raw_pts : Studio::Geometry.rotate_points(raw_pts, twitch_deg, pivot:)
  in_pts = twitch_deg.zero? ? inner_pts : Studio::Geometry.rotate_points(inner_pts, twitch_deg, pivot:)

  outer = Studio::Geometry.world_path(pts, smooth: false, closed: true)
                          .colored(FUR_MID)
                          .outlined(INK_BLACK, width: 3.0)
  inner = Studio::Geometry.world_path(in_pts, smooth: false, closed: true)
                          .colored(CRIMSON_DEEP)
                          .opacity(0.85)
  Studio.compose(outer, inner)
end

# Sculpted cartoon Krampus head with shaggy cheek tufts and pointed goatee.
HEAD_POINTS = sample_closed_beziers(
  [
    # Forehead & crown
    [[-46.0, -68.0], [-22.0, -86.0], [22.0, -86.0], [46.0, -68.0]],
    # Right temple to shaggy cheek tuft
    [[46.0, -68.0], [64.0, -52.0], [72.0, -20.0], [68.0, 6.0]],
    [[68.0, 6.0], [78.0, 14.0], [72.0, 28.0], [54.0, 32.0]],
    # Right jaw tapering into chin & goatee
    [[54.0, 32.0], [48.0, 52.0], [32.0, 68.0], [14.0, 78.0]],
    # Pointed shaggy goatee beard
    [[14.0, 78.0], [20.0, 96.0], [8.0, 108.0], [0.0, 116.0]],
    [[0.0, 116.0], [-10.0, 106.0], [-20.0, 94.0], [-14.0, 78.0]],
    # Left jaw to shaggy cheek tuft
    [[-14.0, 78.0], [-32.0, 68.0], [-48.0, 52.0], [-54.0, 32.0]],
    [[-54.0, 32.0], [-72.0, 28.0], [-78.0, 14.0], [-68.0, 6.0]],
    [[-68.0, 6.0], [-72.0, -20.0], [-64.0, -52.0], [-46.0, -68.0]]
  ],
  steps_per_segment: 9
).freeze

HEAD_RIM_POINTS = Studio::Geometry.cubic_bezier(
  [-46.0, -64.0], [-64.0, -44.0], [-68.0, -12.0], [-62.0, 10.0], steps: 12
).freeze

STATIC_HEAD_BASE = begin
  head = Studio::Geometry.world_path(HEAD_POINTS, smooth: false, closed: true)
                         .colored(FUR_MID)
                         .outlined(INK_BLACK, width: 3.4)

  # Subtle forehead tuft & snout bridge shading
  forehead_tuft = Studio::Geometry.world_path(
    [[-16.0, -78.0], [-4.0, -94.0], [2.0, -82.0], [14.0, -92.0], [18.0, -74.0]],
    smooth: false, closed: true
  ).colored(FUR_MID).outlined(INK_BLACK, width: 2.6)

  cheek_shade = Studio::Geometry.world_path(
    [[-50.0, 16.0], [-26.0, 56.0], [0.0, 72.0], [26.0, 56.0], [50.0, 16.0], [34.0, 44.0], [0.0, 56.0], [-34.0, 44.0]],
    smooth: false, closed: true
  ).colored(FUR_DARK).opacity(0.65)

  snout_bridge = Studio::Geometry.world_path(
    [[-10.0, -14.0], [-14.0, 8.0], [0.0, 14.0], [14.0, 8.0], [10.0, -14.0]],
    smooth: true, closed: true
  ).colored(FUR_LIGHT).opacity(0.42)

  # Flared dark goat nostrils
  nostril_l = ellipse(5.5, 3.0).colored(INK_BLACK).rotate(22).move(left: 8.5, down: 6.0)
  nostril_r = ellipse(5.5, 3.0).colored(INK_BLACK).rotate(-22).move(right: 8.5, down: 6.0)

  rim = Studio::Geometry.world_path(HEAD_RIM_POINTS).stroke(CRIMSON, width: 2.8).opacity(0.82)

  Studio.compose(head, forehead_tuft, cheek_shade, snout_bridge, nostril_l, nostril_r, rim)
end

# Sly heavy-lidded cartoon eyes with animated side-eye gaze and quick blink.
def build_eyes(gaze_x, gaze_y, blink, sly_squint)
  eye_l = build_single_eye(-1, gaze_x, gaze_y, blink, sly_squint)
  eye_r = build_single_eye(1, gaze_x, gaze_y, blink, sly_squint)
  Studio.compose(eye_l, eye_r)
end

def build_single_eye(side, gaze_x, gaze_y, blink, sly_squint)
  s = Float(side)
  cx = s * 25.0
  cy = -24.0

  # Dark recessed socket
  socket = ellipse(20.0, 14.0).colored(INK_BLACK).rotate(s * -14.0).move(right: cx, down: cy)

  # Glowing amber sclera (squashes vertically during blink)
  open_h = Studio::Ease.lerp(10.5, 1.4, blink)
  sclera = ellipse(15.5, open_h).colored(AMBER_GLOW).rotate(s * -14.0).move(right: cx, down: cy + 1.0)
  amber_rim = ellipse(14.5, [open_h * 0.72, 1.0].max).colored(AMBER_DEEP).opacity(0.45)
                                                     .rotate(s * -14.0).move(right: cx, down: cy + 2.5)

  # Slit dark pupil + crisp specular glint (hidden when mostly closed)
  pupil = if blink < 0.72
            px = cx + gaze_x
            py = cy + 1.2 + gaze_y
            slit = ellipse(3.8, [open_h * 0.78, 2.0].max).colored(INK_BLACK).move(right: px, down: py)
            glint = circle(2.0).colored(BONE_BRIGHT).move(right: px - 2.6, down: py - 2.6)
            Studio.compose(slit, glint)
          else
            Asobi.nothing
          end

  # Heavy sly upper eyelid cutting across the top of the eye
  lid_drop = 3.2 * sly_squint + 6.5 * blink
  lid_pts = [
    [cx - s * 18.0, cy - 15.0],
    [cx + s * 18.0, cy - 18.0],
    [cx + s * 18.0, cy - 3.5 + lid_drop],
    [cx - s * 18.0, cy - 0.5 + lid_drop]
  ]
  eyelid = Studio::Geometry.world_path(lid_pts, smooth: false, closed: true)
                           .colored(FUR_MID)
                           .outlined(INK_BLACK, width: 2.2)

  # Expressive angled cartoon brow ridge (left brow arched slightly higher for sly asymmetry)
  brow_lift = side.negative? ? -2.2 * sly_squint : 1.8 * sly_squint
  brow_pts = [
    [cx - s * 18.0, cy - 10.0 + brow_lift],
    [cx + s * 2.0, cy - 18.0 + brow_lift],
    [cx + s * 22.0, cy - 14.0 + brow_lift * 0.5],
    [cx + s * 16.0, cy - 8.5 + brow_lift * 0.5],
    [cx - s * 14.0, cy - 5.0 + brow_lift]
  ]
  brow = Studio::Geometry.world_path(brow_pts, smooth: false, closed: true)
                         .colored(INK_BLACK)

  Studio.compose(socket, sclera, amber_rim, pupil, eyelid, brow)
end

# Lopsided fangy smirk + animated curled cartoon crimson tongue.
def build_mouth_and_tongue(tongue_out, t)
  # Wide lopsided mischievous grin cavity
  mouth_pts = sample_closed_beziers(
    [
      [[-32.0, 26.0], [-14.0, 34.0], [16.0, 32.0], [36.0, 18.0]],
      [[36.0, 18.0], [28.0, 42.0], [4.0, 48.0], [-20.0, 42.0]],
      [[-20.0, 42.0], [-28.0, 38.0], [-34.0, 32.0], [-32.0, 26.0]]
    ],
    steps_per_segment: 8
  )
  mouth_cav = Studio::Geometry.world_path(mouth_pts, smooth: false, closed: true)
                              .colored(MOUTH_DARK)
                              .outlined(INK_BLACK, width: 2.8)

  # Sharp cartoon bone fangs
  fang_l = Studio::Geometry.world_path(
    [[-22.0, 29.5], [-16.5, 42.5], [-11.5, 31.0]], smooth: false, closed: true
  ).colored(BONE_BRIGHT).outlined(INK_BLACK, width: 1.6)

  fang_r = Studio::Geometry.world_path(
    [[14.0, 28.5], [20.5, 42.0], [25.0, 25.0]], smooth: false, closed: true
  ).colored(BONE_BRIGHT).outlined(INK_BLACK, width: 1.6)

  fang_bottom = Studio::Geometry.world_path(
    [[-4.0, 44.5], [1.5, 34.5], [6.5, 44.0]], smooth: false, closed: true
  ).colored(BONE_BRIGHT).outlined(INK_BLACK, width: 1.5)

  # Sly smirk corner crease lines
  crease_l = Studio::Geometry.world_path([[-36.0, 22.0], [-31.0, 28.0]]).stroke(INK_BLACK, width: 2.2)
  crease_r = Studio::Geometry.world_path([[34.0, 14.0], [39.0, 21.0]]).stroke(INK_BLACK, width: 2.2)

  # Animated curled cartoon tongue unfurling from right side of smirk
  tongue = if tongue_out > 0.02
             wag = Math.sin(Studio::Ease::TAU * t * 5.0) * 6.0 * tongue_out
             len = tongue_out
             p0 = [12.0, 34.0]
             p1 = [18.0 + 12.0 * len, 46.0 + 16.0 * len]
             p2 = [26.0 + 20.0 * len + wag, 64.0 + 22.0 * len]
             p3 = [12.0 + 18.0 * len + wag * 1.3, 56.0 + 34.0 * len]
             spine = Studio::Geometry.cubic_bezier(p0, p1, p2, p3, steps: 14)
             ribbon = Studio::Geometry.tapered_ribbon(
               spine,
               start_hw: 7.5 * len,
               end_hw:   3.2 * len,
               caps:     :end
             )
             body = Studio::Geometry.world_path(ribbon, smooth: false, closed: true)
                                    .colored(CRIMSON)
                                    .outlined(INK_BLACK, width: 2.4)
             center_line = Studio::Geometry.world_path(spine[2..10]).stroke(CRIMSON_HI, width: 1.8).opacity(0.8)
             Studio.compose(body, center_line)
           else
             Asobi.nothing
           end

  Studio.compose(mouth_cav, fang_l, fang_r, fang_bottom, crease_l, crease_r, tongue)
end

# Heavy iron/crimson collar and swinging tarnished brass Krampus bell.
def build_collar_and_bell(bell_deg, jingle_alpha)
  collar_pts = [
    [-46.0, 100.0], [-20.0, 114.0], [20.0, 114.0], [46.0, 100.0],
    [48.0, 114.0], [22.0, 128.0], [-22.0, 128.0], [-48.0, 114.0]
  ]
  collar = Studio::Geometry.world_path(collar_pts, smooth: false, closed: true)
                           .colored(CRIMSON_DEEP)
                           .outlined(INK_BLACK, width: 3.0)
  collar_trim = Studio::Geometry.world_path(
    [[-44.0, 107.0], [-20.0, 120.0], [20.0, 120.0], [44.0, 107.0]]
  ).stroke(CRIMSON, width: 2.2).opacity(0.85)

  # Bell assembly pivoted at `[0, 122]`
  bell_shade = Studio::Geometry.world_path(
    Studio::Geometry.arc_points(15.5, 15.5, center: [0.0, 22.0], start_deg: 20.0, end_deg: 155.0, steps: 14)
  ).stroke(BRASS_SHADE, width: 4.0).opacity(0.55)
  bell_hi = Studio::Geometry.world_path(
    Studio::Geometry.arc_points(14.0, 14.0, center: [0.0, 22.0], start_deg: -150.0, end_deg: -80.0, steps: 10)
  ).stroke(BRASS_HI, width: 2.8).opacity(0.9)

  bell_local = Studio.compose(
    ring(6.5, 2.6).colored(BRASS_SHADE).move(down: 4.0),
    circle(20.0).colored(BRASS_MAIN).outlined(INK_BLACK, width: 3.0).move(down: 22.0),
    bell_shade,
    bell_hi,
    # Classic sleigh-bell keyhole slit
    line(18.0).stroke(INK_BLACK, width: 2.6).move(down: 26.0),
    circle(4.2).colored(INK_BLACK).move(down: 26.0)
  )
  bell = bell_local.rotate(bell_deg).move(down: 122.0)

  # Crisp ink jingle-arc lines flashing around the bell when rattling
  jingles = if jingle_alpha > 0.05
              [-1, 1].map do |s|
                arc1 = Studio::Geometry.world_path(
                  [[s * 28.0, 134.0], [s * 34.0, 144.0], [s * 28.0, 154.0]], smooth: true
                ).stroke(BRASS_HI, width: 2.2).opacity(jingle_alpha)
                arc2 = Studio::Geometry.world_path(
                  [[s * 36.0, 130.0], [s * 44.0, 144.0], [s * 36.0, 158.0]], smooth: true
                ).stroke(BRASS_MAIN, width: 1.8).opacity(jingle_alpha * 0.7)
                Studio.compose(arc1, arc2)
              end
            else
              []
            end

  Studio.compose(collar, collar_trim, bell, *jingles)
end

# Very sparse drifting winter snow/ash specks wrapped seamlessly over [0, 1).
def build_minimal_specks(t)
  theta = Studio::Ease::TAU * t
  specks = SPECK_DATA.map do |sp|
    span = 436.0
    raw_y = sp[:y0] + (t * sp[:speed] * span)
    y = ((raw_y + 218.0) % span) - 218.0
    x = sp[:x] + Math.sin(theta + sp[:phase]) * sp[:sway]
    circle(sp[:radius]).colored(sp[:color]).opacity(sp[:opacity]).move(right: x, down: y)
  end
  Studio.compose(*specks)
end

def build_frame(t)
  sec = t * LOOP_SECONDS
  theta = Studio::Ease::TAU * t

  # Gentle continuous breathing & subtle head sway
  breathe_y = Math.sin(theta) * 2.8
  head_tilt = Math.sin(theta - 0.5) * 1.6

  # Hero beat windows (all smooth, seamlessly returning to 0 before loop seam)
  side_eye_r = Studio::Ease.window(sec, start_s: 1.5, in_s: 0.45, hold_s: 1.05, out_s: 0.45)
  side_eye_l = Studio::Ease.window(sec, start_s: 3.45, in_s: 0.35, hold_s: 0.55, out_s: 0.40)
  gaze_x = side_eye_r * 7.2 - side_eye_l * 5.2
  gaze_y = (side_eye_r + side_eye_l) * 1.2

  sly_squint = Studio::Ease.window(sec, start_s: 1.4, in_s: 0.45, hold_s: 2.2, out_s: 0.55)
  tongue_out = Studio::Ease.window(sec, start_s: 1.9, in_s: 0.38, hold_s: 1.25, out_s: 0.42, ease_in: :out_back)
  ear_twitch = Studio::Ease.window(sec, start_s: 2.0, in_s: 0.14, hold_s: 0.12, out_s: 0.24) * -12.0
  bell_env   = Studio::Ease.window(sec, start_s: 2.05, in_s: 0.20, hold_s: 1.35, out_s: 0.45)
  bell_deg   = Math.sin(theta * 9.0) * 11.5 * bell_env + Math.sin(theta - 0.8) * 2.2
  jingle_a   = bell_env * (0.55 + 0.45 * Math.sin(theta * 18.0).abs)
  blink      = Studio::Ease.window(sec, start_s: 4.85, in_s: 0.10, hold_s: 0.06, out_s: 0.14)

  head_group = Studio.compose(
    STATIC_HORNS,
    build_ear(-1),
    build_ear(1, twitch_deg: ear_twitch),
    STATIC_HEAD_BASE,
    build_mouth_and_tongue(tongue_out, t),
    build_eyes(gaze_x, gaze_y, blink, sly_squint)
  ).rotate(head_tilt).move(down: 18.0 + breathe_y)

  bust_lower = Studio.compose(
    STATIC_SHOULDERS,
    build_collar_and_bell(bell_deg, jingle_a)
  ).move(down: 18.0 + breathe_y * 0.55)

  Studio.compose(
    STATIC_BACKDROP,
    build_minimal_specks(t),
    bust_lower,
    head_group
  )
end

Studio.sketch(
  preset:        :reel,
  fps:           FPS,
  seed:          SEED,
  controls:      false,
  canvas_effect: Studio::Effects.risograph(
    misregistration: 0.48,
    grain:           0.62,
    ink_bleed:       0.28,
    stock:           :newsprint,
    paper_aging:     0.34,
    boil:            3,
    seed:            SEED
  )
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    build_frame(t)
  end
end
