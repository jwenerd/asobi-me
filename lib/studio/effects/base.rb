# frozen_string_literal: true

module Studio
  module Effects
    # Structured SVG layer bundle returned by `Studio::Effects::Base#render`.
    #
    # - `defs_svg`:      Raw SVG `<filter>`, `<radialGradient>`, etc. definitions.
    # - `substrate_svg`: Background surface markup rendered behind artwork.
    # - `artwork_attrs`: Hash of attributes applied to the artwork wrapper `<g>`.
    # - `artwork_wrap`:  Optional Proc/lambda `->(inner_svg) { ... }` for multi-pass artwork transforms.
    # - `overlay_svg`:   Foreground lighting, specular creases, scanlines, or vignette rendered over artwork.
    LayerSet = Data.define(:defs_svg, :substrate_svg, :artwork_attrs, :artwork_wrap, :overlay_svg) do
      def initialize(
        defs_svg: "",
        substrate_svg: "",
        artwork_attrs: {}.freeze,
        artwork_wrap: nil,
        overlay_svg: ""
      )
        super(
          defs_svg:      defs_svg.to_s,
          substrate_svg: substrate_svg.to_s,
          artwork_attrs: artwork_attrs.freeze,
          artwork_wrap:,
          overlay_svg:   overlay_svg.to_s
        )
      end
    end

    # Abstract base contract for all opt-in canvas surface and post-process effects.
    class Base
      HEX_PATTERN = /\A#[0-9a-fA-F]{6}\z/

      # Renders the effect layers for the target coordinate space (`[x, y, width, height]`)
      # at normalized phase `t` (`0.0..1.0`) and integer `frame` index.
      def render(width:, height:, x: 0.0, y: 0.0, t: 0.0, frame: 0)
        raise NotImplementedError, "#{self.class}#render must be implemented"
      end

      # Returns `true` when the effect produces identical output across frames (`t` / `frame`),
      # allowing renderers to compute `LayerSet` once per run/segment.
      def static?
        true
      end

      # Deterministic string key representing this effect configuration for cache digests.
      def cache_key
        raise NotImplementedError, "#{self.class}#cache_key must be implemented"
      end

      private

      def fmt(num)
        str = format("%.4f", Float(num)).sub(/\.?0+\z/, "")
        str == "-0" ? "0" : str
      end

      def validate_unit_float(value, name)
        validate_float_range(value, name, min: 0.0, max: 1.0)
      end

      def validate_float_range(value, name, min:, max:)
        raise ArgumentError, "#{name} must be Numeric, got #{value.inspect}" unless value.is_a?(Numeric)

        val = Float(value)
        unless val.finite? && val >= min && val <= max
          raise ArgumentError, "#{name} must be between #{min} and #{max}, got #{value.inspect}"
        end

        val
      end

      def validate_boil(boil)
        return nil if boil.nil?

        unless boil.is_a?(Integer)
          raise ArgumentError, "boil must be nil or a non-negative Integer, got #{boil.inspect}"
        end
        raise ArgumentError, "boil must be >= 0, got #{boil.inspect}" if boil.negative?

        boil.zero? ? nil : boil
      end

      def resolve_named_hex(value, table:, label:)
        if value.is_a?(Symbol)
          return table.fetch(value) do
            raise ArgumentError, "Unknown #{label}: #{value.inspect} (known: #{table.keys.join(', ')})"
          end
        end

        str = value.to_s
        return table[str.to_sym] if table.key?(str.to_sym)
        return str.upcase if HEX_PATTERN.match?(str)

        raise ArgumentError, "Invalid #{label} #{value.inspect}: expected #{table.keys.join(', ')} or '#rrggbb'"
      end

      def validate_dimensions!(width, height, label: self.class.name.split("::").last)
        vw = Float(width)
        vh = Float(height)
        unless vw.finite? && vh.finite? && vw.positive? && vh.positive?
          raise ArgumentError, "#{label} render width and height must be positive"
        end

        [vw, vh]
      end
    end
  end
end
