# frozen_string_literal: true

module RuboCop
  module Cop
    module Studio
      # Ensures every `sketches/<slug>/sketch.rb` ends with a top-level `show`
      # call so both `bin/live` and `bin/export` work automatically.
      class SketchEndsWithShow < Base
        MSG = "End every sketch with `show ...` so `bin/live` and `bin/export` work automatically."

        def on_new_investigation
          ast = processed_source.ast
          return if ast.nil?

          last_node = ast.begin_type? ? ast.children.last : ast
          return if show_call?(last_node)

          add_offense(last_node)
        end

        private

        def show_call?(node)
          node&.send_type? && node.receiver.nil? && node.method?(:show)
        end
      end
    end
  end
end
