# frozen_string_literal: true

require_relative "../../lib/studio"

# 15 — Spring Flower Dance
# Pure flat 2D lineless spring meadow loop: a steady full-green 3-tier branching
# tree sways gently under a smiling sun and softly hopping cloud while 8 symmetric
# smiling flowers alternate even/odd pop-ups (0–6s) and ripple into a happy bounce
# dance (6–12s) joined by 2 cutesy frogs (staggered effort-hops in Act 1, dance in
# Act 2) and 2 fluttering pastel butterflies.

module SpringFlowerDance
  SKY_SPRING = "#a0e4ff"
  HILL_SPRING = "#78cf63"
  HILL_SHADOW = "#62b850"
  BARK = "#82573c"
  SUN_COLOR = "#ffd84d"
  CLOUD_COLOR = "#ffffff"
  FACE_INK = "#4a3728"
  CHEEK = "#ff9bb0"
  STEM_GREEN = "#3f9b4c"
  STEM_LEAF = "#6ec965"

  SPRING_LEAVES = %w[#7ad656 #62c250 #92e26a].freeze
  FLOWER_COLORS = %w[#ff7092 #ffd166 #b388ff #ff9ebb #ff9f43 #56cfe1 #ff758f #c77dff].freeze

  FROG_SPECS = [
    { x: -38.0, y: 152.0, body: "#4cc97b", belly: "#d2f8be", phase: 0.0, dir: 1.0, hop_t0: 1.00 },
    { x: 38.0,  y: 156.0, body: "#38b89a", belly: "#ccf7df", phase: 1.1, dir: -1.0, hop_t0: 3.80 }
  ].freeze

  BUTTERFLY_SPECS = [
    { cx: -42.0, cy: 128.0, rx: 38.0, ry: 14.0, upper: "#ff9f68", lower: "#ffd166", phase: 0.0 },
    { cx: 44.0,  cy: 132.0, rx: 36.0, ry: 13.0, upper: "#c792ff", lower: "#ff9ebb", phase: 2.1 }
  ].freeze

  LOOP_DURATION = 12.0
  SWAY_CYCLES = 4.0
  SWAY_AMP = 2.4

  Ease = Studio::Ease
  Geom = Studio::Geometry

  # Tier 1: 5 primary limbs radiating from upper trunk (`[0, 14..30]`).
  PRIMARY_LIMBS = [
    { start: [-2.5, 28.0], mid: [-27.0, 12.0],  tip: [-58.0, -10.0], start_hw: 4.1, end_hw: 1.5, phase: 0.0 },
    { start: [-1.5, 18.0], mid: [-22.0, -20.0], tip: [-42.0, -68.0], start_hw: 3.9, end_hw: 1.4, phase: 0.8 },
    { start: [0.0, 16.0],  mid: [1.0, -32.0],   tip: [0.0, -88.0],   start_hw: 4.0, end_hw: 1.4, phase: 1.5 },
    { start: [1.5, 18.0],  mid: [24.0, -18.0],  tip: [46.0, -64.0],  start_hw: 3.9, end_hw: 1.4, phase: 2.2 },
    { start: [2.5, 30.0],  mid: [28.0, 14.0],   tip: [60.0, -8.0],   start_hw: 4.0, end_hw: 1.5, phase: 2.9 }
  ].freeze

  # Tier 2: 17 secondary twigs arranged openly across the crown.
  SECONDARY_TWIGS = [
    { parent: 0, frac: 0.42, cdx: -10.0, cdy: -10.0, dx: -22.0, dy: -26.0, hw0: 2.3, hw1: 0.9, phase: 0.3 },
    { parent: 0, frac: 0.65, cdx: -12.0, cdy: 3.0,   dx: -24.0, dy: 0.0,   hw0: 2.0, hw1: 0.8, phase: 0.9 },
    { parent: 0, frac: 0.78, cdx: -6.0,  cdy: -12.0, dx: -14.0, dy: -22.0, hw0: 1.8, hw1: 0.8, phase: 1.4 },
    { parent: 1, frac: 0.38, cdx: -14.0, cdy: -6.0,  dx: -28.0, dy: -16.0, hw0: 2.3, hw1: 0.9, phase: 1.1 },
    { parent: 1, frac: 0.56, cdx: 4.0,   cdy: -12.0, dx: 9.0,   dy: -24.0, hw0: 2.1, hw1: 0.8, phase: 1.7 },
    { parent: 1, frac: 0.76, cdx: -10.0, cdy: -10.0, dx: -20.0, dy: -22.0, hw0: 1.8, hw1: 0.8, phase: 2.0 },
    { parent: 1, frac: 0.84, cdx: 4.0,   cdy: -12.0, dx: 8.0,   dy: -22.0, hw0: 1.7, hw1: 0.8, phase: 2.4 },
    { parent: 2, frac: 0.36, cdx: -5.0,  cdy: -10.0, dx: -11.0, dy: -20.0, hw0: 2.1, hw1: 0.8, phase: 1.9 },
    { parent: 2, frac: 0.46, cdx: 5.0,   cdy: -10.0, dx: 11.0,  dy: -20.0, hw0: 2.1, hw1: 0.8, phase: 2.3 },
    { parent: 2, frac: 0.68, cdx: -9.0,  cdy: -11.0, dx: -16.0, dy: -22.0, hw0: 1.9, hw1: 0.8, phase: 2.7 },
    { parent: 2, frac: 0.73, cdx: 9.0,   cdy: -11.0, dx: 16.0,  dy: -22.0, hw0: 1.9, hw1: 0.8, phase: 3.1 },
    { parent: 2, frac: 0.88, cdx: -4.0,  cdy: -12.0, dx: -8.0,  dy: -20.0, hw0: 1.6, hw1: 0.8, phase: 3.5 },
    { parent: 3, frac: 0.40, cdx: 14.0,  cdy: -6.0,  dx: 27.0,  dy: -16.0, hw0: 2.3, hw1: 0.9, phase: 2.6 },
    { parent: 3, frac: 0.56, cdx: -4.0,  cdy: -12.0, dx: -8.0,  dy: -23.0, hw0: 2.0, hw1: 0.8, phase: 3.0 },
    { parent: 3, frac: 0.78, cdx: 10.0,  cdy: -10.0, dx: 20.0,  dy: -22.0, hw0: 1.8, hw1: 0.8, phase: 3.4 },
    { parent: 4, frac: 0.45, cdx: 10.0,  cdy: -12.0, dx: 22.0,  dy: -26.0, hw0: 2.2, hw1: 0.9, phase: 3.3 },
    { parent: 4, frac: 0.72, cdx: 10.0,  cdy: -8.0,  dx: 18.0,  dy: -18.0, hw0: 1.8, hw1: 0.8, phase: 3.8 }
  ].freeze

  # Tier 3: 5 delicate outer forklets evenly spread across crown sectors.
  TERTIARY_TWIGS = [
    { parent: 0,  frac: 0.58, cdx: -8.0, cdy: -6.0, dx: -14.0, dy: -13.0, hw0: 1.2, hw1: 0.65, phase: 0.6 },
    { parent: 3,  frac: 0.56, cdx: -6.0, cdy: -8.0, dx: -11.0, dy: -15.0, hw0: 1.2, hw1: 0.65, phase: 1.4 },
    { parent: 9,  frac: 0.56, cdx: -5.0, cdy: -7.0, dx: -9.0,  dy: -14.0, hw0: 1.2, hw1: 0.65, phase: 2.8 },
    { parent: 12, frac: 0.56, cdx: 6.0,  cdy: -7.0, dx: 12.0,  dy: -14.0, hw0: 1.2, hw1: 0.65, phase: 3.1 },
    { parent: 15, frac: 0.55, cdx: 6.0,  cdy: -7.0, dx: 11.0,  dy: -14.0, hw0: 1.2, hw1: 0.65, phase: 3.6 }
  ].freeze

  FLOWER_SPOTS = [
    { x: -94.0, stem_h: 21.0, ci: 0, phase: 0.0 },
    { x: -69.0, stem_h: 26.0, ci: 1, phase: 0.9 },
    { x: -45.0, stem_h: 20.0, ci: 2, phase: 1.8 },
    { x: -22.0, stem_h: 24.0, ci: 3, phase: 2.5 },
    { x: 22.0,  stem_h: 24.0, ci: 4, phase: 0.5 },
    { x: 45.0,  stem_h: 20.0, ci: 5, phase: 1.5 },
    { x: 69.0,  stem_h: 26.0, ci: 6, phase: 2.3 },
    { x: 94.0,  stem_h: 21.0, ci: 7, phase: 3.1 }
  ].freeze

  module_function

  def ground_y(x_pos)
    84.0 + 0.0011 * Float(x_pos) * Float(x_pos)
  end

  def generate_leaves(rng)
    leaves = []

    PRIMARY_LIMBS.each_index do |b_idx|
      [0.64, 0.80, 0.96, 1.0].each_with_index do |frac, j|
        leaves << build_leaf_spec(rng, :primary, b_idx, frac, j.even? ? -1.0 : 1.0, terminal: frac >= 0.99)
      end
    end

    SECONDARY_TWIGS.each_index do |t_idx|
      fracs = t_idx == 1 ? [0.25, 0.50, 0.78, 1.0] : [0.34, 0.56, 0.78, 1.0]
      fracs.each_with_index do |frac, j|
        side = (t_idx + j).even? ? -1.0 : 1.0
        leaves << build_leaf_spec(rng, :secondary, t_idx, frac, side, terminal: frac >= 0.99)
      end
    end

    TERTIARY_TWIGS.each_index do |k_idx|
      [0.45, 0.80, 1.0].each_with_index do |frac, j|
        side = (k_idx + j).even? ? 1.0 : -1.0
        leaves << build_leaf_spec(rng, :tertiary, k_idx, frac, side, terminal: frac >= 0.99)
      end
    end

    leaves
  end

  def build_leaf_spec(rng, tier, idx, frac, side, terminal: false)
    {
      tier:,
      idx:,
      frac:,
      angle_offset:  terminal ? rng.rand(-18.0..18.0) : side * rng.rand(32.0..62.0),
      length:        rng.rand(7.8..11.2),
      width:         rng.rand(4.4..6.0),
      ci:            rng.rand(0...SPRING_LEAVES.size),
      back:          rng.rand < 0.36,
      flutter_phase: rng.rand(0.0..Ease::TAU)
    }
  end

  def compute_skeleton(sway_phase)
    primary = PRIMARY_LIMBS.map do |spec|
      dx = Math.sin(sway_phase + spec[:phase]) * SWAY_AMP
      dy = Math.cos(sway_phase + spec[:phase]) * SWAY_AMP * 0.20
      mid = [spec[:mid][0] + dx * 0.42, spec[:mid][1] + dy * 0.42]
      tip = [spec[:tip][0] + dx, spec[:tip][1] + dy]
      spine = Geom.quad_bezier(spec[:start], mid, tip, steps: 10)
      { spine:, hw0: spec[:start_hw], hw1: spec[:end_hw] }
    end

    secondary = SECONDARY_TWIGS.map do |spec|
      anchor = Geom.sample_polyline(primary[spec[:parent]][:spine], spec[:frac])
      flex_x = Math.sin(sway_phase + spec[:phase]) * (SWAY_AMP * 0.55)
      flex_y = Math.cos(sway_phase + spec[:phase]) * (SWAY_AMP * 0.14)
      mid = [anchor[0] + spec[:cdx] + flex_x * 0.45, anchor[1] + spec[:cdy] + flex_y * 0.45]
      tip = [anchor[0] + spec[:dx] + flex_x, anchor[1] + spec[:dy] + flex_y]
      spine = Geom.quad_bezier(anchor, mid, tip, steps: 8)
      { spine:, hw0: spec[:hw0], hw1: spec[:hw1] }
    end

    tertiary = TERTIARY_TWIGS.map do |spec|
      anchor = Geom.sample_polyline(secondary[spec[:parent]][:spine], spec[:frac])
      flex_x = Math.sin(sway_phase + spec[:phase]) * (SWAY_AMP * 0.35)
      flex_y = Math.cos(sway_phase + spec[:phase]) * (SWAY_AMP * 0.10)
      mid = [anchor[0] + spec[:cdx] + flex_x * 0.5, anchor[1] + spec[:cdy] + flex_y * 0.5]
      tip = [anchor[0] + spec[:dx] + flex_x, anchor[1] + spec[:dy] + flex_y]
      spine = Geom.quad_bezier(anchor, mid, tip, steps: 6)
      { spine:, hw0: spec[:hw0], hw1: spec[:hw1] }
    end

    { primary:, secondary:, tertiary: }
  end

  def spine_point_and_angle(spine, frac)
    f = Float(frac).clamp(0.0, 1.0)
    pt = Geom.sample_polyline(spine, f)
    p0 = Geom.sample_polyline(spine, [f - 0.08, 0.0].max)
    p1 = Geom.sample_polyline(spine, [f + 0.08, 1.0].min)
    deg = Math.atan2(p1[0] - p0[0], -(p1[1] - p0[1])) * 180.0 / Math::PI
    [pt, deg]
  end

  def kawaii_face(cx, cy, scale: 1.0, eye_dx: 5.0, eye_y: -1.2, cheek_dx: 7.8, mouth_y: 2.0)
    eye_l = Asobi.circle(1.35 * scale).colored(FACE_INK).move(right: cx - eye_dx * scale, down: cy + eye_y * scale)
    eye_r = Asobi.circle(1.35 * scale).colored(FACE_INK).move(right: cx + eye_dx * scale, down: cy + eye_y * scale)
    cheek_l = Asobi.ellipse(4.0 * scale, 2.3 * scale).colored(CHEEK)
                .move(right: cx - cheek_dx * scale, down: cy + (mouth_y - 0.4) * scale)
    cheek_r = Asobi.ellipse(4.0 * scale, 2.3 * scale).colored(CHEEK)
                .move(right: cx + cheek_dx * scale, down: cy + (mouth_y - 0.4) * scale)
    mouth = Geom.world_path(
      [
        [cx - 2.3 * scale, cy + (mouth_y - 0.4) * scale],
        [cx, cy + (mouth_y + 1.4) * scale],
        [cx + 2.3 * scale, cy + (mouth_y - 0.4) * scale]
      ],
      smooth: true
    ).outlined(FACE_INK, width: 1.15 * scale)

    eye_l + eye_r + cheek_l + cheek_r + mouth
  end

  def render_sun(t)
    sx = -74.0
    sy = -134.0
    # 2/8 full turn (90 deg) over the 12s loop — exact 8-fold symmetry at t=0 / t=1.
    rot_rad = t * (2.0 / 8.0) * Ease::TAU

    rays = (0...8).map do |i|
      ang = (Float(i) / 8.0) * Ease::TAU + rot_rad
      rx = sx + Math.cos(ang) * 22.0
      ry = sy + Math.sin(ang) * 22.0
      Geom.pill(6.2, 2.4).colored(SUN_COLOR)
        .rotate(ang * 180.0 / Math::PI).move(right: rx, down: ry)
    end.sum(Asobi.nothing)

    disk = Asobi.circle(15.5).colored(SUN_COLOR).move(right: sx, down: sy)
    face = kawaii_face(sx, sy + 0.8, scale: 0.82)
    rays + disk + face
  end

  def render_cloud(t)
    pass_u = (t * 2.0) % 1.0
    # Soft billowing hops: 3 buoyant arcs per sky pass with a gentle forward surge and puffy pulse.
    surge = -Math.sin(pass_u * 3.0 * Ease::TAU) * 7.5
    cx = Ease.lerp(-172.0, 172.0, pass_u) + surge
    arch_t = Ease.smoothstep(Ease.remap(cx, -90.0, 45.0, 0.0, 1.0))
    hop_u = Math.sin(pass_u * 3.0 * Math::PI).abs
    hop_lift = (hop_u**0.75) * 12.0
    cy = Ease.lerp(-182.0, -124.0, arch_t) - hop_lift

    puff = 1.0 + (hop_u - 0.4) * 0.07
    tilt = Math.cos(pass_u * 3.0 * Ease::TAU) * 4.0

    body = Asobi.cloud(44.0 * puff).colored(CLOUD_COLOR).rotate(tilt).move(right: cx, down: cy)
    face = kawaii_face(cx, cy + 1.4, scale: 0.72 * puff, eye_dx: 5.5, cheek_dx: 8.6)
    body + face
  end

  def render_hill
    pts = (-150..150).step(15).map { |x| [Float(x), ground_y(x)] } +
          [[155.0, 250.0], [-155.0, 250.0]]
    Geom.world_path(pts, smooth: true, closed: true).colored(HILL_SPRING)
  end

  def render_trunk
    trunk_spine = Geom.quad_bezier([0.0, 96.0], [-2.0, 54.0], [0.0, 14.0], steps: 14)
    trunk_poly = Geom.tapered_ribbon(
      trunk_spine, start_hw: 8.4, end_hw: 5.0, root_hw: 13.5, root_span: 0.16
    )
    Geom.world_path(trunk_poly, smooth: true, closed: true).colored(BARK)
  end

  def render_branch_tiers(skeleton)
    all_branches = skeleton[:primary] + skeleton[:secondary] + skeleton[:tertiary]
    all_branches.map do |br|
      poly = Geom.tapered_ribbon(br[:spine], start_hw: br[:hw0], end_hw: br[:hw1])
      Geom.world_path(poly, smooth: true, closed: true).colored(BARK)
    end.sum(Asobi.nothing)
  end

  def render_leaf_layers(skeleton, leaves, sway_phase)
    back = []
    front = []

    leaves.each do |lf|
      branch = skeleton[lf[:tier]][lf[:idx]]
      pt, base_deg = spine_point_and_angle(branch[:spine], lf[:frac])
      flutter = Math.sin(sway_phase * 2.0 + lf[:flutter_phase]) * 4.5
      deg = base_deg + lf[:angle_offset] + flutter
      col = SPRING_LEAVES[lf[:ci] % SPRING_LEAVES.size]

      art = Asobi.petal(lf[:length], lf[:width]).colored(col)
              .rotate(deg).move(right: pt[0], down: pt[1])
      if lf[:back]
        back << art
      else
        front << art
      end
    end

    [back.sum(Asobi.nothing), front.sum(Asobi.nothing)]
  end

  # Smooth pop-up with :out_back overshoot, hold, then smooth tuck-down to 0.
  def pop_window_scale(sec, pop_start, pop_end, tuck_start, tuck_end)
    return 0.0 if sec <= pop_start || sec >= tuck_end
    return Ease.apply(:out_back, Ease.remap(sec, pop_start, pop_end, 0.0, 1.0)) if sec < pop_end
    return 1.0 if sec <= tuck_start

    1.0 - Ease.smoothstep(Ease.remap(sec, tuck_start, tuck_end, 0.0, 1.0))
  end

  # Two-act 12-second choreography:
  # - Act 1 (0–6s): even flowers (0,2,4,6) pop up & wave, then tuck as odd flowers (1,3,5) pop up & wave.
  # - Act 2 (6–12s): all 7 ripple up left-to-right, bounce-dance together, and tuck smoothly down.
  def flower_motion(idx, fl, sec, sway_phase)
    if sec < 6.0
      scale =
        if idx.even?
          pop_window_scale(sec, 0.05, 0.65, 2.45, 3.10)
        else
          pop_window_scale(sec, 2.80, 3.40, 5.20, 5.85)
        end
      wave = Ease.smoothstep(Ease.clamp(scale))
      sway_x = Math.sin(sway_phase * 1.5 + fl[:phase]) * 4.8 * wave
      { scale:, sway_x:, hop_y: 0.0, petal_spin: sway_x * 2.6 }
    else
      pop_start = 6.00 + idx * 0.12
      pop_end = pop_start + 0.55
      tuck_start = 10.95 + idx * 0.05
      tuck_end = tuck_start + 0.55
      scale = pop_window_scale(sec, pop_start, pop_end, tuck_start, tuck_end)

      wave = Ease.smoothstep(Ease.clamp(scale))
      dance_in = Ease.smoothstep(Ease.remap(sec, pop_end - 0.10, pop_end + 0.35, 0.0, 1.0))
      dance_out = Ease.smoothstep(Ease.remap(sec, 10.65, 11.05, 1.0, 0.0))
      dance_env = dance_in * dance_out

      dance_phase = (sec - 7.0) * 1.45 * Ease::TAU
      sway_x = Math.sin(dance_phase + idx * 0.28) * 6.2 * dance_env +
               Math.sin(sway_phase * 1.2 + fl[:phase]) * 2.0 * wave
      hop_y = Math.sin(dance_phase + idx * 0.28).abs * 3.8 * dance_env
      petal_spin = sway_x * 3.4 + Math.sin(dance_phase * 2.0 + idx * 0.4) * 10.0 * dance_env

      { scale:, sway_x:, hop_y:, petal_spin: }
    end
  end

  def render_flowers(sec, sway_phase)
    FLOWER_SPOTS.each_with_index.map do |fl, idx|
      motion = flower_motion(idx, fl, sec, sway_phase)
      sc = motion[:scale]
      next Asobi.nothing if sc <= 0.04

      bx = fl[:x]
      by = ground_y(bx) + 4.0
      sway_x = motion[:sway_x]
      hop_y = motion[:hop_y]
      top_x = bx + sway_x
      top_y = by - fl[:stem_h] * sc - hop_y

      stem = Geom.world_path([[bx, by], [bx + sway_x * 0.4, (by + top_y) / 2.0], [top_x, top_y]], smooth: true)
               .outlined(STEM_GREEN, width: 2.0)

      leaf_l = Asobi.ellipse(6.5 * sc, 3.4 * sc).colored(STEM_LEAF)
                 .rotate(-30 + sway_x * 1.2)
                 .move(right: bx - 3.4 * sc + sway_x * 0.3, down: by - 8.0 * sc - hop_y * 0.35)
      leaf_r = Asobi.ellipse(6.5 * sc, 3.4 * sc).colored(STEM_LEAF)
                 .rotate(30 + sway_x * 1.2)
                 .move(right: bx + 3.4 * sc + sway_x * 0.3, down: by - 10.0 * sc - hop_y * 0.45)

      col = FLOWER_COLORS[fl[:ci] % FLOWER_COLORS.size]
      petals = (0...5).map do |p_idx|
        ang = (Float(p_idx) / 5.0) * 360.0 + motion[:petal_spin]
        Asobi.petal(7.2 * sc, 5.6 * sc).colored(col)
          .rotate(ang).move(right: top_x, down: top_y)
      end.sum(Asobi.nothing)

      center = Asobi.circle(4.4 * sc).colored(SUN_COLOR).move(right: top_x, down: top_y)
      face = kawaii_face(top_x, top_y, scale: 0.35 * sc, eye_dx: 3.4, cheek_dx: 5.4, mouth_y: 1.8)

      stem + leaf_l + leaf_r + petals + center + face
    end.sum(Asobi.nothing)
  end

  # Staggered Act 1 single effort-hop (1.40s window): deep squash wind-up with
  # squeezed > < eyes & tiny tremble -> big 20px leap with proud ^ ^ eyes -> soft settle.
  def frog_effort_hop(spec, sec)
    dur = 1.40
    u = (sec - spec[:hop_t0]) / dur
    if u <= 0.0 || u >= 1.0
      return { leap: 0.0, sx_d: 0.0, sy_d: 0.0, dx: 0.0, arm_lift: 0.0, arm_rot: 0.0, face: :normal }
    end

    if u < 0.42
      strain = Ease.smoothstep(u / 0.42)
      tremble = Math.sin(u * 42.0) * 1.15 * strain
      face = strain > 0.22 ? :effort : :normal
      {
        leap: 0.0, sx_d: 0.22 * strain, sy_d: -0.24 * strain, dx: tremble,
        arm_lift: -1.5 * strain, arm_rot: -14.0 * strain, face:
      }
    elsif u < 0.84
      arc = Math.sin(((u - 0.42) / 0.42) * Math::PI)
      {
        leap: (arc**0.85) * 20.0, sx_d: -0.15 * arc, sy_d: 0.20 * arc, dx: 0.0,
        arm_lift: 6.5 * arc, arm_rot: 34.0 * arc, face: :joy
      }
    else
      land_u = (u - 0.84) / 0.16
      cush = Math.sin(land_u * Math::PI)
      face = land_u < 0.55 ? :joy : :normal
      { leap: 0.0, sx_d: 0.14 * cush, sy_d: -0.14 * cush, dx: 0.0, arm_lift: 0.0, arm_rot: 0.0, face: }
    end
  end

  # Frogs do a staggered single effort-hop in Act 1 (0–6s), then burst into
  # synchronized happy leaps and arm waves in Act 2 (6–12s).
  def frog_motion(idx, spec, sec, sway_phase)
    dance_in = Ease.smoothstep(Ease.remap(sec, 6.20, 6.85, 0.0, 1.0))
    dance_out = Ease.smoothstep(Ease.remap(sec, 10.95, 11.55, 1.0, 0.0))
    dance_env = dance_in * dance_out

    effort = frog_effort_hop(spec, sec)
    breathe = Math.sin(sway_phase + spec[:phase]) * 0.045
    dance_phase = (sec - 7.0) * 1.45 * Ease::TAU
    hop_wave = Math.sin(dance_phase + idx * 0.95).abs

    leap_y = effort[:leap] + (hop_wave**0.8) * 14.5 * dance_env
    shift_x = effort[:dx] + Math.sin(dance_phase * 0.5 + spec[:phase]) * 6.5 * dance_env
    sx = 1.0 + breathe + effort[:sx_d] - (hop_wave - 0.35) * 0.14 * dance_env
    sy = 1.0 - breathe + effort[:sy_d] + (hop_wave - 0.35) * 0.16 * dance_env
    arm_wave = Math.sin(dance_phase * 2.0 + spec[:phase]) * 22.0 * dance_env
    arm_lift = effort[:arm_lift] + dance_env * 5.0
    arm_rot = effort[:arm_rot] + dance_env * 28.0
    face = effort[:face]

    { leap_y:, shift_x:, sx:, sy:, dance_env:, arm_wave:, arm_lift:, arm_rot:, face: }
  end

  def frog_eyes(fx, eye_y, eye_dx, pupil_dx, face)
    case face
    when :effort
      # Squeezed > < eyes showing determined hopping effort.
      left = Geom.world_path(
        [[fx - eye_dx - 2.3, eye_y - 1.8], [fx - eye_dx + 1.5, eye_y], [fx - eye_dx - 2.3, eye_y + 1.8]]
      ).outlined(FACE_INK, width: 1.35)
      right = Geom.world_path(
        [[fx + eye_dx + 2.3, eye_y - 1.8], [fx + eye_dx - 1.5, eye_y], [fx + eye_dx + 2.3, eye_y + 1.8]]
      ).outlined(FACE_INK, width: 1.35)
      left + right
    when :joy
      # Proud happy ^ ^ arcs at the peak of the effort-hop.
      left = Geom.world_path(
        [[fx - eye_dx - 2.2, eye_y + 0.8], [fx - eye_dx, eye_y - 1.6], [fx - eye_dx + 2.2, eye_y + 0.8]],
        smooth: true
      ).outlined(FACE_INK, width: 1.35)
      right = Geom.world_path(
        [[fx + eye_dx - 2.2, eye_y + 0.8], [fx + eye_dx, eye_y - 1.6], [fx + eye_dx + 2.2, eye_y + 0.8]],
        smooth: true
      ).outlined(FACE_INK, width: 1.35)
      left + right
    else
      Asobi.circle(1.9).colored(FACE_INK).move(right: fx - eye_dx + pupil_dx, down: eye_y) +
        Asobi.circle(1.9).colored(FACE_INK).move(right: fx + eye_dx + pupil_dx, down: eye_y)
    end
  end

  def frog_mouth(fx, fy, sx, sy, dance_env, face)
    case face
    when :effort
      # Tight concentrated "w" / grimace while straining to jump.
      Geom.world_path(
        [
          [fx - 3.2 * sx, fy - 0.2 * sy],
          [fx - 1.4 * sx, fy - 1.2 * sy],
          [fx, fy + 0.4 * sy],
          [fx + 1.4 * sx, fy - 1.2 * sy],
          [fx + 3.2 * sx, fy - 0.2 * sy]
        ],
        smooth: true
      ).outlined(FACE_INK, width: 1.25)
    when :joy
      # Big proud open smile mid-leap.
      Geom.world_path(
        [
          [fx - 5.0 * sx, fy - 1.4 * sy],
          [fx, fy + 3.0 * sy],
          [fx + 5.0 * sx, fy - 1.4 * sy]
        ],
        smooth: true
      ).outlined(FACE_INK, width: 1.3)
    else
      Geom.world_path(
        [
          [fx - 4.4 * sx, fy - 1.2 * sy],
          [fx, fy + (1.6 + dance_env * 1.2) * sy],
          [fx + 4.4 * sx, fy - 1.2 * sy]
        ],
        smooth: true
      ).outlined(FACE_INK, width: 1.25)
    end
  end

  def render_frog(idx, spec, sec, sway_phase)
    m = frog_motion(idx, spec, sec, sway_phase)
    fx = spec[:x] + m[:shift_x]
    fy = spec[:y] - m[:leap_y]
    sx = m[:sx]
    sy = m[:sy]

    shadow_scale = 1.0 - (m[:leap_y] / 46.0)
    shadow = Asobi.ellipse(26.0 * shadow_scale, 6.5 * shadow_scale).colored(HILL_SHADOW)
               .move(right: fx, down: spec[:y] + 10.0)

    foot_l = Asobi.ellipse(8.5 * sx, 4.4 * sy).colored(spec[:body])
               .rotate(-14).move(right: fx - 10.5 * sx, down: fy + 8.5 * sy)
    foot_r = Asobi.ellipse(8.5 * sx, 4.4 * sy).colored(spec[:body])
               .rotate(14).move(right: fx + 10.5 * sx, down: fy + 8.5 * sy)

    arm_l = Geom.pill(7.8, 3.6).colored(spec[:body])
              .rotate(-35 - m[:arm_rot] + m[:arm_wave])
              .move(right: fx - 13.5 * sx, down: fy + 1.5 - m[:arm_lift])
    arm_r = Geom.pill(7.8, 3.6).colored(spec[:body])
              .rotate(35 + m[:arm_rot] - m[:arm_wave])
              .move(right: fx + 13.5 * sx, down: fy + 1.5 - m[:arm_lift])

    body = Asobi.ellipse(27.0 * sx, 20.5 * sy).colored(spec[:body]).move(right: fx, down: fy)
    belly = Asobi.ellipse(16.5 * sx, 11.5 * sy).colored(spec[:belly]).move(right: fx, down: fy + 3.2 * sy)

    eye_y = fy - 9.2 * sy
    eye_dx = 7.4 * sx
    eye_bumps = Asobi.circle(5.5).colored(spec[:body]).move(right: fx - eye_dx, down: eye_y) +
                Asobi.circle(5.5).colored(spec[:body]).move(right: fx + eye_dx, down: eye_y)
    sclera = Asobi.circle(3.7).colored(CLOUD_COLOR).move(right: fx - eye_dx, down: eye_y) +
             Asobi.circle(3.7).colored(CLOUD_COLOR).move(right: fx + eye_dx, down: eye_y)
    eyes = frog_eyes(fx, eye_y, eye_dx, spec[:dir] * 0.6, m[:face])

    cheek_boost = m[:face] == :effort ? 1.25 : 1.0
    cheeks = Asobi.ellipse(4.2 * cheek_boost, 2.4 * cheek_boost).colored(CHEEK)
               .move(right: fx - 8.2 * sx, down: fy - 0.5 * sy) +
             Asobi.ellipse(4.2 * cheek_boost, 2.4 * cheek_boost).colored(CHEEK)
               .move(right: fx + 8.2 * sx, down: fy - 0.5 * sy)
    smile = frog_mouth(fx, fy, sx, sy, m[:dance_env], m[:face])

    shadow + foot_l + foot_r + arm_l + arm_r + body + belly + eye_bumps + sclera + eyes + cheeks + smile
  end

  def render_frogs(sec, sway_phase)
    FROG_SPECS.each_with_index.map do |spec, idx|
      render_frog(idx, spec, sec, sway_phase)
    end.sum(Asobi.nothing)
  end

  def render_butterflies(t, sec)
    dance_in = Ease.smoothstep(Ease.remap(sec, 6.10, 6.80, 0.0, 1.0))
    dance_out = Ease.smoothstep(Ease.remap(sec, 10.90, 11.60, 1.0, 0.0))
    boost = 1.0 + 0.55 * dance_in * dance_out

    BUTTERFLY_SPECS.map do |bf|
      ang_x = t * 2.0 * Ease::TAU + bf[:phase]
      ang_y = t * 4.0 * Ease::TAU + bf[:phase] * 1.3
      bx = bf[:cx] + Math.sin(ang_x) * bf[:rx]
      by = bf[:cy] + Math.sin(ang_y) * bf[:ry] * boost

      vx = Math.cos(ang_x) * bf[:rx]
      tilt = Ease.clamp(vx / 38.0, -1.0, 1.0) * 18.0
      flap = 0.34 + 0.66 * Math.sin(t * 24.0 * Ease::TAU + bf[:phase]).abs

      wing_ul = Asobi.ellipse(6.2 * flap, 4.4).colored(bf[:upper])
                  .rotate(-24 + tilt).move(right: bx - 3.6 * flap, down: by - 2.0)
      wing_ur = Asobi.ellipse(6.2 * flap, 4.4).colored(bf[:upper])
                  .rotate(24 + tilt).move(right: bx + 3.6 * flap, down: by - 2.0)
      wing_ll = Asobi.ellipse(4.4 * flap, 3.2).colored(bf[:lower])
                  .rotate(18 + tilt).move(right: bx - 2.8 * flap, down: by + 2.0)
      wing_lr = Asobi.ellipse(4.4 * flap, 3.2).colored(bf[:lower])
                  .rotate(-18 + tilt).move(right: bx + 2.8 * flap, down: by + 2.0)
      body = Geom.pill(1.8, 5.4).colored(FACE_INK).rotate(tilt).move(right: bx, down: by)

      wing_ll + wing_lr + wing_ul + wing_ur + body
    end.sum(Asobi.nothing)
  end
end

Studio.sketch(preset: :reel, on: SpringFlowerDance::SKY_SPRING, grain: false, seed: 1501) do |stage|
  canopy_leaves = SpringFlowerDance.generate_leaves(stage.rng(:spring_canopy))
  hill = SpringFlowerDance.render_hill
  trunk = SpringFlowerDance.render_trunk
  stage_clip = Asobi.rect(stage.width, stage.height)

  nothing.animate(every: SpringFlowerDance::LOOP_DURATION) do |_picture, t|
    sec = t * SpringFlowerDance::LOOP_DURATION
    sway_phase = t * SpringFlowerDance::SWAY_CYCLES * SpringFlowerDance::Ease::TAU
    skeleton = SpringFlowerDance.compute_skeleton(sway_phase)
    back_leaves, front_leaves = SpringFlowerDance.render_leaf_layers(skeleton, canopy_leaves, sway_phase)

    Studio.compose(
      SpringFlowerDance.render_cloud(t),
      SpringFlowerDance.render_sun(t),
      hill,
      back_leaves,
      trunk,
      SpringFlowerDance.render_branch_tiers(skeleton),
      front_leaves,
      SpringFlowerDance.render_flowers(sec, sway_phase),
      SpringFlowerDance.render_frogs(sec, sway_phase),
      SpringFlowerDance.render_butterflies(t, sec)
    ).clipped_by(stage_clip)
  end
end
