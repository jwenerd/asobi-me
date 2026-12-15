# frozen_string_literal: true

module Studio
  module Effects
    # Lenticular / Prismatic Sheet optical effect with periodic cylindrical lens ribs,
    # horizontal or vertical parallax slicing, RGB chromatic dispersion along high-contrast
    # borders, specular rib grooves, and optional animated iridescent tilt sheen.
    class Lenticular < Base
      SUBSTRATES = {
        dark_foil: "#0B0E16",
        pearl:     "#EDEBF2"
      }.freeze

      ORIENTATIONS = %i[vertical horizontal].freeze

      attr_reader :pitch, :parallax, :dispersion, :rib_sheen, :tilt,
                  :orientation, :substrate, :substrate_hex, :seed

      def initialize(
        pitch: 5.0,
        parallax: 0.42,
        dispersion: 0.42,
        rib_sheen: 0.36,
        tilt: 0.25,
        orientation: :vertical,
        substrate: :none,
        seed: 1
      )
        super()
        @pitch = validate_float_range(pitch, :pitch, min: 2.0, max: 24.0)
        @parallax = validate_unit_float(parallax, :parallax)
        @dispersion = validate_unit_float(dispersion, :dispersion)
        @rib_sheen = validate_unit_float(rib_sheen, :rib_sheen)
        @tilt = validate_unit_float(tilt, :tilt)
        @orientation = resolve_orientation(orientation)
        @substrate, @substrate_hex = resolve_substrate(substrate)
        @seed = Integer(seed)
        freeze
      end

      def static?
        @tilt.zero?
      end

      def cache_key
        "lenticular(pitch=#{fmt(@pitch)},parallax=#{fmt(@parallax)},dispersion=#{fmt(@dispersion)}," \
          "rib_sheen=#{fmt(@rib_sheen)},tilt=#{fmt(@tilt)},orientation=#{@orientation}," \
          "substrate=#{@substrate_hex || @substrate},seed=#{@seed})"
      end

      def render(width:, height:, x: 0.0, y: 0.0, t: 0.0, frame: 0)
        vx = Float(x)
        vy = Float(y)
        vw, vh = validate_dimensions!(width, height, label: "Lenticular")
        phase = Float(t) % 1.0

        unit_scale = [vw, vh].min / 360.0
        pitch_px = @pitch * unit_scale
        suffix = static? ? "s#{@seed}" : "s#{@seed}-f#{Integer(frame)}"

        ids = {
          backing: "asobi-fx-lent-backing-#{suffix}",
          optics:  "asobi-fx-lent-optics-#{suffix}",
          ribs:    "asobi-fx-lent-ribs-#{suffix}",
          sheen:   "asobi-fx-lent-sheen-#{suffix}"
        }

        defs = +""
        substrate_svg = +""
        overlay = +""
        rect_attrs = %(x="#{fmt(vx)}" y="#{fmt(vy)}" width="#{fmt(vw)}" height="#{fmt(vh)}")
        filter_region = %(filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB" #{rect_attrs})

        if @substrate_hex
          defs << build_backing_gradient(ids[:backing], @substrate_hex)
          substrate_svg << %(<rect #{rect_attrs} fill="#{@substrate_hex}"/>)
          substrate_svg << %(<rect #{rect_attrs} fill="url(##{ids[:backing]})"/>)
        end

        artwork_attrs = {}
        if optics_filter_active?
          defs << build_optics_filter(ids[:optics], filter_region, vx, vy, pitch_px, unit_scale, phase)
          artwork_attrs["filter"] = "url(##{ids[:optics]})"
        end

        if @tilt.positive?
          defs << build_sheen_gradient(ids[:sheen])
          overlay << build_sheen_sweeps(ids[:sheen], vx, vy, vw, vh, phase)
        end

        if @rib_sheen.positive?
          defs << build_ribs_pattern(ids[:ribs], pitch_px)
          overlay << %(<rect #{rect_attrs} fill="url(##{ids[:ribs]})" style="mix-blend-mode:soft-light;"/>)
          overlay << %(<rect #{rect_attrs} fill="url(##{ids[:ribs]})" )
          overlay << %(opacity="#{fmt(0.28 * @rib_sheen)}" style="mix-blend-mode:screen;"/>)
        end

        LayerSet.new(
          defs_svg:      defs,
          substrate_svg:,
          artwork_attrs:,
          artwork_wrap:  nil,
          overlay_svg:   overlay
        )
      end

      private

      def resolve_orientation(value)
        sym = value.respond_to?(:to_sym) ? value.to_sym : value
        return sym if ORIENTATIONS.include?(sym)

        raise ArgumentError, "Unknown lenticular orientation: #{value.inspect} (known: #{ORIENTATIONS.join(', ')})"
      end

      def resolve_substrate(value)
        return [:none, nil] if value.nil? || value.to_s == "none"

        if value.is_a?(Symbol)
          hex = SUBSTRATES.fetch(value) do
            raise ArgumentError,
                  "Unknown lenticular substrate: #{value.inspect} (known: none, #{SUBSTRATES.keys.join(', ')})"
          end
          return [value, hex]
        end

        str = value.to_s
        return [str.to_sym, SUBSTRATES[str.to_sym]] if SUBSTRATES.key?(str.to_sym)

        hex = resolve_named_hex(value, table: SUBSTRATES, label: "lenticular substrate")
        [hex, hex]
      end

      def optics_filter_active?
        @parallax.positive? || @dispersion.positive?
      end

      def build_backing_gradient(id, hex)
        highlight = Studio::Color.tint(hex, 0.14)
        edge = Studio::Color.shade(hex, 0.25, target: "#030408")
        [
          %(<radialGradient id="#{id}" cx="50%" cy="46%" r="68%">),
          %(<stop offset="0%" stop-color="#{highlight}" stop-opacity="0.72"/>),
          %(<stop offset="65%" stop-color="#{hex}" stop-opacity="0.15"/>),
          %(<stop offset="100%" stop-color="#{edge}" stop-opacity="0.65"/>),
          "</radialGradient>"
        ].join
      end

      def build_optics_filter(id, filter_region, origin_x, origin_y, pitch_px, unit_scale, phase)
        primitives = +""
        primitives << build_displacement_tile(origin_x, origin_y, pitch_px)

        base_scale = @parallax * pitch_px * 0.75
        if @dispersion.positive?
          disp_delta = @dispersion * pitch_px * 0.36
          tilt_mod = 0.75 + 0.35 * Math.sin(Studio::Ease::TAU * phase) * @tilt
          disp_shift = @dispersion * unit_scale * tilt_mod

          r_scale = base_scale + disp_delta
          g_scale = base_scale
          b_scale = [base_scale - disp_delta, 0.0].max

          dx_shift = @orientation == :vertical ? disp_shift : 0.0
          dy_shift = @orientation == :horizontal ? disp_shift : 0.0

          primitives << channel_matrix("SourceGraphic", "lent_r", r: 1)
          primitives << displace_and_offset("lent_r", r_scale, -dx_shift, -dy_shift, "lent_r_out")

          primitives << channel_matrix("SourceGraphic", "lent_g", g: 1)
          primitives << displace_and_offset("lent_g", g_scale, 0.0, 0.0, "lent_g_out")

          primitives << channel_matrix("SourceGraphic", "lent_b", b: 1)
          primitives << displace_and_offset("lent_b", b_scale, dx_shift, dy_shift, "lent_b_out")

          primitives << %(<feBlend in="lent_r_out" in2="lent_g_out" mode="screen" result="lent_rg"/>)
          primitives << %(<feBlend in="lent_rg" in2="lent_b_out" mode="screen" result="lent_out"/>)
        else
          primitives << %(<feDisplacementMap in="SourceGraphic" in2="lent_map" scale="#{fmt(base_scale)}" )
          primitives << %(xChannelSelector="R" yChannelSelector="G"/>)
        end

        %(<filter id="#{id}" #{filter_region}>#{primitives}</filter>)
      end

      def build_displacement_tile(origin_x, origin_y, pitch_px)
        data_uri = displacement_tile_uri
        [
          %(<feImage href="#{data_uri}" x="#{fmt(origin_x)}" y="#{fmt(origin_y)}" ),
          %(width="#{fmt(pitch_px)}" height="#{fmt(pitch_px)}" preserveAspectRatio="none" result="lent_tile"/>),
          %(<feTile in="lent_tile" result="lent_map"/>)
        ].join
      end

      def displacement_tile_uri
        stops = [
          [0, 128],
          [12, 212],
          [25, 248],
          [38, 212],
          [50, 128],
          [62, 44],
          [75, 8],
          [88, 44],
          [100, 128]
        ]

        if @orientation == :vertical
          grad_attrs = 'x1="0%" y1="0%" x2="100%" y2="0%"'
          stop_tags = stops.map do |pct, val|
            %(<stop offset="#{pct}%" stop-color="rgb(#{val},128,128)"/>)
          end.join
        else
          grad_attrs = 'x1="0%" y1="0%" x2="0%" y2="100%"'
          stop_tags = stops.map do |pct, val|
            %(<stop offset="#{pct}%" stop-color="rgb(128,#{val},128)"/>)
          end.join
        end

        svg = '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">' \
              "<defs><linearGradient id=\"g\" #{grad_attrs}>#{stop_tags}</linearGradient></defs>" \
              '<rect width="64" height="64" fill="url(#g)"/></svg>'

        encoded = svg.gsub("%", "%25").gsub("#", "%23").gsub("<", "%3C")
                    .gsub(">", "%3E").gsub('"', "%22").gsub(" ", "%20")
        "data:image/svg+xml;charset=utf-8,#{encoded}"
      end

      def channel_matrix(input, result, r: 0, g: 0, b: 0)
        values = "#{r} 0 0 0 0  0 #{g} 0 0 0  0 0 #{b} 0 0  0 0 0 1 0"
        %(<feColorMatrix in="#{input}" type="matrix" values="#{values}" result="#{result}"/>)
      end

      def displace_and_offset(input, scale, shift_x, shift_y, result)
        if shift_x.zero? && shift_y.zero?
          return %(<feDisplacementMap in="#{input}" in2="lent_map" scale="#{fmt(scale)}" ) +
                 %(xChannelSelector="R" yChannelSelector="G" result="#{result}"/>)
        end

        disp_res = "#{result}_d"
        [
          %(<feDisplacementMap in="#{input}" in2="lent_map" scale="#{fmt(scale)}" ),
          %(xChannelSelector="R" yChannelSelector="G" result="#{disp_res}"/>),
          %(<feOffset in="#{disp_res}" dx="#{fmt(shift_x)}" dy="#{fmt(shift_y)}" result="#{result}"/>)
        ].join
      end

      def build_ribs_pattern(id, pitch_px)
        grad_attrs = if @orientation == :vertical
                       'x1="0%" y1="0%" x2="100%" y2="0%"'
                     else
                       'x1="0%" y1="0%" x2="0%" y2="100%"'
                     end
        grad_id = "#{id}-g"
        groove_op = 0.24 * @rib_sheen
        ridge_op = 0.28 * @rib_sheen
        glint_op = 0.12 * @rib_sheen

        [
          %(<pattern id="#{id}" width="#{fmt(pitch_px)}" height="#{fmt(pitch_px)}" patternUnits="userSpaceOnUse">),
          %(<linearGradient id="#{grad_id}" #{grad_attrs}>),
          %(<stop offset="0%" stop-color="#000000" stop-opacity="#{fmt(groove_op)}"/>),
          %(<stop offset="22%" stop-color="#FFFFFF" stop-opacity="#{fmt(ridge_op)}"/>),
          %(<stop offset="52%" stop-color="#FFFFFF" stop-opacity="0"/>),
          %(<stop offset="82%" stop-color="#D4F0FF" stop-opacity="#{fmt(glint_op)}"/>),
          %(<stop offset="100%" stop-color="#000000" stop-opacity="#{fmt(groove_op)}"/>),
          "</linearGradient>",
          %(<rect x="0" y="0" width="#{fmt(pitch_px)}" height="#{fmt(pitch_px)}" fill="url(##{grad_id})"/>),
          "</pattern>"
        ].join
      end

      def build_sheen_gradient(id)
        [
          %(<linearGradient id="#{id}" x1="0%" y1="0%" x2="100%" y2="0%">),
          %(<stop offset="0%" stop-color="#FFFFFF" stop-opacity="0"/>),
          %(<stop offset="18%" stop-color="#58E8FF" stop-opacity="0.78"/>),
          %(<stop offset="36%" stop-color="#C47BFF" stop-opacity="0.86"/>),
          %(<stop offset="52%" stop-color="#FF6EC7" stop-opacity="0.82"/>),
          %(<stop offset="68%" stop-color="#FFE066" stop-opacity="0.84"/>),
          %(<stop offset="84%" stop-color="#64FFDA" stop-opacity="0.72"/>),
          %(<stop offset="100%" stop-color="#FFFFFF" stop-opacity="0"/>),
          "</linearGradient>"
        ].join
      end

      def build_sheen_sweeps(id, origin_x, origin_y, width, height, phase)
        band_w = width * 0.56
        travel = width * 1.4 + band_w
        band_x = origin_x - width * 0.2 + (phase * travel) - band_w
        opacity = @tilt * 0.22
        overscan_y = origin_y - height * 0.35
        overscan_h = height * 1.7
        pivot_y = origin_y + height * 0.5

        [band_x, band_x - travel, band_x + travel].filter_map do |x_pos|
          next if x_pos + band_w <= origin_x - width * 0.45 || x_pos >= origin_x + width * 1.45

          pivot_x = x_pos + band_w * 0.5
          %(<rect x="#{fmt(x_pos)}" y="#{fmt(overscan_y)}" width="#{fmt(band_w)}" height="#{fmt(overscan_h)}" ) +
            %(transform="rotate(-14 #{fmt(pivot_x)} #{fmt(pivot_y)})" ) +
            %(fill="url(##{id})" opacity="#{fmt(opacity)}" style="mix-blend-mode:screen;"/>)
        end.join
      end
    end
  end
end
