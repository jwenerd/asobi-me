# frozen_string_literal: true

module Studio
  class Sequence
    # Immutable stage locked by a Sequence and shared across every Scene and Transition.
    # Inherits shared format presets, coordinate helpers, and deterministic RNG from `Studio::Stage`
    # (`lib/studio/stage.rb`), keeping `:reel` as the default preset for sequences.
    class Stage < Studio::Stage
      def initialize(preset: :reel, **)
        super
      end
    end
  end
end
