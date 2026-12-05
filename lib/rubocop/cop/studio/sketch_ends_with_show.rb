# frozen_string_literal: true

module RuboCop
  module Cop
    module Studio
      # Ensures every `sketches/<slug>/sketch.rb` ends with a top-level `show`
      # call or `Studio.sketch(...) { ... }` block so `bin/live` and `bin/export`
      # work automatically.
      class SketchEndsWithShow < Base
        MSG = "End every sketch with `show ...` or `Studio.sketch(...) { ... }` so `bin/live` and `bin/export` " \
              "work automatically."

        def on_new_investigation
          ast = processed_source.ast
          return if ast.nil?

          last_node = ast.begin_type? ? ast.children.last : ast
          return if show_call?(last_node) || studio_sketch_block?(last_node)

          add_offense(last_node)
        end

        private

        def show_call?(node)
          node&.send_type? && node.receiver.nil? && node.method?(:show)
        end

        def studio_sketch_block?(node)
          return false unless node&.block_type? || node&.numblock_type?

          send_node = node.send_node
          recv = send_node.receiver
          recv&.const_type? && recv.namespace.nil? && recv.short_name == :Studio && send_node.method?(:sketch)
        end
      end
    end
  end
end
