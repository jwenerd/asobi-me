# frozen_string_literal: true

require_relative "../world"

module GreatAcornLeekMixup
  # S3: Comedic conflict! The squirrel swarm playfully hoists and tilts the
  # startled leek leftward while the small bunny rallies bravely.
  class LeekHeist < Studio::Sequence::Scene
    W = World
    E = Studio::Ease

    def background
      W::BG_HEIST
    end

    def start_state
      W.deep_merge_state(
        W.default_state,
        sky:       W::BG_HEIST,
        drift:     0.9,
        sun_alpha: 0.16,
        sun_x:     158.0,
        sun_y:     -78.0,
        leek:      { x: -38.0, y: 70.0, scale: 0.50, rot: 0.0, mood: :surprised, shadow: false },
        bunny:     { x: 44.0, y: 78.0, scale: 0.74, facing: :left, ear_perk: 0.85, mood: :brave, alpha: 1.0 },
        squirrels: W.heist_squirrels_at(-38.0)
      )
    end

    def end_state
      W.deep_merge_state(
        start_state,
        drift:     1.25,
        leek:      { x: -108.0, y: 44.0, scale: 0.50, rot: -16.0, mood: :surprised, shadow: false },
        bunny:     { x: 74.0, y: 78.0, scale: 0.74, facing: :left, ear_perk: 0.85, mood: :brave, alpha: 1.0 },
        squirrels: W.heist_squirrels_at(-108.0)
      )
    end

    def render(t)
      @leek_parts ||= W.build_leek_parts

      heave_u = E.apply(:in_out_sine, E.remap(t, 0.04, 0.92))
      leek_x = E.lerp(-38.0, -108.0, heave_u)
      heave_bounce = Math.sin(t * 8.0 * E::TAU).abs
      leek_y = E.lerp(70.0, 44.0, E.remap(t, 0.0, 0.22)) - heave_bounce * 4.5
      leek_rot = E.lerp(0.0, -16.0, E.remap(t, 0.0, 0.28)) + Math.sin(t * 4.0 * E::TAU) * 4.0

      bunny_u = E.apply(:out_cubic, E.remap(t, 0.0, 0.35))
      bunny_x = E.lerp(44.0, 74.0, bunny_u)
      stamp = E.window(t, start_s: 0.32, in_s: 0.06, hold_s: 0.08, out_s: 0.08)
      bunny_y = 78.0 - Math.sin(stamp * Math::PI) * 8.0

      leek_shadow = W.contact_shadow(rx: 28.0, ry: 5.5, x: leek_x, y: 78.5, opacity: 0.22)
      idea_alpha = E.window(t, start_s: 0.68, in_s: 0.06, hold_s: 0.18, out_s: 0.08)
      idea_pop = W.render_sparkle(x: bunny_x - 2.0, y: 16.0, r: 8.5, color: W::SUN_GOLD, opacity: idea_alpha)

      state = W.deep_merge_state(
        start_state,
        drift:     0.9 + t * 0.35,
        leek:      {
          x: leek_x, y: leek_y, scale: 0.50, rot: leek_rot,
          mood: :surprised, shadow: false,
          blink: E.periodic_pulse(t, 0.34, 0.018, 0.022),
          sway_l: Math.sin(t * 6.0 * E::TAU) * 7.0 - 4.0,
          sway_c: Math.sin(t * 6.0 * E::TAU + 0.8) * 6.0,
          sway_r: Math.sin(t * 6.0 * E::TAU + 1.6) * 7.0 + 4.0
        },
        bunny:     {
          x: bunny_x, y: bunny_y, scale: 0.74, facing: :left,
          ear_perk: 0.85, mood: :brave, arm_pose: stamp * 0.7
        },
        squirrels: W.heist_squirrels_at(leek_x, tail_wag_amp: 12.0, t:, bob_amp: 4.5)
      )

      W.render_state(state, leek_parts: @leek_parts, extra_back: leek_shadow, extra_front: idea_pop)
    end
  end
end
