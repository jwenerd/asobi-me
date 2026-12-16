# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Scene 5 (4.0s x 2, fast / kinetic): rapid ping-pong marquee sweep across 11 columns.
  class MarqueeSweepScene < RigScene
    def brightness_for(dot, t)
      cycle = (t * 2.0) % 1.0
      tri = 1.0 - (2.0 * cycle - 1.0).abs
      scan_idx = Studio::Ease.in_out_sine(tri) * (STRAND_COUNT - 1)

      dist = (dot.strand_idx - scan_idx).abs
      bar = Studio::Ease.remap(dist, 0.0, 2.2, 1.0, 0.0)
      bar = Studio::Ease.in_out_sine(bar)

      ripple = 0.72 + 0.28 * Math.sin(Studio::Ease::TAU * 4.0 * t + dot.dot_idx * 0.65)
      Studio::Ease.clamp(bar * ripple)
    end
  end
end
