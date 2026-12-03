# frozen_string_literal: true

module RuboCop
  module Cop
    module Studio
      # Requires an explicit `seed:` keyword argument on `.scattered(...)` calls
      # so sketch exports are deterministic and cache digests stay reproducible.
      class ExplicitSeedOnScattered < Base
        MSG = "Pass an explicit `seed:` to `.scattered(...)` so exports stay deterministic."

        def on_send(node)
          return unless node.method?(:scattered)
          return if explicit_seed_or_splat?(node)

          add_offense(node.loc.selector)
        end
        alias on_csend on_send

        private

        def explicit_seed_or_splat?(node)
          node.arguments.any? do |arg|
            next false unless arg.hash_type?

            arg.children.any? do |child|
              child.kwsplat_type? || (child.pair_type? && child.key.sym_type? && child.key.value == :seed)
            end
          end
        end
      end
    end
  end
end
