# frozen_string_literal: true

module Studio
  module Materials
    # Tactile hand-molded clay backed by a seamless clay relief texture (`:clay_plaster`),
    # optional 3D diffuse shading, mineral speckles, and an organic displaced silhouette.
    class Clay < Texture
      def initialize(**options)
        opts = options.dup
        opts[:source] = opts.delete(:texture) if opts.key?(:texture) && !opts.key?(:source)
        super(**opts)
      end

      def build_clipped_overlay(rng:, bbox:, step: 0, id: nil)
        base_overlay = super
        bx, by, bw, bh = bbox
        return base_overlay unless bw.positive? && bh.positive? && @options[:speckle_density].positive?

        area = bw * bh
        base_count = ((area / 420.0) * @options[:speckle_density]).round.clamp(2, 220)
        count = quality == :light ? [(base_count * 0.5).round, 1].max : base_count

        tint_base = color || "#C96A4B"
        dark = Studio::Color.shade(tint_base, 0.38)
        light = Studio::Color.tint(tint_base, 0.32)
        op_base = 0.18 + 0.38 * intensity

        speckles = Array.new(count) do |idx|
          sx = bx + rng.rand * bw
          sy = by + rng.rand * bh
          sr = (0.65 + rng.rand * 1.0) * scale
          sc = idx.even? ? dark : light
          sop = op_base * (0.60 + rng.rand * 0.40)
          %(<circle cx="#{fmt(sx)}" cy="#{fmt(sy)}" r="#{fmt(sr)}" fill="#{sc}" opacity="#{fmt(sop)}"/>)
        end.join

        "#{base_overlay}#{speckles}"
      end

      private

      def overlay_opacity
        (intensity * (0.55 + 0.45 * @options[:grain])).clamp(0.0, 1.0)
      end

      def edge_octaves
        3
      end

      def specific_default_options
        super.merge(
          source:          :clay_plaster,
          color:           "#C96A4B",
          blend:           :soft_light,
          desaturate:      :auto,
          tile_size:       110.0,
          lighting:        0.42,
          edge_roughness:  0.25,
          intensity:       0.80,
          grain:           0.45,
          speckle_density: 0.28
        )
      end

      def validate_specific_options(opts)
        super.merge(
          grain:           validate_float_range(opts[:grain], :grain, min: 0.0, max: 1.0),
          speckle_density: validate_float_range(opts[:speckle_density], :speckle_density, min: 0.0, max: 1.0)
        )
      end
    end
  end
end
