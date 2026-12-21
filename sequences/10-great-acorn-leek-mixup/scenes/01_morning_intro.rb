# frozen_string_literal: true

require_relative "../world"

module GreatAcornLeekMixup
  # S1: Fades in from black. The plump blinking leek rests in a calm pastel
  # morning meadow while the small bunny hops in from the right to say hi.
  class MorningIntro < Studio::Sequence::Scene
    W = World
    E = Studio::Ease

    def background
      W::BG_MORNING
    end

    def start_state
      W.deep_merge_state(
        W.default_state,
        sky:        W::BG_MORNING,
        drift:      0.0,
        sun_alpha:  0.35,
        sun_x:      162.0,
        sun_y:      -82.0,
        fade_black: 1.0,
        leek:       { x: -38.0, y: 76.0, scale: 0.50, mood: :calm },
        bunny:      { x: 282.0, y: 78.0, scale: 0.72, facing: :left, mood: :calm, alpha: 1.0 }
      )
    end

    def end_state
      W.deep_merge_state(
        start_state,
        drift:      0.5,
        fade_black: 0.0,
        leek:       { x: -38.0, y: 76.0, scale: 0.50, mood: :happy },
        bunny:      { x: 46.0, y: 78.0, scale: 0.72, facing: :left, mood: :happy, alpha: 1.0 }
      )
    end

    def render(t)
      @leek_parts ||= W.build_leek_parts

      breath = Math.sin(t * 2.0 * E::TAU)
      leek_blink = [
        E.periodic_pulse(t, 0.28, 0.024, 0.028),
        E.periodic_pulse(t, 0.72, 0.022, 0.024),
        E.periodic_pulse(t, 0.79, 0.022, 0.024)
      ].max

      hop_u = E.remap(t, 0.16, 0.58, 0.0, 1.0)
      hop_eased = E.apply(:out_cubic, hop_u)
      bunny_x = E.lerp(282.0, 46.0, hop_eased)
      hop_phase = hop_u < 1.0 ? Math.sin(hop_u * 4.0 * Math::PI).abs : 0.0
      bunny_y = 78.0 - hop_phase * 22.0
      bunny_sq = hop_u < 1.0 ? 1.0 + (hop_phase - 0.5) * 0.08 : 1.0

      greet_alpha = E.window(t, start_s: 0.68, in_s: 0.06, hold_s: 0.14, out_s: 0.10)
      sparkle = W.render_sparkle(x: 4.0, y: 20.0, r: 5.5, color: W::BLUSH, opacity: greet_alpha * 0.85)
      fade_in = 1.0 - E.apply(:smootherstep, E.remap(t, 0.0, 0.14, 0.0, 1.0))

      state = W.deep_merge_state(
        start_state,
        drift:      t * 0.5,
        fade_black: fade_in,
        leek:       {
          x: -38.0, y: 76.0, scale: 0.50,
          sx: 1.0 + 0.006 * breath, sy: 1.0 + 0.006 * breath,
          blink: leek_blink, mood: t > 0.65 ? :happy : :calm,
          sway_l: Math.sin(t * E::TAU) * 2.8,
          sway_c: Math.sin(t * E::TAU - 0.65) * 2.2,
          sway_r: Math.sin(t * E::TAU - 1.35) * 3.0,
          face_dy: -0.3 * breath
        },
        bunny:      {
          x: bunny_x, y: bunny_y, scale: 0.72, facing: :left,
          sx: 2.0 - bunny_sq, sy: bunny_sq,
          blink: E.periodic_pulse(t, 0.76, 0.024, 0.028),
          ear_perk: E.window(t, start_s: 0.58, in_s: 0.08, hold_s: 0.18, out_s: 0.10),
          mood: t > 0.68 ? :happy : :calm
        }
      )

      W.render_state(state, leek_parts: @leek_parts, extra_front: sparkle)
    end
  end
end
