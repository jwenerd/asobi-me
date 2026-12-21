# frozen_string_literal: true

require_relative "../world"

module GreatAcornLeekMixup
  # S2: A large playful swarm of 14 squirrels bounds into the meadow, locking
  # onto the plump leek like it is a giant prize acorn.
  class SquirrelSwarm < Studio::Sequence::Scene
    W = World
    E = Studio::Ease

    def background
      W::BG_SWARM
    end

    def start_state
      W.deep_merge_state(
        W.default_state,
        sky:       W::BG_SWARM,
        drift:     0.5,
        sun_alpha: 0.25,
        sun_x:     158.0,
        sun_y:     -78.0,
        leek:      { x: -38.0, y: 76.0, scale: 0.50, mood: :happy },
        bunny:     { x: 46.0, y: 78.0, scale: 0.72, facing: :left, mood: :happy, alpha: 1.0 },
        squirrels: W.offscreen_squirrels(alpha: 1.0)
      )
    end

    def end_state
      W.deep_merge_state(
        start_state,
        drift:     0.9,
        leek:      { x: -38.0, y: 76.0, scale: 0.50, mood: :nervous },
        bunny:     { x: 28.0, y: 78.0, scale: 0.72, facing: :left, ear_perk: 1.0, mood: :surprised, alpha: 1.0 },
        squirrels: W.swarm_squirrels_at(alpha: 1.0)
      )
    end

    def render(t)
      @leek_parts ||= W.build_leek_parts

      wobble = t > 0.4 ? Math.sin(t * 7.0 * E::TAU) * 1.4 * E.remap(t, 0.4, 0.7) : 0.0
      scoot_u = E.apply(:out_cubic, E.remap(t, 0.22, 0.52))
      bunny_x = E.lerp(46.0, 28.0, scoot_u)

      squirrels = W.swarm_roster.map do |sq|
        delay = sq[:phase] * 0.48
        u = E.apply(:out_back, E.remap(t, delay, delay + 0.32))
        start_x = sq[:facing] == :right ? -268.0 : 268.0
        x = E.lerp(start_x, sq[:x_swarm], u)
        hop = if u < 0.98
                Math.sin(E.clamp(u) * 3.0 * Math::PI).abs * 14.0
              else
                Math.sin(t * 5.0 * E::TAU + sq[:id]).abs * 2.5
              end
        {
          id: sq[:id], coat: sq[:coat],
          x:, y: sq[:y] - hop, scale: sq[:scale], facing: sq[:facing],
          rot: 0.0,
          tail_wag: Math.sin(t * 6.0 * E::TAU + sq[:id] * 0.9) * 11.0,
          arm_lift: t > 0.55 ? 0.35 + Math.sin(t * 4.0 * E::TAU + sq[:id]).abs * 0.3 : 0.0,
          arm_reach: 0.0, mood: :excited, alpha: 1.0,
          layer: sq[:y] < 60.0 ? :back : :front
        }
      end

      bang_alpha = E.window(t, start_s: 0.24, in_s: 0.05, hold_s: 0.42, out_s: 0.10)
      thought_alpha = E.window(t, start_s: 0.46, in_s: 0.07, hold_s: 0.36, out_s: 0.08)
      fx = Studio.compose(
        W.render_exclamation(x: -10.0, y: -36.0, scale: 1.05, opacity: bang_alpha),
        W.render_exclamation(x: bunny_x + 14.0, y: 18.0, scale: 0.92, opacity: bang_alpha),
        W.render_thought_acorn(x: -124.0, y: 12.0, scale: 0.95, opacity: thought_alpha),
        W.render_thought_acorn(x: 136.0, y: 10.0, scale: 0.88, opacity: thought_alpha * 0.95)
      )

      state = W.deep_merge_state(
        start_state,
        drift:     0.5 + t * 0.4,
        leek:      {
          x: -38.0, y: 76.0, scale: 0.50, rot: wobble,
          blink: E.periodic_pulse(t, 0.48, 0.02, 0.02),
          mood: t > 0.36 ? :nervous : :happy,
          sway_l: Math.sin(t * 2.0 * E::TAU) * 3.8,
          sway_c: Math.sin(t * 2.0 * E::TAU - 0.5) * 3.2,
          sway_r: Math.sin(t * 2.0 * E::TAU - 1.1) * 4.0
        },
        bunny:     {
          x: bunny_x, y: 78.0, scale: 0.72, facing: :left,
          ear_perk: E.remap(t, 0.15, 0.38),
          mood: t > 0.32 ? :surprised : :happy,
          blink: E.periodic_pulse(t, 0.80, 0.02, 0.02)
        },
        squirrels:
      )

      W.render_state(state, leek_parts: @leek_parts, extra_front: fx)
    end
  end
end
