# frozen_string_literal: true

module RuboCop
  module Cop
    module Studio
      # Ensures sketches reference `::Random` instead of bare `Random` because
      # `Asobi::Sketch.evaluate` runs inside the `Asobi` namespace where
      # `Asobi::Random` shadows Ruby's top-level `::Random`.
      class TopLevelRandomInSketch < Base
        extend AutoCorrector

        MSG = "Use `::Random` instead of `Random` in sketches so `Asobi::Random` does not shadow Ruby's `Random`."

        def_node_matcher :bare_random_const?, "(const nil? :Random)"

        def on_const(node)
          return unless bare_random_const?(node)

          add_offense(node) do |corrector|
            corrector.replace(node, "::Random")
          end
        end
      end
    end
  end
end
