# frozen_string_literal: true

module Studio
  module Effects
    # Woven Aida cloth & true cell-quantized cross-stitch needlework effect.
    # 1. Aligned Aida basket-weave cloth substrate with corner needle holes, fiber grain, and edge vignette.
    # 2. Cell-center quantized embroidery floss blocks shaped into plump, shaded X-stitches (`\` under `/`),
    #    cotton-thread specular sheen, optional frame-stepped `boil`, and soft stitch drop shadows.
    class CrossStitch < Base
      FABRICS = {
        ivory: "#F4EFE2",
        linen: "#E5DAC3",
        ecru:  "#F7F4EC",
        sage:  "#D6DFCE",
        navy:  "#1D273B"
      }.freeze

      attr_reader :fabric, :fabric_hex, :pitch, :relief, :weave, :aging, :boil, :seed

      def initialize(
        fabric: :ivory,
        pitch: 7.5,
        relief: 0.65,
        weave: 0.55,
        aging: 0.18,
        boil: nil,
        seed: 1
      )
        super()
        @fabric = if fabric.is_a?(Symbol) || (fabric.is_a?(String) && FABRICS.key?(fabric.to_sym))
                    fabric.to_sym
                  else
                    fabric.to_s
                  end
        @fabric_hex = resolve_named_hex(fabric, table: FABRICS, label: "cross_stitch fabric")
        @pitch = validate_float_range(pitch, :pitch, min: 1.8, max: 18.0)
        @relief = validate_unit_float(relief, :relief)
        @weave = validate_unit_float(weave, :weave)
        @aging = validate_unit_float(aging, :aging)
        @boil = validate_boil(boil)
        @seed = Integer(seed)
        freeze
      end

      def static?
        @boil.nil?
      end

      def effective_seed(frame = 0)
        static? ? @seed : @seed + (Integer(frame) / @boil)
      end

      def cache_key
        "cross_stitch(fabric=#{@fabric_hex},pitch=#{fmt(@pitch)},relief=#{fmt(@relief)}," \
          "weave=#{fmt(@weave)},aging=#{fmt(@aging)},boil=#{@boil || 'nil'},seed=#{@seed})"
      end

      def render(width:, height:, x: 0.0, y: 0.0, t: 0.0, frame: 0) # rubocop:disable Lint/UnusedMethodArgument
        vx = Float(x)
        vy = Float(y)
        vw, vh = validate_dimensions!(width, height, label: "CrossStitch")

        unit_scale = [vw, vh].min / 360.0
        freq_scale = [unit_scale, 0.25].max
        cell_px = @pitch * unit_scale
        eff_seed = effective_seed(frame)

        ids = {
          aida:   "asobi-fx-xstitch-aida-s#{eff_seed}",
          fiber:  "asobi-fx-xstitch-fiber-s#{eff_seed}",
          aging:  "asobi-fx-xstitch-aging-s#{eff_seed}",
          stitch: "asobi-fx-xstitch-stitch-s#{eff_seed}"
        }

        defs = +""
        substrate = +""
        rect_attrs = %(x="#{fmt(vx)}" y="#{fmt(vy)}" width="#{fmt(vw)}" height="#{fmt(vh)}")
        filter_region = %(filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB" #{rect_attrs})
        dark_fabric = dark_fabric?

        substrate << %(<rect #{rect_attrs} fill="#{@fabric_hex}"/>)

        if @weave.positive?
          defs << build_aida_pattern(ids[:aida], vx, vy, cell_px, dark_fabric)
          substrate << %(<rect #{rect_attrs} fill="url(##{ids[:aida]})"/>)

          defs << build_fiber_filter(ids[:fiber], filter_region, eff_seed, freq_scale)
          fiber_op = dark_fabric ? (0.05 + @weave * 0.10) : (0.05 + @weave * 0.09)
          fiber_blend = dark_fabric ? "soft-light" : "multiply"
          substrate << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:fiber]})" )
          substrate << %(opacity="#{fmt(fiber_op)}" style="mix-blend-mode:#{fiber_blend};"/>)
        end

        if @aging.positive?
          defs << build_aging_gradient(ids[:aging], dark_fabric)
          aging_blend = dark_fabric ? "normal" : "multiply"
          substrate << %(<rect #{rect_attrs} fill="url(##{ids[:aging]})" style="mix-blend-mode:#{aging_blend};"/>)
        end

        defs << build_stitch_filter(ids[:stitch], filter_region, vx, vy, cell_px, unit_scale, freq_scale, eff_seed)
        artwork_attrs = {
          "style"  => "mix-blend-mode:normal;",
          "filter" => "url(##{ids[:stitch]})"
        }

        LayerSet.new(
          defs_svg:      defs,
          substrate_svg: substrate,
          artwork_attrs:,
          artwork_wrap:  nil,
          overlay_svg:   ""
        )
      end

      private

      def dark_fabric?
        r, g, b = Studio::Color.hex_to_rgb(@fabric_hex)
        luma = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0
        luma < 0.35
      end

      def build_aida_pattern(id, origin_x, origin_y, cell_px, dark_fabric)
        c = cell_px
        edge_color = dark_fabric ? "#0B101B" : "#7D6E59"
        hi_color = "#FFFFFF"
        hole_color = dark_fabric ? "#070B13" : "#4A3F32"

        edge_op = @weave * (dark_fabric ? 0.36 : 0.28)
        strand_dark_op = @weave * (dark_fabric ? 0.20 : 0.17)
        strand_hi_op = @weave * (dark_fabric ? 0.10 : 0.34)
        hole_op = @weave * (dark_fabric ? 0.75 : 0.56)
        hole_r = [c * 0.085, 0.16].max
        sw_edge = [c * 0.06, 0.12].max
        sw_strand = [c * 0.055, 0.10].max

        holes = [[0.0, 0.0], [c, 0.0], [0.0, c], [c, c]].map do |hx, hy|
          %(<circle cx="#{fmt(hx)}" cy="#{fmt(hy)}" r="#{fmt(hole_r)}" fill="#{hole_color}" ) +
            %(opacity="#{fmt(hole_op)}"/>) +
            %(<circle cx="#{fmt(hx + hole_r * 0.35)}" cy="#{fmt(hy + hole_r * 0.35)}" r="#{fmt(hole_r * 0.55)}" ) +
            %(fill="#{hi_color}" opacity="#{fmt(strand_hi_op * 0.55)}"/>)
        end.join

        [
          %(<pattern id="#{id}" x="#{fmt(origin_x)}" y="#{fmt(origin_y)}" ),
          %(width="#{fmt(c)}" height="#{fmt(c)}" patternUnits="userSpaceOnUse">),
          %(<rect x="#{fmt(c * 0.14)}" y="#{fmt(c * 0.14)}" width="#{fmt(c * 0.72)}" height="#{fmt(c * 0.72)}" ),
          %(rx="#{fmt(c * 0.10)}" fill="#{hi_color}" opacity="#{fmt(strand_hi_op * 0.65)}"/>),
          %(<line x1="0" y1="0" x2="#{fmt(c)}" y2="0" stroke="#{edge_color}" ) +
            %(stroke-width="#{fmt(sw_edge)}" opacity="#{fmt(edge_op)}"/>),
          %(<line x1="0" y1="0" x2="0" y2="#{fmt(c)}" stroke="#{edge_color}" ) +
            %(stroke-width="#{fmt(sw_edge)}" opacity="#{fmt(edge_op)}"/>),
          %(<line x1="#{fmt(c * 0.34)}" y1="#{fmt(c * 0.16)}" x2="#{fmt(c * 0.34)}" y2="#{fmt(c * 0.84)}" ),
          %(stroke="#{edge_color}" stroke-width="#{fmt(sw_strand)}" opacity="#{fmt(strand_dark_op)}"/>),
          %(<line x1="#{fmt(c * 0.66)}" y1="#{fmt(c * 0.16)}" x2="#{fmt(c * 0.66)}" y2="#{fmt(c * 0.84)}" ),
          %(stroke="#{edge_color}" stroke-width="#{fmt(sw_strand)}" opacity="#{fmt(strand_dark_op)}"/>),
          %(<line x1="#{fmt(c * 0.16)}" y1="#{fmt(c * 0.34)}" x2="#{fmt(c * 0.84)}" y2="#{fmt(c * 0.34)}" ),
          %(stroke="#{edge_color}" stroke-width="#{fmt(sw_strand)}" opacity="#{fmt(strand_dark_op)}"/>),
          %(<line x1="#{fmt(c * 0.16)}" y1="#{fmt(c * 0.66)}" x2="#{fmt(c * 0.84)}" y2="#{fmt(c * 0.66)}" ),
          %(stroke="#{edge_color}" stroke-width="#{fmt(sw_strand)}" opacity="#{fmt(strand_dark_op)}"/>),
          holes,
          "</pattern>"
        ].join
      end

      def build_fiber_filter(id, filter_region, eff_seed, freq_scale)
        freq = 0.65 / freq_scale
        surface_scale = 0.4 + @weave * 0.75
        [
          %(<filter id="#{id}" #{filter_region}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(freq)}" numOctaves="3" ),
          %(seed="#{eff_seed}" result="cloth"/>),
          %(<feDiffuseLighting in="cloth" lighting-color="#FFFDF8" surfaceScale="#{fmt(surface_scale)}" result="lit">),
          %(<feDistantLight azimuth="40" elevation="58"/></feDiffuseLighting></filter>)
        ].join
      end

      def build_aging_gradient(id, dark_fabric)
        if dark_fabric
          [
            %(<radialGradient id="#{id}" cx="50%" cy="50%" r="72%">),
            %(<stop offset="48%" stop-color="#070B14" stop-opacity="0"/>),
            %(<stop offset="84%" stop-color="#070B14" stop-opacity="#{fmt(@aging * 0.25)}"/>),
            %(<stop offset="100%" stop-color="#04070D" stop-opacity="#{fmt(@aging * 0.55)}"/>),
            "</radialGradient>"
          ].join
        else
          [
            %(<radialGradient id="#{id}" cx="50%" cy="50%" r="72%">),
            %(<stop offset="48%" stop-color="#B89B72" stop-opacity="0"/>),
            %(<stop offset="84%" stop-color="#9A7B52" stop-opacity="#{fmt(@aging * 0.18)}"/>),
            %(<stop offset="100%" stop-color="#6F5333" stop-opacity="#{fmt(@aging * 0.38)}"/>),
            "</radialGradient>"
          ].join
        end
      end

      def build_stitch_filter(id, filter_region, origin_x, origin_y, cell_px, unit_scale, freq_scale, eff_seed)
        sample_size = [cell_px * 0.16, [cell_px * 0.34, 1.0 * unit_scale].min].max
        sample_ratio = [sample_size / cell_px, 0.45].min
        gap = [cell_px * 0.06, [cell_px * 0.10, 0.35 * unit_scale].min].max
        dilate_r = [(cell_px - sample_size - gap) * 0.5, 0.20 * unit_scale].max
        pitch_scale = [@pitch / 7.5, 1.0].min.clamp(0.32, 1.0)

        tile_attrs = %(x="#{fmt(origin_x)}" y="#{fmt(origin_y)}" width="#{fmt(cell_px)}" ) +
                     %(height="#{fmt(cell_px)}" preserveAspectRatio="none")

        primitives = +""
        primitives << %(<feImage href="#{sample_tile_uri(sample_ratio)}" #{tile_attrs} result="xs_dot"/>)
        primitives << %(<feTile in="xs_dot" result="xs_grid"/>)
        primitives << %(<feComposite in="SourceGraphic" in2="xs_grid" operator="in" result="xs_sampled"/>)
        primitives << %(<feMorphology in="xs_sampled" operator="dilate" radius="#{fmt(dilate_r)}" result="xs_blocks"/>)
        primitives << %(<feComponentTransfer in="xs_blocks" result="xs_quant">)
        primitives << %(<feFuncA type="linear" slope="1.65" intercept="-0.28"/></feComponentTransfer>)

        primitives << %(<feImage href="#{stitch_shade_tile_uri}" #{tile_attrs} result="xs_mask_tile"/>)
        primitives << %(<feTile in="xs_mask_tile" result="xs_mask"/>)
        primitives << %(<feComposite in="xs_quant" in2="xs_mask" operator="in" result="xs_flat"/>)

        # Mask shade tile to occupied cells BEFORE multiplying so empty cloth remains transparent
        primitives << %(<feComposite in="xs_mask" in2="xs_flat" operator="in" result="xs_active_shade"/>)
        primitives << %(<feBlend in="xs_flat" in2="xs_active_shade" mode="multiply" result="xs_shaded"/>)
        current = "xs_shaded"

        if @relief.positive?
          primitives << %(<feImage href="#{stitch_spec_tile_uri}" #{tile_attrs} result="xs_spec_tile"/>)
          primitives << %(<feTile in="xs_spec_tile" result="xs_spec"/>)
          primitives << %(<feComposite in="xs_spec" in2="xs_flat" operator="in" result="xs_active_spec"/>)
          primitives << %(<feBlend in="#{current}" in2="xs_active_spec" mode="screen" result="xs_lit"/>)
          current = "xs_lit"
        end

        unless static?
          boil_freq = 0.55 / freq_scale
          boil_scale = 0.45 * unit_scale * pitch_scale
          primitives << %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(boil_freq)}" numOctaves="2" )
          primitives << %(seed="#{eff_seed + 41}" result="xs_boil_n"/>)
          primitives << %(<feDisplacementMap in="#{current}" in2="xs_boil_n" scale="#{fmt(boil_scale)}" )
          primitives << %(xChannelSelector="R" yChannelSelector="G" result="xs_boiled"/>)
          current = "xs_boiled"
        end

        if @relief.positive?
          dx = 0.55 * unit_scale * pitch_scale
          dy = 0.75 * unit_scale * pitch_scale
          blur = 0.5 * unit_scale * pitch_scale
          shadow_op = 0.18 + @relief * 0.24
          primitives << %(<feDropShadow in="#{current}" dx="#{fmt(dx)}" dy="#{fmt(dy)}" )
          primitives << %(stdDeviation="#{fmt(blur)}" flood-color="#120E0A" flood-opacity="#{fmt(shadow_op)}"/>)
        end

        %(<filter id="#{id}" #{filter_region}>#{primitives}</filter>)
      end

      def sample_tile_uri(sample_ratio)
        w = [64.0 * sample_ratio, 4.0].max
        offset = (64.0 - w) * 0.5
        rect_tag = %(<rect x="#{fmt(offset)}" y="#{fmt(offset)}" width="#{fmt(w)}" height="#{fmt(w)}" fill="#FFFFFF"/>)
        svg = %(<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">#{rect_tag}</svg>)
        encode_svg_uri(svg)
      end

      def stitch_shade_tile_uri
        # Contrast across thread width scales gently with @relief
        hi_hex = Studio::Color.lerp("#EFEFEF", "#FFFFFF", @relief)
        mid_hex = Studio::Color.lerp("#E4E4E4", "#DCDCDC", @relief)
        edge_hex = Studio::Color.lerp("#CCCCCC", "#88827A", @relief)
        bot_mid = Studio::Color.lerp("#D2D2D2", "#9E9A93", @relief)
        bot_end = Studio::Color.lerp("#CBCBCB", "#B0ACA5", @relief)
        cross_op = fmt(0.16 + @relief * 0.32)
        ply_op = fmt(0.10 + @relief * 0.18)

        svg = <<~SVG.gsub(/\s+/, " ").strip
          <svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
            <defs>
              <linearGradient id="g_bot" x1="10" y1="10" x2="54" y2="54" gradientUnits="userSpaceOnUse">
                <stop offset="0%" stop-color="#{bot_end}"/>
                <stop offset="38%" stop-color="#{bot_mid}"/>
                <stop offset="50%" stop-color="#{edge_hex}"/>
                <stop offset="62%" stop-color="#{bot_mid}"/>
                <stop offset="100%" stop-color="#{bot_end}"/>
              </linearGradient>
              <linearGradient id="g_top" x1="16" y1="16" x2="48" y2="48" gradientUnits="userSpaceOnUse">
                <stop offset="0%" stop-color="#{edge_hex}"/>
                <stop offset="32%" stop-color="#{hi_hex}"/>
                <stop offset="56%" stop-color="#{mid_hex}"/>
                <stop offset="100%" stop-color="#{edge_hex}"/>
              </linearGradient>
            </defs>
            <line x1="10" y1="10" x2="54" y2="54" stroke="url(#g_bot)" stroke-width="19" stroke-linecap="round"/>
            <line x1="20" y1="20" x2="44" y2="44" stroke="#443E37" stroke-width="14" stroke-linecap="round" opacity="#{cross_op}"/>
            <line x1="10" y1="54" x2="54" y2="10" stroke="url(#g_top)" stroke-width="19" stroke-linecap="round"/>
            <line x1="8" y1="51" x2="51" y2="8" stroke="#5A524A" stroke-width="1.2" opacity="#{ply_op}"/>
            <line x1="13" y1="56" x2="56" y2="13" stroke="#5A524A" stroke-width="1.2" opacity="#{ply_op}"/>
          </svg>
        SVG
        encode_svg_uri(svg)
      end

      def stitch_spec_tile_uri
        bot_op = fmt(@relief * 0.20)
        top_op = fmt(@relief * 0.36)
        svg = <<~SVG.gsub(/\s+/, " ").strip
          <svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
            <line x1="11" y1="8" x2="55" y2="52" stroke="#FFFFFF" stroke-width="4.2" stroke-linecap="round" opacity="#{bot_op}"/>
            <line x1="9" y1="51" x2="51" y2="9" stroke="#FFFFFF" stroke-width="5.2" stroke-linecap="round" opacity="#{top_op}"/>
          </svg>
        SVG
        encode_svg_uri(svg)
      end

      def encode_svg_uri(svg)
        encoded = svg
                    .gsub("%", "%25").gsub("#", "%23").gsub("<", "%3C")
                    .gsub(">", "%3E").gsub('"', "%22").gsub(" ", "%20")
        "data:image/svg+xml;charset=utf-8,#{encoded}"
      end
    end
  end
end
