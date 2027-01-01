# frozen_string_literal: true

require_relative "../../series/mirage-basin/shared"

# 152 — Mirage Willow Moose (Mirage Divide companion sketch)
# Dawn across an unnamed snowy Colorado willow flat. A lone female moose (cow)
# stands calmly in a snow-rimmed creek while ripples glide INWARD toward her legs
# and bare winter willow stems sway lazily out of phase like underwater kelp.

MB = Series::MirageBasin

SEED         = 156_001
LOOP_SECONDS = MB::LOOP_SECONDS
TAU          = MB::TAU

SKY_COLORS = %w[#bcc2f5 #e8cfe6 #ffd6c4 #ffb898].freeze

SUN_RINGS = [
  { radius: 70.0, color: "#fff0d1", opacity: 0.14, wobble_amp: 1.9 },
  { radius: 48.0, color: "#ffebd0", opacity: 0.25, wobble_amp: 1.4 },
  { radius: 32.0, color: "#fff5dc", opacity: 0.42, wobble_amp: 1.0 }
].freeze

PALETTE = {
  far_ridge: "#b8afe8",
  far_crest: "#efe4ff",
  mid_ridge: "#cabcf4",
  mid_crest: "#fff0dc",
  snow_a: "#fff2d1",
  snow_b: "#c2efe0",
  creek_core: "#8ea8ff",
  creek_mint: "#aeead5",
  ripple: "#fff5dc",
  moose_ink: "#3f3569",
  moose_rim: "#ffd6c4",
  breath: "#fff5dc",
  willow_a: "#6e5aa8",
  willow_b: "#c96f6b",
  pine_far: "#8e84c7",
  pine_trunk: "#3f3569"
}.freeze

def build_sky_and_ridges(t, phase)
  sky = MB.sky_bands(SKY_COLORS, top_y: -184.0, bottom_y: 10.0, strips: 34)
  sun = MB.wobbly_sun(
    cx:         -84.0,
    cy:         -58.0,
    radius:     24.0,
    core_color: "#fff5dc",
    t:,
    ring_specs: SUN_RINGS,
    wobble_amp: 0.45,
    lobes:      5,
    steps:      72
  )

  far = MB.terrain_ribbon(base_y: -36.0, color: PALETTE[:far_ridge], phase:,
                          amp: 10.0, tilt: -12.0, crest_color: PALETTE[:far_crest], crest_width: 1.5)
  mid = MB.terrain_ribbon(base_y: -2.0, color: PALETTE[:mid_ridge], phase: -phase + 1.2,
                          amp: 8.5, tilt: 10.0, crest_color: PALETTE[:mid_crest], crest_width: 1.5)

  pines = [
    [-162.0, 12.0, 56.0, 20.0, 3.0, 0.2],
    [-136.0, 14.0, 42.0, 15.0, 2.2, 1.3],
    [138.0,  10.0, 46.0, 16.0, 2.5, 2.2],
    [164.0,  12.0, 62.0, 22.0, 3.3, 0.8]
  ].map do |px, py, ph, pw, amp, off|
    MB.swaying_pine(x: px, y: py, height: ph, width: pw, color: PALETTE[:pine_far],
                    trunk_color: PALETTE[:pine_trunk], sway: Math.sin(phase + off) * amp, tiers: 4)
  end.reduce(Asobi.nothing, :+)

  Studio.compose(sky, sun, far, mid, pines)
end

# Articulated tapered leg helper (subtle knee/hock joint tapering toward hoof).
def articulated_leg(spine, start_hw:, end_hw:, color:)
  pts = Studio::Geometry.tapered_ribbon(spine, start_hw:, end_hw:, caps: :both)
  Studio::Geometry.world_path(pts, smooth: false, closed: true).colored(color)
end

# Clean vector female moose (cow) silhouette: articulated tall legs, high shoulder hump,
# broad overhanging muzzle, softer rounded cow ears, zero antlers. Anchored at hooves.
def moose_cow(x:, y:, head_nod: 0.0, scale: 1.0)
  legs = [
    articulated_leg([[-25.0, -50.0], [-29.0, -25.0], [-27.0, 0.0]], start_hw: 5.2, end_hw: 2.3,
                                                                    color: PALETTE[:moose_ink]),
    articulated_leg([[-15.0, -48.0], [-17.5, -24.0], [-13.5, 0.0]], start_hw: 4.8, end_hw: 2.2,
                                                                    color: PALETTE[:moose_ink]),
    articulated_leg([[14.0, -54.0], [15.5, -26.0], [13.5, 0.0]], start_hw: 4.6, end_hw: 2.2,
                                                                 color: PALETTE[:moose_ink]),
    articulated_leg([[24.0, -52.0], [26.5, -25.0], [27.5, 0.0]], start_hw: 4.5, end_hw: 2.1,
                                                                 color: PALETTE[:moose_ink])
  ].reduce(Asobi.nothing, :+)

  # Deep barrel body rising to iconic tall moose shoulder hump
  body = Studio::Geometry.world_path([
    [-34.0, -52.0],
    [-32.0, -68.0],
    [-12.0, -76.0],
    [14.0,  -90.0], # high shoulder hump
    [30.0,  -84.0],
    [34.0,  -62.0],
    [22.0,  -46.0],
    [-18.0, -44.0]
  ], smooth: true, closed: true).colored(PALETTE[:moose_ink])

  # Subtle warm dawn rim along dorsal hump
  rim = Studio::Geometry.world_path([
    [-28.0, -68.0], [-8.0, -76.0], [14.0, -89.0], [28.0, -83.0]
  ], smooth: true, closed: false).outlined(PALETTE[:moose_rim], width: 2.0).opacity(0.75)

  # Neck, longer overhanging moose muzzle, dewlap bell, and softer rounded cow ears
  neck_head = Studio::Geometry.world_path([
    [22.0, -84.0],
    [39.0, -90.0 + head_nod],
    [58.0, -84.0 + head_nod],
    [62.0, -71.0 + head_nod], # broad overhanging nose
    [54.0, -66.0 + head_nod],
    [38.0, -70.0 + head_nod],
    [32.0, -57.0 + head_nod * 0.4], # dewlap bell
    [26.0, -64.0]
  ], smooth: true, closed: true).colored(PALETTE[:moose_ink])

  ears = ellipse(6.2, 13.0).colored(PALETTE[:moose_ink])
           .rotate(-24.0).move(right: 34.5, down: -94.0 + head_nod) +
         ellipse(5.8, 12.0).colored(PALETTE[:moose_ink])
           .rotate(-8.0).move(right: 40.5, down: -93.0 + head_nod)

  Studio.compose(legs, body, neck_head, ears, rim).scale(scale).move(right: x, down: y)
end

def willow_clump(x:, y:, sway:, color:, stems: 5, height: 74.0)
  Array.new(stems) do |idx|
    u = Float(idx) / (stems - 1) - 0.5
    h = height * (0.72 + Math.sin(idx * 1.9).abs * 0.36)
    bow = Math.sin(u * Math::PI) * 14.0
    pts = [
      [x + u * 6.0, y + 2.0],
      [x + u * 22.0 + bow * 0.6 + sway * 0.45, y - h * 0.55],
      [x + u * 34.0 + bow + sway, y - h]
    ]
    Studio::Geometry.world_path(pts, smooth: true, closed: false)
      .outlined(color, width: 2.0).opacity(0.86)
  end.reduce(Asobi.nothing, :+)
end

def build_creek_moose_and_willows(t, phase)
  # Wide snowbank framing a shallow curving creek
  back_snow = MB.terrain_ribbon(base_y: 42.0, color: PALETTE[:snow_a], phase: phase + 0.4,
                                amp: 6.5, tilt: -6.0, crest_color: "#ffffff", crest_width: 2.0)
  creek_top = ->(x) { 80.0 + Math.sin((Float(x) + 180.0) / 360.0 * TAU * 1.2 + phase) * 8.0 }
  creek_bot = ->(x) { 154.0 + Math.cos((Float(x) + 180.0) / 360.0 * TAU * 1.0 - phase) * 7.0 }
  creek = MB.contour_band(creek_top, creek_bot, color: PALETTE[:creek_core], opacity: 0.72)
  creek_glint = MB.contour_band(
    ->(x) { creek_top.call(x) + 4.0 },
    ->(x) { creek_top.call(x) + 14.0 },
    color:   PALETTE[:creek_mint],
    opacity: 0.56
  )

  # Offbeat twist: concentric water ripples contract INWARD toward the moose's ankles
  moose_x = 12.0
  moose_y = 122.0
  ripples = Array.new(4) do |idx|
    u = 1.0 - ((t * 2.0 + Float(idx) / 4.0) % 1.0) # 1 -> 0 contracts inward
    rx = 22.0 + u * 64.0
    ry = 5.0 + u * 13.0
    fade = Math.sin(u * Math::PI)
    ellipse(rx * 2.0, ry * 2.0)
      .outlined(PALETTE[:ripple], width: 1.5)
      .opacity(fade * 0.68)
      .move(right: moose_x, down: moose_y + 1.0)
  end.reduce(Asobi.nothing, :+)

  head_nod = Math.sin(phase) * 2.8
  moose = moose_cow(x: moose_x, y: moose_y, head_nod:, scale: 1.15)

  # Soft tinted breath-mist puff legible against the bright cream snowbank
  bu = (t * 1.0) % 1.0
  bx = moose_x + 76.0 + bu * 20.0
  by = moose_y - 84.0 + head_nod - Math.sin(bu * Math::PI) * 12.0
  breath = Studio::Geometry.pill(14.0 + bu * 12.0, 6.0 + bu * 4.5)
             .colored("#e8cfe6")
             .opacity(Math.sin(bu * Math::PI) * 0.68)
             .move(right: bx, down: by)

  # Foreground snow lip & bare kelp-swaying winter willow clumps
  fg_snow = MB.terrain_ribbon(base_y: 148.0, color: PALETTE[:snow_b], phase: -phase + 1.0,
                              amp: 6.5, tilt: 6.0, crest_color: PALETTE[:snow_a], crest_width: 2.1)

  w1 = willow_clump(x: -148.0, y: 158.0, sway: Math.sin(phase) * 11.0, color: PALETTE[:willow_a], height: 118.0)
  w2 = willow_clump(x: -102.0, y: 164.0, sway: Math.sin(phase + 1.5) * 9.0, color: PALETTE[:willow_b],
                    stems: 4, height: 84.0)
  w3 = willow_clump(x: 136.0,  y: 160.0, sway: Math.sin(phase + 2.4) * 10.5, color: PALETTE[:willow_a], height: 112.0)

  Studio.compose(back_snow, creek, creek_glint, ripples, moose, breath, fg_snow, w1, w2, w3)
end

Studio.sketch(
  preset:   :square,
  on:       SKY_COLORS.first,
  seed:     SEED,
  controls: false
) do |_stage|
  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    phase = t * TAU

    Studio.compose(
      build_sky_and_ridges(t, phase),
      build_creek_moose_and_willows(t, phase)
    )
  end
end
