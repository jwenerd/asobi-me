# frozen_string_literal: true

# Scene 3 (Electric Cobalt): Counter-rotating geometric rings and wavy tendrils.
# Demonstrates closed `world_path(..., closed: true)` halos and Tier 2 `#render_exit`
# inward-tucking choreography (`Ease.in_back`).
class PetalOrbitScene < Studio::Sequence::Scene
  TAU = 2.0 * Math::PI
  Ease = Studio::Sequence::Ease

  COBALT   = "#1d4ed8"
  SKY      = "#60a5fa"
  MARIGOLD = "#facc15"
  SUN      = "#ffb703"
  CORAL    = "#ff4d2e"
  CREAM    = "#fdf6ec"
  MINT     = "#34d399"
  EMERALD  = "#059669"

  def background = COBALT

  def render(t)
    compose(t, spread: 1.0, inner_scale: 1.0, ring_alpha: 1.0)
  end

  def render_exit(t, u)
    e = Ease.in_back(u, overshoot: 1.1)
    spread = Ease.lerp(1.0, 0.12, Ease.clamp(u))
    inner_scale = Ease.lerp(1.0, 0.05, Ease.clamp(u))
    ring_alpha = 1.0 - Ease.smoothstep(Ease.remap(u, 0.45, 1.0, 0.0, 1.0))

    compose(t, spread:, inner_scale:, ring_alpha:).rotate(25.0 * e)
  end

  private

  def compose(t, spread:, inner_scale:, ring_alpha:)
    rot_cw = 360.0 * t
    rot_ccw = -360.0 * t

    # Outer golden wavy botanical halo
    tendril_pts = (0..48).map do |i|
      theta = TAU * Float(i) / 48
      r = (112.0 + 14.0 * Math.sin(6.0 * theta + TAU * 2.0 * t)) * spread
      [r * Math.cos(theta), r * Math.sin(theta)]
    end
    outer_tendril = world_path(tendril_pts, smooth: true, closed: true)
                      .outlined(MARIGOLD, width: 4.5)
                      .opacity(ring_alpha)

    # Outer orbiting solid geometric blooms
    outer_blooms = Array.new(6) do |i|
      theta = TAU * Float(i) / 6 + TAU * t
      cx = 104.0 * spread * Math.cos(theta)
      cy = 136.0 * spread * Math.sin(theta)
      color = i.even? ? CORAL : CREAM
      mini_bloom(color, i.even? ? MARIGOLD : MINT, 14.0 * inner_scale)
        .rotate(rot_ccw)
        .move(right: cx, down: cy)
    end.reduce(:+).opacity(ring_alpha)

    # Mid ring of solid marigold & mint pill-petals
    mid_petals = petal(length: 44 * inner_scale, width: 18 * inner_scale)
                   .colored(MARIGOLD)
                   .move(up: 34 * spread)
                   .repeat(10)
                   .in_fan
                   .rotate(rot_cw)
                   .opacity(ring_alpha)

    # Secondary staggered emerald petals
    alt_petals = petal(length: 34 * inner_scale, width: 14 * inner_scale)
                   .colored(MINT)
                   .move(up: 26 * spread)
                   .repeat(10)
                   .in_fan
                   .rotate(rot_ccw * 0.5 + 18.0)
                   .opacity(ring_alpha)

    # Crisp central Bauhaus sun flowerhead
    center_pulse = 1.0 + 0.1 * Math.sin(TAU * 2.0 * t)
    center = circle(34.0 * center_pulse * inner_scale).colored(CORAL) +
             ring(radius: 24.0 * inner_scale, thickness: 6.0 * inner_scale).colored(CREAM) +
             circle(13.0 * center_pulse * inner_scale).colored(SUN)

    # Upper & lower crisp decorative wave accents
    top_wave = wave(length: 160, height: 18, waves: 3)
                 .outlined(SKY, width: 4.0)
                 .move(up: 182 * spread)
                 .opacity(ring_alpha)
    bot_wave = wave(length: 160, height: 18, waves: 3)
                 .outlined(MINT, width: 4.0)
                 .move(down: 182 * spread)
                 .opacity(ring_alpha)

    top_wave + bot_wave + outer_tendril + alt_petals + mid_petals + outer_blooms + center
  end

  def mini_bloom(petal_color, core_color, size)
    return Asobi.nothing if size <= 0.5

    petal(length: size, width: size * 0.55).colored(petal_color).repeat(5).in_fan +
      circle(size * 0.35).colored(core_color)
  end
end
