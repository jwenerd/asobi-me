# frozen_string_literal: true

require_relative "../dragonfruit_world"

module KawaiiDragonfruitHiLizDance
  # Scene 2 (3.8s / 114f): Seated halved dragonfruit waving its stubby magenta-pink left arm
  # cheerfully while greeting "hi liz" in a gently floating white speech bubble with a rosy "D"
  # smile and a happy double-blink.
  class SayHiLizScene < Studio::Sequence::Scene
    Ease = Studio::Ease

    def background = World::BG_PAPER

    def render(t)
      breath = Math.sin(t * 2.0 * Ease::TAU)

      # Smoothly tapered 4-cycle friendly left-arm wave so t = 0 and t = 1 land cleanly at 46 deg.
      wave_env = Ease.smoothstep(Ease.clamp(t / 0.10, 0.0, 1.0)) *
                 Ease.smoothstep(Ease.clamp((1.0 - t) / 0.10, 0.0, 1.0))
      arm_angle_l = 46.0 + (22.0 * Math.sin(t * 4.0 * Ease::TAU) * wave_env)
      arm_angle_r = 4.0 + (4.5 * Math.sin(t * 2.0 * Ease::TAU) * wave_env)

      # Subtle happy chatter pulse on the open rosy "D" mouth and gentle bubble float.
      greet_mouth = 1.0 + (0.045 * Math.sin(t * 3.0 * Ease::TAU) * wave_env)
      bubble_float_y = Math.sin(t * 2.0 * Ease::TAU) * 0.9

      # Slight cheerful body tilt leaning toward the waving arm.
      tilt = -1.6 * Math.sin(t * 2.0 * Ease::TAU) * wave_env

      World.render_scene(
        breath:,
        blink:          blink_amount(t),
        sway_l:         Math.sin(t * Ease::TAU) * 2.6,
        sway_c:         Math.sin((t * Ease::TAU) - 0.65) * 2.1,
        sway_r:         Math.sin((t * Ease::TAU) - 1.35) * 2.8,
        tilt:,
        arm_reveal:     1.0,
        arm_angle_l:,
        arm_angle_r:,
        greet_mouth:,
        bubble_scale:   1.0,
        bubble_float_y:,
        glyph_reveal:   1.0,
        glyph_wave_t:   t
      )
    end

    private

    # Happy double-blink placed after t = 0.50 so the poster frame at t = 0.45 is wide-eyed.
    def blink_amount(t)
      dbl_a = Ease.periodic_pulse(t, 0.58, 0.025, 0.029)
      dbl_b = Ease.periodic_pulse(t, 0.67, 0.025, 0.029)
      [dbl_a, dbl_b].max
    end
  end
end
