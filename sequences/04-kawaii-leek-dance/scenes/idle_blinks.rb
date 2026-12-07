# frozen_string_literal: true

require_relative "../leek_world"

module KawaiiLeekDance
  # Scene 1: Serene seated kawaii leek matching `19-kawaii-blinking-leek` —
  # whisper-soft idle breathing, gentle leaf-tip sway, and crisp single + double blinks.
  class IdleBlinksScene < Studio::Sequence::Scene
    Ease = Studio::Ease

    def background = World::BG_PAPER

    def render(t)
      breath = Math.sin(t * 2.0 * Ease::TAU)
      World.render_scene(
        breath:,
        blink:          blink_amount(t),
        sway_l:         Math.sin(t * Ease::TAU) * 2.6,
        sway_c:         Math.sin((t * Ease::TAU) - 0.65) * 2.1,
        sway_r:         Math.sin((t * Ease::TAU) - 1.35) * 2.8,
        rootlets_alpha: 1.0
      )
    end

    private

    def blink_amount(t)
      single = Ease.periodic_pulse(t, 0.28, 0.024, 0.028)
      dbl_a  = Ease.periodic_pulse(t, 0.70, 0.022, 0.026)
      dbl_b  = Ease.periodic_pulse(t, 0.77, 0.022, 0.026)
      [single, dbl_a, dbl_b].max
    end
  end
end
