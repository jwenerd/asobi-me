# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Scene 3 (4.5s x 2 = 135f/loop, mid / harsh): zero-fade mechanical RGB channel hops.
  class RgbChannelJumpScene < RigScene
    JUMP_STATES = [
      %i[red].freeze,
      %i[green].freeze,
      %i[blue].freeze,
      [].freeze,
      %i[red green].freeze,
      %i[green blue].freeze,
      %i[red blue].freeze,
      %i[red green blue].freeze,
      [].freeze
    ].freeze

    def brightness_for(dot, t)
      step_idx = Studio::Ease.stepped_state(t, total_frames: 135, hold_frames: 15, states: JUMP_STATES.length)
      return 0.0 unless JUMP_STATES[step_idx].include?(dot.channel)

      0.90 + 0.10 * Math.sin(Studio::Ease::TAU * 18.0 * t + dot.flicker_phase)
    end
  end
end
