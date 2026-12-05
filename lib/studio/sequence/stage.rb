# frozen_string_literal: true

require "digest"

module Studio
  class Sequence
    # Immutable stage locked by a Sequence and shared across every Scene and Transition.
    # Guarantees identical logical paper dimensions, export scale, FPS, grain, and isolated seeds.
    class Stage
      # Compact logical `paper` coordinates keep stroke widths and radii consistent across
      # presets, while `scale` multiplies up to target pixel dimensions:
      #   :reel       -> [270, 480] * 4 = 1080x1920 (9:16 vertical)
      #   :widescreen -> [480, 270] * 4 = 1920x1080 (16:9 horizontal)
      #   :square     -> [360, 360] * 3 = 1080x1080 (1:1 square)
      PRESETS = {
        reel:       { paper: [270, 480].freeze, scale: 4 }.freeze,
        widescreen: { paper: [480, 270].freeze, scale: 4 }.freeze,
        square:     { paper: [360, 360].freeze, scale: 3 }.freeze
      }.freeze

      attr_reader :preset, :paper, :width, :height, :half_w, :half_h,
                  :fps, :scale, :output_width, :output_height, :grain, :seed,
                  :view_box, :grain_svg

      def initialize(preset: :reel, paper: nil, scale: nil, fps: 30, grain: false, seed: 42)
        preset_sym = preset&.to_sym
        preset_spec = preset_sym ? PRESETS.fetch(preset_sym) : nil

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
        # Centered SVG viewBox `[-half_w, -half_h, width, height]` matching asobi's `[0, 0]` origin.
        @view_box = Asobi::SVG.view(nil, paper: @paper).map { |v| Float(v).round(3) }.freeze
        # Precompute static grain overlay once per stage so frames only swap `#layer` markup.
        @grain_svg = build_grain_svg.freeze
        freeze
      end

      # Returns a deterministic `::Random` isolated to `key` via SHA256(seed:key),
      # so adding or reordering scenes never perturbs another scene's RNG stream.
      def rng(key)
        digest = Digest::SHA256.hexdigest("#{seed}:#{key}")
        ::Random.new(Integer(digest[0, 16], 16))
      end

      # Builds an asobi path without losing world-space position.
      # `Asobi::Shapes#path` automatically subtracts bounding-box midpoint `(cx, cy)`
      # to center the path at `[0, 0]`; restoring `(cx, cy)` keeps anchored stems pinned.
      def world_path(points, smooth: false, closed: false)
        pts = points.map { |x, y| [Float(x), Float(y)] }
        xs = pts.map(&:first)
        ys = pts.map(&:last)
        cx = xs.minmax.sum / 2.0
        cy = ys.minmax.sum / 2.0
        Asobi.path(pts, smooth:, closed:).move(right: cx, down: cy)
      end

      private

      def build_grain_svg
        return "" unless grain

        strength = Asobi::SVG.grain_strength(grain)
        return "" unless strength

        Asobi::SVG.grain(view_box, strength)
      end
    end
  end
end
