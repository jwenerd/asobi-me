# frozen_string_literal: true

require_relative "../../lib/studio"

# 35 — Clockwork Songbird
# Antique watchmaker's parchment plate (360x360, 12.0s seamless loop):
# a brass-and-verdigris mechanical songbird tracks an orbiting brass spark inside
# a 2 Hz ticking escapement dial as the palette shifts subtly from morning
# parchment to golden hour and back, culminating in a once-per-loop bell-hammer
# strike where the bird tilts back, lifts its filigree wing, opens its hinged
# beak, and rings out crisp concentric ink chime arcs.

module ClockworkSongbird
  LOOP_DURATION = 12.0
  TOTAL_FRAMES  = 360
  STROKE_W      = 1.65
  FINE_W        = 1.2

  MORNING_PALETTE = {
    paper:        "#f6f0e2",
    dial:         "#fbf7ed",
    dial_inner:   "#f2ead7",
    ink:          "#23201e",
    brass:        "#c9963b",
    brass_light:  "#e8b84b",
    bronze:       "#8a6121",
    verdigris:    "#4d8b7d",
    patina:       "#335e54",
    enamel_cream: "#efe6d0"
  }.freeze

  DUSK_PALETTE = {
    paper:        "#ede2cc",
    dial:         "#f5ecda",
    dial_inner:   "#e8dbc1",
    ink:          "#23201e",
    brass:        "#b57f2c",
    brass_light:  "#df9e3a",
    bronze:       "#754f18",
    verdigris:    "#3f786d",
    patina:       "#294e47",
    enamel_cream: "#e6d8bd"
  }.freeze

  # Closed 4-segment cubic Bezier orbit around the dial (passes cleanly near bell & perch).
  ORBIT_SEGMENTS = [
    [[0.0, -96.0], [56.0, -96.0], [96.0, -56.0], [96.0, 0.0]],
    [[96.0, 0.0], [96.0, 58.0], [54.0, 96.0], [0.0, 96.0]],
    [[0.0, 96.0], [-56.0, 96.0], [-96.0, 56.0], [-96.0, 0.0]],
    [[-96.0, 0.0], [-96.0, -56.0], [-54.0, -96.0], [0.0, -96.0]]
  ].freeze

  # Ornate watchmaker filigree wing silhouette (anchored near shoulder pivot [-14, 8]).
  WING_CMDS = [
    [:M, -14.0, 6.0],
    [:C, -28.0, 2.0, -44.0, 12.0, -48.0, 28.0],
    [:C, -34.0, 31.0, -18.0, 26.0, -4.0, 20.0],
    [:C, 2.0, 16.0, -4.0, 6.0, -14.0, 6.0],
    [:Z]
  ].freeze

  # Wind-up key bow commands in local coordinates around key shaft tip [0, 0].
  KEY_BOW_CMDS = [
    [:M, 0.0, 0.0],
    [:C, -11.0, -4.0, -13.0, -16.0, -4.0, -18.0],
    [:C, 0.0, -19.0, 0.0, -11.0, 0.0, -8.0],
    [:C, 0.0, -11.0, 0.0, -19.0, 4.0, -18.0],
    [:C, 13.0, -16.0, 11.0, -4.0, 0.0, 0.0],
    [:Z]
  ].freeze

  # Pre-sampled invariant path contours & dial polygons.
  DIAL_OUTER_RING  = Studio::Geometry.ellipse_points(136.0, 136.0, steps: 56).freeze
  DIAL_PLATE_RING  = Studio::Geometry.ellipse_points(126.0, 126.0, steps: 56).freeze
  DIAL_CHAPTER_PTS = Studio::Geometry.ellipse_points(112.0, 112.0, steps: 56).freeze
  BELL_DOME_PTS    = Studio::Geometry.ellipse_points(18.0, 14.0, center: [76.0, -72.0], steps: 24).freeze
  TORSO_BASE_PTS   = Studio::Geometry.rotate_points(
    Studio::Geometry.ellipse_points(32.0, 22.0, center: [-8.0, 15.0], steps: 32),
    -14.0,
    pivot: [-8.0, 15.0]
  ).freeze
  BREAST_PLATE_PTS = Studio::Geometry.rotate_points(
    Studio::Geometry.ellipse_points(20.0, 13.5, center: [1.0, 14.0], steps: 24),
    -18.0,
    pivot: [1.0, 14.0]
  ).freeze
  WING_PTS         = Studio::Geometry.sample_path_commands(WING_CMDS, steps: 12).freeze
  KEY_BOW_PTS      = Studio::Geometry.sample_path_commands(KEY_BOW_CMDS, steps: 10).freeze

  GEAR_CENTER = [-22.0, 16.0].freeze
  GEAR_TEETH_BASE = Array.new(12) do |idx|
    a0 = idx * 30.0 - 7.0
    a1 = idx * 30.0 + 7.0
    [
      Studio::Geometry.polar_point(34.0, a0 - 3.0, origin: GEAR_CENTER),
      Studio::Geometry.polar_point(43.0, a0, origin: GEAR_CENTER),
      Studio::Geometry.polar_point(43.0, a1, origin: GEAR_CENTER),
      Studio::Geometry.polar_point(34.0, a1 + 3.0, origin: GEAR_CENTER)
    ].freeze
  end.freeze

  Ease  = Studio::Ease
  Color = Studio::Color
  Geom  = Studio::Geometry

  module_function

  def palette_for(t)
    # Smoothly shift morning -> golden-hour -> morning over one seamless 12s cycle.
    tri = 1.0 - (2.0 * Float(t) - 1.0).abs
    mix = Ease.in_out_sine(tri)
    Color.lerp_palette(MORNING_PALETTE, DUSK_PALETTE, mix, space: :oklab)
  end

  def orbit_state(t)
    # Two full clockwise orbits per 12.0s loop; starts in open upper-left dial (0.875 offset)
    # so the resting t=0 SVG shows the spark clearly before it tucks behind the bell.
    u_total = (Float(t) * 2.0 + 0.875) % 1.0
    scaled = u_total * ORBIT_SEGMENTS.length
    seg_idx = scaled.floor % ORBIT_SEGMENTS.length
    seg_u = scaled - scaled.floor
    seg = ORBIT_SEGMENTS[seg_idx]

    pos = Geom.cubic_point(seg[0], seg[1], seg[2], seg[3], seg_u)
    tan = Geom.cubic_tangent(seg[0], seg[1], seg[2], seg[3], seg_u)
    heading_deg = Math.atan2(tan[1], tan[0]) * 180.0 / Math::PI
    { x: pos[0], y: pos[1], heading_deg: }
  end

  def outlined_poly(points, fill:, ink:, width: STROKE_W)
    path = Geom.world_path(points, smooth: false, closed: true)
    path.colored(fill) + path.outlined(ink, width:)
  end

  def render_backdrop(pal)
    Asobi.rect(364.0, 364.0).colored(pal[:paper])
  end

  def render_dial(pal, tick_idx)
    ink = pal[:ink]

    bezel = outlined_poly(DIAL_OUTER_RING, fill: pal[:brass], ink:, width: STROKE_W)
    plate = outlined_poly(DIAL_PLATE_RING, fill: pal[:dial], ink:, width: STROKE_W)
    chapter = Geom.world_path(DIAL_CHAPTER_PTS, smooth: false, closed: true)
                .colored(pal[:dial_inner])
                .outlined(ink, width: FINE_W)

    # Four engraved outer corner framing arcs around the watch bezel.
    corner_arcs = [45.0, 135.0, 225.0, 315.0].map do |mid_deg|
      pts = Geom.arc_points(146.0, 146.0, start_deg: mid_deg - 18.0, end_deg: mid_deg + 18.0, steps: 12)
      Geom.world_path(pts, smooth: true, closed: false).outlined(ink, width: FINE_W)
    end

    # 12 radial hour tick marks + cardinal brass pips via `polar_point`.
    ticks = (0...12).map do |idx|
      deg = idx * 30.0 - 90.0
      p0 = Geom.polar_point(114.0, deg)
      p1 = Geom.polar_point(123.0, deg)
      line = Geom.world_path([p0, p1], smooth: false, closed: false).outlined(ink, width: (idx % 3).zero? ? 1.9 : 1.1)
      if (idx % 3).zero?
        pip_x, pip_y = Geom.polar_point(105.0, deg)
        pip = Geom.diamond(3.0).colored(pal[:brass]).stroke(ink, width: 1.0).move(right: pip_x, down: pip_y)
        line + pip
      else
        line
      end
    end

    # Ticking escapement gear behind the bird (2 Hz discrete ticks via `stepped_state`).
    gear_deg = tick_idx * 15.0
    gear_teeth = GEAR_TEETH_BASE.map do |quad|
      pts = Geom.rotate_points(quad, gear_deg, pivot: GEAR_CENTER)
      outlined_poly(pts, fill: pal[:bronze], ink:, width: 1.1)
    end
    gear_rim = Asobi.circle(35.0).colored(pal[:brass]).stroke(ink, width: FINE_W)
                 .move(right: GEAR_CENTER[0], down: GEAR_CENTER[1])
    gear_hub = Asobi.circle(18.0).colored(pal[:dial_inner]).stroke(ink, width: FINE_W)
                 .move(right: GEAR_CENTER[0], down: GEAR_CENTER[1])
    hand_tip = Geom.polar_point(30.0, gear_deg - 90.0, origin: GEAR_CENTER)
    gear_hand = Geom.world_path([GEAR_CENTER, hand_tip], smooth: false, closed: false).outlined(ink, width: 1.4)

    Studio.compose(
      bezel, plate, chapter, *corner_arcs, *ticks,
      *gear_teeth, gear_rim, gear_hub, gear_hand
    )
  end

  def render_bell(pal, bell_shake)
    ink = pal[:ink]

    # Raised chime bell dome with subtle strike vibration (sits in front of the spark orbit).
    bell_pts = BELL_DOME_PTS.map { |px, py| [px + bell_shake, py] }
    bell_body = outlined_poly(bell_pts, fill: pal[:brass_light], ink:, width: STROKE_W)
    bell_arc_pts = Geom.arc_points(
      12.5, 9.5, center: [76.0 + bell_shake, -72.0], start_deg: 205.0, end_deg: 315.0, steps: 10
    )
    bell_glint = Geom.world_path(bell_arc_pts, smooth: true, closed: false).outlined(pal[:dial], width: 1.6)
    bell_post = Geom.tapered_capsule([76.0, -72.0], [92.0, -88.0], 2.4, 2.0)
                  .colored(pal[:bronze])
                  .stroke(ink, width: 1.1)
    bell_finial = Asobi.circle(3.8).colored(pal[:brass]).stroke(ink, width: 1.1)
                    .move(right: 76.0 + bell_shake, down: -72.0)

    Studio.compose(bell_post, bell_body, bell_glint, bell_finial)
  end

  def render_perch_and_hammer(pal, strike_u)
    ink = pal[:ink]

    # Articulated perch stand built with `tapered_capsule`.
    pedestal = Geom.tapered_capsule([0.0, 112.0], [0.0, 52.0], 5.4, 3.8).colored(pal[:bronze]).stroke(ink, width: 1.3)
    perch_bar = Geom.tapered_capsule([-54.0, 52.0], [50.0, 52.0], 3.4, 2.8).colored(pal[:brass]).stroke(ink, width: 1.3)
    perch_rivet = Asobi.circle(3.2).colored(pal[:brass_light]).stroke(ink, width: 1.1).move(right: 0.0, down: 52.0)

    # Bell hammer swings from resting angle (-125 deg) up to strike the bell (-48 deg).
    pivot = [46.0, -34.0]
    hammer_deg = Ease.lerp_angle(-124.0, -42.0, strike_u)
    head_pt = Geom.polar_point(34.0, hammer_deg, origin: pivot)
    arm = Geom.tapered_capsule(pivot, head_pt, 2.6, 1.8).colored(pal[:bronze]).stroke(ink, width: 1.2)
    head = Asobi.circle(4.6).colored(pal[:brass_light]).stroke(ink, width: 1.3).move(right: head_pt[0],
                                                                                     down: head_pt[1])
    pivot_pin = Asobi.circle(3.2).colored(pal[:brass]).stroke(ink, width: 1.1).move(right: pivot[0], down: pivot[1])

    Studio.compose(pedestal, perch_bar, perch_rivet, arm, head, pivot_pin)
  end

  def render_songbird(pal, t, sec, spark, chime_u)
    ink = pal[:ink]
    breath = Ease.in_out_sine(0.5 + 0.5 * Math.sin(Ease::TAU * 2.0 * Float(t)))
    breath_dy = -1.6 * breath
    tail_sway = Math.sin(Ease::TAU * Float(t)) * 5.0

    # Brass legs anchored from torso underside down onto perch bar (y = 52).
    leg_l = Geom.tapered_capsule([-16.0, 32.0 + breath_dy], [-18.0, 51.0], 2.7, 1.8)
              .colored(pal[:bronze]).stroke(ink, width: 1.2)
    leg_r = Geom.tapered_capsule([0.0, 33.0 + breath_dy], [2.0, 51.0], 2.7, 1.8)
              .colored(pal[:bronze]).stroke(ink, width: 1.2)

    # Sweeping curved tail plume using `tapered_ribbon(..., caps: :both)` for rounded enamel ends.
    tail_spine = Geom.quad_bezier(
      [-28.0, 22.0 + breath_dy],
      [-58.0, 34.0 + tail_sway * 0.5],
      [-88.0, 52.0 + tail_sway],
      steps: 14
    )
    tail_poly = Geom.tapered_ribbon(tail_spine, start_hw: 7.2, end_hw: 3.2, caps: :both, cap_steps: 6)
    tail = outlined_poly(tail_poly, fill: pal[:verdigris], ink:, width: STROKE_W)

    # Ornate wind-up key rotating subtly on the back via `sample_path_commands`.
    key_pivot = [-26.0, -2.0 + breath_dy]
    key_rot = -42.0 + 9.0 * (Ease.in_out_sine(0.5 + 0.5 * Math.sin(Ease::TAU * 3.0 * Float(t))) - 0.5)
    key_shaft_tip = Geom.polar_point(14.0, key_rot - 90.0, origin: key_pivot)
    key_shaft = Geom.tapered_capsule(key_pivot, key_shaft_tip, 2.2, 2.0).colored(pal[:brass]).stroke(ink, width: 1.2)
    bow_pts = Geom.rotate_points(
      KEY_BOW_PTS.map { |kx, ky| [kx + key_shaft_tip[0], ky + key_shaft_tip[1]] },
      key_rot,
      pivot: key_shaft_tip
    )
    key_bow = outlined_poly(bow_pts, fill: pal[:brass_light], ink:, width: FINE_W)

    # Torso & verdigris enamel breast plate.
    torso_pts = TORSO_BASE_PTS.map { |tx, ty| [tx, ty + breath_dy] }
    torso = outlined_poly(torso_pts, fill: pal[:brass], ink:, width: STROKE_W)
    breast_pts = BREAST_PLATE_PTS.map { |bx, by| [bx, by + breath_dy] }
    breast = outlined_poly(breast_pts, fill: pal[:verdigris], ink:, width: FINE_W)

    # Filigree wing lifts during the chime beat (`rotate_points`).
    wing_pivot = [-14.0, 7.0 + breath_dy]
    wing_angle = -22.0 * chime_u + 2.5 * breath
    wing_raw = WING_PTS.map { |wx, wy| [wx, wy + breath_dy] }
    wing_pts = Geom.rotate_points(wing_raw, wing_angle, pivot: wing_pivot)
    wing = outlined_poly(wing_pts, fill: pal[:enamel_cream], ink:, width: STROKE_W)
    wing_rivet = Asobi.circle(3.2).colored(pal[:brass_light]).stroke(ink, width: 1.1)
                   .move(right: wing_pivot[0], down: wing_pivot[1])

    # Head + shortest-arc spark gaze (`lerp_angle`) across ±180° wrap.
    head_cx = 16.0
    head_cy = -11.0 + breath_dy * 0.85
    raw_spark_deg = Math.atan2(spark[:y] - head_cy, spark[:x] - head_cx) * 180.0 / Math::PI
    gaze_deg = Ease.lerp_angle(raw_spark_deg, -28.0, chime_u)
    head_tilt = -8.0 * chime_u + 10.0 * Math.sin(Geom.deg_to_rad(gaze_deg))

    # Crest feather above the crown (`tapered_ribbon` with `caps: :both`).
    crest_spine = Geom.quad_bezier(
      [head_cx - 2.0, head_cy - 14.0],
      [head_cx - 12.0, head_cy - 28.0],
      [head_cx - 24.0, head_cy - 34.0],
      steps: 10
    )
    crest_poly = Geom.rotate_points(
      Geom.tapered_ribbon(crest_spine, start_hw: 3.6, end_hw: 1.4, caps: :both, cap_steps: 5),
      head_tilt,
      pivot: [head_cx, head_cy]
    )
    crest = outlined_poly(crest_poly, fill: pal[:patina], ink:, width: FINE_W)

    # Hinged upper & lower beak jaws rotating cleanly around beak pivot.
    beak_pivot = Geom.rotate_point([head_cx + 13.5, head_cy + 1.0], head_tilt, pivot: [head_cx, head_cy])
    upper_jaw_base = [
      [beak_pivot[0] - 2.0, beak_pivot[1] - 4.5],
      [beak_pivot[0] + 16.0, beak_pivot[1] - 0.8],
      [beak_pivot[0] - 1.0, beak_pivot[1] + 0.5]
    ]
    lower_jaw_base = [
      [beak_pivot[0] - 1.5, beak_pivot[1] + 0.2],
      [beak_pivot[0] + 13.5, beak_pivot[1] + 0.8],
      [beak_pivot[0] - 2.0, beak_pivot[1] + 4.4]
    ]
    upper_jaw = outlined_poly(
      Geom.rotate_points(upper_jaw_base, -18.0 * chime_u + head_tilt, pivot: beak_pivot),
      fill: pal[:brass_light], ink:, width: FINE_W
    )
    lower_jaw = outlined_poly(
      Geom.rotate_points(lower_jaw_base, 22.0 * chime_u + head_tilt, pivot: beak_pivot),
      fill: pal[:bronze], ink:, width: FINE_W
    )

    head_shell = Asobi.circle(17.5).colored(pal[:brass]).stroke(ink, width: STROKE_W)
                   .move(right: head_cx, down: head_cy)
    eye_center = Geom.rotate_point([head_cx + 4.5, head_cy - 3.0], head_tilt, pivot: [head_cx, head_cy])
    eye_bezel = Asobi.circle(5.6).colored(pal[:enamel_cream]).stroke(ink, width: FINE_W)
                  .move(right: eye_center[0], down: eye_center[1])
    pupil_x, pupil_y = Geom.polar_point(1.9, gaze_deg, origin: eye_center)
    eye_pupil = Asobi.circle(2.7).colored(ink).move(right: pupil_x, down: pupil_y)
    eye_glint = Asobi.circle(0.9).colored(pal[:dial]).move(right: pupil_x - 0.8, down: pupil_y - 0.8)

    # Subtle wind-up blink inside a secondary `Ease.window`.
    blink_u = Ease.window(sec, start_s: 5.55, in_s: 0.10, hold_s: 0.06, out_s: 0.12, ease_in: :in_out_sine)
    eye_lid = if blink_u > 0.02
                Asobi.ellipse(10.8, 10.8 * blink_u).colored(pal[:brass]).stroke(ink, width: 1.0)
                  .move(right: eye_center[0], down: eye_center[1])
              else
                Asobi.nothing
              end

    beak_tip = Geom.rotate_point([beak_pivot[0] + 15.0, beak_pivot[1]], head_tilt, pivot: beak_pivot)
    bird_art = Studio.compose(
      key_shaft, key_bow, tail, leg_l, leg_r, torso, breast,
      crest, upper_jaw, lower_jaw, head_shell, eye_bezel, eye_pupil, eye_glint, eye_lid,
      wing, wing_rivet
    )
    { art: bird_art, beak_tip: }
  end

  def render_spark(pal, spark)
    ink = pal[:ink]

    # Velocity-aligned orbiting brass spark using `cubic_tangent` heading + `deg_to_rad`.
    rad = Geom.deg_to_rad(spark[:heading_deg])
    trail_pt = [spark[:x] - Math.cos(rad) * 14.0, spark[:y] - Math.sin(rad) * 14.0]
    spark_trail = Geom.tapered_capsule(trail_pt, [spark[:x], spark[:y]], 1.0, 3.6)
                    .colored(pal[:brass_light]).opacity(0.65)
    spark_core = Asobi.circle(4.4).colored(pal[:brass_light]).stroke(ink, width: 1.2)
                   .move(right: spark[:x], down: spark[:y])
    spark_ring = Asobi.circle(7.2).outlined(pal[:brass], width: 1.0).opacity(0.55)
                   .move(right: spark[:x], down: spark[:y])

    Studio.compose(spark_trail, spark_ring, spark_core)
  end

  def render_chime(pal, t, beak_tip, chime_u)
    return Asobi.nothing if chime_u <= 0.02

    ink = pal[:ink]
    # Quantized 10 fps frame index shimmer on the concentric chime ripples.
    shimmer_step = Ease.frame_index(t, TOTAL_FRAMES) / 3
    shimmer = shimmer_step.even? ? 1.0 : 0.84
    ripples = [14.0, 25.0, 36.0].each_with_index.map do |base_r, idx|
      r = base_r + 10.0 * chime_u
      arc_pts = Geom.arc_points(
        r, r, center: beak_tip, start_deg: -46.0 + idx * 4.0, end_deg: 24.0 - idx * 3.0, steps: 12
      )
      Geom.world_path(arc_pts, smooth: true, closed: false)
        .outlined(idx.even? ? ink : pal[:verdigris], width: 1.5 - idx * 0.25)
        .opacity(chime_u * shimmer * (0.95 - idx * 0.22))
    end

    Studio.compose(*ripples)
  end

  def render_frame(t)
    sec = Float(t) * LOOP_DURATION
    pal = palette_for(t)
    spark = orbit_state(t)

    # Discrete 2 Hz horological escapement ticks (24 ticks over 12s / 360 frames).
    tick_idx = Ease.stepped_state(t, total_frames: TOTAL_FRAMES, hold_frames: 15, states: 24)
    chime_u = Ease.window(sec, start_s: 6.2, in_s: 0.25, hold_s: 1.4, out_s: 0.45)
    strike_u = Ease.window(sec, start_s: 6.08, in_s: 0.14, hold_s: 0.08, out_s: 0.35,
                                ease_in: :in_cubic, ease_out: :out_back)
    bell_shake = strike_u > 0.01 ? Math.sin(sec * 52.0) * 1.4 * Ease.clamp(strike_u, 0.0, 1.0) : 0.0

    bird = render_songbird(pal, t, sec, spark, chime_u)
    Studio.compose(
      render_backdrop(pal),
      render_dial(pal, tick_idx),
      render_spark(pal, spark),
      render_bell(pal, bell_shake),
      render_perch_and_hammer(pal, strike_u),
      bird[:art],
      render_chime(pal, t, bird[:beak_tip], chime_u)
    )
  end
end

Studio.sketch(
  preset: :square,
  on:     ClockworkSongbird::MORNING_PALETTE[:paper],
  grain:  true,
  seed:   35
) do |_stage|
  Asobi.nothing.animate(every: ClockworkSongbird::LOOP_DURATION) do |_picture, t|
    ClockworkSongbird.render_frame(t)
  end
end
