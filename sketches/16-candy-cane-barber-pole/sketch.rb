# frozen_string_literal: true

require_relative "../../lib/studio"

# 16 — Candy Cane Barber Pole
# Glossy confectionery optical-illusion Droste scale loop on warm cream paper:
# Beat 1 (macro shaft barber pole) -> Beat 2 (stationary solo hero cane) ->
# Beat 3 (dense edge-to-edge candy cane forest) -> Beat 4 (giant meta-candy-cane mosaic) ->
# seamless dive back into the center cane's shaft.

module CandyCaneBarberPole
  CREAM_PAPER   = Studio::Palettes.bg(:paper) # #faf6ee
  CRIMSON       = "#c81d25"
  CRIMSON_EDGE  = "#9e1119"
  SUGAR_WHITE   = "#fffdf9"
  GLOSS_WHITE   = "#ffffff"
  RIM_TINT      = "#dfd3c2"
  SHADOW_TAUPE  = "#cfc2b0"
  SHADE_INK     = "#3b171b"

  LOOP_DURATION = 12.0
  STRIPE_CYCLES = 10
  R_TUBE        = 17.5
  HOOK_R        = 38.0
  STEM_X        = -HOOK_R
  STEM_BOTTOM_Y = 96.0
  HOOK_CENTER_Y = -80.0
  TIP_DROP      = 14.0
  STRIPE_PITCH  = 42.0
  STRIPE_DUTY   = 0.48

  MACRO_ZOOM    = 8.6
  HERO_ZOOM     = 1.0
  FOREST_ZOOM   = 0.52
  META_ZOOM     = 0.088
  MACRO_CAM     = [STEM_X, 8.0].freeze
  HERO_CAM      = [0.0, -11.0].freeze
  FOREST_CAM    = [0.0, 0.0].freeze
  META_CAM      = [575.0, -240.0].freeze

  META_R_TUBE        = 265.0
  META_HOOK_R        = 575.0
  META_STEM_BOTTOM_Y = 1290.0
  META_HOOK_CENTER_Y = -1290.0
  META_TIP_DROP      = 200.0

  Ease = Studio::Ease
  Geom = Studio::Geometry

  module_function

  # Evaluates spine point [x, y] and unit tangent [tx, ty] at arc length `s`.
  # Supports extrapolation below 0 and past `total_length` for clean end-cap clipping.
  def spine_at(s)
    stem_len = STEM_BOTTOM_Y - HOOK_CENTER_Y
    arc_len = Math::PI * HOOK_R

    if s <= stem_len
      [STEM_X, STEM_BOTTOM_Y - s, 0.0, -1.0]
    elsif s <= stem_len + arc_len
      theta = Math::PI - (s - stem_len) / HOOK_R
      cx = Math.cos(theta) * HOOK_R
      cy = HOOK_CENTER_Y - Math.sin(theta) * HOOK_R
      tx = Math.sin(theta)
      ty = Math.cos(theta)
      [cx, cy, tx, ty]
    else
      extra = s - (stem_len + arc_len)
      [HOOK_R, HOOK_CENTER_Y + extra, 0.0, 1.0]
    end
  end

  def total_spine_length
    (STEM_BOTTOM_Y - HOOK_CENTER_Y) + Math::PI * HOOK_R + TIP_DROP
  end

  # Builds the closed J-hook silhouette polygon (with rounded hemispherical caps).
  def build_silhouette_points(spine_steps: 22, cap_steps: 4)
    total_s = total_spine_length
    samples = (0..spine_steps).map { |i| spine_at(total_s * Float(i) / spine_steps) }

    left_side = samples.map do |px, py, tx, ty|
      nx = ty
      ny = -tx
      [px + nx * R_TUBE, py + ny * R_TUBE]
    end

    right_side = samples.reverse.map do |px, py, tx, ty|
      nx = -ty
      ny = tx
      [px + nx * R_TUBE, py + ny * R_TUBE]
    end

    ex, ey, _etx, _ety = samples.last
    tip_cap = (1..cap_steps).map do |i|
      ang = Math::PI * Float(i) / (cap_steps + 1)
      [ex + Math.cos(ang) * R_TUBE, ey + Math.sin(ang) * R_TUBE]
    end

    bx, by, _btx, _bty = samples.first
    bottom_cap = (1..cap_steps).map do |i|
      ang = Math::PI * Float(i) / (cap_steps + 1)
      [bx + Math.cos(ang) * R_TUBE, by + Math.sin(ang) * R_TUBE]
    end

    left_side + tip_cap + right_side + bottom_cap
  end

  # Builds an offset ribbon polygon inside the tube along normalized cross-section u_left..u_right.
  def build_tube_ribbon(u_left, u_right, steps: 18)
    total_s = total_spine_length
    s_start = -R_TUBE * 1.15
    s_end = total_s + R_TUBE * 1.15
    span = s_end - s_start

    edge_a = []
    edge_b = []
    (0..steps).each do |i|
      s = s_start + span * Float(i) / steps
      px, py, tx, ty = spine_at(s)
      nx = -ty
      ny = tx
      edge_a << [px + nx * (R_TUBE * u_left), py + ny * (R_TUBE * u_left)]
      edge_b << [px + nx * (R_TUBE * u_right), py + ny * (R_TUBE * u_right)]
    end

    edge_a + edge_b.reverse
  end

  # Builds an open polyline along normalized cross-section `u_offset` for lightweight stroke overlays.
  def build_tube_stroke(u_offset, steps: 14)
    total_s = total_spine_length
    s_start = 4.0
    s_end = total_s - 4.0
    span = s_end - s_start

    (0..steps).map do |i|
      s = s_start + span * Float(i) / steps
      px, py, tx, ty = spine_at(s)
      nx = -ty
      ny = tx
      [px + nx * (R_TUBE * u_offset), py + ny * (R_TUBE * u_offset)]
    end
  end

  # High-LOD cane assets for Beats 1–2 (`zoom >= 0.82`).
  def build_cane_assets
    sil_pts = build_silhouette_points(spine_steps: 22, cap_steps: 4)
    silhouette = Geom.world_path(sil_pts, smooth: true, closed: true)
    base_white = silhouette.colored(SUGAR_WHITE)
    shadow_shape = silhouette.colored(SHADOW_TAUPE).opacity(0.36).move(right: 3.8, down: 5.2)

    shade_left = Geom.world_path(build_tube_ribbon(-1.06, -0.68, steps: 18), smooth: true, closed: true)
                   .colored(SHADE_INK).opacity(0.11)
    shade_right = Geom.world_path(build_tube_ribbon(0.56, 1.06, steps: 18), smooth: true, closed: true)
                    .colored(SHADE_INK).opacity(0.22)
    gloss_core = Geom.world_path(build_tube_ribbon(-0.50, -0.32, steps: 18), smooth: true, closed: true)
                   .colored(GLOSS_WHITE).opacity(0.76)

    rim = silhouette.outlined(RIM_TINT, width: 0.8)

    {
      silhouette:,
      base_white:,
      shadow_shape:,
      overlay:      shade_left + shade_right + gloss_core,
      rim:
    }
  end

  # Medium-LOD cane assets for Beat 3 Dense Forest (`0.24 <= zoom < 0.82`): no `<mask>` overhead.
  def build_medium_cane_assets
    sil_pts = build_silhouette_points(spine_steps: 16, cap_steps: 2)
    silhouette = Geom.world_path(sil_pts, smooth: false, closed: true)
    base_white = silhouette.colored(SUGAR_WHITE)
    shadow_shape = silhouette.colored(SHADOW_TAUPE).opacity(0.36).move(right: 3.8, down: 5.2)

    shade_stroke = Geom.world_path(build_tube_stroke(0.72, steps: 14), smooth: false, closed: false)
                     .outlined(SHADE_INK, width: 5.5).opacity(0.20)
    gloss_stroke = Geom.world_path(build_tube_stroke(-0.40, steps: 14), smooth: false, closed: false)
                     .outlined(GLOSS_WHITE, width: 3.4).opacity(0.74)
    rim = silhouette.outlined(RIM_TINT, width: 0.9)

    {
      base_white:,
      shadow_shape:,
      overlay:      shade_stroke + gloss_stroke,
      rim:
    }
  end

  # Compact-LOD cane assets for Beat 4 Giant Meta-Candy-Cane (`zoom < 0.24`): zero `<mask>` or extra ribbons.
  def build_compact_cane_assets
    sil_pts = build_silhouette_points(spine_steps: 10, cap_steps: 1)
    silhouette = Geom.world_path(sil_pts, smooth: false, closed: true)
    base_white = silhouette.colored(SUGAR_WHITE)
    shadow_shape = silhouette.colored(SHADOW_TAUPE).opacity(0.36).move(right: 6.0, down: 8.0)

    {
      base_white:,
      shadow_shape:
    }
  end

  # Builds a single helical red stripe polygon using 3D cylindrical foreshortening u = sin(theta).
  def stripe_polygon(s_center, theta_steps: 3)
    half_band = STRIPE_PITCH * STRIPE_DUTY * 0.5
    twist_span = STRIPE_PITCH * 0.56
    thetas = (-theta_steps..theta_steps).map { |k| (Float(k) / theta_steps) * (Math::PI * 0.52) }

    top_edge = []
    bottom_edge = []
    thetas.each do |theta|
      u = Math.sin(theta)
      ds = (theta / Math::PI) * twist_span
      s_bot = s_center + ds - half_band
      s_top = s_center + ds + half_band

      bx, by, btx, bty = spine_at(s_bot)
      bottom_edge << [bx - bty * (R_TUBE * u), by + btx * (R_TUBE * u)]

      tx_p, ty_p, ttx, tty = spine_at(s_top)
      top_edge << [tx_p - tty * (R_TUBE * u), ty_p + ttx * (R_TUBE * u)]
    end

    bottom_edge + top_edge.reverse
  end

  # Builds a self-bounded stripe polygon clamped to `[0, total_s]` and `u * u_scale` so no `<mask>` is needed.
  def bounded_stripe_polygon(s_center, theta_steps:, u_scale:, min_band:)
    total_s = total_spine_length
    half_band = STRIPE_PITCH * STRIPE_DUTY * 0.5
    twist_span = STRIPE_PITCH * 0.56
    thetas = (-theta_steps..theta_steps).map { |k| (Float(k) / theta_steps) * (Math::PI * 0.50) }

    top_edge = []
    bottom_edge = []
    max_span = 0.0
    thetas.each do |theta|
      u = Math.sin(theta) * u_scale
      ds = (theta / Math::PI) * twist_span
      s_bot = Ease.clamp(s_center + ds - half_band, 0.0, total_s)
      s_top = Ease.clamp(s_center + ds + half_band, 0.0, total_s)
      span = s_top - s_bot
      max_span = span if span > max_span

      bx, by, btx, bty = spine_at(s_bot)
      bottom_edge << [bx - bty * (R_TUBE * u), by + btx * (R_TUBE * u)]

      tx_p, ty_p, ttx, tty = spine_at(s_top)
      top_edge << [tx_p - tty * (R_TUBE * u), ty_p + ttx * (R_TUBE * u)]
    end

    return nil if max_span < min_band

    bottom_edge + top_edge.reverse
  end

  def render_stripes(phase_cycles, smooth:, theta_steps:)
    total_s = total_spine_length
    shift = (phase_cycles % 1.0) * STRIPE_PITCH
    min_k = -2
    max_k = (total_s / STRIPE_PITCH).ceil + 2

    (min_k..max_k).map do |k|
      s_center = k * STRIPE_PITCH + shift
      next Asobi.nothing if s_center < -STRIPE_PITCH * 1.2 || s_center > total_s + STRIPE_PITCH * 1.2

      Geom.world_path(stripe_polygon(s_center, theta_steps:), smooth:, closed: true).colored(CRIMSON)
    end.reduce(:+) || Asobi.nothing
  end

  def render_bounded_stripes(phase_cycles, theta_steps:, u_scale:, min_band:)
    total_s = total_spine_length
    shift = (phase_cycles % 1.0) * STRIPE_PITCH
    min_k = -2
    max_k = (total_s / STRIPE_PITCH).ceil + 2

    (min_k..max_k).filter_map do |k|
      s_center = k * STRIPE_PITCH + shift
      next if s_center < -STRIPE_PITCH * 1.2 || s_center > total_s + STRIPE_PITCH * 1.2

      poly = bounded_stripe_polygon(s_center, theta_steps:, u_scale:, min_band:)
      next unless poly

      Geom.world_path(poly, smooth: false, closed: true).colored(CRIMSON)
    end.reduce(:+) || Asobi.nothing
  end

  def render_single_cane(assets, phase_cycles)
    stripes = render_stripes(phase_cycles, smooth: true, theta_steps: 3)
    body = (assets[:base_white] + stripes + assets[:overlay]).clipped_by(assets[:silhouette])
    body + assets[:rim]
  end

  def render_medium_cane(med_assets, phase_cycles)
    stripes = render_bounded_stripes(phase_cycles, theta_steps: 2, u_scale: 0.98, min_band: 1.5)
    med_assets[:base_white] + stripes + med_assets[:overlay] + med_assets[:rim]
  end

  def render_compact_cane(compact_assets, phase_cycles)
    stripes = render_bounded_stripes(phase_cycles, theta_steps: 1, u_scale: 0.96, min_band: 2.5)
    compact_assets[:base_white] + stripes
  end

  # Shortest distance from world point (x, y) to the Giant Meta-Candy-Cane centerline spine.
  def meta_spine_distance(x, y)
    # 1. Straight vertical stem: x = 0, y in [META_HOOK_CENTER_Y, META_STEM_BOTTOM_Y]
    clamped_stem_y = Ease.clamp(y, META_HOOK_CENTER_Y, META_STEM_BOTTOM_Y)
    d_stem = Math.hypot(x, y - clamped_stem_y)

    # 2. Semicircular J-hook arch: center [META_HOOK_R, META_HOOK_CENTER_Y], radius META_HOOK_R
    arch_cx = META_HOOK_R
    arch_cy = META_HOOK_CENTER_Y
    d_arch = if y <= arch_cy
               (Math.hypot(x - arch_cx, y - arch_cy) - META_HOOK_R).abs
             else
               [Math.hypot(x, y - arch_cy), Math.hypot(x - 2.0 * META_HOOK_R, y - arch_cy)].min
             end

    # 3. Short downward tip: x = 2 * META_HOOK_R, y in [META_HOOK_CENTER_Y, META_HOOK_CENTER_Y + META_TIP_DROP]
    tip_x = 2.0 * META_HOOK_R
    clamped_tip_y = Ease.clamp(y, META_HOOK_CENTER_Y, META_HOOK_CENTER_Y + META_TIP_DROP)
    d_tip = Math.hypot(x - tip_x, y - clamped_tip_y)

    [d_stem, d_arch, d_tip].min
  end

  # Packs staggered mini candy canes inside the Giant Meta-Candy-Cane silhouette,
  # reserving [0, 0] cleanly for the hero cane.
  def build_mosaic_specs(rng)
    dx = 122.0
    dy = 190.0
    max_dist = META_R_TUBE - 42.0
    specs = []

    y = -2100.0
    row = 0
    while y <= 1540.0
      x_offset = row.odd? ? dx * 0.5 : 0.0
      x = -260.0 + x_offset
      col = 0
      while x <= 1410.0
        px = x + rng.rand(-15.0..15.0)
        py = y + rng.rand(-18.0..18.0)

        if meta_spine_distance(px, py) <= max_dist && Math.hypot(px, py) >= 115.0
          specs << {
            x:              px,
            y:              py,
            scale:          rng.rand(0.76..0.98),
            rot:            rng.rand(-14.0..14.0),
            mirror:         (row + col).odd? ^ (rng.rand < 0.25),
            dist_from_hero: Math.hypot(px, py)
          }
        end

        x += dx
        col += 1
      end
      y += dy
      row += 1
    end

    specs
  end

  # Smooth radial reveal during Pull-Back #2 (0.36..0.46) and clean fade-out during Dive-In (0.93..0.97).
  def mosaic_alpha_for(spec, t)
    return 0.0 if t <= 0.36 || t >= 0.97

    if t < 0.46
      delay = Ease.clamp(spec[:dist_from_hero] / 1800.0) * 0.04
      start_t = 0.36 + delay
      u = Ease.remap(t, start_t, 0.46, 0.0, 1.0)
      return Ease.smoothstep(u)
    end

    return 1.0 if t <= 0.93

    1.0 - Ease.smoothstep(Ease.remap(t, 0.93, 0.97, 0.0, 1.0))
  end

  # Computes camera [x, y, zoom] for normalized time `t` in [0, 1).
  # Uses logarithmic zoom + 1/z-compensated pan across all 4 Droste beats.
  def camera_at(t)
    if t < 0.14
      [MACRO_CAM[0], MACRO_CAM[1], MACRO_ZOOM]
    elsif t < 0.23
      ease_zoom_pan(MACRO_CAM, MACRO_ZOOM, HERO_CAM, HERO_ZOOM, (t - 0.14) / 0.09)
    elsif t < 0.36
      [HERO_CAM[0], HERO_CAM[1], HERO_ZOOM]
    elsif t < 0.46
      ease_zoom_pan(HERO_CAM, HERO_ZOOM, FOREST_CAM, FOREST_ZOOM, (t - 0.36) / 0.10)
    elsif t < 0.60
      [FOREST_CAM[0], FOREST_CAM[1], FOREST_ZOOM]
    elsif t < 0.71
      ease_zoom_pan(FOREST_CAM, FOREST_ZOOM, META_CAM, META_ZOOM, (t - 0.60) / 0.11)
    elsif t < 0.87
      [META_CAM[0], META_CAM[1], META_ZOOM]
    else
      ease_zoom_pan(META_CAM, META_ZOOM, MACRO_CAM, MACRO_ZOOM, (t - 0.87) / 0.13)
    end
  end

  def ease_zoom_pan(cam_a, zoom_a, cam_b, zoom_b, raw_u)
    e = Ease.apply(:in_out_cubic, raw_u)
    zoom = Math.exp(Ease.lerp(Math.log(zoom_a), Math.log(zoom_b), e))
    inv_a = 1.0 / zoom_a
    inv_b = 1.0 / zoom_b
    pan_u = (inv_a - 1.0 / zoom) / (inv_a - inv_b)
    [
      Ease.lerp(cam_a[0], cam_b[0], pan_u),
      Ease.lerp(cam_a[1], cam_b[1], pan_u),
      zoom
    ]
  end

  def visible_in_frame?(spec, cam_x, cam_y, zoom, stage)
    half_vis_w = stage.half_w / zoom + 68.0 * spec[:scale]
    half_vis_h = stage.half_h / zoom + 138.0 * spec[:scale]
    (spec[:x] - cam_x).abs <= half_vis_w && (spec[:y] - cam_y).abs <= half_vis_h
  end
