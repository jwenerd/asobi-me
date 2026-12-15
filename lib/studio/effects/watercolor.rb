# frozen_string_literal: true

module Studio
  module Effects
    # Watercolor & wet-on-wet wash surface effect with 4-pass hybrid SVG coupling:
    # 1. Paper substrate (cold-press, hot-press, rough, or washi stock + dimpled tooth + edge warmth)
    # 2. Organic contour warp & paper-tooth edge grab
    # 3. Feathered wet-on-wet capillary bloom, interior pigment granulation, and drying tide-line pooling
    # 4. Translucent multiply glazing over the paper and gentle top tooth unification
    class Watercolor < Base
      STOCKS = {
        cold_press: "#F7F3EA",
        hot_press:  "#FAF7F1",
        rough:      "#F1E9D8",
        washi:      "#EFE6D4"
      }.freeze

      attr_reader :stock, :stock_hex, :pooling, :bloom, :granulation, :tooth, :aging, :boil, :seed

      def initialize(
        stock: :cold_press,
        pooling: 0.55,
        bloom: 0.45,
        granulation: 0.45,
        tooth: 0.50,
        aging: 0.18,
        boil: nil,
        seed: 1
      )
        super()
        @stock = stock.is_a?(Symbol) || (stock.is_a?(String) && STOCKS.key?(stock.to_sym)) ? stock.to_sym : stock.to_s
        @stock_hex = resolve_named_hex(stock, table: STOCKS, label: "watercolor stock")
        @pooling = validate_unit_float(pooling, :pooling)
        @bloom = validate_unit_float(bloom, :bloom)
        @granulation = validate_unit_float(granulation, :granulation)
        @tooth = validate_unit_float(tooth, :tooth)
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
        "watercolor(stock=#{@stock_hex},pooling=#{fmt(@pooling)},bloom=#{fmt(@bloom)}," \
          "granulation=#{fmt(@granulation)},tooth=#{fmt(@tooth)},aging=#{fmt(@aging)}," \
          "boil=#{@boil || 'nil'},seed=#{@seed})"
      end

      def render(width:, height:, x: 0.0, y: 0.0, t: 0.0, frame: 0) # rubocop:disable Lint/UnusedMethodArgument
        vx = Float(x)
        vy = Float(y)
        vw, vh = validate_dimensions!(width, height, label: "Watercolor")

        unit_scale = [vw, vh].min / 360.0
        freq_scale = [unit_scale, 0.25].max
        eff_seed = effective_seed(frame)

        ids = {
          tooth:  "asobi-fx-wc-tooth-s#{eff_seed}",
          mottle: "asobi-fx-wc-mottle-s#{eff_seed}",
          edge:   "asobi-fx-wc-edge-s#{eff_seed}",
          wash:   "asobi-fx-wc-wash-s#{eff_seed}"
        }

        defs = +""
        substrate = +""
        overlay = +""
        rect_attrs = %(x="#{fmt(vx)}" y="#{fmt(vy)}" width="#{fmt(vw)}" height="#{fmt(vh)}")
        filter_region = %(filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB" #{rect_attrs})

        substrate << %(<rect #{rect_attrs} fill="#{@stock_hex}"/>)

        if @tooth.positive?
          defs << build_tooth_filter(ids[:tooth], filter_region, eff_seed, freq_scale)
          tooth_opacity = 0.10 + @tooth * 0.24
          substrate << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:tooth]})" )
          substrate << %(opacity="#{fmt(tooth_opacity)}" style="mix-blend-mode:multiply;"/>)
        end

        if @aging.positive?
          defs << build_aging_defs(ids[:mottle], ids[:edge], filter_region, eff_seed, freq_scale)
          substrate << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:mottle]})" )
          substrate << %(style="mix-blend-mode:multiply;"/>)
          substrate << %(<rect #{rect_attrs} fill="url(##{ids[:edge]})" style="mix-blend-mode:multiply;"/>)
        end

        artwork_attrs = { "style" => "mix-blend-mode:multiply;" }
        if wash_filter_active?
          defs << build_wash_filter(ids[:wash], filter_region, eff_seed, unit_scale, freq_scale)
          artwork_attrs["filter"] = "url(##{ids[:wash]})"
        end

        if @tooth.positive?
          overlay << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:tooth]})" )
          overlay << %(opacity="#{fmt(0.04 + @tooth * 0.08)}" style="mix-blend-mode:soft-light;"/>)
        end

        LayerSet.new(
          defs_svg:      defs,
          substrate_svg: substrate,
          artwork_attrs:,
          artwork_wrap:  nil,
          overlay_svg:   overlay
        )
      end

      private

      def wash_filter_active?
        @bloom.positive? || @pooling.positive? || @granulation.positive? || @tooth.positive?
      end

      def tooth_frequency(freq_scale)
        case @stock
        when :washi
          "#{fmt(0.16 / freq_scale)} #{fmt(0.32 / freq_scale)}"
        when :rough
          fmt(0.18 / freq_scale)
        when :hot_press
          fmt(0.52 / freq_scale)
        else
          fmt(0.26 / freq_scale)
        end
      end

      def build_tooth_filter(id, filter_region, eff_seed, freq_scale)
        freq = tooth_frequency(freq_scale)
        surface_scale = 0.38 + @tooth * 1.25
        [
          %(<filter id="#{id}" #{filter_region}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{freq}" numOctaves="4" ),
          %(seed="#{eff_seed}" result="tooth"/>),
          %(<feDiffuseLighting in="tooth" lighting-color="#FFFDF8" surfaceScale="#{fmt(surface_scale)}" result="lit">),
          %(<feDistantLight azimuth="45" elevation="58"/></feDiffuseLighting></filter>)
        ].join
      end

      def build_aging_defs(mottle_id, edge_id, filter_region, eff_seed, freq_scale)
        mottle_freq = 0.011 / freq_scale
        alpha_gain = @aging * 0.52
        alpha_bias = -@aging * 0.10

        [
          %(<filter id="#{mottle_id}" #{filter_region}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(mottle_freq)}" numOctaves="3" ),
          %(seed="#{eff_seed + 7}" result="stain"/>),
          %(<feColorMatrix in="stain" type="matrix" ),
          %(values="0 0 0 0 0.76  0 0 0 0 0.62  0 0 0 0 0.42  0 0 0 #{fmt(alpha_gain)} #{fmt(alpha_bias)}"/>),
          "</filter>",
          %(<radialGradient id="#{edge_id}" cx="50%" cy="50%" r="72%">),
          %(<stop offset="48%" stop-color="#C9AF86" stop-opacity="0"/>),
          %(<stop offset="84%" stop-color="#B39264" stop-opacity="#{fmt(@aging * 0.18)}"/>),
          %(<stop offset="100%" stop-color="#9A7D54" stop-opacity="#{fmt(@aging * 0.36)}"/>),
          "</radialGradient>"
        ].join
      end

      def build_wash_filter(id, filter_region, eff_seed, unit_scale, freq_scale)
        primitives = +""
        shaped = "SourceGraphic"

        if @bloom.positive?
          warp_freq = 0.032 / freq_scale
          warp_scale = @bloom * 6.0 * unit_scale
          primitives << %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(warp_freq)}" numOctaves="3" )
          primitives << %(seed="#{eff_seed + 11}" result="wc_warp_n"/>)
          primitives << %(<feDisplacementMap in="#{shaped}" in2="wc_warp_n" scale="#{fmt(warp_scale)}" )
          primitives << %(xChannelSelector="R" yChannelSelector="G" result="wc_warped"/>)
          shaped = "wc_warped"
        end

        if @tooth.positive?
          edge_freq = 0.45 / freq_scale
          edge_scale = @tooth * 1.1 * unit_scale
          primitives << %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(edge_freq)}" numOctaves="2" )
          primitives << %(seed="#{eff_seed + 19}" result="wc_tooth_n"/>)
          primitives << %(<feDisplacementMap in="#{shaped}" in2="wc_tooth_n" scale="#{fmt(edge_scale)}" )
          primitives << %(xChannelSelector="R" yChannelSelector="G" result="wc_shaped"/>)
          shaped = "wc_shaped"
        end

        if @bloom.positive?
          bloom_blur = (0.9 + @bloom * 3.0) * unit_scale
          bloom_slope = 0.24 + @bloom * 0.34
          core_blur = @bloom * 0.55 * unit_scale
          primitives << %(<feGaussianBlur in="#{shaped}" stdDeviation="#{fmt(bloom_blur)}" result="wc_bloom_blur"/>)
          primitives << %(<feComponentTransfer in="wc_bloom_blur" result="wc_bloom_soft">)
          primitives << %(<feFuncA type="linear" slope="#{fmt(bloom_slope)}"/></feComponentTransfer>)
          primitives << %(<feGaussianBlur in="#{shaped}" stdDeviation="#{fmt(core_blur)}" result="wc_core"/>)
          body = "wc_core"
        else
          body = shaped
        end

        if @granulation.positive?
          gran_freq = 0.18 / freq_scale
          gran_slope = @granulation * 0.65
          gran_intercept = 1.0 - @granulation * 0.56
          primitives << %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(gran_freq)}" numOctaves="4" )
          primitives << %(seed="#{eff_seed + 29}" result="wc_gran_n"/>)
          primitives << %(<feColorMatrix in="wc_gran_n" type="matrix" )
          primitives << %(values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  0.33 0.34 0.33 0 0" result="wc_gran_luma"/>)
          primitives << %(<feComponentTransfer in="wc_gran_luma" result="wc_gran_mask">)
          primitives << %(<feFuncA type="linear" slope="#{fmt(gran_slope)}" intercept="#{fmt(gran_intercept)}"/>)
          primitives << "</feComponentTransfer>"
          primitives << %(<feComposite in="#{body}" in2="wc_gran_mask" operator="in" result="wc_gran_body"/>)
          body = "wc_gran_body"
        end

        if @pooling.positive?
          lift_slope = 0.92 - @pooling * 0.14
          primitives << %(<feComponentTransfer in="#{body}" result="wc_wash_body">)
          primitives << %(<feFuncA type="linear" slope="#{fmt(lift_slope)}"/></feComponentTransfer>)
          body = "wc_wash_body"

          erode_r = (0.85 + @pooling * 1.5) * unit_scale
          erode_blur = (0.5 + @bloom * 0.65) * unit_scale
          pool_freq = 0.05 / freq_scale
          rim_dark = 0.86 - @pooling * 0.22
          rim_alpha = 0.45 + @pooling * 0.48

          primitives << %(<feMorphology in="#{shaped}" operator="erode" radius="#{fmt(erode_r)}" result="wc_eroded"/>)
          primitives << %(<feGaussianBlur in="wc_eroded" stdDeviation="#{fmt(erode_blur)}" result="wc_eroded_soft"/>)
          primitives << %(<feComposite in="#{shaped}" in2="wc_eroded_soft" operator="out" result="wc_rim_raw"/>)
          primitives << %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(pool_freq)}" numOctaves="2" )
          primitives << %(seed="#{eff_seed + 37}" result="wc_pool_n"/>)
          primitives << %(<feColorMatrix in="wc_pool_n" type="matrix" )
          primitives << %(values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  0.33 0.34 0.33 0 0" result="wc_pool_luma"/>)
          primitives << %(<feComponentTransfer in="wc_pool_luma" result="wc_pool_mask">)
          primitives << %(<feFuncA type="linear" slope="0.95" intercept="0.22"/></feComponentTransfer>)
          primitives << %(<feComposite in="wc_rim_raw" in2="wc_pool_mask" operator="in" result="wc_rim_var"/>)
          primitives << %(<feComponentTransfer in="wc_rim_var" result="wc_rim_dark">)
          primitives << %(<feFuncR type="linear" slope="#{fmt(rim_dark)}"/>)
          primitives << %(<feFuncG type="linear" slope="#{fmt(rim_dark)}"/>)
          primitives << %(<feFuncB type="linear" slope="#{fmt(rim_dark)}"/>)
          primitives << %(<feFuncA type="linear" slope="#{fmt(rim_alpha)}"/>)
          primitives << "</feComponentTransfer>"
          primitives << %(<feBlend in="wc_rim_dark" in2="#{body}" mode="multiply" result="wc_pooled"/>)
          current = "wc_pooled"
        else
          current = body
        end

        if @bloom.positive?
          primitives << %(<feMerge><feMergeNode in="wc_bloom_soft"/><feMergeNode in="#{current}"/></feMerge>)
        end

        %(<filter id="#{id}" #{filter_region}>#{primitives}</filter>)
      end
    end
  end
end
