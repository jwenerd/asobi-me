# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Scene 9 (8.5s x 1, mid / gentle): Red, Green, and Blue channels weave in and out of phase.
  class RgbPhaseDriftScene < RigScene
    def brightness_for(dot, t)
      nx = dot.x / 190.0
      ny = dot.y / 126.0

      wave =
        case dot.channel
        when :red   then Math.sin(Studio::Ease::TAU * 2.0 * t - (nx * 1.6 + ny * 0.9))
        when :green then Math.sin(Studio::Ease::TAU * 3.0 * t + nx * 2.2)
        when :blue  then Math.sin(Studio::Ease::TAU * 4.0 * t - ny * 2.0)
        end

      return 0.0 if wave < -0.25

      Studio::Ease.remap(wave, -0.25, 1.0, 0.0, 0.96)
    end
  end
end
