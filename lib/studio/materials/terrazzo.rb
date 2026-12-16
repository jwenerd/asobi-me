# frozen_string_literal: true

module Studio
  module Materials
    # Matte plaster matrix embedded with irregular angular aggregate stone chips.
    class Terrazzo < Base
      DEFAULT_CHIP_COLORS = %w[#D96B43 #2E5A6B #E2B34B #3A3633 #8FA68E].freeze

      def build_defs(id:, step:, canvas_size:, view_box: nil) # rubocop:disable Lint/UnusedMethodArgument
        freq = 0.22 / scale
        contrast = 0.16 * intensity
        offset = 1.0 - contrast * 0.5
        matrix = "#{fmt(contrast)} 0 0 0 #{fmt(offset)} " \
                 "0 #{fmt(contrast)} 0 0 #{fmt(offset)} " \
                 "0 0 #{fmt(contrast)} 0 #{fmt(offset)} " \
                 "0 0 0 1 0"
        noise_seed = seed + Integer(step) * 11

        disp_markup, out_ref = edge_displacement_primitives(
          in_ref:        "terrazzo_fill",
          step:,
          base_freq:     0.025,
          octaves_count: 2,
          max_scale:     10.0
        )

        [
          %(<filter id="#{id}" #{filter_region_attrs(view_box:)}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(freq)}" ),
          %(numOctaves="#{octaves(2)}" seed="#{noise_seed}" stitchTiles="stitch" result="tz_n"/>),
          %(<feColorMatrix in="tz_n" type="matrix" values="#{matrix}" result="tz_m"/>),
          %(<feBlend mode="multiply" in="SourceGraphic" in2="tz_m" result="tz_b"/>),
          %(<feComposite in="tz_b" in2="SourceAlpha" operator="in" result="terrazzo_fill"/>),
          disp_markup,
          %(<feMerge><feMergeNode in="#{out_ref}"/></feMerge></filter>)
        ].join
      end

      def filter_attr(id:)
        "url(##{id})"
      end

      def build_clipped_overlay(rng:, bbox:, step: 0, id: nil) # rubocop:disable Lint/UnusedMethodArgument
        bx, by, bw, bh = bbox
        return nil unless bw.positive? && bh.positive? && @options[:density].positive?

        chip_sz = @options[:chip_scale] * scale
        pitch = (28.0 * chip_sz) / (0.45 + @options[:density] * 0.90)
        pitch *= Math.sqrt(2.0) if quality == :light

        cols = [(bw / pitch).ceil, 1].max
        rows = [(bh / pitch).ceil, 1].max
        colors = @options[:chip_colors]
        chip_op = 0.45 + 0.50 * intensity

        chips = []
        rows.times do |row|
          cols.times do |col|
            next if rng.rand > 0.85

            cx = bx + (col + 0.15 + rng.rand * 0.70) * (bw / cols)
            cy = by + (row + 0.15 + rng.rand * 0.70) * (bh / rows)
            vertices = 4 + rng.rand(3)
            rot = rng.rand * Math::PI * 2.0
            aspect = 0.65 + rng.rand * 0.75
            base_r = (3.8 + rng.rand * 5.8) * chip_sz

            pts = Array.new(vertices) do |vi|
              ang = rot + (Float(vi) / vertices) * Math::PI * 2.0 + (rng.rand - 0.5) * 0.35
              rad = base_r * (0.65 + rng.rand * 0.55)
              lx = Math.cos(ang) * rad * aspect
              ly = Math.sin(ang) * rad / aspect
              "#{fmt(cx + lx)},#{fmt(cy + ly)}"
            end.join(" ")

            col_hex = colors[rng.rand(colors.size)]
            op = chip_op * (0.82 + rng.rand * 0.18)
            chips << %(<polygon points="#{pts}" fill="#{col_hex}" opacity="#{fmt(op)}"/>)
          end
        end

        chips.join
      end

      private

      def specific_default_options
        {
          color:          "#F2ECE1",
          chip_colors:    DEFAULT_CHIP_COLORS,
          chip_scale:     1.0,
          density:        0.55,
          edge_roughness: 0.0
        }
      end

      def validate_specific_options(opts)
        raw_colors = opts[:chip_colors]
        unless raw_colors.is_a?(Array) && !raw_colors.empty?
          raise ArgumentError, "chip_colors must be a non-empty Array of hex strings"
        end

        {
          chip_colors: raw_colors.map { |c| validate_hex(c, :chip_color) }.freeze,
          chip_scale:  validate_positive_float(opts[:chip_scale], :chip_scale),
          density:     validate_float_range(opts[:density], :density, min: 0.0, max: 1.0)
        }
      end
    end
  end
end
