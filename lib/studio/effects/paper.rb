# frozen_string_literal: true

module Studio
  module Effects
    # Tactile paper surface effect with 4-pass hybrid SVG coupling:
    # 1. Substrate (stock color, fine fiber tooth, discoloration/foxing/edge aging, crease relief)
    # 2. Artwork ink coupling (`mix-blend-mode:multiply` + matching crease displacement + micro-tooth)
    # 3. Top crease specular/shadow lighting (`mix-blend-mode:soft-light`)
    # 4. Viewport `<clipPath>` containment (applied by `SvgCompositor`)
    class Paper < Base
      STOCKS = {
        cream:     "#F5EFE4",
        newsprint: "#EAE4D7",
        parchment: "#E8D9BC"
      }.freeze

      HEX_PATTERN = /\A#[0-9a-fA-F]{6}\z/

      attr_reader :stock, :stock_hex, :discoloration, :crumple, :grain, :boil, :seed

      def initialize(stock: :cream, discoloration: 0.25, crumple: 0.30, grain: 0.35, boil: nil, seed: 1)
        super()
        @stock = stock.is_a?(Symbol) || (stock.is_a?(String) && STOCKS.key?(stock.to_sym)) ? stock.to_sym : stock.to_s
        @stock_hex = resolve_stock_hex(stock)
        @discoloration = validate_unit_float(discoloration, :discoloration)
        @crumple = validate_unit_float(crumple, :crumple)
        @grain = validate_unit_float(grain, :grain)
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
        "paper(stock=#{@stock_hex},discoloration=#{fmt(@discoloration)}," \
          "crumple=#{fmt(@crumple)},grain=#{fmt(@grain)},boil=#{@boil || 'nil'},seed=#{@seed})"
      end

      def render(width:, height:, x: 0.0, y: 0.0, t: 0.0, frame: 0) # rubocop:disable Lint/UnusedMethodArgument
        vx = Float(x)
        vy = Float(y)
        vw = Float(width)
        vh = Float(height)
        raise ArgumentError, "Paper render width and height must be positive" unless vw.positive? && vh.positive?

        unit_scale = [vw, vh].min / 360.0
        freq_scale = [unit_scale, 0.25].max
        eff_seed = effective_seed(frame)

        ids = {
          grain:  "asobi-fx-paper-grain-s#{eff_seed}",
          mottle: "asobi-fx-paper-mottle-s#{eff_seed}",
          edge:   "asobi-fx-paper-edge-s#{eff_seed}",
          crease: "asobi-fx-paper-crease-s#{eff_seed}",
          ink:    "asobi-fx-paper-ink-s#{eff_seed}"
        }

        defs = +""
        substrate = +""
        overlay = +""
        rect_attrs = %(x="#{fmt(vx)}" y="#{fmt(vy)}" width="#{fmt(vw)}" height="#{fmt(vh)}")
        filter_region = %(filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB" #{rect_attrs})

        # Base paper stock ground
        substrate << %(<rect #{rect_attrs} fill="#{@stock_hex}"/>)

        if @grain.positive?
          defs << build_grain_filter(ids[:grain], filter_region, eff_seed, freq_scale)
          grain_opacity = 0.18 + @grain * 0.42
          substrate << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:grain]})" )
          substrate << %(opacity="#{fmt(grain_opacity)}" style="mix-blend-mode:multiply;"/>)
        end

        if @discoloration.positive?
          defs << build_discoloration_defs(ids[:mottle], ids[:edge], filter_region, eff_seed, freq_scale)
          substrate << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:mottle]})" )
          substrate << %(style="mix-blend-mode:multiply;"/>)
          substrate << %(<rect #{rect_attrs} fill="url(##{ids[:edge]})" style="mix-blend-mode:multiply;"/>)
          substrate << build_foxing_speckles(vx, vy, vw, vh, unit_scale, eff_seed)
        end

        crease_freq = 0.018 / freq_scale
        if @crumple.positive?
          defs << build_crease_filter(ids[:crease], filter_region, eff_seed, crease_freq)
          substrate << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:crease]})" )
          substrate << %(opacity="#{fmt(@crumple * 0.52)}" style="mix-blend-mode:multiply;"/>)
          overlay << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:crease]})" )
          overlay << %(opacity="#{fmt(@crumple * 0.45)}" style="mix-blend-mode:soft-light;"/>)
        end

        artwork_attrs = { "style" => "mix-blend-mode:multiply;" }
        if @crumple.positive? || @grain.positive?
          defs << build_ink_coupling_filter(ids[:ink], filter_region, eff_seed, unit_scale, freq_scale, crease_freq)
          artwork_attrs["filter"] = "url(##{ids[:ink]})"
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

      def resolve_stock_hex(stock)
        if stock.is_a?(Symbol)
          return STOCKS.fetch(stock) do
            raise ArgumentError, "Unknown paper stock: #{stock.inspect} (known: #{STOCKS.keys.join(', ')})"
          end
        end

        str = stock.to_s
        return STOCKS[str.to_sym] if STOCKS.key?(str.to_sym)
        return str.upcase if HEX_PATTERN.match?(str)

        raise ArgumentError, "Invalid paper stock #{stock.inspect}: expected #{STOCKS.keys.join(', ')} or '#rrggbb'"
      end

      def validate_unit_float(value, name)
        raise ArgumentError, "#{name} must be Numeric, got #{value.inspect}" unless value.is_a?(Numeric)

        val = Float(value)
        unless val.finite? && val >= 0.0 && val <= 1.0
          raise ArgumentError, "#{name} must be between 0.0 and 1.0, got #{value.inspect}"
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

      def build_grain_filter(id, filter_region, eff_seed, freq_scale)
        freq = 0.65 / freq_scale
        surface_scale = 0.6 + @grain * 2.2
        [
          %(<filter id="#{id}" #{filter_region}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(freq)}" numOctaves="4" ),
          %(seed="#{eff_seed}" result="tooth"/>),
          %(<feDiffuseLighting in="tooth" lighting-color="#FFFDF8" surfaceScale="#{fmt(surface_scale)}" result="lit">),
          %(<feDistantLight azimuth="45" elevation="62"/></feDiffuseLighting></filter>)
        ].join
      end

      def build_discoloration_defs(mottle_id, edge_id, filter_region, eff_seed, freq_scale)
        mottle_freq = 0.012 / freq_scale
        alpha_gain = @discoloration * 0.65
        alpha_bias = -@discoloration * 0.12

        [
          %(<filter id="#{mottle_id}" #{filter_region}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(mottle_freq)}" numOctaves="3" ),
          %(seed="#{eff_seed + 17}" result="stain"/>),
          %(<feColorMatrix in="stain" type="matrix" ),
          %(values="0 0 0 0 0.72  0 0 0 0 0.56  0 0 0 0 0.34  0 0 0 #{fmt(alpha_gain)} #{fmt(alpha_bias)}"/>),
          "</filter>",
          %(<radialGradient id="#{edge_id}" cx="50%" cy="50%" r="72%">),
          %(<stop offset="45%" stop-color="#C9A675" stop-opacity="0"/>),
          %(<stop offset="82%" stop-color="#B08956" stop-opacity="#{fmt(@discoloration * 0.22)}"/>),
          %(<stop offset="100%" stop-color="#7B5B35" stop-opacity="#{fmt(@discoloration * 0.48)}"/>),
          "</radialGradient>"
        ].join
      end

      def build_foxing_speckles(origin_x, origin_y, width, height, unit_scale, eff_seed)
        count = (@discoloration * 48).round
        return "" if count <= 0

        rng = ::Random.new(eff_seed)
        out = +""
        count.times do
          cx = origin_x + rng.rand * width
          cy = origin_y + rng.rand * height
          rx = (0.5 + rng.rand * 1.9) * unit_scale
          ry = (0.4 + rng.rand * 1.5) * unit_scale
          angle = rng.rand * 180.0
          opacity = (0.06 + rng.rand * 0.14) * @discoloration
          color = rng.rand < 0.6 ? "#8B6B4A" : "#7A5A3A"
          out << %(<ellipse cx="#{fmt(cx)}" cy="#{fmt(cy)}" rx="#{fmt(rx)}" ry="#{fmt(ry)}" )
          out << %(fill="#{color}" opacity="#{fmt(opacity)}" )
          out << %(transform="rotate(#{fmt(angle)} #{fmt(cx)} #{fmt(cy)})"/>)
        end
        out
      end

      def build_crease_filter(id, filter_region, eff_seed, crease_freq)
        surface_scale = 1.0 + @crumple * 5.0
        [
          %(<filter id="#{id}" #{filter_region}>),
          %(<feTurbulence type="turbulence" baseFrequency="#{fmt(crease_freq)}" numOctaves="3" ),
          %(seed="#{eff_seed + 31}" result="folds"/>),
          %(<feDiffuseLighting in="folds" lighting-color="#FFFDF8" surfaceScale="#{fmt(surface_scale)}" result="lit">),
          %(<feDistantLight azimuth="45" elevation="38"/></feDiffuseLighting></filter>)
        ].join
      end

      def build_ink_coupling_filter(id, filter_region, eff_seed, unit_scale, freq_scale, crease_freq)
        primitives = +""
        current_in = "SourceGraphic"

        if @crumple.positive?
          disp_scale = @crumple * 6.0 * unit_scale
          primitives << %(<feTurbulence type="turbulence" baseFrequency="#{fmt(crease_freq)}" numOctaves="3" )
          primitives << %(seed="#{eff_seed + 31}" result="ink_folds"/>)
          primitives << %(<feDisplacementMap in="#{current_in}" in2="ink_folds" scale="#{fmt(disp_scale)}" )
          primitives << %(xChannelSelector="R" yChannelSelector="G" result="warped"/>)
          current_in = "warped"
        end

        if @grain.positive?
          tooth_freq = 0.55 / freq_scale
          tooth_scale = @grain * 0.8 * unit_scale
          primitives << %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(tooth_freq)}" numOctaves="2" )
          primitives << %(seed="#{eff_seed + 53}" result="tooth_disp"/>)
          primitives << %(<feDisplacementMap in="#{current_in}" in2="tooth_disp" scale="#{fmt(tooth_scale)}" )
          primitives << %(xChannelSelector="R" yChannelSelector="G" result="coupled"/>)
        end

        %(<filter id="#{id}" #{filter_region}>#{primitives}</filter>)
      end
    end
  end
end
