# frozen_string_literal: true

module RuboCop
  module Cop
    module Studio
      # Enforces `asobi`'s grammar rule that `.sounding(...)` must immediately
      # follow an event reaction (`when_clicked`, `while_hovered`,
      # `when_pressed`, or `on_beat`) rather than `.by(...)` or a plain motion.
      class SoundingAfterReaction < Base
        REACTION_METHODS = %i[when_clicked while_hovered when_pressed on_beat].freeze
        MSG = "`.sounding(...)` must directly follow an event reaction " \
              "(`when_clicked`, `while_hovered`, `when_pressed`, or `on_beat`), " \
              "not `.by(...)` or an unreactive motion."

        def on_send(node)
          return unless node.method?(:sounding)

          receiver = node.receiver
          return unless receiver&.call_type?
          return if REACTION_METHODS.include?(receiver.method_name)

          add_offense(node.loc.selector)
        end
        alias on_csend on_send
      end
    end
  end
end
