# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Scene 8 (4.0s x 2, fast / kinetic): dense staccato droplets streaming down at varied speeds.
  class HyperRainScene < RigScene
    def brightness_for(dot, t)
      strand = rig.strands[dot.strand_idx]
      dot_pos = dot.dot_idx / Float(DOTS_PER_STRAND)
      head = (t * strand.rain_speed + strand.rain_phase) % 1.0
      delta = (head - dot_pos) % 1.0
      return 0.0 if delta > 0.38

      val = Studio::Ease.attack_decay(delta / 0.38, peak_at: 0.14, decay_power: 1.9)
      Studio::Ease.clamp(val)
    end
  end
end
