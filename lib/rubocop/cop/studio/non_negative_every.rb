# frozen_string_literal: true

module RuboCop
  module Cop
    module Studio
      # Disallows negative `every:` durations in `asobi` motions.
      # Use `clockwise: false` to reverse rotation or orbit instead.
      class NonNegativeEvery < Base
        MSG = "Motion `every:` duration must be non-negative (>= 0). " \
              "Use `clockwise: false` to reverse rotation or orbit."

        def on_pair(node)
          return unless node.key.sym_type? && node.key.value == :every
          return unless negative_number?(node.value)

          add_offense(node)
        end

        private

        def negative_number?(node)
          return node.value.negative? if node.int_type? || node.float_type?

          node.send_type? && node.method?(:-@) && (node.receiver.int_type? || node.receiver.float_type?)
        end
      end
    end
  end
end
