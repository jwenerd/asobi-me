# frozen_string_literal: true

# Scene 1 (Warm Cream): Bauhaus blocks, sun discs, and a midsection ribbon.
# Demonstrates Tier 2 `#render_enter`, Tier 3 `#elements_at` (shared directly with
# `#render_layers` to feed `:swarm_morph`), and `world_path` for anchored curves.
class SunBlocksScene < Studio::Sequence::Scene
  TAU = 2.0 * Math::PI
  Ease = Studio::Sequence::Ease
  Element = Studio::Sequence::Element

  CREAM   = "#fdf6ec"
  SUN     = "#ffb703"
  MARIGOLD = "#facc15"
  CORAL   = "#ff4d2e"
  COBALT  = "#1d4ed8"
  EMERALD = "#059669"
  TEAL    = "#0d9488"
  BLUSH   = "#ffd6cc"

  def background = CREAM

  def render(t)
    layer = render_layers(t)
    layer[:backdrop] + layer[:solids] + layer[:accents]
  end

  def render_enter(t, u)
    e = Ease.out_cubic(u)
    layer = render_layers(t)
    drop_y = Ease.lerp(-40.0, 0.0, e)
    rise_y = Ease.lerp(55.0, 0.0, e)

    (layer[:backdrop].move(down: rise_y * 0.5).opacity(e) +
      layer[:solids].move(down: drop_y * 0.4).opacity(e) +
      layer[:accents].scale(Ease.lerp(0.65, 1.0, e)).opacity(e))
  end

  def elements_at(t)
    specs(t).map do |s|
      Element.build(
        x:        s[:x],
        y:        s[:y],
        radius:   s[:r],
        width:    s[:w],
        height:   s[:h],
        color:    s[:color],
        shape:    s[:shape],
        rotation: s[:rot] || 0.0,
        opacity:  1.0
      )
    end
  end

  private

  def specs(t)
    w1 = Math.sin(TAU * t)
    w2 = Math.cos(TAU * t)
    w3 = Math.sin(TAU * 2.0 * t + 0.6)

    [
      # Hero marigold sun & warm coral satellite
      { x: 0.0, y: -124.0 + 7.0 * w1, r: 44.0 + 3.5 * w2, w: 88.0, h: 88.0, color: SUN, shape: :circle },
      { x: -66.0 + 10.0 * w2, y: -162.0 + 6.0 * w1, r: 16.0, w: 32.0, h: 32.0, color: CORAL, shape: :circle },
      { x: 68.0 - 8.0 * w1, y: -158.0 + 8.0 * w2, r: 12.0, w: 24.0, h: 24.0, color: COBALT, shape: :circle },

      # Central Bauhaus arch & framing blocks
      { x: -58.0, y: -22.0 + 5.0 * w2, r: 30.0, w: 60.0, h: 98.0, color: COBALT, shape: :arch },
      { x: 46.0, y: -18.0 - 5.0 * w1, r: 34.0, w: 68.0, h: 90.0, color: CORAL, shape: :arch },
      { x: -4.0 + 8.0 * w1, y: -56.0, r: 22.0, w: 66.0, h: 28.0, color: EMERALD, shape: :pill },

      # Mid-lower kinetic pills & geometric tiles
      { x: -64.0 + 8.0 * w3, y: 66.0, r: 18.0, w: 54.0, h: 24.0, color: MARIGOLD, shape: :pill },
      { x: 64.0 - 8.0 * w3, y: 66.0, r: 18.0, w: 54.0, h: 24.0, color: TEAL, shape: :pill },
      { x: 0.0, y: 66.0 + 6.0 * w1, r: 20.0, w: 36.0, h: 36.0, color: COBALT, shape: :diamond, rot: 12.0 * w2 },

      # Lower terrace Bauhaus blocks (morph down into VineCanopy seed anchors)
      { x: -86.0, y: 144.0 + 5.0 * w1, r: 22.0, w: 44.0, h: 74.0, color: EMERALD, shape: :arch },
      { x: -28.0, y: 152.0 - 5.0 * w2, r: 20.0, w: 40.0, h: 62.0, color: SUN, shape: :rect },
      { x: 30.0, y: 152.0 + 5.0 * w2, r: 20.0, w: 40.0, h: 62.0, color: CORAL, shape: :rect },
      { x: 86.0, y: 144.0 - 5.0 * w1, r: 22.0, w: 44.0, h: 74.0, color: COBALT, shape: :arch },

      # Crisp orbiting seed dots
      { x: -92.0 * Math.cos(TAU * t), y: -124.0 + 36.0 * Math.sin(TAU * t), r: 7.5, w: 15.0, h: 15.0, color: EMERALD,
        shape: :circle },
      { x: 92.0 * Math.cos(TAU * t), y: -124.0 - 36.0 * Math.sin(TAU * t), r: 6.5, w: 13.0, h: 13.0, color: MARIGOLD,
        shape: :circle },
      { x: 0.0, y: 198.0, r: 10.0, w: 196.0, h: 16.0, color: TEAL, shape: :pill }
    ]
  end

  def render_layers(t)
    w1 = Math.sin(TAU * t)
    w2 = Math.cos(TAU * t)

    # Soft cream-blush framing arch silhouette in the background (single opacity group)
    backdrop = (rect(216, 360).move(down: 26) + circle(108).move(up: 154))
                 .colored(BLUSH)
                 .opacity(0.45)

    all_elements = elements_at(t)
    solids = all_elements[0..12].map(&:to_art).reduce(:+)

    # Subtle wavy stem-line ribbon weaving across the midsection for continuity
    pts = (0..8).map do |i|
      u = Float(i) / 8
      x = -105.0 + 210.0 * u
      y = 18.0 + 18.0 * Math.sin(TAU * (u * 1.5 + t))
      [x, y]
    end
    ribbon = world_path(pts, smooth: true).outlined(CORAL, width: 4.5)

    accents = ribbon + all_elements[13..].map(&:to_art).reduce(:+) +
              circle(14 + 2.0 * w1).colored(CREAM).move(down: -124 + 7.0 * w1) +
              circle(7 + 1.5 * w2).colored(CORAL).move(down: -124 + 7.0 * w1)

    { backdrop:, solids:, accents: }
  end
end
