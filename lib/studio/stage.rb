# frozen_string_literal: true

require "digest"

module Studio
  # Immutable shared stage base class enforcing locked canvas dimensions (`paper`),
  # export `scale`, `fps`, `grain`, and deterministic derived RNG seeds across both
  # standalone sketches (`Studio::Sketch::Stage`) and multi-scene sequences (`Studio::Sequence::Stage`).
  class Stage
    # Compact logical `paper` coordinates keep stroke widths and radii consistent across
    # presets, while `scale` multiplies up to target pixel dimensions:
    #   :reel       -> [270, 480] * 4 = 1080x1920 (9:16 vertical)
    #   :widescreen -> [480, 270] * 4 = 1920x1080 (16:9 horizontal)
    #   :square     -> [360, 360] * 3 = 1080x1080 (1:1 square)
    #   :landscape  -> [400, 300] * 3 = 1200x900  (4:3 horizontal)
    #   :classic    -> [220, 220] * 4 = 880x880   (1:1 compact studio card)
    PRESETS = {
      reel:       { paper: [270, 480].freeze, scale: 4 }.freeze,
      widescreen: { paper: [480, 270].freeze, scale: 4 }.freeze,
      square:     { paper: [360, 360].freeze, scale: 3 }.freeze,
      landscape:  { paper: [400, 300].freeze, scale: 3 }.freeze,
      classic:    { paper: [220, 220].freeze, scale: 4 }.freeze
    }.freeze

    def self.preset_names
      PRESETS.keys
    end

    def self.preset_spec(name)
      PRESETS.fetch(name.to_sym) do
        raise ArgumentError, "Unknown stage preset: #{name.inspect} (known: #{PRESETS.keys.join(', ')})"
      end
    end

    attr_reader :preset, :paper, :width, :height, :half_w, :half_h,
                :fps, :scale, :output_width, :output_height, :grain, :seed,
                :view_box, :grain_svg, :canvas_effect, :time

    def initialize(preset: :reel, paper: nil, scale: nil, fps: 30, grain: false, seed: 42,
                   canvas_effect: nil, time: 0.0, **)
      preset_sym = preset&.to_sym
      preset_spec = preset_sym ? self.class.preset_spec(preset_sym) : nil

      resolved_paper = paper || preset_spec&.fetch(:paper)
      raise ArgumentError, "Stage requires a valid preset or explicit paper: [w, h]" unless resolved_paper

      valid_paper = resolved_paper.is_a?(Array) && resolved_paper.size == 2 &&
                    resolved_paper.all? { |n| n.is_a?(Numeric) && n.positive? }
      raise ArgumentError, "Invalid paper dimensions: #{resolved_paper.inspect}" unless valid_paper

      resolved_scale = scale || preset_spec&.fetch(:scale) || 4
      unless resolved_scale.is_a?(Numeric) && resolved_scale.positive?
        raise ArgumentError, "Stage scale must be positive"
      end
      raise ArgumentError, "Stage fps must be a positive integer" unless fps.is_a?(Integer) && fps.positive?

      @preset = preset_sym
      @paper = resolved_paper.map { |v| Float(v) }.freeze
      @width = @paper[0]
      @height = @paper[1]
      @half_w = @width / 2.0
      @half_h = @height / 2.0
      @fps = fps
      @scale = Integer(resolved_scale)
      @output_width = (@width * @scale).round
      @output_height = (@height * @scale).round
      @grain = grain
      @seed = Integer(seed)
      @canvas_effect = Studio::Effects.resolve(canvas_effect)
      @time = Float(time)
      # Centered SVG viewBox `[-half_w, -half_h, width, height]` matching asobi's `[0, 0]` origin.
      @view_box = Asobi::SVG.view(nil, paper: @paper).map { |v| Float(v).round(3) }.freeze
      # Precompute static grain overlay once per stage so frames only swap `#layer` markup.
      @grain_svg = build_grain_svg.freeze
      # Subclass hook runs before `freeze` so subclasses can bind extra immutable state.
      configure(**)
      freeze
    end

    # Returns a deterministic `::Random` isolated to `key` via SHA256(seed:key),
    # so adding or reordering scenes/layers never perturbs another stream.
    def rng(key)
      digest = Digest::SHA256.hexdigest("#{seed}:#{key}")
      ::Random.new(Integer(digest[0, 16], 16))
    end

    # Builds an asobi path without losing world-space position.
    # Delegates to `Studio::Geometry.world_path`.
    def world_path(points, smooth: false, closed: false)
      Studio::Geometry.world_path(points, smooth:, closed:)
    end

    # Centered 2D lattice sized to this stage (`width` x `height`).
    def grid(cols:, rows:, margin_x: 0.0, margin_y: 0.0)
      Studio::Layout.grid(cols:, rows:, width:, height:, margin_x:, margin_y:)
    end

    # Deterministic cell-jittered scatter sized to this stage (`width` x `height`).
    def stratified_grid(cols:, rows:, key: :scatter, rng: nil, jitter: 0.72, fill: 1.0,
                        margin_x: 0.0, margin_y: 0.0)
      Studio::Layout.stratified_grid(
        cols:, rows:, width:, height:, rng: rng || self.rng(key),
        jitter:, fill:, margin_x:, margin_y:
      )
    end

    # Collects multiple overlapping shapes inside `&block` and renders them as a single
    # seam-free compound `Studio::Materials::Node` (with optional separate stroke sibling).
    def with_material(material, stroke_mode: :separate, stroke: nil, stroke_width: nil,
                      stroke_dasharray: nil, stroke_linecap: nil, stroke_linejoin: nil,
                      stroke_opacity: nil, opacity: nil, time: nil)
      raise ArgumentError, "with_material requires a block" unless block_given?

      collector = MaterialCollector.new
      result = yield(collector)
      eff_time = time.nil? ? @time : Float(time)
      group_stroke = {
        stroke:,
        stroke_width:,
        stroke_dasharray:,
        stroke_linecap:,
        stroke_linejoin:,
        stroke_opacity:
      }.compact

      if collector.entries.empty?
        return Studio::Materials.apply(
          result,
          material,
          stroke_mode:,
          time:        eff_time,
          view_box:,
          canvas_size: [@width, @height],
          **group_stroke,
          opacity:
        )
      end

      items = collector.entries.map do |entry|
        merged = group_stroke.merge(entry[:stroke_attrs])
        Studio::Materials::Node::Item.new(art: entry[:art], stroke_attrs: merged.freeze)
      end

      Studio::Materials::Node.new(
        items:,
        material:,
        stroke_mode:,
        step:        material.step_for(eff_time),
        view_box:,
        canvas_size: [@width, @height],
        opacity:     opacity.nil? ? 1.0 : Float(opacity)
      )
    end

    # rubocop:disable Naming/MethodParameterName
    def circle(r:, cx: 0.0, cy: 0.0, fill: nil, stroke: nil, stroke_width: nil,
               stroke_dasharray: nil, stroke_linecap: nil, stroke_linejoin: nil,
               stroke_opacity: nil, stroke_mode: :separate, opacity: nil, time: nil)
      art = Asobi.circle(Float(r)).move(right: Float(cx), down: Float(cy))
      build_stage_shape(
        art,
        fill:, stroke:, stroke_width:, stroke_dasharray:, stroke_linecap:,
        stroke_linejoin:, stroke_opacity:, stroke_mode:, opacity:, time:
      )
    end

    def ellipse(rx:, ry:, cx: 0.0, cy: 0.0, fill: nil, stroke: nil, stroke_width: nil,
                stroke_dasharray: nil, stroke_linecap: nil, stroke_linejoin: nil,
                stroke_opacity: nil, stroke_mode: :separate, opacity: nil, time: nil)
      art = Asobi.ellipse(Float(rx), Float(ry)).move(right: Float(cx), down: Float(cy))
      build_stage_shape(
        art,
        fill:, stroke:, stroke_width:, stroke_dasharray:, stroke_linecap:,
        stroke_linejoin:, stroke_opacity:, stroke_mode:, opacity:, time:
      )
    end

    def rect(width:, height:, x: nil, y: nil, cx: nil, cy: nil, rx: 0.0, ry: 0.0,
             fill: nil, stroke: nil, stroke_width: nil, stroke_dasharray: nil,
             stroke_linecap: nil, stroke_linejoin: nil, stroke_opacity: nil,
             stroke_mode: :separate, opacity: nil, time: nil)
      spec = { type: :rect, width:, height:, rx:, ry: }
      spec[:x] = x unless x.nil?
      spec[:y] = y unless y.nil?
      spec[:cx] = cx unless cx.nil?
      spec[:cy] = cy unless cy.nil?
      art = Studio::Materials::SvgComposer.shape_hash_to_art(spec)
      build_stage_shape(
        art,
        fill:, stroke:, stroke_width:, stroke_dasharray:, stroke_linecap:,
        stroke_linejoin:, stroke_opacity:, stroke_mode:, opacity:, time:
      )
    end

    def polygon(points:, fill: nil, stroke: nil, stroke_width: nil,
                stroke_dasharray: nil, stroke_linecap: nil, stroke_linejoin: nil,
                stroke_opacity: nil, stroke_mode: :separate, opacity: nil, time: nil)
      art = Studio::Geometry.world_path(points, smooth: false, closed: true)
      build_stage_shape(
        art,
        fill:, stroke:, stroke_width:, stroke_dasharray:, stroke_linecap:,
        stroke_linejoin:, stroke_opacity:, stroke_mode:, opacity:, time:
      )
    end

    def path(d: nil, points: nil, smooth: false, closed: false, fill: nil,
             stroke: nil, stroke_width: nil, stroke_dasharray: nil,
             stroke_linecap: nil, stroke_linejoin: nil, stroke_opacity: nil,
             stroke_mode: :separate, opacity: nil, time: nil)
      art = if d
              Studio::Materials::SvgComposer.path_art_from_d(d)
            elsif points
              Studio::Geometry.world_path(points, smooth:, closed:)
            else
              raise ArgumentError, "Stage#path requires `d:` or `points:`"
            end
      build_stage_shape(
        art,
        fill:, stroke:, stroke_width:, stroke_dasharray:, stroke_linecap:,
        stroke_linejoin:, stroke_opacity:, stroke_mode:, opacity:, time:
      )
    end
    # rubocop:enable Naming/MethodParameterName

    # Collector yielded by `Stage#with_material` for building compound silhouettes.
    class MaterialCollector
      attr_reader :entries

      def initialize
        @entries = []
      end

      # rubocop:disable Naming/MethodParameterName
      def circle(r:, cx: 0.0, cy: 0.0, **stroke_opts)
        art = Asobi.circle(Float(r)).move(right: Float(cx), down: Float(cy))
        add(art, **stroke_opts)
      end

      def ellipse(rx:, ry:, cx: 0.0, cy: 0.0, **stroke_opts)
        art = Asobi.ellipse(Float(rx), Float(ry)).move(right: Float(cx), down: Float(cy))
        add(art, **stroke_opts)
      end

      def rect(width:, height:, x: nil, y: nil, cx: nil, cy: nil, rx: 0.0, ry: 0.0, **stroke_opts)
        spec = { type: :rect, width:, height:, rx:, ry: }
        spec[:x] = x unless x.nil?
        spec[:y] = y unless y.nil?
        spec[:cx] = cx unless cx.nil?
        spec[:cy] = cy unless cy.nil?
        add(Studio::Materials::SvgComposer.shape_hash_to_art(spec), **stroke_opts)
      end

      def polygon(points:, **stroke_opts)
        add(Studio::Geometry.world_path(points, smooth: false, closed: true), **stroke_opts)
      end

      def path(d: nil, points: nil, smooth: false, closed: false, **stroke_opts)
        art = if d
                Studio::Materials::SvgComposer.path_art_from_d(d)
              elsif points
                Studio::Geometry.world_path(points, smooth:, closed:)
              else
                raise ArgumentError, "path requires `d:` or `points:`"
              end
        add(art, **stroke_opts)
      end
      # rubocop:enable Naming/MethodParameterName

      def add(art, stroke: nil, stroke_width: nil, stroke_dasharray: nil,
              stroke_linecap: nil, stroke_linejoin: nil, stroke_opacity: nil)
        stroke_attrs = {
          stroke:,
          stroke_width:,
          stroke_dasharray:,
          stroke_linecap:,
          stroke_linejoin:,
          stroke_opacity:
        }.compact
        @entries << { art: Asobi.art(art), stroke_attrs: }
        art
      end
    end

    private

    def build_stage_shape(art, fill:, stroke:, stroke_width:, stroke_dasharray:, stroke_linecap:,
                          stroke_linejoin:, stroke_opacity:, stroke_mode:, opacity:, time:)
      if fill.is_a?(Studio::Materials::Base)
        eff_time = time.nil? ? @time : Float(time)
        return Studio::Materials.apply(
          art,
          fill,
          stroke_mode:,
          time:             eff_time,
          view_box:,
          canvas_size:      [@width, @height],
          stroke:,
          stroke_width:,
          stroke_dasharray:,
          stroke_linecap:,
          stroke_linejoin:,
          stroke_opacity:,
          opacity:
        )
      end

      styled = art
      if fill && fill.to_s != "none"
        styled = styled.colored(fill)
        styled = styled.stroke(stroke, width: stroke_width || 1.0) if stroke && stroke.to_s != "none"
      elsif stroke && stroke.to_s != "none"
        styled = styled.outlined(stroke, width: stroke_width || 1.0)
      end
      styled = styled.opacity(opacity) unless opacity.nil?
      styled
    end

    def configure(**extra)
      return if extra.empty?

      raise ArgumentError, "Unknown stage option(s): #{extra.keys.map(&:inspect).join(', ')}"
    end

    def build_grain_svg
      return "" unless grain

      strength = Asobi::SVG.grain_strength(grain)
      return "" unless strength

      Asobi::SVG.grain(view_box, strength)
    end
  end
end
