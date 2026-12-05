# frozen_string_literal: true

# Scene 2 (Periwinkle): Swaying botanical stems, leaves, and glowing tips.
# Demonstrates anchored `world_path(..., smooth: true)` stems tapered at the root
# plus Tier 3 `#elements_at` seed/leaf/bud targets paired with SunBlocks `:swarm_morph`.
class VineCanopyScene < Studio::Sequence::Scene
  TAU = 2.0 * Math::PI
  Element = Studio::Sequence::Element

  PERIWINKLE = "#e6f0ff"
  EMERALD    = "#059669"
  BOTANICAL  = "#047857"
  TEAL       = "#0d9488"
  MINT       = "#34d399"
  CORAL      = "#ff4d2e"
  MARIGOLD   = "#ffb703"
  COBALT     = "#1d4ed8"
  CREAM      = "#fdf6ec"

  STEMS = [
    { x: -94.0, height: 295.0, sway: 16.0, freq: 2.0, width: 6.5, color: BOTANICAL, phase: 0.0, bud: CORAL },
    { x: -56.0, height: 375.0, sway: 20.0, freq: 2.5, width: 7.5, color: EMERALD,   phase: 0.9, bud: MARIGOLD },
    { x: -18.0, height: 330.0, sway: 18.0, freq: 2.0, width: 6.0, color: TEAL,      phase: 1.8, bud: COBALT },
    { x:  22.0, height: 395.0, sway: 22.0, freq: 2.5, width: 8.0, color: EMERALD,   phase: 2.7, bud: CORAL },
    { x:  60.0, height: 345.0, sway: 17.0, freq: 2.0, width: 6.5, color: BOTANICAL, phase: 3.6, bud: MARIGOLD },
    { x:  96.0, height: 280.0, sway: 15.0, freq: 2.0, width: 6.0, color: TEAL,      phase: 4.5, bud: COBALT }
  ].freeze

  LEAF_FRACS = [0.35, 0.58, 0.78].freeze

  def background = PERIWINKLE

  def render(t)
    root_y = half_h + 6.0
    stem_shapes = []
    leaf_shapes = []
    bud_shapes = []

    STEMS.each_with_index do |stem, idx|
      pts = stem_points(stem, root_y, t)
      stem_shapes << world_path(pts, smooth: true).outlined(stem[:color], width: stem[:width])

      # Solid leaf teardrops & petals attached along the wavy stem
      LEAF_FRACS.each_with_index do |frac, l_idx|
        pt = sample_point(pts, frac)
        side = (idx + l_idx).even? ? 1.0 : -1.0
        flutter = 8.0 * Math.sin(TAU * t + stem[:phase] + l_idx)
        leaf_color = l_idx.even? ? MINT : stem[:color]
        leaf = petal(length: 26, width: 13)
                 .colored(leaf_color)
                 .rotate(side * 48.0 + flutter)
                 .move(right: pt[0], down: pt[1])
        leaf_shapes << leaf
      end

      # Solid geometric flower bud / berry at tip
      tip = pts.last
      pulse = 1.0 + 0.14 * Math.sin(TAU * t + stem[:phase])
      bud = circle(11.0 * pulse).colored(stem[:bud]).move(right: tip[0], down: tip[1]) +
            circle(4.5 * pulse).colored(CREAM).move(right: tip[0], down: tip[1])
      bud_shapes << bud
    end

    # Crisp bottom soil/terrace bar & floating pollen dots
    terrace = rect(width + 8.0, 34.0).colored(COBALT).move(down: half_h - 10.0)
    pollen = pollen_dots(t)

    stem_shapes.reduce(:+) + leaf_shapes.reduce(:+) + bud_shapes.reduce(:+) + pollen + terrace
  end

  # Expose root seed anchors + flower buds so SwarmMorph from SunBlocks plants cleanly
  def elements_at(t)
    root_y = half_h - 20.0
    items = []

    STEMS.each_with_index do |stem, idx|
      pts = stem_points(stem, half_h + 6.0, t)
      tip = pts.last
      mid = sample_point(pts, 0.55)

      # Bottom planted seed anchor
      items << Element.build(
        x:      stem[:x],
        y:      root_y,
        radius: 10.0,
        color:  stem[:color],
        shape:  :circle
      )
      # Mid leaf node
      items << Element.build(
        x:        mid[0],
        y:        mid[1],
        radius:   11.0,
        width:    14.0,
        height:   22.0,
        color:    MINT,
        shape:    :petal,
        rotation: idx.even? ? 35.0 : -35.0
      )
      # Tip bud
      items << Element.build(
        x:      tip[0],
        y:      tip[1],
        radius: 11.0,
        color:  stem[:bud],
        shape:  :circle
      )
    end

    items
  end

  private

  def stem_points(stem, root_y, t)
    steps = 12
    Array.new(steps + 1) do |i|
      u = Float(i) / steps
      # Taper sway to zero at root so stem stays firmly anchored
      sway_env = u**1.15
      x = stem[:x] + sway_env * stem[:sway] * Math.sin(TAU * t + u * Math::PI * stem[:freq] + stem[:phase])
      y = root_y - u * stem[:height]
      [x, y]
    end
  end

  def sample_point(pts, frac)
    idx = (frac * (pts.size - 1)).round.clamp(0, pts.size - 1)
    pts[idx]
  end

  def pollen_dots(t)
    [
      { x: -82.0, y: -145.0, r: 5.5, color: MARIGOLD, phase: 0.0 },
      { x: 74.0, y: -175.0, r: 6.5, color: CORAL, phase: 1.4 },
      { x: -12.0, y: -195.0, r: 4.5, color: COBALT, phase: 2.8 },
      { x: 102.0, y: -65.0, r: 5.0, color: MINT, phase: 4.1 }
    ].map do |d|
      dx = 10.0 * Math.cos(TAU * t + d[:phase])
      dy = 14.0 * Math.sin(TAU * t + d[:phase])
      circle(d[:r]).colored(d[:color]).move(right: d[:x] + dx, down: d[:y] + dy)
    end.reduce(:+)
  end
end
