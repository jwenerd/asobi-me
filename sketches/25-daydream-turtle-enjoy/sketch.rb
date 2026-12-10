# frozen_string_literal: true

require_relative "../../lib/studio"

# 25 — Daydream Turtle: Enjoy Yourself
# Playful poster-style variation of 23-daydream-turtle (360x360, 6.0s seamless loop):
# adds a bold two-line DynaPuff-Bold headline ("don't get stuck, / enjoy yourself")
# across the top of the pastel daydream sky with a crisp white sticker halo and
# gentle per-letter buoyant wave synced to the upside-down turtle's hammock rock.

module DaydreamTurtleEnjoy
  SKY_BG          = "#d8f1ff"
  SKY_HAZE        = "#eaf8ff"
  CLOUD_WHITE     = "#ffffff"
  CLOUD_SHADE     = "#e3f3fc"

  TEXT_FONT       = "DynaPuff-Bold"
  TEXT_INK        = "#184a2c"
  TEXT_HALO       = "#ffffff"

  MEADOW_BASE     = "#7ce063"
  MEADOW_CREST    = "#9ef07a"
  MEADOW_SHADE    = "#62cc55"
  GRASS_TUFT      = "#4ec95b"

  SHADOW_OUTER    = "#3da64e"
  SHADOW_INNER    = "#2e8540"

  SKIN_LIME       = "#6be046"
  SKIN_LIGHT      = "#9cf26d"
  SKIN_SHADE      = "#4bc236"
  EYELID_GREEN    = "#5fd43d"

  SHELL_EMERALD   = "#2fd46b"
  SHELL_SCUTE     = "#1fb558"
  SHELL_DEEP      = "#1ca350"
  SHELL_HIGHLIGHT = "#7bf09b"
  SHELL_RIM       = "#d8f7b0"

  BELLY_CREAM     = "#fff3b0"
  BELLY_LINE      = "#e8cf74"
  BELLY_LIGHT     = "#fff9d6"

  INK             = "#184a2c"
  CATCHLIGHT      = "#ffffff"
  BLUSH           = "#ff9eb5"
  MOTION_ARC      = "#1b5e34"

  LOOP_DURATION   = 6.0
  GROUND_Y        = 110.0
  SHELL_RADIUS    = 62.0
  PIVOT_Y         = GROUND_Y - SHELL_RADIUS
  CENTER_X        = 9.0
  MAX_ROCK_DEG    = 17.5
  CLOUD_SPAN      = 460.0

  HEADLINE_LINES = [
    { text: "don't get stuck,", size: 38.0, y: -132.0, phase_offset: 0.0 },
    { text: "enjoy yourself",   size: 40.5, y: -82.0,  phase_offset: 0.75 }
  ].freeze

  Ease = Studio::Ease
  Geom = Studio::Geometry
  Typo = Studio::Typography

  module_function

  def arc_points(radius, start_deg, end_deg, steps: 14)
    (0..steps).map do |idx|
      deg = Ease.lerp(start_deg, end_deg, Float(idx) / steps)
      rad = deg * Math::PI / 180.0
      [radius * Math.cos(rad), radius * Math.sin(rad)]
    end
  end

  def build_sky
    haze = Asobi.ellipse(420.0, 120.0).colored(SKY_HAZE).opacity(0.85).move(down: 70.0)
    sun_wash = Asobi.circle(135.0).colored(SKY_HAZE).opacity(0.45).move(right: -95.0, up: -115.0)
    haze + sun_wash
  end

  def build_cloud(scale: 1.0)
    puffs = [
      [-28.0, 5.0, 16.0],
      [-12.0, -4.0, 21.0],
      [11.0, -2.0, 19.0],
      [27.0, 6.0, 14.0]
    ]
    base_bar = Geom.pill(66.0, 22.0).move(down: 10.0)
    fluff = puffs.map { |px, py, r| Asobi.circle(r).move(right: px, down: py) }.sum(Asobi.nothing)
    underside = Geom.pill(62.0, 12.0).colored(CLOUD_SHADE).opacity(0.65).move(down: 14.0)
    top_white = (base_bar + fluff).colored(CLOUD_WHITE)
    (underside + top_white).scale(scale)
  end

  def render_clouds(cloud_parts, t)
    shift = t * (CLOUD_SPAN * 0.5)
    lanes = [
      { art: cloud_parts[:big], y: -134.0, offset: 40.0, opacity: 0.90 },
      { art: cloud_parts[:small], y: -50.0, offset: 155.0, opacity: 0.85 }
    ]

    lanes.flat_map do |lane|
      [0.0, CLOUD_SPAN * 0.5].map do |dup_offset|
        wx = ((lane[:offset] + shift + dup_offset + CLOUD_SPAN * 0.5) % CLOUD_SPAN) - CLOUD_SPAN * 0.5
        lane[:art].opacity(lane[:opacity]).move(right: wx, down: lane[:y])
      end
    end.sum(Asobi.nothing)
  end

  def build_headline_glyphs
    HEADLINE_LINES.flat_map do |line|
      layout = Typo.shape(line[:text], font: TEXT_FONT, size: line[:size], tracking: 0.4)
      layout.glyphs.reject(&:whitespace?).each_with_index.map do |glyph, idx|
        base = glyph.local_art
        halo = base.outlined(TEXT_HALO, width: 6.5)
        fill = base.colored(TEXT_INK)

        {
          art:   Studio.compose(halo, fill),
          cx:    glyph.cx,
          cy:    glyph.cy + line[:y],
          phase: line[:phase_offset] + idx * 0.34
        }
      end
    end
  end

  def render_headline(glyph_parts, t)
    wave_base = t * 2.0 * Ease::TAU
    glyph_parts.map do |item|
      wave = Math.sin(wave_base - item[:phase])
      tilt = Math.cos(wave_base - item[:phase]) * 2.1
      dy = wave * 2.4
      item[:art].rotate(tilt).move(right: item[:cx], down: item[:cy] + dy)
    end.sum(Asobi.nothing)
  end

  def build_grass_tuft(px, py, scale: 1.0)
    blade_l = Geom.world_path([[-1.5, 0.0], [-4.5, -7.5], [-8.0, -11.5]], smooth: true, closed: false)
                .outlined(GRASS_TUFT, width: 2.3)
    blade_r = Geom.world_path([[1.5, 0.0], [3.5, -9.0], [6.5, -13.0]], smooth: true, closed: false)
                .outlined(GRASS_TUFT, width: 2.3)
    (blade_l + blade_r).scale(scale).move(right: px, down: py)
  end

  def build_meadow
    hill_pts = [
      [-196.0, 100.0],
      [-115.0, 90.0],
      [0.0, 87.0],
      [115.0, 90.0],
      [196.0, 100.0],
      [196.0, 194.0],
      [-196.0, 194.0]
    ]
    hill = Geom.world_path(hill_pts, smooth: true, closed: true).colored(MEADOW_BASE)

    crest_pts = [[-192.0, 101.0], [-100.0, 91.0], [0.0, 88.5], [100.0, 91.0], [192.0, 101.0]]
    crest = Geom.world_path(crest_pts, smooth: true, closed: false)
              .outlined(MEADOW_CREST, width: 5.0).opacity(0.75)

    lower_shade = Geom.world_path(
      [[-196.0, 140.0], [0.0, 133.0], [196.0, 140.0], [196.0, 194.0], [-196.0, 194.0]],
      smooth: true, closed: true
    ).colored(MEADOW_SHADE).opacity(0.55)

    tufts = [
      build_grass_tuft(-136.0, 103.0, scale: 0.95),
      build_grass_tuft(-96.0, 98.0, scale: 0.78),
      build_grass_tuft(106.0, 99.0, scale: 0.85),
      build_grass_tuft(144.0, 105.0, scale: 0.92)
    ].sum(Asobi.nothing)

    Studio.compose(hill, lower_shade, crest, tufts)
  end

  def render_shadow(roll_x, rock_sin)
    stretch = 1.0 + 0.08 * rock_sin.abs
    outer = Asobi.ellipse(104.0 * stretch, 18.5).colored(SHADOW_OUTER).opacity(0.45)
              .move(right: CENTER_X + roll_x, down: GROUND_Y + 3.5)
    inner = Asobi.ellipse(66.0 * stretch, 10.0).colored(SHADOW_INNER).opacity(0.42)
              .move(right: CENTER_X + roll_x, down: GROUND_Y + 2.5)
    outer + inner
  end

  def render_motion_arcs(roll_x, rock_cos, rock_sin)
    cx = CENTER_X + roll_x
    cy = PIVOT_Y
    speed = rock_cos.abs
    tilt_deg = MAX_ROCK_DEG * rock_sin * 0.45
    pulse_r = 2.4 * speed

    inner_alpha = Ease.lerp(0.42, 0.90, speed)
    outer_alpha = Ease.lerp(0.24, 0.70, speed)

    left_inner = Geom.world_path(arc_points(72.0 + pulse_r, 122.0 + tilt_deg, 154.0 + tilt_deg), smooth: true)
                   .outlined(MOTION_ARC, width: 2.3).opacity(inner_alpha)
    left_outer = Geom.world_path(arc_points(81.0 + pulse_r * 1.2, 126.0 + tilt_deg, 149.0 + tilt_deg), smooth: true)
                   .outlined(MOTION_ARC, width: 1.6).opacity(outer_alpha)

    right_inner = Geom.world_path(arc_points(72.0 + pulse_r, 26.0 + tilt_deg, 58.0 + tilt_deg), smooth: true)
                    .outlined(MOTION_ARC, width: 2.3).opacity(inner_alpha)
    right_outer = Geom.world_path(arc_points(81.0 + pulse_r * 1.2, 31.0 + tilt_deg, 54.0 + tilt_deg), smooth: true)
                    .outlined(MOTION_ARC, width: 1.6).opacity(outer_alpha)

    Studio.compose(left_inner, left_outer, right_inner, right_outer).move(right: cx, down: cy)
  end

  def build_shell
    dome_pts = arc_points(SHELL_RADIUS, 18.0, 162.0, steps: 26)
    dome = Geom.world_path(dome_pts, smooth: true, closed: true).colored(SHELL_EMERALD)

    scute_center = Asobi.ellipse(29.0, 17.5).colored(SHELL_SCUTE).move(down: 47.5)
    scute_left = Asobi.ellipse(23.0, 14.5).colored(SHELL_SCUTE).rotate(26.0).move(right: -30.0, down: 37.5)
    scute_right = Asobi.ellipse(23.0, 14.5).colored(SHELL_SCUTE).rotate(-26.0).move(right: 30.0, down: 37.5)
    scute_edge_l = Asobi.ellipse(14.5, 9.5).colored(SHELL_SCUTE).rotate(48.0).move(right: -48.5, down: 26.0)
    scute_edge_r = Asobi.ellipse(14.5, 9.5).colored(SHELL_SCUTE).rotate(-48.0).move(right: 48.5, down: 26.0)

    shade_pts = arc_points(SHELL_RADIUS - 1.5, 22.0, 86.0, steps: 14) +
                arc_points(SHELL_RADIUS - 11.0, 86.0, 22.0, steps: 14)
    shell_shade = Geom.world_path(shade_pts, smooth: true, closed: true).colored(SHELL_DEEP).opacity(0.36)

    gloss_pts = arc_points(SHELL_RADIUS - 7.0, 120.0, 154.0, steps: 12) +
                arc_points(SHELL_RADIUS - 13.5, 154.0, 120.0, steps: 12)
    shell_gloss = Geom.world_path(gloss_pts, smooth: true, closed: true).colored(SHELL_HIGHLIGHT).opacity(0.68)

    rim = Geom.world_path(
      [[-63.0, 17.5], [-35.0, 22.5], [0.0, 24.0], [35.0, 22.5], [63.0, 17.5],
       [60.0, 11.5], [0.0, 15.5], [-60.0, 11.5]],
      smooth: true, closed: true
    ).colored(SHELL_RIM)

    Studio.compose(dome, scute_center, scute_left, scute_right, scute_edge_l, scute_edge_r, shell_shade, shell_gloss,
                   rim)
  end

  def build_belly
    plastron = Geom.world_path(
      [[-48.5, 13.5], [-33.0, 4.5], [0.0, 2.0], [33.0, 4.5], [48.5, 13.5],
       [27.0, 18.5], [0.0, 19.5], [-27.0, 18.5]],
      smooth: true, closed: true
    ).colored(BELLY_CREAM)

    belly_highlight = Asobi.ellipse(56.0, 5.5).colored(BELLY_LIGHT).opacity(0.72).move(down: 6.0)

    seams = [
      [[-20.0, 5.0], [-21.0, 16.0]],
      [[0.0, 2.8], [0.0, 17.0]],
      [[20.0, 5.0], [21.0, 16.0]]
    ].map do |pts|
      Geom.world_path(pts, smooth: false, closed: false).outlined(BELLY_LINE, width: 1.5).opacity(0.72)
    end.sum(Asobi.nothing)

    Studio.compose(plastron, belly_highlight, seams)
  end

  def build_flipper(width: 24.0, height: 34.0, shade: false)
    base_color = shade ? SKIN_SHADE : SKIN_LIME
    pad = Geom.pill(width, height).colored(base_color)
    return pad if shade

    highlight = Geom.pill(width * 0.45, height * 0.55).colored(SKIN_LIGHT).opacity(0.55)
                  .move(right: -width * 0.14, up: height * 0.1)
    pad + highlight
  end

  def build_tail
    Geom.world_path(
      [[0.0, 3.0], [10.0, -2.0], [18.0, -9.0], [13.0, -1.0], [4.0, 6.5]],
      smooth: true, closed: true
    ).colored(SKIN_LIME)
  end

  def render_sleepy_eye(cx, cy, blink, r: 6.2)
    if blink >= 0.76
      return Geom.world_path(
        [[-r * 0.88, 0.4], [0.0, -1.8], [r * 0.88, 0.4]],
        smooth: true, closed: false
      ).outlined(INK, width: 2.0).move(right: cx, down: cy)
    end

    mask = Asobi.circle(r)
    sclera = Asobi.circle(r).colored(CLOUD_WHITE)
    pupil = Asobi.circle(r * 0.66).colored(INK).move(right: r * 0.12, up: r * 0.30)
    catch_a = Asobi.circle(r * 0.23).colored(CATCHLIGHT).move(right: -r * 0.08, up: r * 0.48)
    catch_b = Asobi.circle(r * 0.11).colored(CATCHLIGHT).move(right: r * 0.30, up: r * 0.16)

    lid_rise = Ease.lerp(0.0, 1.0, blink / 0.76)
    lid_offset_y = Ease.lerp(r * 0.80, -r * 0.10, lid_rise)
    lid_fill = Asobi.ellipse(r * 2.5, r * 1.4).colored(EYELID_GREEN).move(down: lid_offset_y)
    lid_crease = Geom.world_path(
      [[-r * 1.1, lid_offset_y - r * 0.66], [0.0, lid_offset_y - r * 0.74], [r * 1.1, lid_offset_y - r * 0.66]],
      smooth: true, closed: false
    ).outlined(INK, width: 1.7)
    lid_group = (lid_fill + lid_crease).rotate(18.0)

    Studio.compose(sclera, pupil, catch_a, catch_b, lid_group)
      .clipped_by(mask)
      .move(right: cx, down: cy)
  end

  def render_head(t, rock_sin)
    head_pts = Geom.sample_beziers(
      [-44.0, 6.5],
      [
        [[-50.5, 4.5], [-54.0, -3.5], [-54.8, -11.5]],
        [[-53.2, -17.5], [-57.0, -26.4], [-64.5, -26.6]],
        [[-74.5, -26.8], [-86.0, -18.0], [-86.0, -4.5]],
        [[-86.0, 9.5], [-72.5, 17.0], [-45.0, 16.5]],
        [[-44.5, 12.5], [-44.2, 9.5], [-44.0, 6.5]]
      ],
      steps: 18
    )
    head_silhouette = Geom.world_path(head_pts, smooth: false, closed: true).colored(SKIN_LIME)

    snout_light = Asobi.ellipse(12.5, 6.0).colored(SKIN_LIGHT).opacity(0.52).rotate(-25.0)
                    .move(right: -63.5, down: -21.0)
    skull_shade = Asobi.ellipse(26.0, 8.2).colored(SKIN_SHADE).opacity(0.32).rotate(14.0)
                    .move(right: -68.5, down: 11.0)

    blink = Ease.periodic_pulse(t, 0.62, 0.045, 0.055)
    eye = render_sleepy_eye(-72.5, -14.2, blink, r: 6.2)

    blush = Asobi.ellipse(9.5, 5.4).colored(BLUSH).opacity(0.64).rotate(18.0)
              .move(right: -67.0, down: -5.6)

    smile = Geom.world_path(
      [[-54.8, -11.6], [-58.6, -9.6], [-62.0, -11.3]],
      smooth: true, closed: false
    ).outlined(INK, width: 1.9)

    nod_deg = 2.8 * rock_sin
    Studio.compose(head_silhouette, snout_light, skull_shade, blush, eye, smile)
      .move(right: 49.0, down: -11.0)
      .rotate(nod_deg)
      .move(right: -49.0, down: 11.0)
  end

  def render_turtle(t, parts, angle_deg, roll_x, rock_sin)
    wiggle_a = Math.sin(t * 2.0 * Ease::TAU - 0.6) * 9.0
    wiggle_b = Math.sin(t * 2.0 * Ease::TAU + 0.5) * 10.5
    wiggle_c = Math.sin(t * 4.0 * Ease::TAU - 0.3) * 6.5
    tail_wag = Math.sin(t * 2.0 * Ease::TAU - 0.9) * 11.0

    back_fl = parts[:back_flipper].rotate(-24.0 + wiggle_a).move(right: -31.0, down: 4.0)
    back_fr = parts[:back_flipper].rotate(28.0 - wiggle_b).move(right: 34.0, down: 5.0)
    tail = parts[:tail].rotate(tail_wag).move(right: 52.0, down: 11.5)

    front_fl = parts[:front_flipper].rotate(-18.0 + wiggle_b + wiggle_c).move(right: -20.5, down: 2.0)
    front_fr = parts[:front_flipper].rotate(24.0 - wiggle_a + wiggle_c).move(right: 25.0, down: 2.0)

    head = render_head(t, rock_sin)

    Studio.compose(back_fl, back_fr, tail, parts[:shell], parts[:belly], front_fl, front_fr, head)
      .rotate(angle_deg)
      .move(right: CENTER_X + roll_x, down: PIVOT_Y)
  end

  def build_static_parts
    {
      sky:           build_sky,
      meadow:        build_meadow,
      clouds:        { big: build_cloud(scale: 1.02), small: build_cloud(scale: 0.70) },
      headline:      build_headline_glyphs,
      shell:         build_shell,
      belly:         build_belly,
      front_flipper: build_flipper(width: 21.5, height: 31.0, shade: false),
      back_flipper:  build_flipper(width: 19.5, height: 28.0, shade: true),
      tail:          build_tail
    }
  end

  def render_frame(t, parts)
    phase = t * 2.0 * Ease::TAU
    rock_sin = Math.sin(phase)
    rock_cos = Math.cos(phase)
    angle_deg = MAX_ROCK_DEG * rock_sin
    roll_x = SHELL_RADIUS * Math.sin(angle_deg * Math::PI / 180.0)

    Studio.compose(
      parts[:sky],
      render_clouds(parts[:clouds], t),
      render_headline(parts[:headline], t),
      parts[:meadow],
      render_shadow(roll_x, rock_sin),
      render_motion_arcs(roll_x, rock_cos, rock_sin),
      render_turtle(t, parts, angle_deg, roll_x, rock_sin)
    )
  end
end

Studio.sketch(preset: :square, on: DaydreamTurtleEnjoy::SKY_BG, grain: false, seed: 2501) do |_stage|
  parts = DaydreamTurtleEnjoy.build_static_parts

  nothing.animate(every: DaydreamTurtleEnjoy::LOOP_DURATION) do |_picture, t|
    DaydreamTurtleEnjoy.render_frame(t, parts)
  end
end
