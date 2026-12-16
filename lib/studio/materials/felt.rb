# frozen_string_literal: true

module Studio
  module Materials
    # Cozy craft-felt fabric with heathered wool mottling, curved micro-fibers, and fuzzy edge.
    class Felt < Base
      def build_defs(id:, step:, canvas_size:, view_box: nil) # rubocop:disable Lint/UnusedMethodArgument
        freq = 0.06 / scale
        contrast = 0.30 * intensity
        offset = 1.0 - contrast * 0.5
        matrix = "#{fmt(contrast)} 0 0 0 #{fmt(offset)} " \
                 "0 #{fmt(contrast)} 0 0 #{fmt(offset)} " \
                 "0 0 #{fmt(contrast)} 0 #{fmt(offset)} " \
                 "0 0 0 1 0"
        noise_seed = seed + Integer(step) * 19

        disp_markup, out_ref = edge_displacement_primitives(
          in_ref:        "felt_fill",
          step:,
          base_freq:     0.12,
          octaves_count: 2,
          max_scale:     8.5
        )

        [
          %(<filter id="#{id}" #{filter_region_attrs(view_box:)}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(freq)}" ),
          %(numOctaves="#{octaves(3)}" seed="#{noise_seed}" stitchTiles="stitch" result="felt_n"/>),
          %(<feColorMatrix in="felt_n" type="matrix" values="#{matrix}" result="felt_m"/>),
          %(<feBlend mode="multiply" in="SourceGraphic" in2="felt_m" result="felt_b"/>),
          %(<feComposite in="felt_b" in2="SourceAlpha" operator="in" result="felt_fill"/>),
          disp_markup,
          %(<feMerge><feMergeNode in="#{out_ref}"/></feMerge></filter>)
        ].join
      end

      def filter_attr(id:)
        "url(##{id})"
      end

      def build_clipped_overlay(rng:, bbox:, step: 0, id: nil) # rubocop:disable Lint/UnusedMethodArgument
        bx, by, bw, bh = bbox
        return nil unless bw.positive? && bh.positive? && @options[:fiber_density].positive?

        area = bw * bh
        base_count = ((area / 280.0) * @options[:fiber_density]).round.clamp(4, 300)
        count = quality == :light ? [(base_count * 0.5).round, 1].max : base_count

        light = Studio::Color.tint(@options[:fiber_color], 0.28)
        dark = Studio::Color.shade(@options[:fiber_color], 0.28)
        op_scale = 0.35 + 0.55 * intensity
        sw = 0.9 * scale

        Array.new(count) do |idx|
          x0 = bx + rng.rand * bw
          y0 = by + rng.rand * bh
          len = (4.0 + rng.rand * 5.0) * scale
          ang = rng.rand * Math::PI * 2.0
          x1 = x0 + Math.cos(ang) * len
          y1 = y0 + Math.sin(ang) * len
          bend = (rng.rand - 0.5) * len * 0.85
          qx = (x0 + x1) * 0.5 - Math.sin(ang) * bend
          qy = (y0 + y1) * 0.5 + Math.cos(ang) * bend
          f_col = idx.even? ? light : dark
          f_op = (0.35 + rng.rand * 0.40) * op_scale
          %(<path d="M #{fmt(x0)} #{fmt(y0)} Q #{fmt(qx)} #{fmt(qy)} #{fmt(x1)} #{fmt(y1)}" ) +
            %(fill="none" stroke="#{f_col}" stroke-width="#{fmt(sw)}" stroke-linecap="round" opacity="#{fmt(f_op)}"/>)
        end.join
      end

      private

      def specific_default_options
        {
          color:          "#4A7C59",
          fiber_color:    "#6B9E78",
          fiber_density:  0.5,
          edge_roughness: 0.3
        }
      end

      def validate_specific_options(opts)
        {
          fiber_color:   validate_hex(opts[:fiber_color], :fiber_color),
          fiber_density: validate_float_range(opts[:fiber_density], :fiber_density, min: 0.0, max: 1.0)
        }
      end
    end
  end
end
