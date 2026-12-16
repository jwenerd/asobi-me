# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Scene 10 (9.5s x 1, fast -> slow finale): accelerating center-out chevrons -> hero
  # full-rig twinkle peak (t = 0.65) -> crisp top-to-bottom curtain drop into darkness.
  class CrescendoCurtainDropScene < RigScene
    def brightness_for(dot, t)
      dist_x = (dot.strand_idx - 5.0).abs / 5.0
      dist_y = dot.y.abs / DOT_BOT_Y

      # Opening gentle center-strand shimmer (0.00..0.16)
      opening = Studio::Ease.window(t, start_s: 0.0, in_s: 0.04, hold_s: 0.06, out_s: 0.08, ease_in: :in_out_sine)
      opening *= (1.0 - dist_x * 0.7)

      # Three accelerating center-out chevron bursts (0.08..0.54)
      chevron_delay = dist_x * 0.055 + dist_y * 0.028
      burst1 = Studio::Ease.window(t, start_s: 0.08 + chevron_delay, in_s: 0.03, hold_s: 0.02, out_s: 0.09,
                                   ease_in: :in_out_sine)
      burst2 = Studio::Ease.window(t, start_s: 0.22 + chevron_delay * 0.85, in_s: 0.025, hold_s: 0.02, out_s: 0.08,
                                   ease_in: :in_out_sine)
      burst3 = Studio::Ease.window(t, start_s: 0.35 + chevron_delay * 0.70, in_s: 0.02, hold_s: 0.02, out_s: 0.07,
                                   ease_in: :in_out_sine)

      # Hero full-curtain twinkling crescendo peaking around t = 0.65 and holding into drop
      peak_env = Studio::Ease.window(t, start_s: 0.44 + dist_x * 0.025, in_s: 0.08, hold_s: 0.36, out_s: 0.08,
                                     ease_in: :in_out_sine)
      twinkle = 0.76 + 0.24 * Math.sin(Studio::Ease::TAU * 22.0 * t + dot.flicker_phase + dot.dot_idx * 0.7)
      peak_val = peak_env * twinkle

      raw = [opening * 0.75, burst1 * 0.90, burst2 * 0.95, burst3, peak_val].max

      # Crisp top-to-bottom curtain drop (0.78..0.95) into pure midnight dark (0.95..1.0)
      y_norm = Studio::Ease.remap(dot.y, DOT_TOP_Y, DOT_BOT_Y, 0.0, 1.0)
      drop_start = 0.78 + y_norm * 0.13
      curtain = 1.0 - Studio::Ease.smoothstep(Studio::Ease.remap(t, drop_start, drop_start + 0.04, 0.0, 1.0))

      Studio::Ease.clamp(raw * curtain)
    end
  end
end