end

Studio.sketch(preset: :reel, on: CandyCaneBarberPole::CREAM_PAPER, grain: false, seed: 42) do |stage|
  high_assets = CandyCaneBarberPole.build_cane_assets
  med_assets = CandyCaneBarberPole.build_medium_cane_assets
  compact_assets = CandyCaneBarberPole.build_compact_cane_assets
  mosaic_specs = CandyCaneBarberPole.build_mosaic_specs(stage.rng(:mosaic))

  nothing.animate(every: CandyCaneBarberPole::LOOP_DURATION) do |_picture, t|
    cam_x, cam_y, zoom = CandyCaneBarberPole.camera_at(t)
    phase_cycles = t * CandyCaneBarberPole::STRIPE_CYCLES

    cane, shadow_proto =
      if zoom >= 0.82
        [CandyCaneBarberPole.render_single_cane(high_assets, phase_cycles), high_assets[:shadow_shape]]
      elsif zoom >= 0.24
        [CandyCaneBarberPole.render_medium_cane(med_assets, phase_cycles), med_assets[:shadow_shape]]
      else
        [CandyCaneBarberPole.render_compact_cane(compact_assets, phase_cycles), compact_assets[:shadow_shape]]
      end

    visible_mosaic = if t <= 0.36 || t >= 0.97
                       []
                     else
                       mosaic_specs.filter_map do |spec|
                         next unless CandyCaneBarberPole.visible_in_frame?(spec, cam_x, cam_y, zoom, stage)

                         alpha = CandyCaneBarberPole.mosaic_alpha_for(spec, t)
                         next if alpha <= 0.005

                         [spec, alpha]
                       end
                     end

    mosaic_art = visible_mosaic.map do |spec, alpha|
      instance = spec[:mirror] ? cane.mirror : cane
      positioned = instance.scale(spec[:scale]).rotate(spec[:rot]).move(right: spec[:x], down: spec[:y])
      alpha < 0.995 ? positioned.opacity(alpha) : positioned
    end.reduce(:+) || Asobi.nothing

    shadows = if zoom < 5.5
                mosaic_shadows = visible_mosaic.map do |spec, alpha|
                  sh = spec[:mirror] ? shadow_proto.mirror : shadow_proto
                  placed = sh.scale(spec[:scale]).rotate(spec[:rot]).move(right: spec[:x], down: spec[:y])
                  alpha < 0.995 ? placed.opacity(alpha) : placed
                end.reduce(:+) || Asobi.nothing
                (mosaic_shadows + shadow_proto).blurred(zoom < 0.24 ? 14.0 : 4.0)
              else
                Asobi.nothing
              end

    world = Studio.compose(shadows, mosaic_art, cane)
    world.move(right: -cam_x, down: -cam_y).scale(zoom)
  end
end
