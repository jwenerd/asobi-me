# frozen_string_literal: true

require_relative "../../lib/studio"

# 22 — Orbital Satellite
# Dark, mysterious deep-space opening with faintly shimmering stars (270x480, 12.0s seamless loop):
# pans smoothly down to reveal a cartoony Earth horizon in the bottom third of the frame,
# watches an emoji-style satellite glide slowly across orbit with a blinking beacon and
# subtle radio-ping arcs, then pans back up into the void to loop seamlessly.

module OrbitalSatellite
  BG_NIGHT        = Studio::Palettes.bg(:night)
  NEBULA_INDIGO   = "#141a3a"
  NEBULA_TEAL     = "#0e2238"

  STAR_WHITE      = "#e8f1ff"
  STAR_ICE        = "#caf0f8"
  STAR_BLUE       = "#90e0ef"
  STAR_GOLD       = "#ffd166"

  ATMO_OUTER      = "#00b4d8"
  ATMO_MID        = "#48cae4"
  ATMO_INNER      = "#90e0ef"

  OCEAN_DEEP      = "#023e8a"
  OCEAN_MAIN      = "#0077b6"
  OCEAN_BRIGHT    = "#0096c7"
  OCEAN_SHEEN     = "#00b4d8"

  LAND_SHADOW     = "#40916c"
  LAND_MAIN       = "#52b788"
  LAND_LIGHT      = "#74c69d"
  LAND_SAND       = "#e9c46a"

  CLOUD_LIGHT     = "#ffffff"
  CLOUD_SHADE     = "#d8eef8"

  SAT_INK         = "#1e293b"
  SAT_SILVER_HI   = "#f8fafc"
  SAT_SILVER      = "#dce4ee"
  SAT_SILVER_SH   = "#94a3b8"
  SAT_GOLD_HI     = "#fcd34d"
  SAT_GOLD        = "#f59e0b"
  SAT_GOLD_SH     = "#d97706"
  SAT_PANEL_BG    = "#1d4ed8"
  SAT_PANEL_CELL  = "#2563eb"
  SAT_PANEL_GRID  = "#60a5fa"
  SAT_PANEL_GLINT = "#e0f2fe"
  SAT_BEACON      = "#ff4d6d"
  SAT_BEACON_CORE = "#fff0f3"
  SAT_PING        = "#00f5d4"

  LOOP_DURATION   = 12.0
  EARTH_R         = 390.0
  EARTH_REST_CY   = 485.0
  PAN_TRAVEL      = 205.0

  SAT_START_T     = 0.34
  SAT_END_T       = 0.80
  PING_CENTERS    = [0.24, 0.45, 0.68].freeze
  PING_ARC_DELAYS = [0.0, 0.28].freeze

  Ease = Studio::Ease
  Geom = Studio::Geometry

  module_function

  # Smooth 4-beat camera pan in [0.0, 1.0]:
  # 0.00..0.18 deep space -> 0.18..0.36 pan down -> 0.36..0.78 orbit hold -> 0.78..0.96 pan up -> 0.96..1.00 deep space
  def camera_pan(t)
    return 0.0 if t < 0.18 || t >= 0.96

    if t < 0.36
      Ease.smootherstep((t - 0.18) / 0.18)
    elsif t < 0.78
      1.0
    else
      1.0 - Ease.smootherstep((t - 0.78) / 0.18)
    end
  end

  # Precomputes a deterministic 3-tier starfield spanning the full vertical camera pan range.
  def build_starfield(rng)
    far = Array.new(38) do
      {
        x:        rng.rand(-130.0..130.0),
        y:        rng.rand(-235.0..340.0),
        r:        rng.rand(0.55..1.05),
        color:    rng.rand < 0.7 ? STAR_WHITE : STAR_ICE,
        base_op:  rng.rand(0.08..0.22),
        amp_op:   rng.rand(0.10..0.26),
        freq:     rng.rand(1..3),
        phase:    rng.rand(0.0..Ease::TAU),
        parallax: 82.0
      }
    end

    mid = Array.new(20) do
      palette = [STAR_WHITE, STAR_ICE, STAR_BLUE, STAR_GOLD]
      {
        x:        rng.rand(-126.0..126.0),
        y:        rng.rand(-230.0..390.0),
        r:        rng.rand(1.05..1.65),
        color:    palette[rng.rand(palette.length)],
        base_op:  rng.rand(0.18..0.36),
        amp_op:   rng.rand(0.22..0.42),
        freq:     rng.rand(2..4),
        phase:    rng.rand(0.0..Ease::TAU),
        parallax: 142.0
      }
    end

    # Curated hero sparkle stars (including a few visible in the dark opening frame).
    sparkles = [
      { x: -78.0, y: -148.0, size: 5.2, color: STAR_ICE, center: 0.08, parallax: 195.0 },
      { x: 64.0, y: -96.0, size: 4.4, color: STAR_GOLD, center: 0.15, parallax: 195.0 },
      { x: -24.0, y: 22.0, size: 4.8, color: STAR_WHITE, center: 0.27, parallax: 195.0 },
      { x: 92.0, y: 72.0, size: 5.0, color: STAR_BLUE, center: 0.44, parallax: 195.0 },
      { x: -88.0, y: 118.0, size: 4.6, color: STAR_WHITE, center: 0.62, parallax: 195.0 },
      { x: 32.0, y: 168.0, size: 4.2, color: STAR_GOLD, center: 0.79, parallax: 195.0 },
      { x: -46.0, y: -42.0, size: 4.0, color: STAR_ICE, center: 0.91, parallax: 195.0 }
    ]

    { far:, mid:, sparkles: }
  end

  def render_nebula(pan)
    drift_y = -pan * 45.0
    upper = Asobi.ellipse(220.0, 170.0).colored(NEBULA_INDIGO).opacity(0.32)
              .blurred(26).move(right: -35.0, down: -110.0 + drift_y)
    lower = Asobi.ellipse(200.0, 140.0).colored(NEBULA_TEAL).opacity(0.24)
              .blurred(24).move(right: 50.0, down: 70.0 + drift_y)
    upper + lower
  end

  def render_stars(starfield, t, pan)
    dots = (starfield[:far] + starfield[:mid]).filter_map do |s|
      sy = s[:y] - pan * s[:parallax]
      next if sy < -246.0 || sy > 246.0

      wave = 0.5 + 0.5 * Math.sin(s[:freq] * Ease::TAU * t + s[:phase])
      op = Ease.clamp(s[:base_op] + s[:amp_op] * wave, 0.04, 0.92)
      Asobi.circle(s[:r]).colored(s[:color]).opacity(op).move(right: s[:x], down: sy)
    end

    sparkles = starfield[:sparkles].filter_map do |sp|
      sy = sp[:y] - pan * sp[:parallax]
      next if sy < -248.0 || sy > 248.0

      flare = Ease.periodic_pulse(t, sp[:center], 0.07, 0.09)
      idle = 0.22 + 0.16 * (0.5 + 0.5 * Math.sin(2.0 * Ease::TAU * t + sp[:x]))
      op = Ease.clamp(idle + 0.72 * flare, 0.12, 0.98)
      sc = 0.55 + 0.60 * flare

      spike_v = Geom.star_spike(sp[:size] * sc, 1.35 * sc).colored(sp[:color]).opacity(op)
      spike_h = Geom.star_spike(sp[:size] * sc, 1.35 * sc).rotate(90).colored(sp[:color]).opacity(op)
      core = Asobi.circle(1.1 * sc).colored(STAR_WHITE).opacity(op)

      (spike_v + spike_h + core).move(right: sp[:x], down: sy)
    end

    (dots + sparkles).sum(Asobi.nothing)
  end

  # Builds a fluffy cartoony cloud cluster in local coordinates.
  def build_cloud_puff(scale: 1.0)
    shade = Studio.compose(
      Asobi.ellipse(30.0 * scale, 10.5 * scale).colored(CLOUD_SHADE).move(down: 2.8 * scale),
      Asobi.circle(7.2 * scale).colored(CLOUD_SHADE).move(right: -11.0 * scale, down: 2.2 * scale),
      Asobi.circle(6.8 * scale).colored(CLOUD_SHADE).move(right: 11.5 * scale, down: 2.4 * scale)
    )
    top = Studio.compose(
      Asobi.ellipse(29.0 * scale, 10.0 * scale).colored(CLOUD_LIGHT),
      Asobi.circle(7.8 * scale).colored(CLOUD_LIGHT).move(right: -8.5 * scale, down: -3.2 * scale),
      Asobi.circle(9.2 * scale).colored(CLOUD_LIGHT).move(right: 1.0 * scale, down: -5.2 * scale),
      Asobi.circle(6.8 * scale).colored(CLOUD_LIGHT).move(right: 10.0 * scale, down: -2.4 * scale)
    )
    shade + top
  end

  # Precomputes static Earth interior layers (ocean + cartoony continents) in Earth-local coords.
  def build_earth_surface
    ocean_base = Asobi.circle(EARTH_R).colored(OCEAN_MAIN)
    ocean_sunlit = Asobi.circle(EARTH_R - 4.0).colored(OCEAN_BRIGHT).opacity(0.65)
                     .move(down: -14.0)
    ocean_sheen = Asobi.ellipse(310.0, 95.0).colored(OCEAN_SHEEN).opacity(0.32)
                    .move(down: -EARTH_R + 42.0)
    ocean_deep = Asobi.ellipse(520.0, 180.0).colored(OCEAN_DEEP).opacity(0.45)
                   .move(down: -EARTH_R + 175.0)

    # Playful rounded cartoony continents along the visible upper orbital arc.
    west_land = Geom.world_path(
      [
        [-148.0, -356.0], [-116.0, -372.0], [-74.0, -370.0],
        [-52.0, -348.0], [-60.0, -318.0], [-36.0, -296.0],
        [-48.0, -264.0], [-92.0, -252.0], [-134.0, -270.0],
        [-158.0, -310.0]
      ],
      smooth: true, closed: true
    )
    west_continent = west_land.colored(LAND_SHADOW).move(down: 3.5) +
                     west_land.colored(LAND_MAIN) +
                     Geom.world_path(
                       [[-118.0, -362.0], [-82.0, -360.0], [-74.0, -334.0], [-108.0, -326.0]],
                       smooth: true, closed: true
                     ).colored(LAND_LIGHT).opacity(0.85) +
                     Asobi.ellipse(20.0, 11.0).colored(LAND_SAND).opacity(0.75)
                       .rotate(-14).move(right: -86.0, down: -288.0)

    east_land = Geom.world_path(
      [
        [34.0, -384.0], [78.0, -382.0], [126.0, -366.0],
        [152.0, -334.0], [140.0, -296.0], [104.0, -282.0],
        [68.0, -292.0], [52.0, -318.0], [26.0, -342.0],
        [18.0, -366.0]
      ],
      smooth: true, closed: true
    )
    east_continent = east_land.colored(LAND_SHADOW).move(down: 3.5) +
                     east_land.colored(LAND_MAIN) +
                     Geom.world_path(
                       [[52.0, -374.0], [98.0, -368.0], [116.0, -342.0], [74.0, -334.0], [44.0, -352.0]],
                       smooth: true, closed: true
                     ).colored(LAND_LIGHT).opacity(0.85) +
                     Asobi.ellipse(26.0, 12.0).colored(LAND_SAND).opacity(0.70)
                       .rotate(12).move(right: 102.0, down: -316.0)

    center_island = Geom.world_path(
      [[-18.0, -326.0], [6.0, -332.0], [18.0, -316.0], [4.0, -304.0], [-16.0, -310.0]],
      smooth: true, closed: true
    )
    island = center_island.colored(LAND_SHADOW).move(down: 2.5) +
             center_island.colored(LAND_LIGHT)

    south_isle = Asobi.ellipse(38.0, 18.0).colored(LAND_MAIN)
                   .rotate(-8).move(right: 20.0, down: -252.0)

    Studio.compose(
      ocean_base,
      ocean_sunlit,
      ocean_sheen,
      ocean_deep,
      west_continent,
      east_continent,
      island,
      south_isle
    )
  end

  def build_earth_clouds
    specs = [
      { angle: -17.0, r: EARTH_R - 26.0, scale: 0.92, op: 0.94 },
      { angle: -5.5, r: EARTH_R - 44.0, scale: 1.15, op: 0.96 },
      { angle: 6.5, r: EARTH_R - 18.0, scale: 0.82, op: 0.90 },
      { angle: 15.5, r: EARTH_R - 54.0, scale: 1.05, op: 0.94 },
      { angle: -11.0, r: EARTH_R - 86.0, scale: 0.88, op: 0.88 },
      { angle: 1.5, r: EARTH_R - 98.0, scale: 1.00, op: 0.86 }
    ]

    specs.map do |c|
      rad = c[:angle] * Math::PI / 180.0
      cx = Math.sin(rad) * c[:r]
      cy = -Math.cos(rad) * c[:r]
      build_cloud_puff(scale: c[:scale])
        .opacity(c[:op])
        .rotate(c[:angle])
        .move(right: cx, down: cy)
    end.sum(Asobi.nothing)
  end

  def render_earth(earth_surface, earth_clouds, pan, t)
    return Asobi.nothing if pan <= 0.001

    earth_cy = EARTH_REST_CY + (1.0 - pan) * PAN_TRAVEL

    # Clouds drift slowly across the planet while Earth is visible; resets off-screen when pan == 0.
    cloud_progress = Ease.clamp((t - 0.18) / 0.78)
    cloud_drift_deg = Ease.lerp(-3.5, 4.2, cloud_progress)

    # Soft layered atmospheric halo glowing into dark space.
    atmo_outer = Asobi.circle(EARTH_R + 22.0).colored(ATMO_OUTER).opacity(0.18).blurred(10)
    atmo_mid   = Asobi.circle(EARTH_R + 10.0).colored(ATMO_MID).opacity(0.34).blurred(4)
    atmo_inner = Asobi.circle(EARTH_R + 3.0).colored(ATMO_INNER).opacity(0.65).glowing(3)

    # Interior clipped cleanly to the planet silhouette.
    rim_highlight = Asobi.circle(EARTH_R - 1.5).outlined(ATMO_INNER, width: 3.2).opacity(0.65)
    interior = Studio.compose(
      earth_surface,
      earth_clouds.rotate(cloud_drift_deg),
      rim_highlight
    ).clipped_by(Asobi.circle(EARTH_R))

    Studio.compose(atmo_outer, atmo_mid, atmo_inner, interior).move(down: earth_cy)
  end

  # Builds one gridded cartoony solar panel wing in local coordinates.
  def build_solar_wing(side)
    wing_w = 24.0
    wing_h = 13.0
    cx = side * 23.0

    strut = Asobi.rect(9.0, 2.8).colored(SAT_SILVER_SH)
              .outlined(SAT_INK, width: 1.0)
              .move(right: side * 11.5)

    panel_bg = Asobi.rect(wing_w, wing_h).colored(SAT_PANEL_BG)
                 .outlined(SAT_PANEL_GRID, width: 1.3)
                 .move(right: cx)

    # Inner cobalt cell grid (3 columns x 2 rows).
    v_lines = [-4.0, 4.0].map do |dx|
      Asobi.line(wing_h - 1.2).rotate(90).outlined(SAT_PANEL_GRID, width: 0.9)
        .move(right: cx + dx)
    end
    h_line = Asobi.line(wing_w - 1.2).outlined(SAT_PANEL_GRID, width: 0.9)
               .move(right: cx)

    cell_tint = Asobi.rect(wing_w - 3.0, wing_h * 0.42).colored(SAT_PANEL_CELL)
                  .opacity(0.55)
                  .move(right: cx, down: -wing_h * 0.22)

    outer_ink = Asobi.rect(wing_w + 1.0, wing_h + 1.0).outlined(SAT_INK, width: 1.1)
                  .move(right: cx)

    Studio.compose(strut, panel_bg, cell_tint, *v_lines, h_line, outer_ink)
  end

  # Precomputes the classic emoji-style satellite chassis (wings, silver/gold body, dish).
  def build_satellite_chassis
    left_wing  = build_solar_wing(-1)
    right_wing = build_solar_wing(1)

    # Chunky silver-and-gold cylindrical core body.
    body_base = Asobi.rect(17.0, 14.5).colored(SAT_SILVER)
                  .outlined(SAT_INK, width: 1.3)
    body_top  = Asobi.rect(15.2, 4.2).colored(SAT_SILVER_HI)
                  .move(down: -4.2)
    body_bot  = Asobi.rect(15.2, 3.6).colored(SAT_SILVER_SH)
                  .move(down: 4.5)

    # Signature warm-gold thermal foil center band.
    gold_band = Asobi.rect(7.2, 13.4).colored(SAT_GOLD)
                  .outlined(SAT_INK, width: 0.9)
    gold_hi   = Asobi.rect(5.4, 3.8).colored(SAT_GOLD_HI).move(down: -3.6)
    gold_sh   = Asobi.rect(5.4, 3.2).colored(SAT_GOLD_SH).move(down: 4.0)

    # Small dark viewport/sensor dot on the gold band.
    sensor = Asobi.circle(1.7).colored(SAT_INK).move(down: -0.5) +
             Asobi.circle(0.6).colored(SAT_PANEL_GLINT).move(right: -0.5, down: -1.0)

    # Bottom-facing cartoony parabolic dish antenna.
    dish_neck = Asobi.rect(3.0, 4.5).colored(SAT_SILVER_SH)
                  .outlined(SAT_INK, width: 0.9)
                  .move(down: 9.0)
    dish_cup = Geom.world_path(
      [[-8.5, 11.2], [-4.5, 15.8], [0.0, 16.8], [4.5, 15.8], [8.5, 11.2]],
      smooth: true, closed: true
    ).colored(SAT_SILVER_HI).outlined(SAT_INK, width: 1.2)
    dish_inner = Geom.world_path(
      [[-6.2, 11.8], [0.0, 14.6], [6.2, 11.8]],
      smooth: true, closed: false
    ).outlined(SAT_SILVER_SH, width: 1.4)
    dish_feed = Asobi.line(4.5).rotate(90).outlined(SAT_INK, width: 1.1).move(down: 17.5) +
                Asobi.circle(1.6).colored(SAT_GOLD_HI).outlined(SAT_INK, width: 0.8).move(down: 19.6)

    # Top beacon mount stem.
    beacon_stem = Asobi.rect(2.4, 3.8).colored(SAT_SILVER_SH)
                    .outlined(SAT_INK, width: 0.9)
                    .move(down: -9.0)

    Studio.compose(
      dish_neck,
      dish_cup,
      dish_inner,
      dish_feed,
      beacon_stem,
      left_wing,
      right_wing,
      body_base,
      body_top,
      body_bot,
      gold_band,
      gold_hi,
      gold_sh,
      sensor
    )
  end

  # Renders animated beacon glow, expanding radio-ping arcs, and a subtle panel glint.
  def render_satellite_fx(u)
    # Compute strongest active ping pulse among the 3 rhythmic beats.
    ping_glow = PING_CENTERS.map do |c|
      d = (u - c).abs
      d < 0.08 ? Ease.smoothstep(1.0 - d / 0.08) : 0.0
    end.max

    # Top blinking beacon dome.
    beacon_halo = if ping_glow > 0.05
                    Asobi.circle(3.5 + 3.5 * ping_glow).colored(SAT_BEACON)
                      .opacity(0.65 * ping_glow).glowing(4)
                      .move(down: -11.5)
                  else
                    Asobi.nothing
                  end
    beacon_bulb = Asobi.circle(2.0).colored(SAT_BEACON).outlined(SAT_INK, width: 0.7)
                    .move(down: -11.5)
    beacon_core = Asobi.circle(0.85).colored(SAT_BEACON_CORE)
                    .opacity(0.35 + 0.65 * ping_glow)
                    .move(down: -11.8)

    # Subtle expanding radio-ping arcs radiating downward from the dish toward Earth.
    ping_arcs = PING_CENTERS.filter_map do |c|
      age = (u - c) / 0.14
      next if age <= 0.0 || age >= 1.0

      PING_ARC_DELAYS.filter_map do |delay|
        a = (age - delay) / (1.0 - delay)
        next if a <= 0.0 || a >= 1.0

        radius = 6.0 + 18.0 * Ease.out_cubic(a)
        op = (1.0 - Ease.smoothstep(a)) * 0.72
        arc_pts = (-2..2).map do |i|
          ang = i * 0.28
          [Math.sin(ang) * radius, 20.0 + Math.cos(ang) * radius * 0.78]
        end
        Geom.world_path(arc_pts, smooth: true, closed: false)
          .outlined(SAT_PING, width: 1.35)
          .opacity(op)
      end.sum(Asobi.nothing)
    end.sum(Asobi.nothing)

    # Brief specular glint sweeping across the right solar panel near mid-pass.
    glint_pulse = Ease.attack_decay(Ease.clamp((u - 0.40) / 0.16), peak_at: 0.35, decay_power: 1.5)
    glint = if glint_pulse > 0.02
              sc = 0.4 + 0.8 * glint_pulse
              (Geom.star_spike(5.5 * sc, 1.4 * sc) + Geom.star_spike(5.5 * sc, 1.4 * sc).rotate(90))
                .colored(SAT_PANEL_GLINT).opacity(0.85 * glint_pulse)
                .move(right: 26.0, down: -3.5)
            else
              Asobi.nothing
            end

    Studio.compose(ping_arcs, beacon_halo, beacon_bulb, beacon_core, glint)
  end

  def render_satellite(chassis, t)
    return Asobi.nothing if t < SAT_START_T || t > SAT_END_T

    u = (t - SAT_START_T) / (SAT_END_T - SAT_START_T)
    sx = Ease.lerp(-185.0, 185.0, u)
    sy = -30.0 - 24.0 * Math.sin(Math::PI * u)
    tilt = -19.0 + 6.0 * Math.sin(u * Math::PI)

    Studio.compose(chassis, render_satellite_fx(u))
      .rotate(tilt)
      .move(right: sx, down: sy)
  end
end

Studio.sketch(preset: :reel, on: OrbitalSatellite::BG_NIGHT, grain: false, seed: 2201) do |stage|
  starfield     = OrbitalSatellite.build_starfield(stage.rng(:stars))
  earth_surface = OrbitalSatellite.build_earth_surface
  earth_clouds  = OrbitalSatellite.build_earth_clouds
  sat_chassis   = OrbitalSatellite.build_satellite_chassis

  nothing.animate(every: OrbitalSatellite::LOOP_DURATION) do |_picture, t|
    pan = OrbitalSatellite.camera_pan(t)

    Studio.compose(
      OrbitalSatellite.render_nebula(pan),
      OrbitalSatellite.render_stars(starfield, t, pan),
      OrbitalSatellite.render_earth(earth_surface, earth_clouds, pan, t),
      OrbitalSatellite.render_satellite(sat_chassis, t)
    )
  end
end
