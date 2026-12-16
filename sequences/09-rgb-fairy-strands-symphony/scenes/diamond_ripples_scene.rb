# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Scene 7 (4.5s x 2, mid / gentle): symmetrical diamond shockwaves from center bulb.
  class DiamondRipplesScene < RigScene
    def brightness_for(dot, t)
      dx = (dot.strand_idx - 5.0).abs / 5.0
      dy = (dot.dot_idx - 4.5).abs / 4.5
      diamond_dist = 0.55 * dx + 0.45 * dy

      wave_t = (t * 3.0 - diamond_dist * 0.85) % 1.0
      pulse = Studio::Ease.periodic_pulse(wave_t, 0.5, 0.24, 0.34)

      core_glow = 0.14 * (1.0 - diamond_dist)
      Studio::Ease.clamp(pulse + core_glow)
    end
  end
end
