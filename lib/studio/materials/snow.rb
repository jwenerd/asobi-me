# frozen_string_literal: true

module Studio
  module Materials
    # Soft powdery packed snow with cool-tinted micro-grain and deterministic 4-point glints.
    class Snow < Base
      def build_defs(id:, step:, canvas_size:, view_box: nil) # rubocop:disable Lint/UnusedMethodArgument
        freq = 0.12 / scale
        noise_seed = seed + Integer(step) * 13
        tr, tg, tb = Studio::Color.hex_to_rgb(@options[:tint]).map { |ch| ch / 255.0 }
        alpha_scale = 0.72 * intensity
        alpha_bias = -0.10 * intensity
        matrix = "0 0 0 0 #{fmt(tr)} " \
                 "0 0 0 0 #{fmt(tg)} " \
                 "0 0 0 0 #{fmt(tb)} " \
                 "0 0 0 #{fmt(alpha_scale)} #{fmt(alpha_bias)}"

        disp_markup, out_ref = edge_displacement_primitives(
          in_ref:        "snow_fill",
          step:,
          base_freq:     0.03,
          octaves_count: 2,
          max_scale:     10.0
        )

        [
          %(<filter id="#{id}" #{filter_region_attrs(view_box:)}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(freq)}" ),
          %(numOctaves="#{octaves(3)}" seed="#{noise_seed}" stitchTiles="stitch" result="snow_n"/>),
          %(<feColorMatrix in="snow_n" type="matrix" values="#{matrix}" result="snow_tint"/>),
          %(<feMerge result="snow_merged"><feMergeNode in="SourceGraphic"/><feMergeNode in="snow_tint"/></feMerge>),
          %(<feComposite in="snow_merged" in2="SourceAlpha" operator="in" result="snow_fill"/>),
          disp_markup,
          %(<feMerge><feMergeNode in="#{out_ref}"/></feMerge></filter>)
        ].join
      end

      def filter_attr(id:)
        "url(##{id})"
      end

      def build_clipped_overlay(rng:, bbox:, step: 0, id: nil) # rubocop:disable Lint/UnusedMethodArgument
        bx, by, bw, bh = bbox
        return nil unless bw.positive? && bh.positive? && @options[:sparkle_density].positive?

        area = bw * bh
        base_count = ((area / 560.0) * @options[:sparkle_density]).round.clamp(2, 160)
        count = quality == :light ? [(base_count * 0.5).round, 1].max : base_count

        pos_rng = rng_for(step: 0, salt: :snow_positions)
        twinkle_rng = rng_for(step: Integer(step), salt: :snow_twinkle)

        Array.new(count) do |idx|
          gx = bx + pos_rng.rand * bw
          gy = by + pos_rng.rand * bh
          base_r = (2.4 + pos_rng.rand * 3.0) * scale
          phase_on = boil_fps ? twinkle_rng.rand > 0.35 : true
          twinkle_boost = if boil_fps
                            phase_on ? 1.0 : 0.38
                          else
                            1.0
                          end
          r = base_r * (0.75 + 0.40 * twinkle_boost)
          op = (0.45 + twinkle_rng.rand * 0.55) * twinkle_boost * (0.50 + 0.50 * intensity)
          glint_color = idx.even? ? "#FFFFFF" : "#E8F6FF"
          halo = %(<circle cx="#{fmt(gx)}" cy="#{fmt(gy)}" r="#{fmt(r * 0.60)}" ) \
                 "fill=\"#7BC6F2\" opacity=\"#{fmt(op * 0.48)}\"/>"
          d = "M #{fmt(gx)} #{fmt(gy - r)} " \
              "Q #{fmt(gx)} #{fmt(gy)} #{fmt(gx + r)} #{fmt(gy)} " \
              "Q #{fmt(gx)} #{fmt(gy)} #{fmt(gx)} #{fmt(gy + r)} " \
              "Q #{fmt(gx)} #{fmt(gy)} #{fmt(gx - r)} #{fmt(gy)} " \
              "Q #{fmt(gx)} #{fmt(gy)} #{fmt(gx)} #{fmt(gy - r)} Z"
          %(#{halo}<path d="#{d}" fill="#{glint_color}" opacity="#{fmt(op)}"/>)
        end.join
      end

      private

      def specific_default_options
        {
          color:           "#F3F8FC",
          tint:            "#9AC0E5",
          sparkle_density: 0.4,
          edge_roughness:  0.2
        }
      end

      def validate_specific_options(opts)
        {
          tint:            validate_hex(opts[:tint], :tint),
          sparkle_density: validate_float_range(opts[:sparkle_density], :sparkle_density, min: 0.0, max: 1.0)
        }
      end
    end
  end
end
