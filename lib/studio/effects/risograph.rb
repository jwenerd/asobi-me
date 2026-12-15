# frozen_string_literal: true

module Studio
  module Effects
    # Risograph / screenprint surface effect with uncoated paper stock, subtractive CMY
    # plate misregistration, organic soy-ink edge bleed, stochastic halftone tooth dropout,
    # overprint `multiply` blending, and optional stop-motion `boil`.
    class Risograph < Base
      STOCKS = {
        cream:     "#F5EFE4",
        newsprint: "#EAE4D7",
        bright:    "#F8F6F0"
      }.freeze

      attr_reader :misregistration, :grain, :ink_bleed, :stock, :stock_hex, :paper_aging, :boil, :seed

      def initialize(
        misregistration: 0.45,
        grain: 0.5,
        ink_bleed: 0.25,
        stock: :cream,
        paper_aging: 0.15,
        boil: nil,
        seed: 1
      )
        super()
        @misregistration = validate_unit_float(misregistration, :misregistration)
        @grain = validate_unit_float(grain, :grain)
        @ink_bleed = validate_unit_float(ink_bleed, :ink_bleed)
        @stock = stock.is_a?(Symbol) || (stock.is_a?(String) && STOCKS.key?(stock.to_sym)) ? stock.to_sym : stock.to_s
        @stock_hex = resolve_named_hex(stock, table: STOCKS, label: "risograph stock")
        @paper_aging = validate_unit_float(paper_aging, :paper_aging)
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
        "risograph(misregistration=#{fmt(@misregistration)},grain=#{fmt(@grain)},ink_bleed=#{fmt(@ink_bleed)}," \
          "stock=#{@stock_hex},paper_aging=#{fmt(@paper_aging)},boil=#{@boil || 'nil'},seed=#{@seed})"
      end

      def render(width:, height:, x: 0.0, y: 0.0, t: 0.0, frame: 0) # rubocop:disable Lint/UnusedMethodArgument
        vx = Float(x)
        vy = Float(y)
        vw, vh = validate_dimensions!(width, height, label: "Risograph")

        unit_scale = [vw, vh].min / 360.0
        freq_scale = [unit_scale, 0.25].max
        eff_seed = effective_seed(frame)

        ids = {
          grain:  "asobi-fx-riso-grain-s#{eff_seed}",
          mottle: "asobi-fx-riso-mottle-s#{eff_seed}",
          edge:   "asobi-fx-riso-edge-s#{eff_seed}",
          print:  "asobi-fx-riso-print-s#{eff_seed}"
        }

        defs = +""
        substrate = +""
        overlay = +""
        rect_attrs = %(x="#{fmt(vx)}" y="#{fmt(vy)}" width="#{fmt(vw)}" height="#{fmt(vh)}")
        filter_region = %(filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB" #{rect_attrs})

        substrate << %(<rect #{rect_attrs} fill="#{@stock_hex}"/>)

        defs << build_paper_tooth_filter(ids[:grain], filter_region, eff_seed, freq_scale)
        substrate << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:grain]})" )
        substrate << %(opacity="0.28" style="mix-blend-mode:multiply;"/>)

        if @paper_aging.positive?
          defs << build_aging_defs(ids[:mottle], ids[:edge], filter_region, eff_seed, freq_scale)
          substrate << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:mottle]})" )
          substrate << %(style="mix-blend-mode:multiply;"/>)
          substrate << %(<rect #{rect_attrs} fill="url(##{ids[:edge]})" style="mix-blend-mode:multiply;"/>)
        end

        artwork_attrs = { "style" => "mix-blend-mode:multiply;" }
        if print_filter_active?
          defs << build_print_filter(ids[:print], filter_region, vw, unit_scale, freq_scale, eff_seed)
          artwork_attrs["filter"] = "url(##{ids[:print]})"
        end

        overlay << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:grain]})" )
        overlay << %(opacity="0.08" style="mix-blend-mode:multiply;"/>)

        LayerSet.new(
          defs_svg:      defs,
          substrate_svg: substrate,
          artwork_attrs:,
          artwork_wrap:  nil,
          overlay_svg:   overlay
        )
      end

      private

      def print_filter_active?
        @misregistration.positive? || @ink_bleed.positive? || @grain.positive?
      end

      def build_paper_tooth_filter(id, filter_region, eff_seed, freq_scale)
        freq = 0.72 / freq_scale
        [
          %(<filter id="#{id}" #{filter_region}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(freq)}" numOctaves="3" ),
          %(seed="#{eff_seed}" result="fiber"/>),
          %(<feDiffuseLighting in="fiber" lighting-color="#FFFDF8" surfaceScale="1.15" result="lit">),
          %(<feDistantLight azimuth="45" elevation="62"/></feDiffuseLighting></filter>)
        ].join
      end

      def build_aging_defs(mottle_id, edge_id, filter_region, eff_seed, freq_scale)
        mottle_freq = 0.014 / freq_scale
        alpha_gain = @paper_aging * 0.55
        alpha_bias = -@paper_aging * 0.10
        [
          %(<filter id="#{mottle_id}" #{filter_region}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(mottle_freq)}" numOctaves="3" ),
          %(seed="#{eff_seed + 13}" result="stain"/>),
          %(<feColorMatrix in="stain" type="matrix" ),
          %(values="0 0 0 0 0.74  0 0 0 0 0.58  0 0 0 0 0.36  0 0 0 #{fmt(alpha_gain)} #{fmt(alpha_bias)}"/>),
          "</filter>",
          %(<radialGradient id="#{edge_id}" cx="50%" cy="50%" r="72%">),
          %(<stop offset="48%" stop-color="#C9A675" stop-opacity="0"/>),
          %(<stop offset="84%" stop-color="#B08956" stop-opacity="#{fmt(@paper_aging * 0.18)}"/>),
          %(<stop offset="100%" stop-color="#7B5B35" stop-opacity="#{fmt(@paper_aging * 0.40)}"/>),
          "</radialGradient>"
        ].join
      end

      def build_print_filter(id, filter_region, width, unit_scale, freq_scale, eff_seed)
        primitives = +""
        current = "SourceGraphic"

        if @misregistration.positive?
          dx_c, dy_c, dx_y, dy_y = misreg_offsets(width, eff_seed)
          primitives << %(<feColorMatrix in="#{current}" type="matrix" )
          primitives << %(values="1 0 0 0 0  0 0 0 0 1  0 0 0 0 1  0 0 0 1 0" result="plate_c"/>)
          primitives << %(<feOffset in="plate_c" dx="#{fmt(dx_c)}" dy="#{fmt(dy_c)}" result="plate_c_off"/>)
          primitives << %(<feColorMatrix in="#{current}" type="matrix" )
          primitives << %(values="0 0 0 0 1  0 1 0 0 0  0 0 0 0 1  0 0 0 1 0" result="plate_m"/>)
          primitives << %(<feColorMatrix in="#{current}" type="matrix" )
          primitives << %(values="0 0 0 0 1  0 0 0 0 1  0 0 1 0 0  0 0 0 1 0" result="plate_y"/>)
          primitives << %(<feOffset in="plate_y" dx="#{fmt(dx_y)}" dy="#{fmt(dy_y)}" result="plate_y_off"/>)
          primitives << %(<feBlend in="plate_c_off" in2="plate_m" mode="multiply" result="plate_cm"/>)
          primitives << %(<feBlend in="plate_cm" in2="plate_y_off" mode="multiply" result="riso_misreg"/>)
          current = "riso_misreg"
        end

        if @ink_bleed.positive?
          bleed_freq = 0.45 / freq_scale
          bleed_scale = @ink_bleed * 1.4 * unit_scale
          primitives << %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(bleed_freq)}" numOctaves="2" )
          primitives << %(seed="#{eff_seed + 29}" result="bleed_noise"/>)
          primitives << %(<feDisplacementMap in="#{current}" in2="bleed_noise" scale="#{fmt(bleed_scale)}" )
          primitives << %(xChannelSelector="R" yChannelSelector="G" result="riso_bleed"/>)
          current = "riso_bleed"
        end

        if @grain.positive?
          tooth_freq = 0.95 / freq_scale
          slope = 6.0
          threshold = 0.22 + @grain * 0.28
          intercept = 0.5 - slope * threshold
          primitives << %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(tooth_freq)}" numOctaves="2" )
          primitives << %(seed="#{eff_seed + 61}" result="grain_noise"/>)
          primitives << %(<feColorMatrix in="grain_noise" type="matrix" )
          primitives << %(values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  0.33 0.34 0.33 0 0" result="grain_luma"/>)
          primitives << %(<feComponentTransfer in="grain_luma" result="grain_mask">)
          primitives << %(<feFuncA type="linear" slope="#{fmt(slope)}" intercept="#{fmt(intercept)}"/>)
          primitives << "</feComponentTransfer>"
          primitives << %(<feComposite in="#{current}" in2="grain_mask" operator="in" result="riso_grain"/>)
        end

        %(<filter id="#{id}" #{filter_region}>#{primitives}</filter>)
      end

      def misreg_offsets(width, eff_seed)
        rng = ::Random.new(eff_seed)
        max_shift = @misregistration * (width * 0.009)
        angle_c = rng.rand * 2.0 * Math::PI
        angle_y = angle_c + 1.8 + rng.rand * 2.7
        mag_c = max_shift * (0.78 + rng.rand * 0.22)
        mag_y = max_shift * (0.78 + rng.rand * 0.22)
        [
          Math.cos(angle_c) * mag_c,
          Math.sin(angle_c) * mag_c,
          Math.cos(angle_y) * mag_y,
          Math.sin(angle_y) * mag_y
        ]
      end
    end
  end
end
