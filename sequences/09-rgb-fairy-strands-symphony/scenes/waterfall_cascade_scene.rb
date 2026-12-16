# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Scene 2 (4.2s x 2, mid / rhythmic): alternating up/down column chases with fading tails.
  class WaterfallCascadeScene < RigScene
    def brightness_for(dot, t)
      dir = dot.strand_idx.even? ? 1.0 : -1.0
      dot_pos = dot.dot_idx / Float(DOTS_PER_STRAND)
      strand_offset = dot.strand_idx * 0.11
      travel = t * 2.0 * dir + strand_offset

      best = 0.0
      2.times do |packet_idx|
        head = (travel + packet_idx * 0.5) % 1.0
        delta = dir.positive? ? (head - dot_pos) % 1.0 : (dot_pos - head) % 1.0
        next if delta > 0.28

        val = Studio::Ease.attack_decay(delta / 0.28, peak_at: 0.16, decay_power: 1.75)
        best = val if val > best
      end

      flicker = 0.92 + 0.08 * Math.sin(Studio::Ease::TAU * 14.0 * t + dot.flicker_phase)
      Studio::Ease.clamp(best * flicker)
    end
  end
end
