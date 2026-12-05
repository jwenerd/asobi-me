# frozen_string_literal: true

# Scene 4 (Warm Marigold): Architectural greenhouse arches framing swaying ribbons.
# Demonstrates `clipped_by` arch cutouts and both Tier 2 `#render_enter` and
# `#render_exit` choreography bridging cleanly back into Scene 1 (`SunBlocksScene`).
class ArchGardenScene < Studio::Sequence::Scene
  TAU = 2.0 * Math::PI
  Ease = Studio::Sequence::Ease

  MARIGOLD  = "#facc15"
  CREAM     = "#fdf6ec"
  CORAL     = "#ff4d2e"
  COBALT    = "#1d4ed8"
  EMERALD   = "#059669"
  BOTANICAL = "#047857"
  TEAL      = "#0d9488"
  MINT      = "#34d399"
  DEEP_INK  = "#102a43"

  ARCHES = [
    { x: -64.0, y: 60.0, w: 96.0, h: 192.0, frame: CREAM, bg: COBALT, ribbon: MINT, accent: CORAL, phase: 0.0 },
    { x: 64.0, y: 60.0, w: 96.0, h: 192.0, frame: CREAM, bg: DEEP_INK, ribbon: EMERALD, accent: MARIGOLD, phase: 2.1 },
    { x: 0.0, y: -122.0, w: 136.0, h: 136.0, frame: CORAL, bg: CREAM, ribbon: TEAL, accent: COBALT, phase: 4.2 }
  ].freeze

  def background = MARIGOLD

  def render(t)
    compose(t, arch_rise: 0.0, ribbon_scale: 1.0, alpha: 1.0)
  end

  def render_enter(t, u)
    e = Ease.out_cubic(u)
    arch_rise = Ease.lerp(180.0, 0.0, e)
    ribbon_scale = Ease.lerp(0.15, 1.0, Ease.smoothstep(u))
    compose(t, arch_rise:, ribbon_scale:, alpha: Ease.smoothstep(u))
  end

  def render_exit(t, u)
    e = Ease.in_cubic(u)
    ribbon_scale = Ease.lerp(1.0, 0.05, Ease.clamp(u * 1.3))
    arch_rise = Ease.lerp(0.0, -24.0, e)
    alpha = 1.0 - Ease.smoothstep(Ease.remap(u, 0.55, 1.0, 0.0, 1.0))
    compose(t, arch_rise:, ribbon_scale:, alpha:)
  end

  private

  def compose(t, arch_rise:, ribbon_scale:, alpha:)
    windows = ARCHES.map do |a|
      build_arch_window(a, t, ribbon_scale:)
    end.reduce(:+)

    # Crisp floating greenhouse sun-discs above/below
    w1 = Math.sin(TAU * t)
    suns = circle(18.0 + 2.0 * w1).colored(CORAL).move(right: -86, down: -186) +
           circle(14.0 - 2.0 * w1).colored(COBALT).move(right: 88, down: -186) +
           rect(224, 18).colored(BOTANICAL).move(down: 182)

    (windows + suns).move(down: arch_rise).opacity(alpha)
  end

  def build_arch_window(arch, t, ribbon_scale:)
    w = arch[:w]
    h = arch[:h]
    inner_w = w - 16.0
    inner_h = h - 16.0

    outer_plate = arch_shape(w, h).colored(arch[:frame])
    inner_bg = arch_shape(inner_w, inner_h).colored(arch[:bg])
    clip_mask = arch_shape(inner_w, inner_h).colored("#000000")

    # Kelp-like wavy botanical ribbons inside each arch window
    ribbons = [-18.0, 0.0, 18.0].each_with_index.map do |dx, idx|
      pts = Array.new(11) do |i|
        u = Float(i) / 10
        sway = (8.0 + 4.0 * idx) * Math.sin(TAU * t + u * Math::PI * 2.0 + arch[:phase] + idx)
        px = arch[:x] + dx + sway * (u**0.9)
        py = arch[:y] + inner_h / 2.0 - u * inner_h * ribbon_scale
        [px, py]
      end
      color = idx == 1 ? arch[:ribbon] : arch[:accent]
      world_path(pts, smooth: true).outlined(color, width: idx == 1 ? 7.0 : 4.5)
    end.reduce(:+)

    # Solid floating berry circles inside the window
    berry = circle(7.5).colored(arch[:accent]).move(
      right: arch[:x] + 14.0 * Math.cos(TAU * t + arch[:phase]),
      down:  arch[:y] - 12.0 + 16.0 * Math.sin(TAU * t + arch[:phase])
    )

    clipped = (ribbons + berry).clipped_by(clip_mask.move(right: arch[:x], down: arch[:y]))

    outer_plate.move(right: arch[:x], down: arch[:y]) +
      inner_bg.move(right: arch[:x], down: arch[:y]) +
      clipped
  end

  def arch_shape(w, h)
    r = w / 2.0
    stem_h = [h - r, 0.0].max
    top_offset = h / 2.0 - r
    dome = circle(r).move(up: top_offset)
    return dome if stem_h <= 0.01

    dome + rect(w, stem_h).move(down: (h - stem_h) / 2.0)
  end
end
