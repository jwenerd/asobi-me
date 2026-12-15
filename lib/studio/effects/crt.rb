# frozen_string_literal: true

module Studio
  module Effects
    # CRT / phosphor monitor effect with emissive screen blending, RGB chromatic fringe or
    # monochrome phosphor tinting, dual-pass halation bloom, scanlines, rolling hum bar,
    # deterministic per-frame luminance flicker, and cathode-tube vignette.
    class Crt < Base
      PHOSPHORS = {
        green: "#39FF88",
        amber: "#FFB03B"
      }.freeze

      BACKING_COLORS = {
        rgb:   "#070A0E",
        green: "#040D07",
        amber: "#0E0903"
      }.freeze

      attr_reader :phosphor, :phosphor_hex, :scanlines, :bloom, :chromatic, :hum_bar, :flicker, :vignette, :seed

      def initialize(
        phosphor: :rgb,
        scanlines: 0.5,
        bloom: 0.45,
        chromatic: 0.4,
        hum_bar: 0.25,
        flicker: 0.1,
        vignette: 0.45,
        seed: 1
      )
        super()
        @phosphor, @phosphor_hex = resolve_phosphor(phosphor)
        @scanlines = validate_unit_float(scanlines, :scanlines)
        @bloom = validate_unit_float(bloom, :bloom)
        @chromatic = validate_unit_float(chromatic, :chromatic)
        @hum_bar = validate_unit_float(hum_bar, :hum_bar)
        @flicker = validate_unit_float(flicker, :flicker)
        @vignette = validate_unit_float(vignette, :vignette)
        @seed = Integer(seed)
        freeze
      end

      def static?
        @hum_bar.zero? && @flicker.zero?
      end

      def cache_key
        "crt(phosphor=#{@phosphor_hex || @phosphor},scanlines=#{fmt(@scanlines)},bloom=#{fmt(@bloom)}," \
          "chromatic=#{fmt(@chromatic)},hum_bar=#{fmt(@hum_bar)},flicker=#{fmt(@flicker)}," \
          "vignette=#{fmt(@vignette)},seed=#{@seed})"
      end

      def render(width:, height:, x: 0.0, y: 0.0, t: 0.0, frame: 0)
        vx = Float(x)
        vy = Float(y)
        vw, vh = validate_dimensions!(width, height, label: "CRT")
        frame_idx = Integer(frame)
        phase = Float(t) % 1.0

        unit_scale = [vw, vh].min / 360.0
        suffix = static? ? "s#{@seed}" : "s#{@seed}-f#{frame_idx}"

        ids = {
          backing:   "asobi-fx-crt-backing-#{suffix}",
          beam:      "asobi-fx-crt-beam-#{suffix}",
          scanlines: "asobi-fx-crt-scanlines-#{suffix}",
          hum:       "asobi-fx-crt-hum-#{suffix}",
          vignette:  "asobi-fx-crt-vignette-#{suffix}",
          sheen:     "asobi-fx-crt-sheen-#{suffix}"
        }

        defs = +""
        substrate = +""
        overlay = +""
        rect_attrs = %(x="#{fmt(vx)}" y="#{fmt(vy)}" width="#{fmt(vw)}" height="#{fmt(vh)}")
        filter_region = %(filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB" #{rect_attrs})

        backing_hex = resolve_backing_hex
        glow_hex = @phosphor_hex ? Studio::Color.shade(@phosphor_hex, 0.80, target: backing_hex) : "#121D28"
        defs << build_backing_gradient(ids[:backing], backing_hex, glow_hex)
        substrate << %(<rect #{rect_attrs} fill="#{backing_hex}"/>)
        substrate << %(<rect #{rect_attrs} fill="url(##{ids[:backing]})"/>)

        artwork_attrs = { "style" => "mix-blend-mode:screen;" }
        if beam_filter_active?
          defs << build_beam_filter(ids[:beam], filter_region, vw, unit_scale, frame_idx)
          artwork_attrs["filter"] = "url(##{ids[:beam]})"
        end

        if @scanlines.positive?
          defs << build_scanlines_pattern(ids[:scanlines], unit_scale)
          overlay << %(<rect #{rect_attrs} fill="url(##{ids[:scanlines]})"/>)
        end

        if @hum_bar.positive?
          defs << build_hum_gradient(ids[:hum])
          overlay << build_hum_bars(ids[:hum], vx, vy, vw, vh, phase)
        end

        if @vignette.positive?
          defs << build_vignette_defs(ids[:vignette], ids[:sheen])
          overlay << %(<rect #{rect_attrs} fill="url(##{ids[:vignette]})"/>)
          overlay << build_glass_sheen(ids[:sheen], vx, vy, vw, vh)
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

      def resolve_phosphor(value)
        if value.is_a?(Symbol)
          return [:rgb, nil] if value == :rgb

          hex = PHOSPHORS.fetch(value) do
            raise ArgumentError, "Unknown CRT phosphor: #{value.inspect} (known: rgb, #{PHOSPHORS.keys.join(', ')})"
          end
          return [value, hex]
        end

        str = value.to_s
        return [:rgb, nil] if str == "rgb"
        return [str.to_sym, PHOSPHORS[str.to_sym]] if PHOSPHORS.key?(str.to_sym)

        hex = resolve_named_hex(value, table: PHOSPHORS, label: "CRT phosphor")
        [hex, hex]
      end

      def resolve_backing_hex
        return BACKING_COLORS[@phosphor] if BACKING_COLORS.key?(@phosphor)

        Studio::Color.shade(@phosphor_hex, 0.94, target: "#040507")
      end

      def beam_filter_active?
        (@phosphor == :rgb && @chromatic.positive?) ||
          @phosphor != :rgb ||
          @bloom.positive? ||
          @flicker.positive?
      end

      def build_backing_gradient(id, backing_hex, glow_hex)
        [
          %(<radialGradient id="#{id}" cx="50%" cy="50%" r="65%">),
          %(<stop offset="0%" stop-color="#{glow_hex}" stop-opacity="0.72"/>),
          %(<stop offset="68%" stop-color="#{backing_hex}" stop-opacity="0.18"/>),
          %(<stop offset="100%" stop-color="#{backing_hex}" stop-opacity="0"/>),
          "</radialGradient>"
        ].join
      end

      def build_beam_filter(id, filter_region, width, unit_scale, frame_idx)
        primitives = +""
        current = "SourceGraphic"

        if @phosphor == :rgb && @chromatic.positive?
          dx = @chromatic * (width * 0.006)
          primitives << %(<feColorMatrix in="#{current}" type="matrix" )
          primitives << %(values="1 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 1 0" result="crt_r"/>)
          primitives << %(<feOffset in="crt_r" dx="#{fmt(-dx)}" dy="0" result="crt_r_shift"/>)
          primitives << %(<feColorMatrix in="#{current}" type="matrix" )
          primitives << %(values="0 0 0 0 0  0 1 0 0 0  0 0 0 0 0  0 0 0 1 0" result="crt_g"/>)
          primitives << %(<feColorMatrix in="#{current}" type="matrix" )
          primitives << %(values="0 0 0 0 0  0 0 0 0 0  0 0 1 0 0  0 0 0 1 0" result="crt_b"/>)
          primitives << %(<feOffset in="crt_b" dx="#{fmt(dx)}" dy="0" result="crt_b_shift"/>)
          primitives << %(<feBlend in="crt_r_shift" in2="crt_g" mode="screen" result="crt_rg"/>)
          primitives << %(<feBlend in="crt_rg" in2="crt_b_shift" mode="screen" result="crt_chroma"/>)
          current = "crt_chroma"
        elsif @phosphor != :rgb
          r, g, b = Studio::Color.hex_to_rgb(@phosphor_hex).map { |c| c / 255.0 }
          matrix = [
            "#{fmt(0.2126 * r)} #{fmt(0.7152 * r)} #{fmt(0.0722 * r)} 0 0",
            "#{fmt(0.2126 * g)} #{fmt(0.7152 * g)} #{fmt(0.0722 * g)} 0 0",
            "#{fmt(0.2126 * b)} #{fmt(0.7152 * b)} #{fmt(0.0722 * b)} 0 0",
            "0 0 0 1 0"
          ].join("  ")
          primitives << %(<feColorMatrix in="#{current}" type="matrix" values="#{matrix}" result="crt_mono"/>)
          current = "crt_mono"
        end

        if @bloom.positive?
          tight_sd = @bloom * 1.8 * unit_scale
          wide_sd = @bloom * 6.0 * unit_scale
          wide_slope = 0.45 + @bloom * 0.25
          primitives << %(<feGaussianBlur in="#{current}" stdDeviation="#{fmt(tight_sd)}" result="crt_tight"/>)
          primitives << %(<feGaussianBlur in="#{current}" stdDeviation="#{fmt(wide_sd)}" result="crt_wide_raw"/>)
          primitives << %(<feComponentTransfer in="crt_wide_raw" result="crt_wide">)
          primitives << %(<feFuncA type="linear" slope="#{fmt(wide_slope)}"/></feComponentTransfer>)
          primitives << %(<feMerge result="crt_bloom">)
          primitives << %(<feMergeNode in="crt_wide"/><feMergeNode in="crt_tight"/><feMergeNode in="#{current}"/>)
          primitives << "</feMerge>"
          current = "crt_bloom"
        end

        if @flicker.positive?
          rng = ::Random.new(@seed * 1_000_003 + frame_idx * 7_919)
          gain = 1.0 + (rng.rand(-1.0..1.0) * @flicker * 0.06)
          primitives << %(<feComponentTransfer in="#{current}" result="crt_flicker">)
          primitives << %(<feFuncR type="linear" slope="#{fmt(gain)}"/>)
          primitives << %(<feFuncG type="linear" slope="#{fmt(gain)}"/>)
          primitives << %(<feFuncB type="linear" slope="#{fmt(gain)}"/>)
          primitives << "</feComponentTransfer>"
        end

        %(<filter id="#{id}" #{filter_region}>#{primitives}</filter>)
      end

      def build_scanlines_pattern(id, unit_scale)
        pat_w = 4.0 * unit_scale
        pat_h = 3.0 * unit_scale
        bar_h = 1.2 * unit_scale
        bar_op = @scanlines * 0.55
        [
          %(<pattern id="#{id}" width="#{fmt(pat_w)}" height="#{fmt(pat_h)}" patternUnits="userSpaceOnUse">),
          %(<rect x="0" y="0" width="#{fmt(pat_w)}" height="#{fmt(bar_h)}" fill="#000000" opacity="#{fmt(bar_op)}"/>),
          "</pattern>"
        ].join
      end

      def build_hum_gradient(id)
        [
          %(<linearGradient id="#{id}" x1="0%" y1="0%" x2="0%" y2="100%">),
          %(<stop offset="0%" stop-color="#FFFFFF" stop-opacity="0"/>),
          %(<stop offset="35%" stop-color="#FFFFFF" stop-opacity="0.72"/>),
          %(<stop offset="50%" stop-color="#FFFFFF" stop-opacity="1"/>),
          %(<stop offset="65%" stop-color="#FFFFFF" stop-opacity="0.72"/>),
          %(<stop offset="100%" stop-color="#FFFFFF" stop-opacity="0"/>),
          "</linearGradient>"
        ].join
      end

      def build_hum_bars(id, origin_x, origin_y, width, height, phase)
        band_h = height * 0.22
        travel = height + band_h
        band_y = origin_y + (phase * travel) - band_h
        opacity = @hum_bar * 0.14

        [band_y, band_y - travel, band_y + travel].filter_map do |y_pos|
          next if y_pos + band_h <= origin_y || y_pos >= origin_y + height

          %(<rect x="#{fmt(origin_x)}" y="#{fmt(y_pos)}" width="#{fmt(width)}" height="#{fmt(band_h)}" ) +
            %(fill="url(##{id})" opacity="#{fmt(opacity)}" style="mix-blend-mode:screen;"/>)
        end.join
      end

      def build_vignette_defs(vig_id, sheen_id)
        mid_op = @vignette * 0.30
        edge_op = @vignette * 0.86
        sheen_op = @vignette * 0.14
        [
          %(<radialGradient id="#{vig_id}" cx="50%" cy="50%" r="72%">),
          %(<stop offset="52%" stop-color="#000000" stop-opacity="0"/>),
          %(<stop offset="82%" stop-color="#000000" stop-opacity="#{fmt(mid_op)}"/>),
          %(<stop offset="100%" stop-color="#000000" stop-opacity="#{fmt(edge_op)}"/>),
          "</radialGradient>",
          %(<linearGradient id="#{sheen_id}" x1="0%" y1="0%" x2="85%" y2="85%">),
          %(<stop offset="0%" stop-color="#E6F2FF" stop-opacity="#{fmt(sheen_op)}"/>),
          %(<stop offset="48%" stop-color="#E6F2FF" stop-opacity="#{fmt(sheen_op * 0.22)}"/>),
          %(<stop offset="100%" stop-color="#E6F2FF" stop-opacity="0"/>),
          "</linearGradient>"
        ].join
      end

      def build_glass_sheen(sheen_id, origin_x, origin_y, width, height)
        cx = origin_x + width * 0.24
        cy = origin_y + height * 0.20
        rx = width * 0.42
        ry = height * 0.26
        %(<ellipse cx="#{fmt(cx)}" cy="#{fmt(cy)}" rx="#{fmt(rx)}" ry="#{fmt(ry)}" ) +
          %(transform="rotate(-18 #{fmt(cx)} #{fmt(cy)})" fill="url(##{sheen_id})" style="mix-blend-mode:screen;"/>)
      end
    end
  end
end
