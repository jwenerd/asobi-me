# frozen_string_literal: true

require_relative "../../series/mirage-basin/shared"

# 150 — Mirage Kebler Aspens (Mirage Divide companion sketch)
# Rhythmic white-barked aspen trunks rising out of golden-dusk pastel snowdrifts.
# Surreal twists: trunks sway lazily out of phase like underwater reeds while
# golden autumn leaves hover and drift slowly UPWARD in harmonic arcs.

MB = Series::MirageBasin

SEED         = 153_002
LOOP_SECONDS = MB::LOOP_SECONDS
TAU          = MB::TAU

SKY_COLORS = %w[#6f5ca8 #cabcf4 #ffd6c4 #ffb898].freeze

PALETTE = {
  far_ridge: "#8f7ec4",
  far_crest: "#ffe8dc",
  drift_a: "#cabcf4",
  drift_b: "#aeead5",
  drift_c: "#fff2d1",
  drift_d: "#6f5ca8",
  bark_far: "#d8ccf5",
  bark_lit: "#fff4d4",
  bark_shade: "#efe4ff",
  knot: "#3f3569",
  leaf_gold: "#ffd166",
  leaf_apricot: "#ff9157",
  leaf_tanger: "#ff7426",
  shadow: "#493f8a"
}.freeze

def build_sky_and_ridge(phase)
  sky = MB.sky_bands(SKY_COLORS, top_y: -184.0, bottom_y: 48.0, strips: 30)
  far_fn = lambda do |x|
    MB.wave_y(x, base_y: 10.0, phase: phase + 0.5, amp: 11.0, freq: 1.0, tilt: -8.0,
                 secondary_amp: 4.0, secondary_freq: 2.0, secondary_phase: -phase)
  end
  far = MB.terrain_ribbon(base_y: 10.0, color: PALETTE[:far_ridge], y_fn: far_fn,
                          crest_color: PALETTE[:far_crest], crest_width: 1.5)
  Studio.compose(sky, far)
end

# Curved tapered white-bark aspen trunk with eye-knot dashes and soft golden leaf crown.
def aspen_trunk(x:, base_y:, top_y:, width:, bark_color:, sway:, knots: 5, leaves: true)
  steps = 8
  spine = Array.new(steps + 1) do |idx|
    u = Float(idx) / steps
    [Float(x) + sway * (u * u), Float(base_y) + (Float(top_y) - Float(base_y)) * u]
  end

  poly = Studio::Geometry.tapered_ribbon(spine, start_hw: width * 0.55, end_hw: width * 0.24, caps: :end)
  trunk = Studio::Geometry.world_path(poly, smooth: false, closed: true).colored(bark_color)

  knot_marks = Array.new(knots) do |idx|
    jitter = Math.sin(x * 0.37 + idx * 2.9) * 0.06
    u = Studio::Ease.clamp(0.14 + Float(idx) / knots * 0.68 + jitter, 0.08, 0.88)
    px = Float(x) + sway * (u * u)
    py = Float(base_y) + (Float(top_y) - Float(base_y)) * u
    kw = width * (0.42 + ((idx + x.to_i) % 3) * 0.16)
    off_x = (idx.even? ? -1.0 : 1.0) * width * 0.14
    Studio::Geometry.world_path([[px + off_x - kw * 0.5, py], [px + off_x + kw * 0.5, py]],
                                smooth: false, closed: false)
      .outlined(PALETTE[:knot], width: 1.25).opacity(0.68)
  end.reduce(Asobi.nothing, :+)

  # Soft organic horizontal leaf-cluster puffs (avoids balloon/lollipop circles)
  crown = if leaves
            tx = Float(x) + sway
            ty = Float(top_y) + 20.0
            [
              ellipse(width * 8.2, width * 3.4).colored(PALETTE[:leaf_gold]).opacity(0.50)
                .rotate(-8.0).move(right: tx - width * 1.4, down: ty + 14.0),
              ellipse(width * 7.2, width * 3.0).colored(PALETTE[:leaf_apricot]).opacity(0.52)
                .rotate(10.0).move(right: tx + width * 1.8, down: ty + 2.0),
              ellipse(width * 6.0, width * 2.6).colored(PALETTE[:leaf_gold]).opacity(0.54)
                .rotate(-5.0).move(right: tx - width * 0.2, down: ty - 8.0),
              ellipse(width * 4.4, width * 2.0).colored(PALETTE[:leaf_tanger]).opacity(0.46)
                .rotate(6.0).move(right: tx + width * 0.6, down: ty + 8.0)
            ].reduce(Asobi.nothing, :+)
          else
            Asobi.nothing
          end

  Studio.compose(trunk, knot_marks, crown)
end

def build_grove_and_drifts(t, phase)
  # Back-plane muted lavender aspens flexing out of phase
  far_specs = [
    [-156.0, 74.0, -172.0, 4.2, 0.2],
    [-118.0, 78.0, -176.0, 3.8, 1.3],
    [-68.0,  70.0, -168.0, 4.0, 2.4],
    [-14.0,  76.0, -174.0, 3.6, 3.6],
    [42.0,   72.0, -170.0, 4.1, 4.7],
    [98.0,   76.0, -176.0, 3.9, 5.5],
    [146.0,  72.0, -168.0, 4.3, 0.9]
  ]
  far_trunks = far_specs.map do |tx, by, ty, tw, off|
    aspen_trunk(x: tx, base_y: by, top_y: ty, width: tw, bark_color: PALETTE[:bark_far],
                sway: Math.sin(phase + off) * 7.5, knots: 3, leaves: true)
  end.reduce(Asobi.nothing, :+)

  drift_a = MB.terrain_ribbon(
    base_y: 66.0, color: PALETTE[:drift_a], phase: -phase + 0.5, amp: 8.0, tilt: 8.0,
    crest_color: PALETTE[:bark_lit], crest_width: 1.8
  )
  drift_b = MB.terrain_ribbon(
    base_y: 108.0, color: PALETTE[:drift_b], phase: phase + 1.2, amp: 9.0, tilt: -10.0,
    crest_color: "#ffffff", crest_width: 1.9
  )

  # Midground & foreground white-barked hero aspens
  hero_specs = [
    [-168.0, 178.0, -188.0, 11.5, PALETTE[:bark_lit],   11.0, 0.0, 6],
    [-108.0, 152.0, -186.0, 8.2,  PALETTE[:bark_shade], 9.0,  1.5, 5],
    [-46.0,  168.0, -188.0, 9.6,  PALETTE[:bark_lit],   10.5, 2.8, 6],
    [22.0,   146.0, -184.0, 7.6,  PALETTE[:bark_shade], 8.5,  3.9, 5],
    [84.0,   172.0, -188.0, 10.2, PALETTE[:bark_lit],   10.0, 5.1, 6],
    [152.0,  160.0, -188.0, 9.0,  PALETTE[:bark_shade], 9.2,  0.7, 5]
  ]
  hero_trunks = hero_specs.map do |tx, by, ty, tw, col, amp, off, knots|
    aspen_trunk(x: tx, base_y: by, top_y: ty, width: tw, bark_color: col,
                sway: Math.sin(phase + off) * amp, knots:, leaves: false)
  end.reduce(Asobi.nothing, :+)

  drift_c = MB.terrain_ribbon(
    base_y: 152.0, color: PALETTE[:drift_c], phase: -phase + 1.8, amp: 7.5, tilt: 6.0,
    crest_color: "#ffffff", crest_width: 2.0
  )

  # Resting fallen amber/gold leaves on the snowdrifts
  rng = ::Random.new(SEED)
  resting = Array.new(20) do |idx|
    lx = rng.rand(-168.0..168.0)
    ly = rng.rand(132.0..176.0)
    col = case idx % 3
          when 0 then PALETTE[:leaf_gold]
          when 1 then PALETTE[:leaf_apricot]
          else PALETTE[:leaf_tanger]
          end
    ellipse(rng.rand(3.8..6.0), rng.rand(1.8..2.8)).colored(col)
      .rotate(rng.rand(-24.0..24.0)).move(right: lx, down: ly)
  end.reduce(Asobi.nothing, :+)

  # Offbeat twist: 16 golden leaves drifting lazily UPWARD in seamless harmonic arcs
  rising = Array.new(16) do |idx|
    u = (t + Float(idx) / 16.0) % 1.0
    base_x = rng.rand(-156.0..156.0)
    lx = base_x + Math.sin(u * TAU * 1.0 + idx * 1.1) * 16.0
    ly = 166.0 - u * 340.0
    fade = Math.sin(u * Math::PI)
    col = if ly > 110.0
            PALETTE[:leaf_tanger]
          else
            idx.even? ? PALETTE[:leaf_gold] : PALETTE[:leaf_apricot]
          end
    ellipse(5.8, 3.2).colored(col)
      .opacity(0.32 + fade * 0.65)
      .rotate(Math.sin(phase + idx) * 35.0)
      .move(right: lx, down: ly)
  end.reduce(Asobi.nothing, :+)

  Studio.compose(far_trunks, drift_a, drift_b, hero_trunks, drift_c, resting, rising)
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
      build_sky_and_ridge(phase),
      build_grove_and_drifts(t, phase)
    )
  end
end
