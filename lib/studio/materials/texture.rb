# frozen_string_literal: true

module Studio
  module Materials
    # Seamless, tileable PNG/JPG/WebP image-texture fill (`Studio::Materials.texture`).
    # Supports direct full-color fills (`color: nil`) as well as arbitrary hue tinting
    # via SVG blend modes (`soft_light`, `overlay`, `multiply`), auto-desaturation,
    # and optional 3D radial diffuse lighting.
    class Texture < Base
      BLENDS = %i[auto normal multiply soft_light overlay hard_light screen luminosity].freeze
      DESAT_MODES = [:auto, true, false].freeze
      TILE_REF_SIZE = 512.0

      attr_reader :spec

      def configure
        @spec = Studio::Textures.resolve(@options[:source])
      end

      def uses_pattern?
        direct_fill?
      end

      def edge_filter_only?
        true
      end

      def allow_nil_color?
        true
      end

      def source
        @options[:source]
      end

      def blend
        @options[:blend]
      end

      def tile_size
        @options[:tile_size]
      end

      def angle
        @options[:angle]
      end

      def lighting
        @options[:lighting]
      end

      def effective_blend
        b = @options[:blend]
        return b unless b == :auto
        return :normal if color.nil?

        default_b = spec.default_blend
        default_b == :normal ? :soft_light : default_b
      end

      def direct_fill?
        color.nil? || effective_blend == :normal
      end

      def desaturate_active?
        case @options[:desaturate]
        when :auto then !direct_fill? && !spec.grayscale
        when true then true
        else false
        end
      end

      def build_defs(id:, step:, canvas_size:, view_box: nil) # rubocop:disable Lint/UnusedMethodArgument
        tile = @options[:tile_size] * scale
        img_id = Studio::Textures.asset_id(@spec)
        uri = Studio::Textures.data_uri(@spec)
        use_scale = tile / TILE_REF_SIZE

        dx = 0.0
        dy = 0.0
        drot = 0.0
        if Integer(step).positive?
          boil_rng = rng_for(step: Integer(step), salt: :texture_boil)
          dx = boil_rng.rand * tile
          dy = boil_rng.rand * tile
          drot = (boil_rng.rand - 0.5) * 18.0
        end

        img_tag = %(<image id="#{img_id}" href="#{uri}" width="512" height="512" preserveAspectRatio="none"/>)
        defs = +""
        if defined?(Asobi::Memo) && (shelf = Asobi::Memo.shelf(:studio_mat_images))
          by_id = (shelf[:by_id] ||= {})
          by_id[img_id] ||= img_tag
        else
          defs << img_tag
        end

        desat_attr = ""
        if desaturate_active?
          defs << %(<filter id="mat-desat"><feColorMatrix type="saturate" values="0"/></filter>)
          desat_attr = %( filter="url(#mat-desat)")
        end

        total_angle = @options[:angle] + drot
        defs << [
          %(<pattern id="#{id}" width="#{fmt(tile)}" height="#{fmt(tile)}" patternUnits="userSpaceOnUse" ),
          %(patternTransform="rotate(#{fmt(total_angle)}) translate(#{fmt(dx)} #{fmt(dy)})">),
          %(<use href="##{img_id}" transform="scale(#{fmt(use_scale)})"#{desat_attr}/>),
          "</pattern>"
        ].join

        if @options[:lighting].positive?
          l_val = @options[:lighting]
          defs << [
            %(<radialGradient id="#{id}-light" cx="35%" cy="30%" r="70%">),
            %(<stop offset="0%" stop-color="#FFFFFF" stop-opacity="#{fmt(0.28 * l_val)}"/>),
            %(<stop offset="55%" stop-color="#FFFFFF" stop-opacity="0"/>),
            %(<stop offset="100%" stop-color="#1E1410" stop-opacity="#{fmt(0.42 * l_val)}"/>),
            "</radialGradient>"
          ].join
        end

        if @options[:edge_roughness].positive?
          disp_markup, out_ref = edge_displacement_primitives(
            in_ref:        "SourceGraphic",
            step:,
            base_freq:     0.025,
            octaves_count: edge_octaves,
            max_scale:     14.0
          )
          defs << [
            %(<filter id="#{id}-edge" #{filter_region_attrs(view_box:)}>),
            disp_markup,
            %(<feMerge><feMergeNode in="#{out_ref}"/></feMerge></filter>)
          ].join
        end

        defs
      end

      def base_fill_attr(id:)
        direct_fill? ? "url(##{id})" : color
      end

      def filter_attr(id:)
        @options[:edge_roughness].positive? ? "url(##{id}-edge)" : nil
      end

      def build_clipped_overlay(rng:, bbox:, step: 0, id: nil) # rubocop:disable Lint/UnusedMethodArgument
        bx, by, bw, bh = bbox
        return nil unless bw.positive? && bh.positive?

        pattern_id = id || def_id(step: Integer(step))
        parts = []

        unless direct_fill?
          css_blend = effective_blend.to_s.tr("_", "-")
          parts << [
            %(<rect x="#{fmt(bx)}" y="#{fmt(by)}" width="#{fmt(bw)}" height="#{fmt(bh)}" ),
            %(fill="url(##{pattern_id})" opacity="#{fmt(overlay_opacity)}" style="mix-blend-mode:#{css_blend};"/>)
          ].join
        end

        if @options[:lighting].positive?
          parts << [
            %(<rect x="#{fmt(bx)}" y="#{fmt(by)}" width="#{fmt(bw)}" height="#{fmt(bh)}" ),
            %(fill="url(##{pattern_id}-light)"/>)
          ].join
        end

        parts.empty? ? nil : parts.join
      end

      private

      def overlay_opacity
        intensity
      end

      def edge_octaves
        2
      end

      def specific_default_options
        {
          source:     nil,
          color:      nil,
          blend:      :auto,
          desaturate: :auto,
          tile_size:  120.0,
          angle:      0.0,
          lighting:   0.0
        }
      end

      def normalized_options
        resolved = @spec || Studio::Textures.resolve(@options[:source])
        img_digest = Studio::Textures.asset_id(resolved)
        @options.keys.sort.map do |k|
          val = k == :source ? img_digest : @options[k]
          [k, normalize_for_digest(val)]
        end
      end

      def validate_specific_options(opts)
        raise ArgumentError, "Texture requires `source:`" if opts[:source].nil?

        resolved = Studio::Textures.resolve(opts[:source])
        raise ArgumentError, "angle must be Numeric, got #{opts[:angle].inspect}" unless opts[:angle].is_a?(Numeric)

        desat = opts[:desaturate]
        unless DESAT_MODES.include?(desat)
          raise ArgumentError, "Invalid desaturate: #{desat.inspect} (expected :auto, true, or false)"
        end

        stored_source = Studio::Textures::CATALOG.key?(resolved.key) ? resolved.key : resolved.path
        {
          source:     stored_source,
          blend:      validate_enum(opts[:blend], :blend, BLENDS),
          desaturate: desat,
          tile_size:  validate_positive_float(opts[:tile_size], :tile_size),
          angle:      Float(opts[:angle]),
          lighting:   validate_float_range(opts[:lighting], :lighting, min: 0.0, max: 1.0)
        }
      end
    end
  end
end
