# frozen_string_literal: true

require_relative "../../lib/studio"

module JellyfishOdyssey
  # Shared underwater world for 07-jellyfish-odyssey:
  # - Core 5-hex palette + gentle Studio::Color.tint highlights for sunlit open-sea chapters
  # - Deterministic 12-state 10 fps dry-marker boil table (exact cycles on 180f scenes & 72f bridges)
  # - Unified HeroJellyfish rig (continuity from 26-jellyfish-drift) with zoom-safe line clamping
  # - Shared lineless builders for kelp, schooling fish, humpback whale, caustics, sunbeams, & jellies
  module OceanWorld
    BG_DEEP = "#513B56"
    SLATE   = "#525174"
    TEAL    = "#348AA7"
    SEAFOAM = "#5DD39E"
    LIME    = "#BCE784"

    # Lighter tints reserved for :ribbon_school and :sunbreak bright-water contrast.
    SEAFOAM_LIGHT = Studio::Color.tint(SEAFOAM, 0.28)
    LIME_LIGHT    = Studio::Color.tint(LIME, 0.38)
    LIME_PALE     = Studio::Color.tint(LIME, 0.52)
    TEAL_LIGHT    = Studio::Color.tint(TEAL, 0.22)

    SCENE_FRAMES  = 90
    BRIDGE_FRAMES = 36
    BOIL_HOLD     = 3
    BOIL_STATES   = 6
    SEED          = 4207

    Ease  = Studio::Ease
    Color = Studio::Color
    Geom  = Studio::Geometry
    TAU   = Ease::TAU

    RNG = ::Random.new(SEED)

    BOIL_TABLE = Array.new(BOIL_STATES) do
      Array.new(256) { [RNG.rand(-1.0..1.0), RNG.rand(-1.0..1.0)] }.freeze
    end.freeze

    BACK_TENTACLES = [
      { anchor_x: -22.0, length: 132.0, amp: 10.5, phase: 0.6, color: TEAL,    width: 1.7, slot: 121 },
      { anchor_x: 23.0,  length: 138.0, amp: 11.0, phase: 2.1, color: SEAFOAM, width: 1.6, slot: 139 }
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

    SANCTUARY_KELP = [
      {
        layer: :far, base_x: -112.0, top_y: -115.0, start_hw: 7.4, end_hw: 2.1,
        sway_amp: 16.0, phase: 0.45, color: SLATE, opacity: 0.48, blur: 1.2,
        slot: 11, blades: [0.34, 0.58, 0.78]
      },
      {
        layer: :far, base_x: 116.0, top_y: -62.0, start_hw: 6.8, end_hw: 2.0,
        sway_amp: 15.0, phase: 2.35, color: SLATE, opacity: 0.46, blur: 1.2,
        slot: 37, blades: [0.38, 0.64, 0.82]
      },
      {
        layer: :near, base_x: -74.0, top_y: -44.0, start_hw: 6.0, end_hw: 1.8,
        sway_amp: 20.0, phase: 4.10, color: TEAL, opacity: 0.42, stroke_opacity: 0.55,
        slot: 67, blades: [0.42, 0.72]
      },
      {
        layer: :near, base_x: 82.0, top_y: -16.0, start_hw: 5.6, end_hw: 1.6,
        sway_amp: 18.0, phase: 5.45, color: TEAL, opacity: 0.40, stroke_opacity: 0.55,
        slot: 97, blades: [0.46, 0.76]
      }
    ].freeze

    module_function

    def boil_index_for_scene(t, frames: SCENE_FRAMES)
      frame = (Float(t) * frames).floor % frames
      (frame / BOIL_HOLD) % BOIL_STATES
    end

    def boil_index_for_bridge(u, frames: BRIDGE_FRAMES)
      idx = ((Float(u) * (frames + 1)).round - 1).clamp(0, frames - 1)
      (idx / BOIL_HOLD) % BOIL_STATES
    end

    def boil_offset(boil_idx, key, amp)
      dx, dy = BOIL_TABLE[boil_idx % BOIL_STATES][key % 256]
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

    # Double-pass dry-marker stroke: main jittered path + slightly offset thinner echo stroke.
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

    # --- Hero Jellyfish Rig (continuous across all 5 scenes and 5 bridges) ---

    def hero_kinematics(pulse_phase:, drift_phase:, bob_amp: 16.0, glow_boost: 0.0)
      bob_phase = TAU * (pulse_phase - 0.375)
      bob_y = -bob_amp * Math.cos(bob_phase) - (bob_amp * 0.14) * Math.sin(2.0 * bob_phase)

      squeeze_raw = Math.sin(bob_phase + 0.85) + 0.24 * Math.sin(2.0 * (bob_phase + 0.85))
      squeeze = Ease.clamp(squeeze_raw / 1.18, -1.0, 1.0)

      {
        bob_y:,
        sway_x:   5.0 * Math.sin(TAU * drift_phase + 0.35),
        sway_deg: 2.8 * Math.cos(TAU * drift_phase + 0.35),
        rx_scale: 1.0 - 0.10 * squeeze,
        ry_scale: 1.0 + 0.08 * squeeze,
        flare:    -0.14 * squeeze,
        glow:     Ease.clamp(glow_boost, 0.0, 1.0)
      }
    end

    def bell_contour_points(state)
      half_w = 48.0 * state[:rx_scale]
      dome_h = 54.0 * state[:ry_scale]
      rim_y = 6.0
      flare = state[:flare]

      dome_steps = 16
      dome = (0..dome_steps).map do |idx|
        u = Float(idx) / dome_steps
        angle = Math::PI * (1.0 - u)
        shoulder = 1.0 + 0.06 * Math.sin(Math::PI * u)
        [half_w * Math.cos(angle) * shoulder, rim_y - dome_h * (Math.sin(angle)**0.86)]
      end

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

    def tentacle_spine(cfg, pulse_phase, drift_phase, state, steps: 14)
      anchor_x = cfg[:anchor_x] * state[:rx_scale]
      anchor_y = 8.5
      (0..steps).map do |idx|
        s = Float(idx) / steps
        amp = cfg[:amp] * (0.15 + 0.85 * (s**1.25))
        wave = Math.sin(TAU * (pulse_phase - 0.65 * s) + cfg[:phase])
        drift = 3.0 * s * Math.sin(TAU * drift_phase + cfg[:phase] * 0.5)
        [anchor_x + amp * wave + drift, anchor_y + cfg[:length] * s]
      end
    end

    def render_hero_jellyfish(pulse_phase:, drift_phase:, boil_idx:, zoom: 1.0,
                              anchor: [0.0, -52.0], tilt_deg: 0.0, glow_boost: 0.0,
                              bright_water: 0.0, bob_amp: 16.0)
      z = Float(zoom)
      bw = Ease.clamp(bright_water, 0.0, 1.0)
      state = hero_kinematics(pulse_phase:, drift_phase:, bob_amp:, glow_boost:)
      glow = state[:glow]

      # Compensate stroke width in local space so rendered width stays >= 1.25px even at 0.42x zoom.
      stroke_boost = [1.25 / [z * 2.1, 0.5].max, 1.0].max
      bell_stroke_w = 2.6 * stroke_boost
      tentacle_scale = stroke_boost

      dome_color = Color.lerp(SEAFOAM, SEAFOAM_LIGHT, bw)
      line_color = Color.lerp(LIME, LIME_LIGHT, bw)
      oral_edge_color = Color.lerp(SEAFOAM, SEAFOAM_LIGHT, bw)
      under_shadow_color = Color.lerp(SLATE, BG_DEEP, bw * 0.85)
      under_shadow_op = Ease.lerp(0.40, 0.52, bw)

      bell_pts = bell_contour_points(state)

      back_tentacles = BACK_TENTACLES.map do |cfg|
        spine = tentacle_spine(cfg, pulse_phase, drift_phase, state)
        c = cfg[:color] == SEAFOAM ? dome_color : TEAL
        dry_marker_stroke(
          spine, color: c, width: cfg[:width] * tentacle_scale, boil_idx:, slot: cfg[:slot],
                 amp: 1.05, opacity: 0.58, tip_scale: 1.45
        )
      end

      oral_arms = ORAL_ARMS.map do |cfg|
        spine = tentacle_spine(cfg, pulse_phase, drift_phase, state, steps: 12)
        j_spine = jitter_points(spine, boil_idx:, slot: cfg[:slot], amp: 0.9, tip_scale: 1.35)
        ribbon = Geom.tapered_ribbon(j_spine, start_hw: cfg[:start_hw], end_hw: 1.3)
        ruffled = ribbon.each_with_index.map do |(px, py), i|
          [px + 1.6 * Math.sin(i * 1.15 + cfg[:phase]), py]
        end
        fill = Geom.world_path(ruffled, smooth: true, closed: true)
                 .colored(TEAL).opacity(0.44 + 0.08 * glow)
        edge = dry_marker_stroke(
          spine, color: oral_edge_color, width: 1.3 * tentacle_scale, boil_idx:, slot: cfg[:slot] + 9,
                 amp: 0.95, opacity: 0.65, tip_scale: 1.35
        )
        fill + edge
      end

      j_bell_fill = jitter_points(bell_pts, boil_idx:, slot: 3, amp: 0.75)
      dome_fill = Geom.world_path(j_bell_fill, smooth: true, closed: true)
                    .colored(dome_color).opacity(Ease.lerp(0.48, 0.62, glow) + 0.08 * bw)

      rx = state[:rx_scale]
      ry = state[:ry_scale]
      shadow_pts = [
        [-40.0 * rx, 6.0], [-20.0 * rx, 12.0], [0.0, 14.0], [20.0 * rx, 12.0], [40.0 * rx, 6.0],
        [28.0 * rx, 1.5], [0.0, 4.5], [-28.0 * rx, 1.5]
      ]
      under_shadow = Geom.world_path(shadow_pts, smooth: true, closed: true)
                       .colored(under_shadow_color).opacity(under_shadow_op)

      depth_pts = [
        [-42.0 * rx, 3.0], [-36.0 * rx, -22.0 * ry], [-16.0 * rx, -42.0 * ry], [8.0 * rx, -46.0 * ry],
        [-6.0 * rx, -32.0 * ry], [-22.0 * rx, -12.0 * ry], [-28.0 * rx, 5.0]
      ]
      depth_crescent = Geom.world_path(depth_pts, smooth: true, closed: true)
                         .colored(TEAL).opacity(0.32)

      clover_op = Ease.lerp(0.22, 0.56, glow) + 0.10 * bw
      clover = [[-10.5, -24.0], [10.5, -24.0], [-7.5, -13.0], [7.5, -13.0]].each_with_index.map do |(lx, ly), i|
        dx, dy = boil_offset(boil_idx, 53 + i * 11, 0.65)
        Asobi.ellipse(11.0 * rx, 7.5 * ry).outlined(line_color, width: 1.5 * stroke_boost)
          .opacity(Ease.clamp(clover_op)).move(right: lx * rx + dx, down: ly * ry + dy)
      end

      rib_op = Ease.lerp(0.38, 0.72, glow) + 0.08 * bw
      ribs = [-22.0, 0.0, 22.0].each_with_index.map do |end_x, i|
        pts = [
          [0.0, -45.0 * ry],
          [end_x * 0.55 * rx, -26.0 * ry],
          [end_x * 0.92 * rx, -8.0 * ry],
          [end_x * rx, 7.5]
        ]
        j_pts = jitter_points(pts, boil_idx:, slot: 73 + i * 13, amp: 0.75)
        Geom.world_path(j_pts, smooth: true, closed: false)
          .outlined(line_color, width: 1.35 * stroke_boost).opacity(Ease.clamp(rib_op))
      end

      rim_glow = Geom.world_path(j_bell_fill, smooth: true, closed: true)
                   .outlined(line_color, width: 4.4 * stroke_boost)
                   .glowing(Ease.lerp(4.0, 8.5, glow))
                   .opacity(Ease.clamp(Ease.lerp(0.26, 0.62, glow) + 0.14 * bw))
      core_aura = Asobi.ellipse(54.0 * rx, 34.0 * ry)
                    .colored(line_color).blurred(10.0)
                    .opacity(Ease.clamp(Ease.lerp(0.08, 0.28, glow) + 0.10 * bw))
                    .move(down: -18.0 * ry)

      bell_outline = dry_marker_stroke(
        bell_pts, color: line_color, width: bell_stroke_w, boil_idx:, slot: 7,
                  amp: 0.95, closed: true, opacity: 0.98
      )

      front_tentacles = FRONT_TENTACLES.map do |cfg|
        spine = tentacle_spine(cfg, pulse_phase, drift_phase, state, steps: 14)
        dry_marker_stroke(
          spine, color: line_color, width: cfg[:width] * tentacle_scale, boil_idx:, slot: cfg[:slot],
                 amp: 1.05, opacity: 0.94, tip_scale: 1.45
        )
      end

      rig = Studio.compose(
        back_tentacles,
        oral_arms,
        dome_fill,
        under_shadow,
        depth_crescent,
        clover,
        ribs,
        core_aura,
        rim_glow,
        bell_outline,
        front_tentacles
      )

      cx = Float(anchor[0]) + state[:sway_x] * z
      cy = Float(anchor[1]) + state[:bob_y] * z
      total_tilt = Float(tilt_deg) + state[:sway_deg]

      rig.scale(z).rotate(total_tilt).move(right: cx, down: cy)
    end

    # --- Kelp Builders ---

    def kelp_spine(cfg, t, base_x_offset: 0.0, base_y: 270.0, steps: 14)
      height = base_y - cfg[:top_y]
      (0..steps).map do |idx|
        s = Float(idx) / steps
        wave = Math.sin(TAU * t + cfg[:phase] - 1.45 * s) +
               0.25 * Math.sin(TAU * t + cfg[:phase] * 1.3 + 1.1 * s)
        x = cfg[:base_x] + base_x_offset + (s**1.55) * cfg[:sway_amp] * wave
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

    def render_kelp_ribbon(cfg, t, boil_idx: 0, base_x_offset: 0.0, base_y: 268.0,
                           lineless: true, opacity_scale: 1.0)
      spine = kelp_spine(cfg, t, base_x_offset:, base_y:)
      drawn_spine =
        if lineless
          spine
        else
          jitter_points(spine, boil_idx:, slot: cfg[:slot], amp: 1.15, tip_scale: 1.35)
        end

      op = Ease.clamp(cfg[:opacity] * opacity_scale)
      return Asobi.nothing if op <= 0.005

      ribbon_pts = Geom.tapered_ribbon(drawn_spine, start_hw: cfg[:start_hw], end_hw: cfg[:end_hw])
      ribbon = Geom.world_path(ribbon_pts, smooth: true, closed: true).colored(cfg[:color]).opacity(op)

      blades = (cfg[:blades] || []).each_with_index.map do |frac, idx|
        anchor = Geom.sample_polyline(drawn_spine, frac)
        side = idx.even? ? 1.0 : -1.0
        b_scale = Ease.lerp(1.05, 0.72, frac) * (cfg[:blade_scale] || 1.0)
        build_kelp_blade(anchor, side, b_scale, cfg[:color], op * 0.92)
      end

      piece = Studio.compose(ribbon, blades)
      if cfg[:blur] && cfg[:blur] > 0.0
        piece.blurred(cfg[:blur])
      elsif !lineless && cfg[:stroke_opacity]
        vein = dry_marker_stroke(
          spine, color: cfg[:color], width: 1.35, boil_idx:, slot: cfg[:slot] + 17,
                 amp: 1.1, opacity: cfg[:stroke_opacity] * opacity_scale, tip_scale: 1.35
        )
        piece + vein
      else
        piece
      end
    end

    # --- Open-Sea Creature Builders (Pure Flat 2D Lineless Silhouettes) ---

    # Graceful teardrop fish pointing along +x (rotated by heading_deg), with animated tail wag.
    def render_fish_silhouette(x:, y:, length:, heading_deg:, tail_phase:, color:, opacity:)
      return Asobi.nothing if opacity <= 0.01

      hl = length * 0.5
      hh = length * 0.22
      wag = Math.sin(tail_phase) * length * 0.14

      body_pts = [
        [hl, 0.0],
        [hl * 0.45, -hh],
        [-hl * 0.15, -hh * 0.85],
        [-hl * 0.72, -hh * 0.22 + wag * 0.45],
        [-hl * 1.18, -hh * 0.95 + wag],
        [-hl * 0.92, wag * 0.65],
        [-hl * 1.18, hh * 0.95 + wag],
        [-hl * 0.72, hh * 0.22 + wag * 0.45],
        [-hl * 0.15, hh * 0.85],
        [hl * 0.45, hh]
      ]
      Geom.world_path(body_pts, smooth: true, closed: true)
        .colored(color).opacity(opacity)
        .rotate(heading_deg)
        .move(right: x, down: y)
    end

    # Colossal graceful humpback whale swimming left-to-right (:right) or right-to-left (:left) with slow fluke beat.
    def render_humpback_whale(x:, y:, scale: 1.0, swim_phase: 0.0, color: SLATE,
                              opacity: 0.34, blur: 2.8, facing: :right)
      return Asobi.nothing if opacity <= 0.01

      fluke_dy = Math.sin(swim_phase) * 11.0
      fin_dy = Math.sin(swim_phase - 0.9) * 4.5
      dir = facing == :left ? -1.0 : 1.0

      body_pts = [
        [116.0, -4.0],
        [98.0, -17.0],
        [58.0, -24.0],
        [12.0, -23.0],
        [-22.0, -25.0],  # subtle dorsal ridge
        [-34.0, -18.0],
        [-72.0, -10.0 + fluke_dy * 0.45],
        [-106.0, -5.0 + fluke_dy * 0.85],
        [-126.0, -24.0 + fluke_dy], # upper fluke lobe
        [-114.0, -2.0 + fluke_dy * 0.85],
        [-128.0, 17.0 + fluke_dy], # lower fluke lobe
        [-104.0, 5.0 + fluke_dy * 0.8],
        [-64.0, 9.0 + fluke_dy * 0.35],
        [-18.0, 18.0],
        [36.0, 22.0],
        [86.0, 15.0],
        [112.0, 5.0]
      ].map { |px, py| [px * dir, py] }

      pec_fin_pts = [
        [44.0, 14.0],
        [24.0, 34.0 + fin_dy * 0.6],
        [-8.0, 52.0 + fin_dy],
        [-18.0, 48.0 + fin_dy],
        [4.0, 26.0 + fin_dy * 0.4],
        [22.0, 14.0]
      ].map { |px, py| [px * dir, py] }

      body = Geom.world_path(body_pts, smooth: true, closed: true).colored(color)
      fin = Geom.world_path(pec_fin_pts, smooth: true, closed: true).colored(color)
      whale = (body + fin).opacity(opacity).scale(scale)
      whale = whale.blurred(blur) if blur > 0.0
      whale.move(right: x, down: y)
    end

    # Lineless companion jellyfish for :twilight_bloom (preserves dry-marker outline as hero-only signature).
    def render_companion_jelly(x:, y:, scale:, pulse_phase:, color:, heart_color: LIME,
                               opacity: 0.55, heart_glow: 0.4, blur: 0.0, tilt_deg: 0.0)
      return Asobi.nothing if opacity <= 0.01

      bob_phase = TAU * (pulse_phase - 0.375)
      bob_y = -11.0 * Math.cos(bob_phase)
      squeeze = Math.sin(bob_phase + 0.85)
      rx = 1.0 - 0.09 * squeeze
      ry = 1.0 + 0.07 * squeeze

      half_w = 34.0 * rx
      dome_h = 36.0 * ry
      dome = (0..10).map do |i|
        u = Float(i) / 10
        a = Math::PI * (1.0 - u)
        [half_w * Math.cos(a), 4.0 - dome_h * (Math.sin(a)**0.88)]
      end
      hem = [
        [half_w * 0.5, 9.0],
        [0.0, 7.0],
        [-half_w * 0.5, 9.0]
      ]
      bell = Geom.world_path(dome + hem, smooth: true, closed: true).colored(color).opacity(opacity)

      tentacles = [-16.0, -5.0, 6.0, 17.0].each_with_index.map do |ax, i|
        pts = (0..8).map do |j|
          s = Float(j) / 8
          wx = Math.sin(TAU * (pulse_phase - 0.55 * s) + i * 1.4) * (7.5 * s)
          [ax * rx + wx, 7.0 + (62.0 + (i.even? ? 16.0 : 0.0)) * s]
        end
        ribbon = Geom.tapered_ribbon(pts, start_hw: 1.6, end_hw: 0.35)
        Geom.world_path(ribbon, smooth: true, closed: true).colored(color).opacity(opacity * 0.62)
      end

      heart = Asobi.ellipse(11.0 * rx, 8.0 * ry).colored(heart_color)
                .opacity(Ease.clamp(opacity * (0.35 + 0.55 * heart_glow)))
                .blurred(2.2)
                .move(down: -12.0 * ry)

      jelly = Studio.compose(tentacles, bell, heart).scale(scale).rotate(tilt_deg)
      jelly = jelly.blurred(blur) if blur > 0.0
      jelly.move(right: x, down: y + bob_y * scale)
    end

    # --- Particle & Light Helpers ---

    def render_plankton(items, t, boil_idx:, span: 504.0, opacity_scale: 1.0,
                        drift_x: 0.0, drift_y: 0.0, rise_cycles: 1.0)
      return Asobi.nothing if opacity_scale <= 0.01

      dots = items.map do |p|
        wrapped_u = (p[:y0] - t * rise_cycles) % 1.0
        y = wrapped_u * span - span * 0.5 + drift_y
        x = p[:x] + p[:wobble] * Math.sin(TAU * t + p[:phase]) + drift_x
        dx, dy = boil_offset(boil_idx, p[:slot], 0.75)
        Asobi.circle(p[:r]).colored(p[:color]).opacity(Ease.clamp(p[:opacity] * opacity_scale))
          .move(right: x + dx, down: y + dy)
      end
      Studio.compose(dots)
    end

    def render_sunbeam_shaft(top_x:, top_y: -255.0, length: 440.0, top_w: 18.0, bottom_w: 58.0,
                             angle_deg: 16.0, color: LIME_LIGHT, opacity: 0.18, blur: 3.0)
      return Asobi.nothing if opacity <= 0.005

      rad = angle_deg * Math::PI / 180.0
      dx = Math.sin(rad) * length
      dy = Math.cos(rad) * length
      bx = top_x + dx
      by = top_y + dy

      pts = [
        [top_x - top_w * 0.5, top_y],
        [top_x + top_w * 0.5, top_y],
        [bx + bottom_w * 0.5, by],
        [bx - bottom_w * 0.5, by]
      ]
      Geom.world_path(pts, smooth: false, closed: true)
        .colored(color).opacity(opacity).blurred(blur)
    end

    def render_surface_caustics(t, y_base: -242.0, depth: 82.0, phase: 0.0,
                                color: SEAFOAM_LIGHT, opacity: 0.34, blur: 1.8)
      return Asobi.nothing if opacity <= 0.005

      steps = 16
      bottom_pts = (0..steps).map do |i|
        u = Float(i) / steps
        x = Ease.lerp(-155.0, 155.0, u)
        wave = 11.0 * Math.sin(TAU * (t + u * 1.5) + phase) +
               5.5 * Math.sin(TAU * (2.0 * t - u * 2.4) + phase * 1.7)
        [x, y_base + depth + wave]
      end

      pts = [[-155.0, y_base - 18.0], [155.0, y_base - 18.0]] + bottom_pts.reverse
      Geom.world_path(pts, smooth: true, closed: true)
        .colored(color).opacity(opacity).blurred(blur)
    end
  end

  # Shared base class for all 5 scenes so CurrentBridge can cleanly compose
  # backdrop + single unbroken hero + foreground without double-rendering the jellyfish.
  class BaseScene < Studio::Sequence::Scene
    def hero_zoom
      1.0
    end

    def hero_anchor
      [0.0, -52.0]
    end

    def hero_tilt(_t)
      0.0
    end

    def hero_glow_boost(_t)
      0.0
    end

    def bright_water
      0.0
    end

    def render_backdrop(_t, boil_idx:, fade: 1.0, in_bridge: false)
      _ = [boil_idx, fade, in_bridge]
      Asobi.nothing
    end

    def render_foreground(_t, boil_idx:, fade: 1.0)
      _ = [boil_idx, fade]
      Asobi.nothing
    end

    def render(t)
      boil_idx = OceanWorld.boil_index_for_scene(t)
      backdrop = render_backdrop(t, boil_idx:, fade: 1.0)
      hero = OceanWorld.render_hero_jellyfish(
        pulse_phase:  t,
        drift_phase:  t,
        boil_idx:,
        zoom:         hero_zoom,
        anchor:       hero_anchor,
        tilt_deg:     hero_tilt(t),
        glow_boost:   hero_glow_boost(t),
        bright_water:
      )
      foreground = render_foreground(t, boil_idx:, fade: 1.0)
      Studio.compose(backdrop, hero, foreground)
    end
  end
end
