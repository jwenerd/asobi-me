# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Scene 1 (8.0s x 1, slow / gentle): wide unhurried breathing swells across the 11-strand rig.
  class SlowWakeScene < RigScene
    def brightness_for(dot, t)
      nx = dot.x / 190.0
      ny = dot.y / 126.0
      dist = Math.sqrt(nx * nx * 0.65 + ny * ny * 0.35)

      swell = 0.5 + 0.5 * Math.cos(Studio::Ease::TAU * t - dist * 2.1)
      drift = 0.5 + 0.5 * Math.sin(Studio::Ease::TAU * 2.0 * t - (nx * 1.4 + ny * 0.9))
      raw = 0.62 * swell + 0.38 * drift

      return 0.0 if raw < 0.18

      Studio::Ease.remap(raw, 0.18, 0.98, 0.0, 0.88)
    end
  end
end
