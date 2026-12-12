# frozen_string_literal: true

require_relative "../../lib/studio"

# 34 — Pressed Flora Morph
# Top-down botanical herbarium specimen (360x360, 20.0s seamless loop):
# a unified 28-slot parametric petal rig organically reshapes, multiplies,
# tucks, and blends pigment in OKLab through five contrasting flowers —
# Forget-Me-Not, Complex Rose, Golden-Amber Orchid, Deep Violet Dahlia,
# and Crisp White Lotus — with a gentle unfurling swirl and delicate midrib
# ink veins on warm archival cream paper.

module PressedFloraMorph
  PAPER_BG   = "#F6F1E7"
  INK        = "#2B2623"
  UNDERTONE  = "#EAE2D3"

  PETAL_STROKE  = 1.1
  DETAIL_STROKE = 0.78

  LOOP_DURATION    = 20.0
  CHAPTER_COUNT    = 5
  CHAPTER_DURATION = LOOP_DURATION / CHAPTER_COUNT
  HOLD_DURATION    = 2.2
  MORPH_DURATION   = CHAPTER_DURATION - HOLD_DURATION
  SLOT_COUNT       = 28
  SEED             = 4207

  SWIRL_PEAK_DEG   = 24.0
  TIER_STAGGER_MAX = 0.16

  Ease  = Studio::Ease
  Color = Studio::Color
  Geom  = Studio::Geometry

  # Immutable slot descriptor for one petal in one species pose.
  SlotSpec = Data.define(
    :scale, :angle, :dist, :len, :w, :peak_pos, :base_w,
    :tip_round, :notch, :wing_lobe, :fill, :vein_alpha
  )

  module_function

  def dormant_slot(angle:, fill:)
    SlotSpec.new(
      scale: 0.0, angle: Float(angle), dist: 4.0, len: 18.0, w: 6.0,
      peak_pos: 0.5, base_w: 0.35, tip_round: 0.5, notch: 0.0,
      wing_lobe: 0.0, fill:, vein_alpha: 0.0
    )
  end

  def active_slot(angle:, dist:, len:, w:, peak_pos:, base_w:, tip_round:, fill:,
                  notch: 0.0, wing_lobe: 0.0, vein_alpha: 0.0)
    SlotSpec.new(
      scale: 1.0, angle: Float(angle), dist: Float(dist), len: Float(len), w: Float(w),
      peak_pos: Float(peak_pos), base_w: Float(base_w), tip_round: Float(tip_round),
      notch: Float(notch), wing_lobe: Float(wing_lobe), fill:, vein_alpha: Float(vein_alpha)
    )
  end

  # Species 0: Blue Forget-Me-Not (5 broad rounded petals + 23 dormant slots)
  def build_forget_me_not_slots
    Array.new(SLOT_COUNT) do |idx|
      if idx < 5
        active_slot(
          angle: -90.0 + idx * 72.0,
          dist: 15.0, len: 96.0, w: 43.0, peak_pos: 0.63, base_w: 0.28,
          tip_round: 0.90, notch: 0.07, fill: "#5B9BD5", vein_alpha: 0.34
        )
      else
        dormant_slot(angle: -90.0 + (idx * 137.5 % 360.0), fill: "#8FC0EA")
      end
    end
  end

  # Species 1: Complex Pink Rose (all 28 slots across 4 lush spiral tiers)
  def build_rose_slots
    Array.new(SLOT_COUNT) do |idx|
      tier = idx / 7
      pos  = idx % 7
      step = 360.0 / 7.0
      case tier
      when 0
        active_slot(
          angle: -90.0 + pos * step,
          dist: 34.0, len: 86.0, w: 43.0, peak_pos: 0.62, base_w: 0.45,
          tip_round: 0.86, notch: 0.04, fill: "#E98AA4"
        )
      when 1
        active_slot(
          angle: -90.0 + pos * step + 25.7,
          dist: 24.0, len: 68.0, w: 35.0, peak_pos: 0.60, base_w: 0.48,
          tip_round: 0.84, notch: 0.03, fill: "#D85C81"
        )
      when 2
        active_slot(
          angle: -90.0 + pos * step + 51.4,
          dist: 14.0, len: 50.0, w: 26.0, peak_pos: 0.58, base_w: 0.50,
          tip_round: 0.82, fill: "#A63257"
        )
      else
        active_slot(
          angle: -90.0 + pos * step + 77.1,
          dist: 6.0, len: 32.0, w: 18.0, peak_pos: 0.55, base_w: 0.52,
          tip_round: 0.78, fill: "#751F3C"
        )
      end
    end
  end

  # Species 2: Golden-Amber & Coral Orchid (6 bilateral slots + 22 dormant)
  def build_orchid_slots
    slots = Array.new(SLOT_COUNT) do |idx|
      dormant_slot(angle: -90.0 + (idx * 137.5 % 360.0), fill: "#F3C85F")
    end

    # Tier 0: 3 broad, softly arched back sepals (Phalaenopsis silhouette)
    # Dorsal sepal centered at top; lower lateral sepals tucked snugly beneath wings & lip
    slots[0] = active_slot(
      angle: -90.0, dist: 8.0, len: 110.0, w: 43.0, peak_pos: 0.48, base_w: 0.56,
      tip_round: 0.62, wing_lobe: 0.10, fill: "#F3C85F", vein_alpha: 0.30
    )
    [42.0, 138.0].each_with_index do |deg, idx|
      slots[idx + 1] = active_slot(
        angle: deg, dist: 8.0, len: 98.0, w: 37.0, peak_pos: 0.50, base_w: 0.52,
        tip_round: 0.60, wing_lobe: 0.08, fill: "#F3C85F", vein_alpha: 0.28
      )
    end

    # Tier 1: 2 broad winged lateral petals overlapping in front of sepals
    slots[7] = active_slot(
      angle: -14.0, dist: 12.0, len: 112.0, w: 48.0, peak_pos: 0.54, base_w: 0.34,
      tip_round: 0.76, wing_lobe: 0.16, fill: "#E8A838", vein_alpha: 0.32
    )
    slots[8] = active_slot(
      angle: 194.0, dist: 12.0, len: 112.0, w: 48.0, peak_pos: 0.54, base_w: 0.34,
      tip_round: 0.76, wing_lobe: 0.16, fill: "#E8A838", vein_alpha: 0.32
    )

    # Tier 3: 1 sculpted trilobed coral-rose lip (labellum) pointing down
    slots[21] = active_slot(
      angle: 90.0, dist: 8.0, len: 86.0, w: 37.0, peak_pos: 0.54, base_w: 0.38,
      tip_round: 0.76, notch: 0.14, wing_lobe: 0.34, fill: "#D95B5B", vein_alpha: 0.24
    )

    slots
  end

  # Species 3: Deep Violet Dahlia (all 28 pointed quills across 3 geometric rings)
  def build_dahlia_slots
    Array.new(SLOT_COUNT) do |idx|
      if idx < 12
        active_slot(
          angle: -90.0 + idx * 30.0,
          dist: 20.0, len: 108.0, w: 16.5, peak_pos: 0.42, base_w: 0.42,
          tip_round: 0.04, fill: "#5E3A8C"
        )
      elsif idx < 22
        pos = idx - 12
        active_slot(
          angle: -72.0 + pos * 36.0,
          dist: 16.0, len: 84.0, w: 14.5, peak_pos: 0.42, base_w: 0.42,
          tip_round: 0.06, fill: "#7E52B5"
        )
      else
        pos = idx - 22
        active_slot(
          angle: -90.0 + pos * 60.0,
          dist: 12.0, len: 58.0, w: 12.5, peak_pos: 0.44, base_w: 0.44,
          tip_round: 0.08, fill: "#A87CE0"
        )
      end
    end
  end

  # Species 4: Crisp White & Pale Blush Lotus (18 teardrop petals across 3 tiers + 10 dormant)
  def build_lotus_slots
    slots = Array.new(SLOT_COUNT) do |idx|
      dormant_slot(angle: -90.0 + (idx * 137.5 % 360.0), fill: "#F5EFE6")
    end

    # Outer 8 broad ivory petals
    8.times do |idx|
      slots[idx] = active_slot(
        angle: -90.0 + idx * 45.0,
        dist: 18.0, len: 106.0, w: 30.0, peak_pos: 0.50, base_w: 0.34,
        tip_round: 0.28, fill: "#FCFBF7", vein_alpha: 0.32
      )
    end

    # Mid 6 warm-white petals
    6.times do |idx|
      slots[8 + idx] = active_slot(
        angle: -60.0 + idx * 60.0,
        dist: 16.0, len: 86.0, w: 26.0, peak_pos: 0.50, base_w: 0.36,
        tip_round: 0.32, fill: "#F5EFE6", vein_alpha: 0.28
      )
    end

    # Inner 4 cupped pale rose-blush petals
    4.times do |idx|
      slots[21 + idx] = active_slot(
        angle: -45.0 + idx * 90.0,
        dist: 14.0, len: 64.0, w: 22.0, peak_pos: 0.52, base_w: 0.38,
        tip_round: 0.36, fill: "#EFE0E3", vein_alpha: 0.22
      )
    end

    slots
  end

  SPECIES_SLOTS = [
    build_forget_me_not_slots,
    build_rose_slots,
    build_orchid_slots,
    build_dahlia_slots,
    build_lotus_slots
  ].freeze

  # Shortest signed angular interpolation in degrees.
  def lerp_angle(deg_a, deg_b, u)
    diff = ((deg_b - deg_a + 180.0) % 360.0) - 180.0
    deg_a + diff * u
  end

  # Interpolates two SlotSpecs with clean dormant-petal angle pinning so emerging
  # or tucking petals never whip across the flower while invisible.
  def blend_slot(spec_a, spec_b, u)
    scale = Ease.lerp(spec_a.scale, spec_b.scale, u)
    return nil if scale < 0.03

    angle = if spec_a.scale < 0.01 && spec_b.scale > 0.01
              spec_b.angle
            elsif spec_b.scale < 0.01 && spec_a.scale > 0.01
              spec_a.angle
            else
              lerp_angle(spec_a.angle, spec_b.angle, u)
            end

    {
      scale:,
      angle:,
      dist:       Ease.lerp(spec_a.dist, spec_b.dist, u),
      len:        Ease.lerp(spec_a.len, spec_b.len, u),
      w:          Ease.lerp(spec_a.w, spec_b.w, u),
      peak_pos:   Ease.lerp(spec_a.peak_pos, spec_b.peak_pos, u),
      base_w:     Ease.lerp(spec_a.base_w, spec_b.base_w, u),
      tip_round:  Ease.lerp(spec_a.tip_round, spec_b.tip_round, u),
      notch:      Ease.lerp(spec_a.notch, spec_b.notch, u),
      wing_lobe:  Ease.lerp(spec_a.wing_lobe, spec_b.wing_lobe, u),
      fill:       Color.lerp(spec_a.fill, spec_b.fill, u, space: :oklab),
      vein_alpha: Ease.lerp(spec_a.vein_alpha, spec_b.vein_alpha, u)
    }
  end

  # Transforms a local petal point `[lx, ly]` into world space with polar anchor + global breathing.
  def to_world(lx, ly, dist, cos_a, sin_a, breath_scale)
    px = (dist + lx) * breath_scale
    py = ly * breath_scale
    [px * cos_a - py * sin_a, px * sin_a + py * cos_a]
  end

  # Renders a single parametric petal (filled + archival-ink outline + optional midrib vein).
  def render_petal(params, global_rot_deg, breath_scale)
    scale = params[:scale]
    len   = params[:len] * scale
    w     = params[:w] * scale
    return Asobi.nothing if len < 1.5 || w < 0.8

    dist      = params[:dist] * (0.35 + 0.65 * scale)
    peak_pos  = params[:peak_pos]
    base_hw   = w * params[:base_w]
    tip_round = params[:tip_round]
    notch     = params[:notch]
    wing_lobe = params[:wing_lobe]

    rad   = (params[:angle] + global_rot_deg) * Math::PI / 180.0
    cos_a = Math.cos(rad)
    sin_a = Math.sin(rad)

    p_base_top = [0.0, -base_hw]
    p_mid_top  = [len * peak_pos, -w]
    p_tip      = [len * (1.0 - notch), 0.0]
    p_mid_bot  = [len * peak_pos, w]
    p_base_bot = [0.0, base_hw]

    c1_top = [len * peak_pos * 0.32, -base_hw - (w - base_hw) * (0.45 + 0.35 * wing_lobe)]
    c2_top = [len * peak_pos * 0.72, -w * (1.0 + 0.18 * wing_lobe)]
    c3_top = [len * (peak_pos + (1.0 - peak_pos) * (0.42 + 0.34 * tip_round)), -w * (0.42 + 0.54 * tip_round)]
    c4_top = [len * (0.94 + 0.06 * tip_round), -w * (0.04 + 0.58 * tip_round + 0.22 * notch)]

    c1_bot = [c4_top[0], -c4_top[1]]
    c2_bot = [c3_top[0], -c3_top[1]]
    c3_bot = [c2_top[0], -c2_top[1]]
    c4_bot = [c1_top[0], -c1_top[1]]

    local_pts = Geom.sample_beziers(
      p_base_top,
      [
        [c1_top, c2_top, p_mid_top],
        [c3_top, c4_top, p_tip],
        [c1_bot, c2_bot, p_mid_bot],
        [c3_bot, c4_bot, p_base_bot]
      ],
      steps: 6
    )

    world_pts = local_pts.map { |lx, ly| to_world(lx, ly, dist, cos_a, sin_a, breath_scale) }
    path = Geom.world_path(world_pts, smooth: false, closed: true)

    alpha = Ease.smoothstep(Ease.remap(scale, 0.03, 0.24))
    petal_art = path.colored(params[:fill]).stroke(INK, width: PETAL_STROKE)

    vein_alpha = params[:vein_alpha] * alpha
    if vein_alpha > 0.03 && len > 24.0
      v0 = to_world(len * 0.14, 0.0, dist, cos_a, sin_a, breath_scale)
      v1 = to_world(len * 0.72, 0.0, dist, cos_a, sin_a, breath_scale)
      vein = Geom.world_path([v0, v1], smooth: false, closed: false)
               .outlined(INK, width: DETAIL_STROKE)
               .opacity(vein_alpha)
      petal_art += vein
    end

    alpha < 0.995 ? petal_art.opacity(alpha) : petal_art
  end

  # --- Five Botanical Hearts (Centered at [0, 0]) ----------------------------

  def build_forget_me_not_heart
    # 5 pale sky inner highlight cheeks radiating into petals
    cheeks = Array.new(5) do |idx|
      rad = (-90.0 + idx * 72.0) * Math::PI / 180.0
      Asobi.circle(9.5).colored("#8FC0EA")
        .move(right: Math.cos(rad) * 19.0, down: Math.sin(rad) * 19.0)
    end

    # 5-lobed golden corona ring
    lobes = Array.new(5) do |idx|
      rad = (-90.0 + idx * 72.0) * Math::PI / 180.0
      cx = Math.cos(rad) * 10.5
      cy = Math.sin(rad) * 10.5
      Asobi.circle(7.8).colored("#F2C94C").stroke(INK, width: DETAIL_STROKE)
        .move(right: cx, down: cy)
    end

    corona_fill = Asobi.circle(13.5).colored("#F2C94C")
    eye = Asobi.circle(7.6).colored("#C88A1E").stroke(INK, width: DETAIL_STROKE)

    Studio.compose(*cheeks, *lobes, corona_fill, eye)
  end

  def build_rose_heart
    base = Asobi.circle(16.0).colored("#751F3C").stroke(INK, width: PETAL_STROKE)

    # Tight botanical spiral furled center
    spiral_pts = Array.new(24) do |idx|
      frac = Float(idx) / 23.0
      theta = frac * 2.6 * Ease::TAU
      r = 1.6 + frac * 11.8
      [Math.cos(theta) * r, Math.sin(theta) * r]
    end
    spiral = Geom.world_path(spiral_pts, smooth: true, closed: false)
               .outlined(INK, width: 0.9)

    base + spiral
  end

  def build_orchid_heart
    # Coral-rose throat cushion
    throat = Asobi.ellipse(14.0, 11.0).colored("#D95B5B").stroke(INK, width: DETAIL_STROKE)
               .move(down: 8.0)

    # Deep burgundy throat freckles
    freckle_coords = [
      [-6.0, 14.0], [0.0, 16.5], [6.0, 14.0],
      [-4.2, 21.5], [4.2, 21.5], [-2.0, 27.0], [2.0, 27.0]
    ]
    freckles = freckle_coords.map do |fx, fy|
      Asobi.circle(1.45).colored("#6E2433").move(right: fx, down: fy)
    end

    # Sculpted golden-cream orchid column centered over throat
    column = Geom.pill(11.0, 19.0).colored("#F3C85F").stroke(INK, width: DETAIL_STROKE)
               .move(down: 1.5)
    cap = Asobi.circle(4.2).colored("#FCFBF7").stroke(INK, width: DETAIL_STROKE)
            .move(down: 6.5)

    Studio.compose(throat, *freckles, column, cap)
  end

  def build_dahlia_heart
    disc = Asobi.circle(21.5).colored("#3D2259").stroke(INK, width: PETAL_STROKE)

    outer_pollen = Array.new(12) do |idx|
      rad = (idx * 30.0) * Math::PI / 180.0
      Asobi.circle(2.1).colored("#E0B04B")
        .move(right: Math.cos(rad) * 14.2, down: Math.sin(rad) * 14.2)
    end

    inner_pollen = Array.new(6) do |idx|
      rad = (idx * 60.0 + 15.0) * Math::PI / 180.0
      Asobi.circle(1.85).colored("#E0B04B")
        .move(right: Math.cos(rad) * 7.2, down: Math.sin(rad) * 7.2)
    end

    center_dot = Asobi.circle(2.2).colored("#E0B04B")
    Studio.compose(disc, *outer_pollen, *inner_pollen, center_dot)
  end

  def build_lotus_heart
    pod = Asobi.circle(22.5).colored("#9EB384").stroke(INK, width: PETAL_STROKE)
    inner_ring = Asobi.circle(18.0).outlined(INK, width: 0.65).opacity(0.35)

    seeds = Array.new(7) do |idx|
      rad = (-90.0 + idx * (360.0 / 7.0)) * Math::PI / 180.0
      cx = Math.cos(rad) * 11.5
      cy = Math.sin(rad) * 11.5
      Asobi.circle(3.0).colored("#C9A449").stroke(INK, width: 0.7)
        .move(right: cx, down: cy)
    end

    center_seed = Asobi.circle(3.2).colored("#C9A449").stroke(INK, width: 0.7)
    Studio.compose(pod, inner_ring, *seeds, center_seed)
  end

  HEARTS = [
    build_forget_me_not_heart,
    build_rose_heart,
    build_orchid_heart,
    build_dahlia_heart,
    build_lotus_heart
  ].freeze

  # Static archival paper flecks + soft pressed-paper grounding halo.
  def build_paper_ground
    rng = ::Random.new(SEED)
    flecks = Array.new(44) do
      fx = rng.rand(-170.0..170.0)
      fy = rng.rand(-170.0..170.0)
      r  = rng.rand(0.7..1.4)
      op = rng.rand(0.40..0.68)
      Asobi.circle(r).colored(UNDERTONE).opacity(op).move(right: fx, down: fy)
    end

    halo = Asobi.circle(116.0).colored(UNDERTONE).opacity(0.34)
    Studio.compose(*flecks, halo)
  end

  def render_hearts(chapter_a, chapter_b, raw_morph, breath_scale, sway_deg)
    return HEARTS[chapter_a].scale(breath_scale).rotate(sway_deg) if raw_morph <= 0.001

    u = Ease.in_out_cubic(raw_morph)
    swirl = Math.sin(raw_morph * Math::PI) * (SWIRL_PEAK_DEG * 0.55)
    rot = sway_deg + swirl

    parts = []
    if 1.0 - u > 0.02
      scale_a = breath_scale * Ease.lerp(1.0, 0.68, u)
      parts << HEARTS[chapter_a].scale(scale_a).rotate(rot).opacity(1.0 - u)
    end
    if u > 0.02
      scale_b = breath_scale * Ease.lerp(0.68, 1.0, u)
      parts << HEARTS[chapter_b].scale(scale_b).rotate(rot).opacity(u)
    end
    Studio.compose(*parts)
  end

  def render_frame(t, paper_ground)
    sec       = Float(t) * LOOP_DURATION
    chapter_a = (sec / CHAPTER_DURATION).floor % CHAPTER_COUNT
    chapter_b = (chapter_a + 1) % CHAPTER_COUNT
    local_sec = sec - (chapter_a * CHAPTER_DURATION)
    raw_morph = local_sec > HOLD_DURATION ? Ease.clamp((local_sec - HOLD_DURATION) / MORPH_DURATION) : 0.0

    # Seamless periodic breathing (5 cycles/20s) and micro-sway (1 cycle/20s)
    breath_scale = 1.0 + 0.014 * Math.sin(Ease::TAU * Float(t) * CHAPTER_COUNT)
    sway_deg     = 2.0 * Math.sin(Ease::TAU * Float(t))

    slots_a = SPECIES_SLOTS[chapter_a]
    slots_b = SPECIES_SLOTS[chapter_b]

    petals = Array.new(SLOT_COUNT) do |idx|
      tier_frac = Float(idx) / (SLOT_COUNT - 1)
      delay     = tier_frac * TIER_STAGGER_MAX
      slot_u    = if raw_morph <= 0.0
                    0.0
                  else
                    Ease.in_out_cubic(Ease.remap(raw_morph, delay, delay + (1.0 - TIER_STAGGER_MAX)))
                  end

      blended = blend_slot(slots_a[idx], slots_b[idx], slot_u)
      next Asobi.nothing unless blended

      # Gentle unfurling swirl peaking mid-morph and returning cleanly to 0 for zero net drift
      swirl_deg = Math.sin(slot_u * Math::PI) * SWIRL_PEAK_DEG * (1.0 - 0.25 * tier_frac)
      render_petal(blended, sway_deg + swirl_deg, breath_scale)
    end

    hearts = render_hearts(chapter_a, chapter_b, raw_morph, breath_scale, sway_deg)
    Studio.compose(paper_ground, *petals, hearts)
  end
end

paper_ground = PressedFloraMorph.build_paper_ground

animation = Asobi.nothing.animate(every: PressedFloraMorph::LOOP_DURATION) do |_picture, t|
  PressedFloraMorph.render_frame(t, paper_ground)
end

show animation, on: PressedFloraMorph::PAPER_BG, paper: [360, 360], grain: true
