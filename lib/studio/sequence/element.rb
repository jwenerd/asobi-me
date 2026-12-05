# frozen_string_literal: true

module Studio
  class Sequence
    # Primitive shapes supported by `Element#to_art` and `SwarmMorph`.
    ELEMENT_SHAPES = %i[circle square rect pill arch diamond petal star].freeze

    # Immutable geometric element descriptor used by `SwarmMorph` transitions (and
    # optionally shared directly with a scene's own `#render(t)` geometry).
    Element = Data.define(
      :x, :y, :radius, :color, :opacity, :shape, :rotation, :width, :height
    ) do
      # Constructs a normalized `Element`. `width` and `height` default to `2 * radius`
      # when omitted; `:circle`, `:diamond`, and `:star` use `radius`, while `:rect`,
      # `:pill`, `:arch`, and `:petal` use `width`/`height` (`:square` uses the larger).
      def self.build(
        x: 0.0,
        y: 0.0,
        radius: 8.0,
        color: "#ffffff",
        opacity: 1.0,
        shape: :circle,
        rotation: 0.0,
        width: nil,
        height: nil
      )
        sym = shape.to_sym
        raise ArgumentError, "Unknown Element shape: #{shape.inspect}" unless ELEMENT_SHAPES.include?(sym)

        r = Float(radius)
        new(
          x:        Float(x),
          y:        Float(y),
          radius:   r,
          color:    color.to_s,
          opacity:  Ease.clamp(opacity),
          shape:    sym,
          rotation: Float(rotation),
          width:    Float(width || r * 2.0),
          height:   Float(height || r * 2.0)
        )
      end

      # Interpolates between `from_el` and `to_el` over `u` in `[0.0, 1.0]`:
      # - Position follows a perpendicular sine-arch arc (`swirl * dist * dir`, peaking at `u = 0.5`).
      # - Shape performs a 3-phase handoff (`< 0.35` source -> `0.35..0.65` `:circle` seed bead -> `> 0.65` target).
      # - Color blends perceptually via `Ease.lerp_color` (OKLab); dimensions clamp above zero.
      def self.interpolate(from_el, to_el, u, swirl: 0.0, dir: 1.0)
        c = Ease.clamp(u)
        dx = to_el.x - from_el.x
        dy = to_el.y - from_el.y
        dist = Math.hypot(dx, dy)
        arc_amp = Math.sin(Math::PI * c) * Float(swirl) * dist * Float(dir)

        if dist > 1e-4
          px = -dy / dist
          py = dx / dist
        else
          px = 0.0
          py = -1.0
        end

        x = Ease.lerp(from_el.x, to_el.x, c) + px * arc_amp
        y = Ease.lerp(from_el.y, to_el.y, c) + py * arc_amp

        shape = if c < 0.35
                  from_el.shape
                elsif c > 0.65
                  to_el.shape
                else
                  :circle
                end

        # Minimum size floors (`0.5` / `1.0`) prevent degenerate zero-area SVG primitives.
        build(
          x:,
          y:,
          radius:   [Ease.lerp(from_el.radius, to_el.radius, c), 0.5].max,
          color:    Ease.lerp_color(from_el.color, to_el.color, c),
          opacity:  Ease.lerp(from_el.opacity, to_el.opacity, c),
          shape:,
          rotation: Ease.lerp(from_el.rotation, to_el.rotation, c),
          width:    [Ease.lerp(from_el.width, to_el.width, c), 1.0].max,
          height:   [Ease.lerp(from_el.height, to_el.height, c), 1.0].max
        )
      end

      # Materializes this descriptor into an `Asobi::Art` centered at `(x, y)`.
      def to_art
        # Cull sub-pixel or near-invisible particles early to keep SVG output compact.
        return Asobi.nothing if opacity <= 0.005 || radius <= 0.05

        pic =
          case shape
          when :circle
            Asobi.circle(radius)
          when :square
            Asobi.square([width, height].max)
          when :rect
            Asobi.rect(width, height)
          when :pill
            pill_art(width, height)
          when :arch
            arch_art(width, height)
          when :diamond
            # Inscribed diagonal of `radius * sqrt(2)` matches circle half-extent.
            Asobi.square(radius * 1.414).rotate(45)
          when :petal
            # `Asobi.petal` anchors at its base; shift down so the petal rotates around its midpoint.
            Asobi.petal(height, width).move(down: height / 2.0)
          when :star
            Asobi.star(points: 6, radius:, inner: radius * 0.45)
          end

        pic = pic.rotate(rotation) unless rotation.abs < 1e-4
        pic = pic.colored(color)
        pic = pic.opacity(opacity) if opacity < 0.995
        pic.move(right: x, down: y)
      end

      private

      # Capsule built from a center rect capped with two end circles (collapses to a circle when `span <= 0.01`).
      def pill_art(w, h)
        if w >= h
          r = h / 2.0
          span = [w - h, 0.0].max
          return Asobi.circle(r) if span <= 0.01

          Asobi.rect(span, h) + Asobi.circle(r).move(left: span / 2.0) + Asobi.circle(r).move(right: span / 2.0)
        else
          r = w / 2.0
          span = [h - w, 0.0].max
          return Asobi.circle(r) if span <= 0.01

          Asobi.rect(w, span) + Asobi.circle(r).move(up: span / 2.0) + Asobi.circle(r).move(down: span / 2.0)
        end
      end

      # Flat-bottomed arch built from a top dome circle overlapping a rectangular base stem.
      def arch_art(w, h)
        r = w / 2.0
        stem_h = [h - r, 0.0].max
        top_offset = h / 2.0 - r
        dome = Asobi.circle(r).move(up: top_offset)
        return dome if stem_h <= 0.01

        dome + Asobi.rect(w, stem_h).move(down: (h - stem_h) / 2.0)
      end
    end
  end
end
