# frozen_string_literal: true

module Studio
  # Sketch-focused stage & concise DSL for standalone `sketches/<slug>/sketch.rb` files.
  module Sketch
    @last_stage = nil

    class << self
      attr_accessor :last_stage

      def reset_stage!
        @last_stage = nil
      end
    end

    # Immutable stage passed into `Studio.sketch` blocks, adding sketch-specific `on`
    # background and `controls` metadata on top of `Studio::Stage`.
    class Stage < Studio::Stage
      attr_reader :on, :controls, :clip

      alias background on
      alias clip? clip

      def initialize(preset: :square, paper: nil, scale: nil, fps: 30, grain: nil, seed: 42,
                     on: :white, controls: true, clip: true, canvas_effect: nil, time: 0.0)
        # Preserve `raw_grain` (including `nil`) for `Asobi::Sketch.show`, while coercing
        # `grain` to boolean/numeric for `Studio::Stage#grain_svg` generation.
        super(
          preset:,
          paper:,
          scale:,
          fps:,
          grain:         grain || false,
          seed:,
          canvas_effect:,
          time:,
          on:,
          controls:,
          clip:,
          raw_grain:     grain
        )
      end

      # Options forwarded directly to `Asobi::Sketch.show` / `Asobi::Reel`.
      def show_options
        opts = { on: @on, paper: @paper, grain: @raw_grain, controls: @controls }
        opts[:renderer] = :svg if @canvas_effect
        opts
      end

      private

      def configure(on: :white, controls: true, clip: true, raw_grain: nil)
        @on = on
        @controls = controls
        @clip = clip ? true : false
        @raw_grain = raw_grain
      end
    end
  end

  module_function

  # Evaluates a standalone sketch inside an immutable `Studio::Sketch::Stage` and registers
  # the resulting `Asobi::Art` or `Asobi::Motion` with `Asobi::Sketch.show` so `bin/live`,
  # `bin/export`, and `bin/build-site` work seamlessly without trailing `show` boilerplate.
  # By default (`clip: true`), clips the stage output to `[stage.width, stage.height]` so
  # off-stage geometry never bleeds outside the paper frame in standalone or fullscreen views.
  def sketch(preset: :square, paper: nil, scale: nil, fps: 30, on: :white, grain: nil, seed: 42,
             controls: true, clip: true, canvas_effect: nil)
    raise ArgumentError, "Studio.sketch requires a block" unless block_given?

    stage = Sketch::Stage.new(preset:, paper:, scale:, fps:, grain:, seed:, on:, controls:, clip:, canvas_effect:)
    Sketch.last_stage = stage
    piece = yield(stage)
    piece = piece.clipped_by(Asobi.rect(stage.width, stage.height)) if stage.clip? && piece.respond_to?(:clipped_by)
    Asobi::Sketch.show(piece, **stage.show_options)
    piece
  end
end
