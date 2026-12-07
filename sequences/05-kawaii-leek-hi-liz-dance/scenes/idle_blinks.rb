# frozen_string_literal: true

require_relative "../leek_world"

module KawaiiLeekHiLizDance
  # Scene 1 (3.5s / 105f): Serene seated kawaii leek on warm stationery paper —
  # whisper-soft breathing, gentle leaf-tip sway, and calm single + double blinks.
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
      single = Ease.periodic_pulse(t, 0.30, 0.028, 0.032)
      dbl_a  = Ease.periodic_pulse(t, 0.70, 0.026, 0.030)
      dbl_b  = Ease.periodic_pulse(t, 0.78, 0.026, 0.030)
      [single, dbl_a, dbl_b].max
    end
  end
end
