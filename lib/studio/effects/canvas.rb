# frozen_string_literal: true

module Studio
  module Effects
    # Woven fabric canvas surface effect with orthogonal warp/weft normal maps,
    # lit thread relief, opaque paint-on-tooth displacement, top specular weave catch,
    # warm aging patina, and optional stretcher-bar or easel framing.
    class Canvas < Base
      FABRICS = {
        gesso: "#F4F1EA",
        linen: "#E6DCCB",
        raw:   "#D7C7AE"
      }.freeze

      FRAMES = %i[none stretcher easel].freeze

      attr_reader :fabric, :fabric_hex, :weave, :thread_scale, :tooth, :frame, :aging, :seed

      def initialize(
        fabric: :gesso,
        weave: 0.55,
        thread_scale: 1.0,
        tooth: 0.45,
        frame: :stretcher,
        aging: 0.2,
        seed: 1
      )
        super()
        @fabric = if fabric.is_a?(Symbol) || (fabric.is_a?(String) && FABRICS.key?(fabric.to_sym))
                    fabric.to_sym
                  else
                    fabric.to_s
                  end
        @fabric_hex = resolve_named_hex(fabric, table: FABRICS, label: "canvas fabric")
        @weave = validate_unit_float(weave, :weave)
        @thread_scale = validate_float_range(thread_scale, :thread_scale, min: 0.5, max: 2.0)
        @tooth = validate_unit_float(tooth, :tooth)
        @frame = resolve_frame(frame)
        @aging = validate_unit_float(aging, :aging)
        @seed = Integer(seed)
        freeze
      end

      def static?
        true
      end

      def cache_key
        "canvas(fabric=#{@fabric_hex},weave=#{fmt(@weave)},thread_scale=#{fmt(@thread_scale)}," \
          "tooth=#{fmt(@tooth)},frame=#{@frame},aging=#{fmt(@aging)},seed=#{@seed})"
      end

      def render(width:, height:, x: 0.0, y: 0.0, t: 0.0, frame: 0) # rubocop:disable Lint/UnusedMethodArgument
        vx = Float(x)
        vy = Float(y)
        vw, vh = validate_dimensions!(width, height, label: "Canvas")

        unit_scale = [vw, vh].min / 360.0
        freq_scale = [unit_scale, 0.25].max
        weave_scale = @thread_scale * freq_scale

        ids = {
          weave: "asobi-fx-canvas-weave-s#{@seed}",
          paint: "asobi-fx-canvas-paint-s#{@seed}",
          aging: "asobi-fx-canvas-aging-s#{@seed}",
          frame: "asobi-fx-canvas-frame-s#{@seed}",
          wood:  "asobi-fx-canvas-wood-s#{@seed}"
        }

        defs = +""
        substrate = +""
        overlay = +""
        rect_attrs = %(x="#{fmt(vx)}" y="#{fmt(vy)}" width="#{fmt(vw)}" height="#{fmt(vh)}")
        filter_region = %(filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB" #{rect_attrs})

        substrate << %(<rect #{rect_attrs} fill="#{@fabric_hex}"/>)

        if @weave.positive?
          defs << build_weave_filter(ids[:weave], filter_region, weave_scale)
          sub_op = 0.35 + @weave * 0.45
          substrate << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:weave]})" )
          substrate << %(opacity="#{fmt(sub_op)}" style="mix-blend-mode:multiply;"/>)
        end

        if @aging.positive?
          defs << build_aging_gradient(ids[:aging])
          substrate << %(<rect #{rect_attrs} fill="url(##{ids[:aging]})" style="mix-blend-mode:multiply;"/>)
        end

        artwork_attrs = { "style" => "mix-blend-mode:normal;" }
        if @tooth.positive?
          defs << build_paint_coupling_filter(ids[:paint], filter_region, weave_scale, unit_scale)
          artwork_attrs["filter"] = "url(##{ids[:paint]})"
        end

        if @tooth.positive? && @weave.positive?
          overlay << %(<rect #{rect_attrs} fill="#FFFFFF" filter="url(##{ids[:weave]})" )
          overlay << %(opacity="#{fmt(@tooth * 0.42)}" style="mix-blend-mode:soft-light;"/>)
        end

        case @frame
        when :stretcher
          defs << build_stretcher_gradient(ids[:frame])
          overlay << build_stretcher_overlay(ids[:frame], vx, vy, vw, vh, unit_scale)
        when :easel
          defs << build_easel_defs(ids[:frame], ids[:wood])
          overlay << build_easel_overlay(ids[:frame], ids[:wood], vx, vy, vw, vh, unit_scale)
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

      def resolve_frame(value)
        sym = value.respond_to?(:to_sym) ? value.to_sym : value
        return sym if FRAMES.include?(sym)

        raise ArgumentError, "Unknown canvas frame: #{value.inspect} (known: #{FRAMES.join(', ')})"
      end

      def build_weave_filter(id, filter_region, weave_scale)
        hi_freq = 0.42 / weave_scale
        lo_freq = 0.045 / weave_scale
        surface_scale = 1.2 + @weave * 3.8
        [
          %(<filter id="#{id}" #{filter_region}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(hi_freq)} #{fmt(lo_freq)}" ),
          %(numOctaves="2" seed="#{@seed}" result="warp"/>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(lo_freq)} #{fmt(hi_freq)}" ),
          %(numOctaves="2" seed="#{@seed + 17}" result="weft"/>),
          %(<feBlend in="warp" in2="weft" mode="multiply" result="threads"/>),
          %(<feDiffuseLighting in="threads" lighting-color="#FFFDF8" ),
          %(surfaceScale="#{fmt(surface_scale)}" result="lit">),
          %(<feDistantLight azimuth="35" elevation="52"/></feDiffuseLighting></filter>)
        ].join
      end

      def build_paint_coupling_filter(id, filter_region, weave_scale, unit_scale)
        hi_freq = 0.42 / weave_scale
        lo_freq = 0.045 / weave_scale
        disp_scale = @tooth * 2.4 * unit_scale
        [
          %(<filter id="#{id}" #{filter_region}>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(hi_freq)} #{fmt(lo_freq)}" ),
          %(numOctaves="2" seed="#{@seed}" result="warp"/>),
          %(<feTurbulence type="fractalNoise" baseFrequency="#{fmt(lo_freq)} #{fmt(hi_freq)}" ),
          %(numOctaves="2" seed="#{@seed + 17}" result="weft"/>),
          %(<feBlend in="warp" in2="weft" mode="multiply" result="weave_disp"/>),
          %(<feDisplacementMap in="SourceGraphic" in2="weave_disp" scale="#{fmt(disp_scale)}" ),
          %(xChannelSelector="R" yChannelSelector="G" result="paint_tooth"/>),
          "</filter>"
        ].join
      end

      def build_aging_gradient(id)
        [
          %(<radialGradient id="#{id}" cx="50%" cy="50%" r="72%">),
          %(<stop offset="0%" stop-color="#E7CE9B" stop-opacity="#{fmt(@aging * 0.14)}"/>),
          %(<stop offset="60%" stop-color="#D4B278" stop-opacity="#{fmt(@aging * 0.24)}"/>),
          %(<stop offset="100%" stop-color="#9A7643" stop-opacity="#{fmt(@aging * 0.46)}"/>),
          "</radialGradient>"
        ].join
      end

      def build_stretcher_gradient(id)
        [
          %(<radialGradient id="#{id}" cx="50%" cy="50%" r="74%">),
          %(<stop offset="76%" stop-color="#3B2B1C" stop-opacity="0"/>),
          %(<stop offset="93%" stop-color="#3B2B1C" stop-opacity="0.16"/>),
          %(<stop offset="100%" stop-color="#221810" stop-opacity="0.34"/>),
          "</radialGradient>"
        ].join
      end

      def build_stretcher_overlay(grad_id, origin_x, origin_y, width, height, unit_scale)
        inset = 14.0 * unit_scale
        sw = 1.1 * unit_scale
        inner_w = [width - inset * 2.0, 2.0].max
        inner_h = [height - inset * 2.0, 2.0].max
        [
          %(<rect x="#{fmt(origin_x)}" y="#{fmt(origin_y)}" width="#{fmt(width)}" height="#{fmt(height)}" ) +
            %(fill="url(##{grad_id})"/>),
          %(<rect x="#{fmt(origin_x + inset)}" y="#{fmt(origin_y + inset)}" ) +
            %(width="#{fmt(inner_w)}" height="#{fmt(inner_h)}" fill="none" stroke="#4D3A28" ) +
            %(stroke-width="#{fmt(sw)}" opacity="0.14"/>),
          %(<rect x="#{fmt(origin_x + inset - sw)}" y="#{fmt(origin_y + inset - sw)}" ) +
            %(width="#{fmt(inner_w + sw * 2.0)}" height="#{fmt(inner_h + sw * 2.0)}" fill="none" stroke="#FFFDF8" ) +
            %(stroke-width="#{fmt(sw * 0.7)}" opacity="0.16"/>)
        ].join
      end

      def build_easel_defs(frame_id, wood_id)
        [
          %(<radialGradient id="#{frame_id}" cx="50%" cy="48%" r="74%">),
          %(<stop offset="78%" stop-color="#1C140E" stop-opacity="0"/>),
          %(<stop offset="94%" stop-color="#1C140E" stop-opacity="0.28"/>),
          %(<stop offset="100%" stop-color="#120C08" stop-opacity="0.58"/>),
          "</radialGradient>",
          %(<linearGradient id="#{wood_id}" x1="0%" y1="0%" x2="0%" y2="100%">),
          %(<stop offset="0%" stop-color="#5C4028"/>),
          %(<stop offset="18%" stop-color="#47301D"/>),
          %(<stop offset="82%" stop-color="#2E1E12"/>),
          %(<stop offset="100%" stop-color="#1A1009"/>),
          "</linearGradient>"
        ].join
      end

      def build_easel_overlay(frame_id, wood_id, origin_x, origin_y, width, height, unit_scale)
        border_w = 5.0 * unit_scale
        ledge_h = 18.0 * unit_scale
        ledge_y = origin_y + height - ledge_h
        cast_h = 6.0 * unit_scale
        bevel_h = 1.6 * unit_scale
        [
          %(<rect x="#{fmt(origin_x)}" y="#{fmt(origin_y)}" width="#{fmt(width)}" height="#{fmt(height)}" ) +
            %(fill="url(##{frame_id})"/>),
          %(<rect x="#{fmt(origin_x)}" y="#{fmt(origin_y)}" width="#{fmt(width)}" height="#{fmt(height)}" ) +
            %(fill="none" stroke="#22170F" stroke-width="#{fmt(border_w)}" opacity="0.65"/>),
          %(<rect x="#{fmt(origin_x)}" y="#{fmt(ledge_y - cast_h)}" ) +
            %(width="#{fmt(width)}" height="#{fmt(cast_h)}" fill="#120C08" opacity="0.34"/>),
          %(<rect x="#{fmt(origin_x)}" y="#{fmt(ledge_y)}" width="#{fmt(width)}" height="#{fmt(ledge_h)}" ) +
            %(fill="url(##{wood_id})"/>),
          %(<rect x="#{fmt(origin_x)}" y="#{fmt(ledge_y)}" ) +
            %(width="#{fmt(width)}" height="#{fmt(bevel_h)}" fill="#B99264" opacity="0.45"/>)
        ].join
      end
    end
  end
end
