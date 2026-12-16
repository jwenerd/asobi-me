# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Scene 6 (4.2s x 2 = 126f/loop, fast / harsh): 21 quantized zero-fade matrix strobe hits.
  class StrobeMatrixScene < RigScene
    TOTAL_STATES = 21

    def brightness_for(dot, t)
      state = Studio::Ease.stepped_state(t, total_frames: 126, hold_frames: 6, states: TOTAL_STATES)
      lit = active_for_state?(state, dot)
      lit ? 0.96 : 0.0
    end

    private

    def active_for_state?(state, dot)
      s = dot.strand_idx
      d = dot.dot_idx
      case state
      when 0, 2   then (s + d).even?
      when 1, 3   then (s + d).odd?
      when 4      then s < 5
      when 5      then s > 5
      when 6      then s == 5
      when 7      then s < 3 || s > 7
      when 8      then d < 5
      when 9      then d >= 5
      when 10     then d.between?(3, 6)
      when 11     then d <= 1 || d >= 8
      when 12, 14 then s.odd?
      when 13, 15 then s.even?
      when 16     then dot.channel == :red
      when 17     then dot.channel == :green
      when 18     then dot.channel == :blue
      when 19     then true
      else             false
      end
    end
  end
end
