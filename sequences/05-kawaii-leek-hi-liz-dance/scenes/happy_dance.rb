# frozen_string_literal: true

require_relative "../leek_world"

module KawaiiLeekHiLizDance
  # Scene 3 (7.0s / 210f): Standing happy in-place bouncy groove — double-time
  # squash-and-stretch bounce, symmetrical stubby arm pumps, cheeky side-tilt wiggle,
  # pleased `^ ^` eyes with sparkly open-eye peeks, and 6 floating pastel musical notes.
  class HappyDanceScene < Studio::Sequence::Scene
    Ease = Studio::Ease

    BEATS      = 14.0
    TILT_WAVES = 7.0

    def background = World::BG_PAPER

    def render(t)
      beat_phase = t * BEATS * Ease::TAU
      beat_wave = Math.sin(beat_phase)
      groove_pulse = (1.0 - Math.cos(beat_phase)) * 0.5

      groove_env = Ease.smoothstep(Ease.clamp(t / 0.05, 0.0, 1.0)) *
                   Ease.smoothstep(Ease.clamp((1.0 - t) / 0.05, 0.0, 1.0))

      squash = (0.055 * Math.cos(beat_phase) - 0.015) * groove_env
      bounce_y = (5.8 * groove_pulse) * groove_env

      tilt_wave = Math.sin(t * TILT_WAVES * Ease::TAU)
      tilt = 6.8 * tilt_wave * groove_env

      arm_angle = (6.0 + 30.0 * groove_pulse) * groove_env

      sway_l = (Math.sin(t * Ease::TAU) * 2.6) - (tilt * 0.85) - (3.2 * beat_wave * groove_env)
      sway_c = (Math.sin((t * Ease::TAU) - 0.65) * 2.1) - (tilt * 1.05)
      sway_r = (Math.sin((t * Ease::TAU) - 1.35) * 2.8) - (tilt * 0.85) + (3.2 * beat_wave * groove_env)

      sparkle_a = Ease.periodic_pulse(t, 0.34, 0.045, 0.045)
      sparkle_b = Ease.periodic_pulse(t, 0.74, 0.045, 0.045)
      sparkle_peek = [sparkle_a, sparkle_b].max

      note_env = Ease.smoothstep(Ease.clamp(t / 0.08, 0.0, 1.0)) *
                 Ease.smoothstep(Ease.clamp((1.0 - t) / 0.10, 0.0, 1.0))

      World.render_scene(
        breath:         0.0,
        blink:          0.0,
        sway_l:,
        sway_c:,
        sway_r:,
        jump_y:         bounce_y,
        squash:,
        tilt:,
        leg_reveal:     1.0,
        arm_reveal:     1.0,
        arm_angle:,
        leg_bounce:     groove_pulse * groove_env,
        rootlets_alpha: 0.0,
        happy_mix:      1.0,
        sparkle_peek:,
        mouth_open:     (0.35 + 0.55 * groove_pulse) * groove_env,
        note_intensity: note_env,
        note_phase:     t * 2.0
      )
    end
  end
end
