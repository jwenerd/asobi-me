# frozen_string_literal: true

require "digest"

module Studio
  module Materials
    # Abstract base contract for per-shape and compound-group 2D surface materials.
    class Base
      HEX_PATTERN = /\A#[0-9a-fA-F]{6}\z/
      SPACES = %i[object world].freeze
      QUALITIES = %i[standard light].freeze

      attr_reader :options

      def initialize(**options)
        merged = default_options.merge(options)
        unknown = merged.keys - allowed_option_keys
        unless unknown.empty?
          raise ArgumentError, "Unknown #{material_name} option(s): #{unknown.map(&:inspect).join(', ')}"
        end

        @options = validate_and_normalize(merged).freeze
        configure
        freeze
      end

      def material_name
        self.class.name.split("::").last.downcase
      end

      # Quantized animation step for `boil_fps`. Returns `0` when static.
      def step_for(time)
        fps = @options[:boil_fps]
        return 0 if fps.nil? || fps <= 0

        (Float(time) * fps).floor
      end

      # Deterministic short hash for `<defs>` deduplication.
      def def_id(step: 0, canvas_size: nil)
        world_size = @options[:space] == :world && canvas_size ? canvas_size.map { |v| Float(v).round(4) } : nil
        payload = [material_name, normalized_options, Integer(step), world_size]
        digest = Digest::SHA256.hexdigest(Marshal.dump(payload))[0, 10]
        "mat-#{material_name}-#{digest}"
      end

      # Deterministic `::Random` stream isolated to material, seed, step, and salt.
      def rng_for(step: 0, salt: nil)
        key = "#{material_name}:#{@options[:seed]}:#{Integer(step)}:#{salt}"
        ::Random.new(Integer(Digest::SHA256.hexdigest(key)[0, 16], 16))
      end

      def octaves(standard_count)
        @options[:quality] == :light ? 1 : Integer(standard_count)
      end

      def density_multiplier
        @options[:quality] == :light ? 0.5 : 1.0
      end

      def uses_pattern?
        false
      end

      def edge_filter_only?
        false
      end

      def allow_nil_color?
        false
      end

      def space
        @options[:space]
      end

      def color
        @options[:color]
      end

      def seed
        @options[:seed]
      end

      def edge_roughness
        @options[:edge_roughness]
      end

      def boil_fps
        @options[:boil_fps]
      end

      def quality
        @options[:quality]
      end

      def scale
        @options[:scale]
      end

      def intensity
        @options[:intensity]
      end

      # Filter coordinate space attributes respecting `space:`.
      def filter_region_attrs(view_box: nil)
        if @options[:space] == :world
          vx, vy, vw, vh = view_box || [0.0, 0.0, 360.0, 360.0]
          [
            %(filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB" ),
            %(x="#{fmt(vx)}" y="#{fmt(vy)}" width="#{fmt(vw)}" height="#{fmt(vh)}")
          ].join
        else
          'filterUnits="objectBoundingBox" color-interpolation-filters="sRGB" ' \
            'x="-15%" y="-15%" width="130%" height="130%"'
        end
      end

      # Hook 1: Return SVG `<filter>` and/or `<pattern>` markup for `<defs>` (or `nil`).
      def build_defs(id:, step:, canvas_size:, view_box: nil) # rubocop:disable Lint/UnusedMethodArgument
        nil
      end

      # Hook 2: Return fill attribute value (hex color or `"url(#mat-...)"`).
      def base_fill_attr(id:) # rubocop:disable Lint/UnusedMethodArgument
        @options[:color]
      end

      # Hook 3: Return filter attribute value (`"url(#mat-...)"`) or `nil`.
      def filter_attr(id:) # rubocop:disable Lint/UnusedMethodArgument
        nil
      end

      # Hook 4: Return procedural SVG geometry string clipped inside the shape/group (or `nil`).
      def build_clipped_overlay(rng:, bbox:, step: 0, id: nil) # rubocop:disable Lint/UnusedMethodArgument
        nil
      end

      def ==(other)
        other.instance_of?(self.class) && @options == other.options
      end
      alias eql? ==

      def hash
        [self.class, @options].hash
      end

      private

      def configure; end

      def default_options
        common_default_options.merge(specific_default_options)
      end

      def common_default_options
        {
          color:          "#C96A4B",
          seed:           1,
          space:          :object,
          edge_roughness: 0.0,
          boil_fps:       nil,
          quality:        :standard,
          scale:          1.0,
          intensity:      0.6
        }
      end

      def specific_default_options
        {}
      end

      def allowed_option_keys
        default_options.keys
      end

      def normalized_options
        @options.keys.sort.map { |k| [k, normalize_for_digest(@options[k])] }
      end

      def normalize_for_digest(val)
        case val
        when Float then val.round(6)
        when Array then val.map { |item| normalize_for_digest(item) }
        else val
        end
      end

      def validate_and_normalize(opts)
        resolved_color = if opts[:color].nil? && allow_nil_color?
                           nil
                         else
                           validate_hex(opts[:color], :color)
                         end
        {
          color:          resolved_color,
          seed:           validate_integer(opts[:seed], :seed),
          space:          validate_enum(opts[:space], :space, SPACES),
          edge_roughness: validate_float_range(opts[:edge_roughness], :edge_roughness, min: 0.0, max: 1.0),
          boil_fps:       validate_boil_fps(opts[:boil_fps]),
          quality:        validate_enum(opts[:quality], :quality, QUALITIES),
          scale:          validate_positive_float(opts[:scale], :scale),
          intensity:      validate_float_range(opts[:intensity], :intensity, min: 0.0, max: 1.0)
        }.merge(validate_specific_options(opts))
      end

      def validate_specific_options(_opts)
        {}
      end

      def validate_hex(value, name)
        str = value.to_s.strip
        return Studio::Color.rgb_to_hex(*Studio::Color.hex_to_rgb(str)).upcase if str.match?(/\A#[0-9a-fA-F]{3}\z/)
        return str.upcase if HEX_PATTERN.match?(str)

        raise ArgumentError, "Invalid #{name}: expected '#rrggbb' hex string, got #{value.inspect}"
      end

      def validate_integer(value, name)
        raise ArgumentError, "#{name} must be an Integer, got #{value.inspect}" unless value.is_a?(Integer)

        value
      end

      def validate_boil_fps(value)
        return nil if value.nil?
        unless value.is_a?(Integer)
          raise ArgumentError, "boil_fps must be nil or a positive Integer, got #{value.inspect}"
        end
        raise ArgumentError, "boil_fps must be >= 0, got #{value.inspect}" if value.negative?

        value.zero? ? nil : value
      end

      def validate_enum(value, name, allowed)
        sym = value.is_a?(Symbol) || value.is_a?(String) ? value.to_sym : nil
        return sym if sym && allowed.include?(sym)

        raise ArgumentError, "Invalid #{name}: #{value.inspect} (expected #{allowed.map(&:inspect).join(' or ')})"
      end

      def validate_float_range(value, name, min:, max:)
        raise ArgumentError, "#{name} must be Numeric, got #{value.inspect}" unless value.is_a?(Numeric)

        val = Float(value)
        unless val.finite? && val >= min && val <= max
          raise ArgumentError, "#{name} must be between #{min} and #{max}, got #{value.inspect}"
        end

        val
      end

      def validate_positive_float(value, name)
        raise ArgumentError, "#{name} must be Numeric, got #{value.inspect}" unless value.is_a?(Numeric)

        val = Float(value)
        raise ArgumentError, "#{name} must be finite and > 0, got #{value.inspect}" unless val.finite? && val.positive?

        val
      end

      def fmt(num)
        str = format("%.4f", Float(num)).sub(/\.?0+\z/, "")
        str == "-0" ? "0" : str
      end

      # Builds an optional `feDisplacementMap` chain from `in_ref` and returns `[markup, out_ref]`.
      def edge_displacement_primitives(in_ref:, step:, base_freq: 0.025, octaves_count: 2, max_scale: 14.0)
        return ["", in_ref] unless @options[:edge_roughness].positive?

        freq = base_freq / @options[:scale]
        disp_scale = @options[:edge_roughness] * max_scale * @options[:scale]
        disp_seed = @options[:seed] + Integer(step) * 31 + 97
        markup = [
          %(<feTurbulence type="turbulence" baseFrequency="#{fmt(freq)}" ),
          %(numOctaves="#{octaves(octaves_count)}" seed="#{disp_seed}" result="mat_edge_n"/>),
          %(<feDisplacementMap in="#{in_ref}" in2="mat_edge_n" scale="#{fmt(disp_scale)}" ),
          %(xChannelSelector="R" yChannelSelector="G" result="mat_edge_out"/>)
        ].join
        [markup, "mat_edge_out"]
      end
    end
  end
end
