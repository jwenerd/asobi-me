# frozen_string_literal: true

module Studio
  module Materials
    # Matte, hand-molded clay with tonal mottling, mineral speckles, and optional organic edge.
    class Clay < Base
      def build_defs(id:, step:, canvas_size:, view_box: nil) # rubocop:disable Lint/UnusedMethodArgument
        freq = 0.035 / scale
        contrast = @options[:grain] * intensity * 0.45
        offset = 1.0 - contrast * 0.5
        matrix = "#{fmt(contrast)} 0 0 0 #{fmt(offset)} " \
                 "0 #{fmt(contrast)} 0 0 #{fmt(offset)} " \
                 "0 0 #{fmt(contrast)} 0 #{fmt(offset)} " \
                 "0 0 0 1 0"
        noise_seed = seed + Integer(step) * 17

        disp_markup, out_ref = edge_displacement_primitives(
          in_ref:        "clay_fill",
          step:,
          base_freq:     0.025,
          octaves_count: 2,
          max_scale:     14.0
        )

        [
          %(<filter id="#{id}" #{filter_region_attrs(view_box:)}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(freq)}" ),
          %(numOctaves="#{octaves(3)}" seed="#{noise_seed}" stitchTiles="stitch" result="clay_n"/>),
          %(<feColorMatrix in="clay_n" type="matrix" values="#{matrix}" result="clay_mottle"/>),
          %(<feBlend mode="multiply" in="SourceGraphic" in2="clay_mottle" result="clay_blend"/>),
          %(<feComposite in="clay_blend" in2="SourceAlpha" operator="in" result="clay_fill"/>),
          disp_markup,
          %(<feMerge><feMergeNode in="#{out_ref}"/></feMerge></filter>)
        ].join
      end

      def filter_attr(id:)
        "url(##{id})"
      end

      def build_clipped_overlay(rng:, bbox:, step: 0) # rubocop:disable Lint/UnusedMethodArgument
        bx, by, bw, bh = bbox
        return nil unless bw.positive? && bh.positive? && @options[:speckle_density].positive?

        area = bw * bh
        base_count = ((area / 420.0) * @options[:speckle_density]).round.clamp(2, 220)
        count = quality == :light ? [(base_count * 0.5).round, 1].max : base_count

        dark = Studio::Color.shade(color, 0.38)
        light = Studio::Color.tint(color, 0.32)
        op_base = 0.20 + 0.45 * intensity

        Array.new(count) do |idx|
          sx = bx + rng.rand * bw
          sy = by + rng.rand * bh
          sr = (0.7 + rng.rand * 1.1) * scale
          sc = idx.even? ? dark : light
          sop = op_base * (0.65 + rng.rand * 0.35)
          %(<circle cx="#{fmt(sx)}" cy="#{fmt(sy)}" r="#{fmt(sr)}" fill="#{sc}" opacity="#{fmt(sop)}"/>)
        end.join
      end

      private

      def specific_default_options
        {
          color:           "#C96A4B",
          grain:           0.45,
          speckle_density: 0.35,
          edge_roughness:  0.25
        }
      end

      def validate_specific_options(opts)
        {
          grain:           validate_float_range(opts[:grain], :grain, min: 0.0, max: 1.0),
          speckle_density: validate_float_range(opts[:speckle_density], :speckle_density, min: 0.0, max: 1.0)
        }
      end
    end
  end
end
