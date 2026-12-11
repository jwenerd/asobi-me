# frozen_string_literal: true

require_relative "../../lib/studio"

# 26 — Jellyfish Drift
# Solitary hand-drawn jellyfish drifting through floorless plum-indigo water
# (270x480 9:16 Reel, 8.0s seamless loop, 10 fps 3-frame dry-marker boil).

module JellyfishDrift
  BG        = "#513B56"
  DEEP_KELP = "#525174"
  MID_TEAL  = "#348AA7"
  SEAFOAM   = "#5DD39E"
  LIME      = "#BCE784"

  LOOP_DURATION = 8.0
  FPS           = 30
  TOTAL_FRAMES  = 240
  BOIL_HOLD     = 3
  BOIL_STATES   = 8
  SEED          = 4207

  BASE_X        = 0.0
  BASE_Y        = -52.0
  PLANKTON_SPAN = 504.0

  Ease = Studio::Ease
  Geom = Studio::Geometry
  TAU  = Ease::TAU

  RNG = ::Random.new(SEED)

  BOIL_TABLE = Array.new(BOIL_STATES) do
    Array.new(256) { [RNG.rand(-1.0..1.0), RNG.rand(-1.0..1.0)] }.freeze
  end.freeze

  KELP_RIBBONS = [
    {
      layer: :far, base_x: -112.0, top_y: -115.0, start_hw: 7.4, end_hw: 2.1,
      sway_amp: 16.0, phase: 0.45, color: DEEP_KELP, opacity: 0.48, blur: 1.2,
      slot: 11, blades: [0.34, 0.58, 0.78]
    },
    {
      layer: :far, base_x: 116.0, top_y: -62.0, start_hw: 6.8, end_hw: 2.0,
      sway_amp: 15.0, phase: 2.35, color: DEEP_KELP, opacity: 0.46, blur: 1.2,
      slot: 37, blades: [0.38, 0.64, 0.82]
    },
    {
      layer: :near, base_x: -74.0, top_y: -44.0, start_hw: 6.0, end_hw: 1.8,
      sway_amp: 20.0, phase: 4.10, color: MID_TEAL, opacity: 0.42, stroke_opacity: 0.55,
      slot: 67, blades: [0.42, 0.72]
    },
    {
      layer: :near, base_x: 82.0, top_y: -16.0, start_hw: 5.6, end_hw: 1.6,
      sway_amp: 18.0, phase: 5.45, color: MID_TEAL, opacity: 0.40, stroke_opacity: 0.55,
      slot: 97, blades: [0.46, 0.76]
    }
  ].freeze

  BACK_TENTACLES = [
    { anchor_x: -22.0, length: 132.0, amp: 10.5, phase: 0.6, color: MID_TEAL, width: 1.7, slot: 121 },
    { anchor_x: 23.0,  length: 138.0, amp: 11.0, phase: 2.1, color: SEAFOAM,  width: 1.6, slot: 139 }
  ].freeze

  ORAL_ARMS = [
    { anchor_x: -13.0, length: 84.0,  start_hw: 5.4, amp: 8.5, phase: 0.3, slot: 151 },
    { anchor_x: 0.0,   length: 104.0, start_hw: 6.6, amp: 9.5, phase: 1.4, slot: 167 },
    { anchor_x: 13.0,  length: 80.0,  start_hw: 5.2, amp: 8.0, phase: 2.6, slot: 181 }
  ].freeze

  FRONT_TENTACLES = [
    { anchor_x: -35.0, length: 134.0, amp: 13.0, phase: 0.15, width: 2.1, slot: 193 },
    { anchor_x: -13.0, length: 158.0, amp: 14.5, phase: 1.25, width: 2.4, slot: 211 },
    { anchor_x: 14.0,  length: 154.0, amp: 14.0, phase: 2.45, width: 2.3, slot: 227 },
    { anchor_x: 35.0,  length: 128.0, amp: 12.5, phase: 3.55, width: 2.0, slot: 241 }
  ].freeze

  PLANKTON = [
    [-112.0, 0.08, 1.8, 4.2, 0.5, LIME,    0.62, 5],
    [-88.0,  0.64, 1.3, 3.6, 1.7, SEAFOAM, 0.44, 19],
    [-64.0,  0.31, 2.1, 4.8, 2.8, LIME,    0.58, 33],
    [-42.0,  0.86, 1.1, 3.2, 4.1, SEAFOAM, 0.34, 47],
    [-18.0,  0.48, 1.5, 4.0, 0.9, LIME,    0.36, 61],
    [16.0,   0.14, 1.4, 3.8, 3.3, SEAFOAM, 0.40, 75],
    [46.0,   0.73, 2.0, 5.0, 5.1, LIME,    0.64, 89],
    [72.0,   0.26, 1.2, 3.5, 2.0, SEAFOAM, 0.38, 103],
    [94.0,   0.57, 1.9, 4.6, 4.6, LIME,    0.54, 117],
    [114.0,  0.91, 1.5, 3.9, 1.2, SEAFOAM, 0.46, 131],
    [-98.0,  0.42, 1.0, 3.0, 5.6, LIME,    0.30, 145],
    [62.0,   0.03, 1.6, 4.4, 3.9, LIME,    0.50, 159]
  ].map do |x, y0, r, wobble, phase, color, opacity, slot|
    { x:, y0:, r:, wobble:, phase:, color:, opacity:, slot: }.freeze
  end.freeze

  module_function

  def boil_index(t)
    frame = (Float(t) * TOTAL_FRAMES).floor % TOTAL_FRAMES
    (frame / BOIL_HOLD) % BOIL_STATES
  end

  def boil_offset(boil_idx, key, amp)
    dx, dy = BOIL_TABLE[boil_idx][key % 256]
    [dx * amp, dy * amp]
  end

  def jitter_points(points, boil_idx:, slot:, amp: 1.0, tip_scale: 1.0)
    last = [points.length - 1, 1].max
    points.each_with_index.map do |(px, py), idx|
      scale = amp * Ease.lerp(1.0, tip_scale, Float(idx) / last)
      dx, dy = boil_offset(boil_idx, slot + idx * 7, scale)
      [px + dx, py + dy]
    end
  end

  # Two-pass dry-marker stroke: main jittered path + subtly offset thinner echo stroke.
  def dry_marker_stroke(points, color:, width:, boil_idx:, slot:, amp: 1.0,
                        closed: false, opacity: 1.0, tip_scale: 1.0)
    main_pts = jitter_points(points, boil_idx:, slot:, amp:, tip_scale:)
    ghost_pts = jitter_points(points, boil_idx:, slot: slot + 41, amp: amp * 1.15, tip_scale:).map do |px, py|
      [px + 0.85, py - 0.55]
    end

    main = Geom.world_path(main_pts, smooth: true, closed:).outlined(color, width:).opacity(opacity)
    ghost = Geom.world_path(ghost_pts, smooth: true, closed:).outlined(color, width: width * 0.48)
              .opacity(opacity * 0.42)
    main + ghost
  end

  def build_ambient_water
    Asobi.ellipse(230.0, 290.0).colored(DEEP_KELP).opacity(0.12).blurred(26.0).move(down: -24.0)
  end

  def kelp_spine(cfg, t, steps: 16)
    base_y = 265.0
    height = base_y - cfg[:top_y]
    (0..steps).map do |idx|
      s = Float(idx) / steps
      wave = Math.sin(TAU * t + cfg[:phase] - 1.45 * s) + 0.25 * Math.sin(TAU * t + cfg[:phase] * 1.3 + 1.1 * s)
      x = cfg[:base_x] + (s**1.55) * cfg[:sway_amp] * wave
      y = base_y - height * s
      [x, y]
    end
  end

  def build_kelp_blade(anchor, side, scale, color, opacity)
    px, py = anchor
    pts = [
      [px, py],
      [px + side * 7.5 * scale, py - 4.0 * scale],
      [px + side * 14.0 * scale, py - 11.5 * scale],
      [px + side * 5.5 * scale, py - 14.0 * scale],
      [px, py - 6.0 * scale]
    ]
    Geom.world_path(pts, smooth: true, closed: true).colored(color).opacity(opacity)
  end

  def render_kelp_ribbon(cfg, t, boil_idx)
    spine = kelp_spine(cfg, t)
    j_spine = jitter_points(spine, boil_idx:, slot: cfg[:slot], amp: 1.15, tip_scale: 1.35)
    ribbon_pts = Geom.tapered_ribbon(j_spine, start_hw: cfg[:start_hw], end_hw: cfg[:end_hw])
    ribbon = Geom.world_path(ribbon_pts, smooth: true, closed: true)
               .colored(cfg[:color]).opacity(cfg[:opacity])

    blades = cfg[:blades].each_with_index.map do |frac, idx|
      anchor = Geom.sample_polyline(j_spine, frac)
      side = idx.even? ? 1.0 : -1.0
      scale = Ease.lerp(1.05, 0.72, frac)
      build_kelp_blade(anchor, side, scale, cfg[:color], cfg[:opacity] * 0.92)
    end

    piece = Studio.compose(ribbon, blades)
    if cfg[:layer] == :far
      piece.blurred(cfg[:blur])
    else
      vein = dry_marker_stroke(
        spine, color: cfg[:color], width: 1.35, boil_idx:, slot: cfg[:slot] + 17,
               amp: 1.1, opacity: cfg[:stroke_opacity], tip_scale: 1.35
      )
      piece + vein
    end
  end

  def render_kelp(t, boil_idx)
    Studio.compose(KELP_RIBBONS.map { |cfg| render_kelp_ribbon(cfg, t, boil_idx) })
  end

  def jelly_state(t)
    # Two 4.0s propulsion pulses; upward glide crests at t = 0.1875 (1.5s) and t = 0.6875 (5.5s).
    bob_phase = TAU * 2.0 * (t - 0.1875)
    bob_y = -18.0 * Math.cos(bob_phase) - 2.6 * Math.sin(2.0 * bob_phase)

    # Contraction precedes the upward glide peak, narrowing width and elongating dome height.
    squeeze_raw = Math.sin(bob_phase + 0.85) + 0.24 * Math.sin(2.0 * (bob_phase + 0.85))
    squeeze = Ease.clamp(squeeze_raw / 1.18, -1.0, 1.0)

    {
      cx: BASE_X + 6.0 * Math.sin(TAU * t + 0.35),
      cy: BASE_Y + bob_y,
      tilt_deg: 3.5 * Math.cos(TAU * t + 0.35),
      rx_scale: 1.0 - 0.10 * squeeze,
      ry_scale: 1.0 + 0.08 * squeeze,
      flare: -0.14 * squeeze,
      glow: Ease.periodic_pulse(t, 0.6875, 0.16, 0.18)
    }
  end

  def bell_contour_points(state)
    half_w = 48.0 * state[:rx_scale]
    dome_h = 54.0 * state[:ry_scale]
    rim_y = 6.0
    flare = state[:flare]

    # Upper rounded umbrella dome from left rim (-half_w) to right rim (+half_w).
    dome_steps = 16
    dome = (0..dome_steps).map do |idx|
      u = Float(idx) / dome_steps
      angle = Math::PI * (1.0 - u)
      cos_a = Math.cos(angle)
      sin_a = Math.sin(angle)
      # Slightly fuller shoulder curve for an organic moon-jelly silhouette.
      shoulder = 1.0 + 0.06 * Math.sin(Math::PI * u)
      x = half_w * cos_a * shoulder
      y = rim_y - dome_h * (sin_a**0.86)
      [x, y]
    end

    # Scalloped underside hem returning from right rim to left rim.
    scallop_steps = 14
    hem = (1...scallop_steps).map do |idx|
      u = Float(idx) / scallop_steps
      x = Ease.lerp(half_w, -half_w, u)
      arch_dip = 5.5 * Math.sin(Math::PI * u)
      lobe = (3.8 + 2.2 * flare) * Math.sin(5.0 * Math::PI * u).abs
      [x, rim_y + arch_dip + lobe]
    end

    dome + hem
  end

  def tentacle_spine(cfg, t, state, steps: 16)
    anchor_x = cfg[:anchor_x] * state[:rx_scale]
    anchor_y = 8.5
    (0..steps).map do |idx|
      s = Float(idx) / steps
      amp = cfg[:amp] * (0.15 + 0.85 * (s**1.25))
      wave = Math.sin(TAU * (2.0 * t - 0.65 * s) + cfg[:phase])
      drift = 3.2 * s * Math.sin(TAU * t + cfg[:phase] * 0.5)
      [anchor_x + amp * wave + drift, anchor_y + cfg[:length] * s]
    end
  end

  def render_back_tentacles(t, state, boil_idx)
    items = BACK_TENTACLES.map do |cfg|
      spine = tentacle_spine(cfg, t, state)
      dry_marker_stroke(
        spine, color: cfg[:color], width: cfg[:width], boil_idx:, slot: cfg[:slot],
               amp: 1.05, opacity: 0.55, tip_scale: 1.45
      )
    end
    Studio.compose(items)
  end

  def render_oral_arms(t, state, boil_idx)
    items = ORAL_ARMS.map do |cfg|
      spine = tentacle_spine(cfg, t, state, steps: 14)
      j_spine = jitter_points(spine, boil_idx:, slot: cfg[:slot], amp: 0.9, tip_scale: 1.35)
      ruffled = Geom.tapered_ribbon(j_spine, start_hw: cfg[:start_hw], end_hw: 1.3).each_with_index.map do |(px, py), i|
        ruffle = 1.6 * Math.sin(i * 1.15 + cfg[:phase])
        [px + ruffle, py]
      end
      fill = Geom.world_path(ruffled, smooth: true, closed: true)
               .colored(MID_TEAL).opacity(0.42 + 0.08 * state[:glow])
      edge = dry_marker_stroke(
        spine, color: SEAFOAM, width: 1.3, boil_idx:, slot: cfg[:slot] + 9,
               amp: 0.95, opacity: 0.62, tip_scale: 1.35
      )
      fill + edge
    end
    Studio.compose(items)
  end

  def render_inner_bell_details(state, boil_idx)
    rx = state[:rx_scale]
    ry = state[:ry_scale]
    glow = state[:glow]

    # Soft underside bell shadow crescent.
    shadow_pts = [
      [-40.0 * rx, 6.0], [-20.0 * rx, 12.0], [0.0, 14.0], [20.0 * rx, 12.0], [40.0 * rx, 6.0],
      [28.0 * rx, 1.5], [0.0, 4.5], [-28.0 * rx, 1.5]
    ]
    under_shadow = Geom.world_path(shadow_pts, smooth: true, closed: true).colored(DEEP_KELP).opacity(0.40)

    # Inner volumetric depth crescent on the upper-left bell wall.
    depth_pts = [
      [-42.0 * rx, 3.0], [-36.0 * rx, -22.0 * ry], [-16.0 * rx, -42.0 * ry], [8.0 * rx, -46.0 * ry],
      [-6.0 * rx, -32.0 * ry], [-22.0 * rx, -12.0 * ry], [-28.0 * rx, 5.0]
    ]
    depth_crescent = Geom.world_path(depth_pts, smooth: true, closed: true).colored(MID_TEAL).opacity(0.32)

    # Subtle 4-lobe moon-jelly clover motif inside the dome that illuminates on the glow swell.
    clover_op = Ease.lerp(0.18, 0.48, glow)
    clover = [[-10.5, -24.0], [10.5, -24.0], [-7.5, -13.0], [7.5, -13.0]].each_with_index.map do |(lx, ly), i|
      dx, dy = boil_offset(boil_idx, 53 + i * 11, 0.65)
      Asobi.ellipse(11.0 * rx, 7.5 * ry).outlined(LIME, width: 1.5).opacity(clover_op)
        .move(right: lx * rx + dx, down: ly * ry + dy)
    end

    # 3 delicate internal radial ribs arching from crown toward the scalloped rim.
    rib_op = Ease.lerp(0.35, 0.66, glow)
    ribs = [-22.0, 0.0, 22.0].each_with_index.map do |end_x, i|
      pts = [
        [0.0, -45.0 * ry],
        [end_x * 0.55 * rx, -26.0 * ry],
        [end_x * 0.92 * rx, -8.0 * ry],
        [end_x * rx, 7.5]
      ]
      j_pts = jitter_points(pts, boil_idx:, slot: 73 + i * 13, amp: 0.75)
      Geom.world_path(j_pts, smooth: true, closed: false).outlined(LIME, width: 1.35).opacity(rib_op)
    end

    Studio.compose(under_shadow, depth_crescent, clover, ribs)
  end

  def render_front_tentacles(t, state, boil_idx)
    items = FRONT_TENTACLES.map do |cfg|
      spine = tentacle_spine(cfg, t, state, steps: 16)
      dry_marker_stroke(
        spine, color: LIME, width: cfg[:width], boil_idx:, slot: cfg[:slot],
               amp: 1.05, opacity: 0.92, tip_scale: 1.45
      )
    end
    Studio.compose(items)
  end

  def render_jellyfish(t, boil_idx)
    state = jelly_state(t)
    bell_pts = bell_contour_points(state)
    glow = state[:glow]

    back_tentacles = render_back_tentacles(t, state, boil_idx)
    oral_arms = render_oral_arms(t, state, boil_idx)

    # Translucent seafoam dome body.
    j_bell_fill = jitter_points(bell_pts, boil_idx:, slot: 3, amp: 0.75)
    dome_fill = Geom.world_path(j_bell_fill, smooth: true, closed: true)
                  .colored(SEAFOAM).opacity(Ease.lerp(0.46, 0.55, glow))

    inner_details = render_inner_bell_details(state, boil_idx)

    # Soft bioluminescent aura & rim glow cresting at t = 0.6875 (5.5s).
    rim_glow = Geom.world_path(j_bell_fill, smooth: true, closed: true)
                 .outlined(LIME, width: 4.4)
                 .glowing(Ease.lerp(4.0, 8.0, glow))
                 .opacity(Ease.lerp(0.22, 0.58, glow))
    core_aura = Asobi.ellipse(52.0 * state[:rx_scale], 32.0 * state[:ry_scale])
                  .colored(LIME).blurred(10.0)
                  .opacity(Ease.lerp(0.06, 0.24, glow))
                  .move(down: -18.0 * state[:ry_scale])

    # Hero double-pass dry-marker boiling bell outline & foreground tentacles.
    bell_outline = dry_marker_stroke(
      bell_pts, color: LIME, width: 2.6, boil_idx:, slot: 7,
                amp: 0.95, closed: true, opacity: 0.96
    )
    front_tentacles = render_front_tentacles(t, state, boil_idx)

    rig = Studio.compose(
      back_tentacles,
      oral_arms,
      dome_fill,
      inner_details,
      core_aura,
      rim_glow,
      bell_outline,
      front_tentacles
    )

    rig.rotate(state[:tilt_deg]).move(right: state[:cx], down: state[:cy])
  end

  def render_plankton(t, boil_idx)
    dots = PLANKTON.map do |p|
      # Exact 1-wrap upward drift per 8.0s loop with gentle horizontal wobble.
      wrapped_u = (p[:y0] - t) % 1.0
      y = wrapped_u * PLANKTON_SPAN - PLANKTON_SPAN * 0.5
      x = p[:x] + p[:wobble] * Math.sin(TAU * t + p[:phase])
      dx, dy = boil_offset(boil_idx, p[:slot], 0.85)
      Asobi.circle(p[:r]).colored(p[:color]).opacity(p[:opacity]).move(right: x + dx, down: y + dy)
    end
    Studio.compose(dots)
  end

  def build_scene
    ambient_water = build_ambient_water

    Asobi.nothing.animate(every: LOOP_DURATION) do |_picture, t|
      boil_idx = boil_index(t)
      Studio.compose(
        ambient_water,
        render_kelp(t, boil_idx),
        render_jellyfish(t, boil_idx),
        render_plankton(t, boil_idx)
      )
    end
  end
end

show JellyfishDrift.build_scene, on: JellyfishDrift::BG, paper: [270, 480], grain: true
