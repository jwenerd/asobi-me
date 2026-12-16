# frozen_string_literal: true

module Studio
  module Materials
    # Clean, graphic Ben-Day / comic screen-tone dot grid using a pure SVG `<pattern>`.
    class Halftone < Base
      def uses_pattern?
        true
      end

      def edge_filter_only?
        true
      end

      def build_defs(id:, step:, canvas_size:, view_box: nil) # rubocop:disable Lint/UnusedMethodArgument
        p = @options[:pitch] * scale
        r = p * @options[:dot_size] * 0.5
        shift = Integer(step).zero? ? 0.0 : ((Integer(step) * 1.7) % p)
        dot_op = 0.40 + 0.60 * intensity

        pattern = [
          %(<pattern id="#{id}" width="#{fmt(p)}" height="#{fmt(p)}" patternUnits="userSpaceOnUse" ),
          %(patternTransform="rotate(#{fmt(@options[:angle])}) translate(#{fmt(shift)} #{fmt(shift)})">),
          %(<rect width="#{fmt(p)}" height="#{fmt(p)}" fill="#{@options[:bg_color]}"/>),
          %(<circle cx="#{fmt(p * 0.5)}" cy="#{fmt(p * 0.5)}" r="#{fmt(r)}" ),
          %(fill="#{@options[:color]}" opacity="#{fmt(dot_op)}"/>),
          "</pattern>"
        ].join

        return pattern unless @options[:edge_roughness].positive?

        disp_markup, out_ref = edge_displacement_primitives(
          in_ref:        "SourceGraphic",
          step:,
          base_freq:     0.04,
          octaves_count: 2,
          max_scale:     8.0
        )

        edge_filter = [
          %(<filter id="#{id}-edge" #{filter_region_attrs(view_box:)}>),
          disp_markup,
          %(<feMerge><feMergeNode in="#{out_ref}"/></feMerge></filter>)
        ].join

        "#{pattern}#{edge_filter}"
      end

      def base_fill_attr(id:)
        "url(##{id})"
      end

      def filter_attr(id:)
        @options[:edge_roughness].positive? ? "url(##{id}-edge)" : nil
      end

      private

      def specific_default_options
        {
          color:          "#E63946",
          bg_color:       "#FFF5E4",
          dot_size:       0.42,
          pitch:          10.0,
          angle:          22.5,
          edge_roughness: 0.0
        }
      end

      def validate_specific_options(opts)
        raise ArgumentError, "angle must be Numeric, got #{opts[:angle].inspect}" unless opts[:angle].is_a?(Numeric)

        {
          bg_color: validate_hex(opts[:bg_color], :bg_color),
          dot_size: validate_float_range(opts[:dot_size], :dot_size, min: 0.1, max: 0.9),
          pitch:    validate_positive_float(opts[:pitch], :pitch),
          angle:    Float(opts[:angle])
        }
      end
    end
  end
end
