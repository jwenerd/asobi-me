# frozen_string_literal: true

module FourSeasonsTree
  # Shared pure-flat 2D storybook world geometry, 3-tier branching skeleton,
  # individual almond leaves, seasonal palettes, and kawaii characters for
  # `02-four-seasons-tree`. Kept outside `scenes/` so `Kernel.load` order is safe.
  module World
    SKY_SUMMER = "#9ad8ff"
    SKY_AUTUMN = "#fcd9b6"
    SKY_LEAF_FALL = "#dcd1e0"
    SKY_WINTER = "#cbe1f2"
    SKY_THAW = "#b6e4f8"
    SKY_SPRING = "#a0e4ff"

    HILL_SUMMER = "#72c464"
    HILL_AUTUMN = "#9fb053"
    HILL_LATE = "#ada36b"
    HILL_SPRING = "#78cf63"

    SNOW_HILL = "#f4f9fd"
    SNOW_BRANCH = "#ffffff"
    PUDDLE_BLUE = "#8bd3ee"

    BARK = "#82573c"
    SUN_COLOR = "#ffd84d"
    CLOUD_COLOR = "#ffffff"
    FACE_INK = "#4a3728"
    CHEEK = "#ff9bb0"

    BUNNY_FUR = "#fffaf2"
    BUNNY_PINK = "#ffb6c8"
    WHITE = "#ffffff"

    SUMMER_LEAVES = %w[#4ea854 #61bc5f #3e9348].freeze
    AUTUMN_LEAVES = %w[#e66242 #f29132 #f4bd46].freeze
    SPRING_LEAVES = %w[#7ad656 #62c250 #92e26a].freeze
    FLOWER_COLORS = %w[#ff7092 #ffd166 #b388ff #ff9ebb #ff9f43 #56cfe1 #ff758f].freeze

    MEGA_SWAY_CYCLES = 14.0
    Ease = Studio::Ease
    Color = Studio::Color
    Geom = Studio::Geometry

    # Tier 1: 5 primary limbs radiating from upper trunk (`[0, 14..30]`).
    PRIMARY_LIMBS = [
      { start: [-2.5, 28.0], mid: [-27.0, 12.0],  tip: [-58.0, -10.0], start_hw: 4.1, end_hw: 1.5, phase: 0.0 },
      { start: [-1.5, 18.0], mid: [-22.0, -20.0], tip: [-42.0, -68.0], start_hw: 3.9, end_hw: 1.4, phase: 0.8 },
      { start: [0.0, 16.0],  mid: [1.0, -32.0],   tip: [0.0, -88.0],   start_hw: 4.0, end_hw: 1.4, phase: 1.5 },
      { start: [1.5, 18.0],  mid: [24.0, -18.0],  tip: [46.0, -64.0],  start_hw: 3.9, end_hw: 1.4, phase: 2.2 },
      { start: [2.5, 30.0],  mid: [28.0, 14.0],   tip: [60.0, -8.0],   start_hw: 4.0, end_hw: 1.5, phase: 2.9 }
    ].freeze

    # Tier 2: 17 secondary twigs arranged openly so no twig fuses into an adjacent limb.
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
      { x: -92.0, stem_h: 21.0, ci: 0, phase: 0.0, delay: 0.00 },
      { x: -67.0, stem_h: 26.0, ci: 1, phase: 0.9, delay: 0.09 },
      { x: -42.0, stem_h: 19.0, ci: 2, phase: 1.8, delay: 0.16 },
      { x: -20.0, stem_h: 23.0, ci: 3, phase: 2.5, delay: 0.24 },
      { x: 30.0,  stem_h: 25.0, ci: 4, phase: 0.5, delay: 0.08 },
      { x: 54.0,  stem_h: 20.0, ci: 5, phase: 1.5, delay: 0.15 },
      { x: 74.0,  stem_h: 23.0, ci: 6, phase: 2.3, delay: 0.22 }
    ].freeze

    module_function

    def ground_y(x_pos)
      84.0 + 0.0011 * Float(x_pos) * Float(x_pos)
    end

    def default_state
      {
        sky:           SKY_SUMMER,
        hill:          HILL_SUMMER,
        sun_scale:     1.0,
        sun_y_offset:  0.0,
        sun_mood:      0.0,
        cloud_color:   CLOUD_COLOR,
        cloud_mood:    0.0,
        sway_amp:      2.5,
        sway_phase:    0.0,
        leaf_colors:   SUMMER_LEAVES,
        leaf_scale:    1.0,
        snow_ground:   0.0,
        snow_branch:   0.0,
        snowman_scale: 0.0,
        snowman_melt:  0.0,
        flower_scale:  0.0,
        flower_wave:   0.0
      }
    end

    def blend_palette(pal_a, pal_b, mix)
      return pal_a if mix <= 0.001
      return pal_b if mix >= 0.999

      pal_a.each_with_index.map do |col_a, idx|
        Color.lerp(col_a, pal_b[idx % pal_b.size], mix, space: :oklab)
      end
    end

    def interpolate_state(state_a, state_b, u)
      e = Ease.apply(:in_out_cubic, u)
      phase_a = state_a[:sway_phase]
      phase_b = state_b[:sway_phase]
      phase_b += MEGA_SWAY_CYCLES * Ease::TAU if phase_b < phase_a
      {
        sky:           Color.lerp(state_a[:sky], state_b[:sky], e, space: :oklab),
        hill:          Color.lerp(state_a[:hill], state_b[:hill], e, space: :oklab),
        sun_scale:     Ease.lerp(state_a[:sun_scale], state_b[:sun_scale], e),
        sun_y_offset:  Ease.lerp(state_a[:sun_y_offset], state_b[:sun_y_offset], e),
        sun_mood:      Ease.lerp(state_a[:sun_mood], state_b[:sun_mood], e),
        cloud_color:   Color.lerp(state_a[:cloud_color], state_b[:cloud_color], e, space: :oklab),
        cloud_mood:    Ease.lerp(state_a[:cloud_mood], state_b[:cloud_mood], e),
        sway_amp:      Ease.lerp(state_a[:sway_amp], state_b[:sway_amp], e),
        sway_phase:    Ease.lerp(phase_a, phase_b, u),
        leaf_colors:   blend_palette(state_a[:leaf_colors], state_b[:leaf_colors], e),
        leaf_scale:    Ease.lerp(state_a[:leaf_scale], state_b[:leaf_scale], e),
        snow_ground:   Ease.lerp(state_a[:snow_ground], state_b[:snow_ground], e),
        snow_branch:   Ease.lerp(state_a[:snow_branch], state_b[:snow_branch], e),
        snowman_scale: Ease.lerp(state_a[:snowman_scale], state_b[:snowman_scale], e),
        snowman_melt:  Ease.lerp(state_a[:snowman_melt], state_b[:snowman_melt], e),
        flower_scale:  Ease.lerp(state_a[:flower_scale], state_b[:flower_scale], e),
        flower_wave:   Ease.lerp(state_a[:flower_wave], state_b[:flower_wave], e)
      }
    end

    def compute_skeleton(sway_phase, sway_amp)
      primary = PRIMARY_LIMBS.map do |spec|
        dx = Math.sin(sway_phase + spec[:phase]) * sway_amp
        dy = Math.cos(sway_phase + spec[:phase]) * sway_amp * 0.20
        mid = [spec[:mid][0] + dx * 0.42, spec[:mid][1] + dy * 0.42]
        tip = [spec[:tip][0] + dx, spec[:tip][1] + dy]
        spine = Geom.quad_bezier(spec[:start], mid, tip, steps: 10)
        { spine:, hw0: spec[:start_hw], hw1: spec[:end_hw] }
      end

      secondary = SECONDARY_TWIGS.map do |spec|
        anchor = Geom.sample_polyline(primary[spec[:parent]][:spine], spec[:frac])
        flex_x = Math.sin(sway_phase + spec[:phase]) * (sway_amp * 0.55)
        flex_y = Math.cos(sway_phase + spec[:phase]) * (sway_amp * 0.14)
        mid = [anchor[0] + spec[:cdx] + flex_x * 0.45, anchor[1] + spec[:cdy] + flex_y * 0.45]
        tip = [anchor[0] + spec[:dx] + flex_x, anchor[1] + spec[:dy] + flex_y]
        spine = Geom.quad_bezier(anchor, mid, tip, steps: 8)
        { spine:, hw0: spec[:hw0], hw1: spec[:hw1] }
      end

      tertiary = TERTIARY_TWIGS.map do |spec|
        anchor = Geom.sample_polyline(secondary[spec[:parent]][:spine], spec[:frac])
        flex_x = Math.sin(sway_phase + spec[:phase]) * (sway_amp * 0.35)
        flex_y = Math.cos(sway_phase + spec[:phase]) * (sway_amp * 0.10)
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
      dx = p1[0] - p0[0]
      dy = p1[1] - p0[1]
      deg = Math.atan2(dx, -dy) * 180.0 / Math::PI
      [pt, deg]
    end

    # Generates ~100 deterministic small almond leaves attached across all 3 branch tiers.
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
        ci:            rng.rand(0...SUMMER_LEAVES.size),
        back:          rng.rand < 0.36,
        flutter_phase: rng.rand(0.0..Ease::TAU)
      }
    end

    def render_world(state, leaves:, bunny: nil, leaf_overrides: nil, blown_leaves: [],
                     snow_flakes: [], snake: nil, flower_items: nil)
      mega_u = (state[:sway_phase] / (MEGA_SWAY_CYCLES * Ease::TAU)) % 1.0
      ray_u = state[:sway_phase] / Ease::TAU
      skeleton = compute_skeleton(state[:sway_phase], state[:sway_amp])
      back_leaves, front_leaves = render_leaf_layers(
        skeleton, leaves, state, leaf_overrides:
      )

      layers = [
        render_cloud(state, mega_u),
        render_sun(state, ray_u),
        render_hill(state)
      ]
      layers << render_bunny(bunny) if bunny
      layers << back_leaves
      layers << render_trunk
      layers << render_branch_tiers(skeleton, state[:snow_branch])
      layers << front_leaves
      layers.concat(blown_leaves) unless blown_leaves.empty?
      layers << render_snowman(state) if state[:snowman_scale] > 0.02 || state[:snowman_melt] > 0.01
      layers << render_flowers(state, flower_items) if state[:flower_scale] > 0.02 || flower_items
      layers << render_snake(snake) if snake
      layers.concat(snow_flakes) unless snow_flakes.empty?

      Studio.compose(*layers)
    end

    # Minimal thin strokes solely for kawaii smiles/closed eyes; cheeks are flat lineless ovals.
    def kawaii_face(cx, cy, scale: 1.0, mood: 0.0, eye_dx: 5.0, eye_y: -1.2, cheek_dx: 7.8, mouth_y: 2.0)
      eye_l, eye_r = kawaii_eyes(cx, cy, scale:, mood:, eye_dx:, eye_y:)
      cheek_l = Asobi.ellipse(4.0 * scale, 2.3 * scale).colored(CHEEK)
                  .move(right: cx - cheek_dx * scale, down: cy + (mouth_y - 0.4) * scale)
      cheek_r = Asobi.ellipse(4.0 * scale, 2.3 * scale).colored(CHEEK)
                  .move(right: cx + cheek_dx * scale, down: cy + (mouth_y - 0.4) * scale)

      mouth =
        if mood > 0.72
          Asobi.circle(1.35 * scale).colored(FACE_INK).move(right: cx, down: cy + mouth_y * scale)
        else
          Geom.world_path(
            [
              [cx - 2.3 * scale, cy + (mouth_y - 0.4) * scale],
              [cx, cy + (mouth_y + 1.4) * scale],
              [cx + 2.3 * scale, cy + (mouth_y - 0.4) * scale]
            ],
            smooth: true
          ).outlined(FACE_INK, width: 1.15 * scale)
        end

      eye_l + eye_r + cheek_l + cheek_r + mouth
    end

    def kawaii_eyes(cx, cy, scale:, mood:, eye_dx:, eye_y:)
      if mood > 0.65
        [
          Geom.world_path(
            [
              [cx - eye_dx * scale - 1.8 * scale, cy + eye_y * scale],
              [cx - eye_dx * scale, cy + (eye_y - 1.4) * scale],
              [cx - eye_dx * scale + 1.8 * scale, cy + eye_y * scale]
            ],
            smooth: true
          ).outlined(FACE_INK, width: 1.1 * scale),
          Geom.world_path(
            [
              [cx + eye_dx * scale - 1.8 * scale, cy + eye_y * scale],
              [cx + eye_dx * scale, cy + (eye_y - 1.4) * scale],
              [cx + eye_dx * scale + 1.8 * scale, cy + eye_y * scale]
            ],
            smooth: true
          ).outlined(FACE_INK, width: 1.1 * scale)
        ]
      else
        [
          Asobi.circle(1.35 * scale).colored(FACE_INK).move(right: cx - eye_dx * scale, down: cy + eye_y * scale),
          Asobi.circle(1.35 * scale).colored(FACE_INK).move(right: cx + eye_dx * scale, down: cy + eye_y * scale)
        ]
      end
    end

    def render_sun(state, ray_u)
      sc = state[:sun_scale]
      return Asobi.nothing if sc <= 0.05

      sx = -74.0
      sy = -134.0 + state[:sun_y_offset]
      rot_rad = ray_u * (Ease::TAU / 8.0)

      rays = (0...8).map do |i|
        ang = (Float(i) / 8.0) * Ease::TAU + rot_rad
        rx = sx + Math.cos(ang) * 22.0 * sc
        ry = sy + Math.sin(ang) * 22.0 * sc
        Geom.pill(6.2 * sc, 2.4 * sc).colored(SUN_COLOR)
          .rotate(ang * 180.0 / Math::PI).move(right: rx, down: ry)
      end.sum(Asobi.nothing)

      disk = Asobi.circle(15.5 * sc).colored(SUN_COLOR).move(right: sx, down: sy)
      face = kawaii_face(sx, sy + 0.8 * sc, scale: 0.82 * sc, mood: state[:sun_mood])

      rays + disk + face
    end

    def render_cloud(state, phase_u)
      pass_u = (phase_u * 2.0) % 1.0
      cx = Ease.lerp(-172.0, 172.0, pass_u)
      arch_t = Ease.smoothstep(Ease.remap(cx, -90.0, 45.0, 0.0, 1.0))
      cy = Ease.lerp(-184.0, -126.0, arch_t) + Math.sin(pass_u * Ease::TAU * 2.0) * 2.5

      body = Asobi.cloud(44.0).colored(state[:cloud_color]).move(right: cx, down: cy)
      face = kawaii_face(
        cx, cy + 1.4,
        scale: 0.72, mood: state[:cloud_mood], eye_dx: 5.5, cheek_dx: 8.6
      )
      body + face
    end

    def render_hill(state)
      pts = (-150..150).step(15).map { |x| [Float(x), ground_y(x)] } +
            [[155.0, 250.0], [-155.0, 250.0]]
      hill = Geom.world_path(pts, smooth: true, closed: true).colored(state[:hill])
      snow_amt = state[:snow_ground]
      return hill if snow_amt <= 0.01

      snow = Geom.world_path(pts, smooth: true, closed: true).colored(SNOW_HILL).opacity(snow_amt)
      hill + snow
    end

    def render_trunk
      trunk_spine = Geom.quad_bezier([0.0, 96.0], [-2.0, 54.0], [0.0, 14.0], steps: 14)
      trunk_poly = Geom.tapered_ribbon(
        trunk_spine, start_hw: 8.4, end_hw: 5.0, root_hw: 13.5, root_span: 0.16
      )
      Geom.world_path(trunk_poly, smooth: true, closed: true).colored(BARK)
    end

    def render_branch_tiers(skeleton, snow_branch)
      all_branches = skeleton[:primary] + skeleton[:secondary] + skeleton[:tertiary]
      bark_art = all_branches.map do |br|
        poly = Geom.tapered_ribbon(br[:spine], start_hw: br[:hw0], end_hw: br[:hw1])
        Geom.world_path(poly, smooth: true, closed: true).colored(BARK)
      end.sum(Asobi.nothing)

      return bark_art if snow_branch <= 0.02

      snow_branches = (skeleton[:primary] + skeleton[:secondary]).map do |br|
        pts = br[:spine][2..]
        next Asobi.nothing if pts.nil? || pts.size < 3

        lifted = pts.map { |px, py| [px, py - 1.6] }
        Geom.world_path(lifted, smooth: true)
          .outlined(SNOW_BRANCH, width: 2.8 * snow_branch)
          .opacity(Ease.clamp(snow_branch * 1.1))
      end.sum(Asobi.nothing)

      bark_art + snow_branches
    end

    def render_leaf_layers(skeleton, leaves, state, leaf_overrides: nil)
      sc = state[:leaf_scale]
      return [Asobi.nothing, Asobi.nothing] if sc <= 0.02 && leaf_overrides.nil?

      pal = state[:leaf_colors]
      back = []
      front = []

      leaves.each_with_index do |lf, idx|
        ovr = leaf_overrides ? leaf_overrides[idx] : nil
        item_sc = ovr ? ovr[:scale] : sc
        next if item_sc <= 0.04

        branch = skeleton[lf[:tier]][lf[:idx]]
        pt, base_deg = spine_point_and_angle(branch[:spine], lf[:frac])
        flutter = Math.sin(state[:sway_phase] * 2.0 + lf[:flutter_phase]) * 4.5
        deg = base_deg + lf[:angle_offset] + flutter
        col = pal[lf[:ci] % pal.size]
        dx = ovr ? ovr.fetch(:dx, 0.0) : 0.0
        dy = ovr ? ovr.fetch(:dy, 0.0) : 0.0

        art = Asobi.petal(lf[:length] * item_sc, lf[:width] * item_sc).colored(col)
                .rotate(deg).move(right: pt[0] + dx, down: pt[1] + dy)
        if lf[:back]
          back << art
        else
          front << art
        end
      end

      [back.sum(Asobi.nothing), front.sum(Asobi.nothing)]
    end

    # Pure flat lineless bunny firmly grounded at `ground_y(sx) + 1.5` when `hop == 0`.
    def render_bunny(opts)
      peek = Ease.clamp(opts.fetch(:peek, 0.0))
      return Asobi.nothing if peek <= 0.02

      hop = opts.fetch(:hop, 0.0)
      ear_wiggle = opts.fetch(:ear_wiggle, 0.0)
      sx = Ease.lerp(-4.0, -34.0, peek)
      body_ry = 7.5
      body_cy = ground_y(sx) + 2.5 - body_ry - hop * 7.0

      tail = Asobi.circle(3.8).colored(WHITE).move(right: sx - 7.0, down: body_cy + 2.5)
      body = Asobi.ellipse(12.5, body_ry * 2.0).colored(BUNNY_FUR).move(right: sx, down: body_cy)

      ear_l_outer = Asobi.ellipse(3.6, 11.5).colored(BUNNY_FUR)
                      .rotate(-10.0 + ear_wiggle).move(right: sx - 2.6, down: body_cy - 19.5)
      ear_l_inner = Asobi.ellipse(1.8, 7.5).colored(BUNNY_PINK)
                      .rotate(-10.0 + ear_wiggle).move(right: sx - 2.6, down: body_cy - 19.0)
      ear_r_outer = Asobi.ellipse(3.6, 11.5).colored(BUNNY_FUR)
                      .rotate(10.0 - ear_wiggle).move(right: sx + 3.6, down: body_cy - 19.5)
      ear_r_inner = Asobi.ellipse(1.8, 7.5).colored(BUNNY_PINK)
                      .rotate(10.0 - ear_wiggle).move(right: sx + 3.6, down: body_cy - 19.0)

      head = Asobi.circle(7.4).colored(BUNNY_FUR).move(right: sx + 0.5, down: body_cy - 9.5)
      face = kawaii_face(sx + 0.8, body_cy - 9.0, scale: 0.56, eye_dx: 4.4, cheek_dx: 6.8, mouth_y: 2.2)
      nose = Asobi.ellipse(2.0, 1.4).colored(BUNNY_PINK).move(right: sx + 0.8, down: body_cy - 8.4)
      feet = Asobi.ellipse(4.0, 2.4).colored(BUNNY_FUR).move(right: sx - 2.5, down: body_cy + 6.8) +
             Asobi.ellipse(4.0, 2.4).colored(BUNNY_FUR).move(right: sx + 3.2, down: body_cy + 6.8)

      tail + ear_l_outer + ear_l_inner + ear_r_outer + ear_r_inner + body + feet + head + face + nose
    end

    def render_snowman(state)
      sc = state[:snowman_scale]
      melt = state[:snowman_melt]
      base_x = -56.0
      base_y = ground_y(base_x) + 2.0

      puddle =
        if melt > 0.02
          pr = 18.0 * melt
          p_alpha = melt < 0.7 ? 0.85 : Ease.remap(melt, 0.7, 1.0, 0.85, 0.0)
          Asobi.ellipse(pr * 2.0, pr * 0.65).colored(PUDDLE_BLUE)
            .opacity(p_alpha).move(right: base_x, down: base_y + 1.0)
        else
          Asobi.nothing
        end

      return puddle if sc <= 0.02

      sx = sc * (1.0 + melt * 0.25)
      sy = sc * (1.0 - melt * 0.75)
      return puddle if sy <= 0.04

      body_r = 14.5
      head_r = 10.5
      bot_y = base_y - body_r * sy + 2.0
      top_y = bot_y - (body_r + head_r - 3.5) * sy

      twig_l = Geom.world_path([[base_x - 11 * sx, bot_y - 3 * sy], [base_x - 22 * sx, bot_y - 10 * sy]])
                 .outlined(BARK, width: 1.5)
      twig_r = Geom.world_path([[base_x + 11 * sx, bot_y - 3 * sy], [base_x + 22 * sx, bot_y - 10 * sy]])
                 .outlined(BARK, width: 1.5)

      bot_ball = Asobi.ellipse(body_r * 2.0 * sx, body_r * 2.0 * sy).colored(WHITE)
                   .move(right: base_x, down: bot_y)
      top_ball = Asobi.ellipse(head_r * 2.0 * sx, head_r * 2.0 * sy).colored(WHITE)
                   .move(right: base_x, down: top_y)

      buttons = Asobi.circle(1.4).colored(FACE_INK).move(right: base_x, down: bot_y - 3.8 * sy) +
                Asobi.circle(1.4).colored(FACE_INK).move(right: base_x, down: bot_y + 2.4 * sy)

      scarf_y = top_y + head_r * sy - 1.5 * sy
      scarf = Geom.pill(18.0 * sx, 4.8 * sy).colored("#e63946").move(right: base_x, down: scarf_y)
      scarf_tail = Geom.pill(4.6 * sx, 10.5 * sy).colored("#e63946")
                     .rotate(18).move(right: base_x + 6.2 * sx, down: scarf_y + 4.8 * sy)

      carrot = Asobi.triangle(4.6 * sx).colored("#ff8c24")
                 .rotate(90).move(right: base_x + 1.8 * sx, down: top_y + 0.5 * sy)

      face = kawaii_face(base_x, top_y - 0.5 * sy, scale: 0.65 * [sx, sy].min, eye_dx: 4.8, cheek_dx: 8.2)

      puddle + twig_l + twig_r + bot_ball + top_ball + buttons + scarf_tail + scarf + face + carrot
    end

    def render_snake(opts)
      head_x = opts.fetch(:head_x, 0.0)
      phase = opts.fetch(:phase, 0.0)
      length = 46.0
      segs = 14

      spine = (0..segs).map do |i|
        frac = Float(i) / segs
        px = head_x - frac * length
        wave = Math.sin(phase - frac * 7.5) * (3.2 * (0.35 + 0.65 * frac))
        py = ground_y(px) + 10.0 + wave
        [px, py]
      end

      poly = Geom.tapered_ribbon(spine, start_hw: 3.5, end_hw: 1.0)
      body = Geom.world_path(poly, smooth: true, closed: true).colored("#52b788")

      spots = [3, 6, 9].map do |idx|
        px, py = spine[idx]
        Asobi.circle(1.35).colored("#2d6a4f").move(right: px, down: py)
      end.sum(Asobi.nothing)

      hx, hy = spine.first
      tongue_out = Math.sin(phase * 2.0) > 0.15
      tongue =
        if tongue_out
          Geom.world_path([[hx + 5.0, hy + 0.8], [hx + 9.5, hy + 0.5], [hx + 11.5, hy - 1.0]])
            .outlined("#ff4d6d", width: 1.0) +
            Geom.world_path([[hx + 9.5, hy + 0.5], [hx + 11.5, hy + 1.8]])
              .outlined("#ff4d6d", width: 1.0)
        else
          Asobi.nothing
        end

      head = Asobi.ellipse(12.0, 9.8).colored("#64cf99").move(right: hx + 1.5, down: hy)
      face = kawaii_face(hx + 2.5, hy, scale: 0.54, eye_dx: 3.8, cheek_dx: 6.4, mouth_y: 2.0)

      body + spots + tongue + head + face
    end

    def render_flowers(state, custom_items = nil)
      sc = state[:flower_scale]
      wave = state[:flower_wave]

      FLOWER_SPOTS.each_with_index.map do |fl, idx|
        item_sc = custom_items ? custom_items[idx][:scale] : sc
        item_wave = custom_items ? custom_items[idx][:wave] : wave
        next Asobi.nothing if item_sc <= 0.04

        bx = fl[:x]
        by = ground_y(bx) + 4.0
        sway_x = Math.sin(state[:sway_phase] * 1.1 + fl[:phase]) * 4.5 * item_wave
        top_x = bx + sway_x
        top_y = by - fl[:stem_h] * item_sc

        stem = Geom.world_path([[bx, by], [bx + sway_x * 0.4, (by + top_y) / 2.0], [top_x, top_y]], smooth: true)
                 .outlined("#3f9b4c", width: 2.0)

        leaf_l = Asobi.ellipse(6.5 * item_sc, 3.4 * item_sc).colored("#6ec965")
                   .rotate(-30).move(right: bx - 3.4 * item_sc + sway_x * 0.3, down: by - 8.0 * item_sc)
        leaf_r = Asobi.ellipse(6.5 * item_sc, 3.4 * item_sc).colored("#6ec965")
                   .rotate(30).move(right: bx + 3.4 * item_sc + sway_x * 0.3, down: by - 10.0 * item_sc)

        col = FLOWER_COLORS[fl[:ci] % FLOWER_COLORS.size]
        petals = (0...5).map do |p_idx|
          ang = (Float(p_idx) / 5.0) * 360.0 + sway_x * 2.5
          Asobi.petal(7.2 * item_sc, 5.6 * item_sc).colored(col)
            .rotate(ang).move(right: top_x, down: top_y)
        end.sum(Asobi.nothing)

        center = Asobi.circle(4.4 * item_sc).colored(SUN_COLOR).move(right: top_x, down: top_y)
        face = kawaii_face(top_x, top_y, scale: 0.35 * item_sc, eye_dx: 3.4, cheek_dx: 5.4, mouth_y: 1.8)

        stem + leaf_l + leaf_r + petals + center + face
      end.sum(Asobi.nothing)
    end
  end

  # Shared base class for all six seasonal scenes, guaranteeing identical canopy
  # leaf seeding and seamless state boundaries across `SeasonBridge`.
  class BaseScene < Studio::Sequence::Scene
    def background = start_state[:sky]

    def start_state
      raise NotImplementedError
    end

    def end_state
      raise NotImplementedError
    end

    def sway_phase_at(t)
      World::Ease.lerp(start_state[:sway_phase], end_state[:sway_phase], t)
    end

    def canopy_leaves
      @canopy_leaves ||= World.generate_leaves(stage.rng(:four_seasons_canopy))
    end
  end
end
