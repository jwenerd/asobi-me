# frozen_string_literal: true

module Studio
  # Sketch-focused stage & concise DSL for standalone `sketches/<slug>/sketch.rb` files.
  module Sketch
    # Immutable stage passed into `Studio.sketch` blocks, adding sketch-specific `on`
    # background and `controls` metadata on top of `Studio::Stage`.
    class Stage < Studio::Stage
      attr_reader :on, :controls

      alias background on

      def initialize(preset: :square, paper: nil, scale: nil, fps: 30, grain: nil, seed: 42,
                     on: :white, controls: true)
        super(
          preset:,
          paper:,
          scale:,
          fps:,
          grain:     grain || false,
          seed:,
          on:,
          controls:,
          raw_grain: grain
        )
      end

      def show_options
        { on: @on, paper: @paper, grain: @raw_grain, controls: @controls }
      end

      private

      def configure(on: :white, controls: true, raw_grain: nil)
        @on = on
        @controls = controls
        @raw_grain = raw_grain
      end
    end
  end

  module_function

  def sketch(preset: :square, paper: nil, scale: nil, fps: 30, on: :white, grain: nil, seed: 42,
             controls: true)
    raise ArgumentError, "Studio.sketch requires a block" unless block_given?

    stage = Sketch::Stage.new(preset:, paper:, scale:, fps:, grain:, seed:, on:, controls:)
    piece = yield(stage)
    Asobi::Sketch.show(piece, **stage.show_options)
    piece
  end
end
