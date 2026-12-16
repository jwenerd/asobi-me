# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Scene 4 (8.0s x 1, slow / gentle): sparse prime-cycle fireflies winking cleanly off.
  class FireflyDuskScene < RigScene
    def brightness_for(dot, t)
      twinkle_t = (t * dot.twinkle_cycles + dot.twinkle_phase) % 1.0
      twinkle = Studio::Ease.periodic_pulse(twinkle_t, 0.5, 0.20, 0.28)

      breeze_phase = (t - dot.x / 460.0) % 1.0
      breeze = 0.45 + 0.55 * Studio::Ease.periodic_pulse(breeze_phase, 0.5, 0.35, 0.35)

      val = twinkle * breeze
      return 0.0 if val < 0.08

      Studio::Ease.remap(val, 0.08, 0.95, 0.0, 0.96)
    end
  end
end
