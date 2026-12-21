# frozen_string_literal: true

require_relative "../world"

module GreatAcornLeekMixup
  # S5: A tiny squirrel wearing sleek sunglasses pushes the retro pastel
  # boom box to center stage, hops onto the top-right edge, and presses Play!
  class BoomboxEntrance < Studio::Sequence::Scene
    W = World
    E = Studio::Ease

    def background
      W::BG_ENTRANCE
    end

    def start_state
      W.deep_merge_state(
        W.default_state,
        sky:       W::BG_ENTRANCE,
        drift:     1.6,
        sun_alpha: 0.55,
        sun_x:     152.0,
        sun_y:     -76.0,
        leek:      { x: -92.0, y: 78.0, scale: 0.50, mood: :calm },
        bunny:     { x: 108.0, y: 80.0, scale: 0.72, facing: :left, ear_perk: 0.25, mood: :calm, alpha: 1.0 },
        boombox:   { x: 292.0, y: 82.0, scale: 0.94, beat: 0.0, press: 0.0, reel_phase: 0.0, alpha: 1.0 },
        cool_sq:   { x: 338.0, y: 82.0, scale: 0.68, facing: :left, rot: 0.0, shadow: true, alpha: 1.0 },
        squirrels: W.offscreen_squirrels(alpha: 0.0, party_sides: true)
      )
    end

    def end_state
      W.deep_merge_state(
        start_state,
        drift:   1.9,
        leek:    { x: -92.0, y: 78.0, scale: 0.50, mood: :happy },
        bunny:   { x: 108.0, y: 80.0, scale: 0.72, facing: :left, ear_perk: 0.65, mood: :happy, alpha: 1.0 },
        boombox: { x: 0.0, y: 82.0, scale: 0.94, beat: 0.0, press: 0.45, reel_phase: 0.0, alpha: 1.0 },
        cool_sq: { x: 24.0, y: 44.0, scale: 0.68, facing: :left, rot: 0.0, arm_lift: 0.25, shadow: false, alpha: 1.0 }
      )
    end

    def render(t)
      @leek_parts ||= W.build_leek_parts

      push_u = E.apply(:out_cubic, E.remap(t, 0.06, 0.56))
      box_x = E.lerp(292.0, 0.0, push_u)
      pushing = t >= 0.06 && t < 0.58
      shove_wave = pushing ? Math.sin((t - 0.06) / 0.52 * 4.0 * Math::PI).abs : 0.0

      press_pulse = E.window(t, start_s: 0.74, in_s: 0.04, hold_s: 0.05, out_s: 0.12)
      press_hold = t > 0.85 ? 0.45 : press_pulse
      beat_pop = t > 0.78 ? E.attack_decay(E.remap(t, 0.78, 0.98), peak_at: 0.16, decay_power: 2.0) : 0.0
      reel_phase = t > 0.78 ? (t - 0.78) * 3.0 : 0.0

      if t < 0.60
        sq_x = box_x + 46.0 - shove_wave * 4.0
        sq_y = 82.0 - shove_wave * 3.0
        sq_lean = pushing ? -10.0 : 0.0
        arm_lift = 0.25
        arm_reach = 0.85
        sq_shadow = true
      else
        hop_u = E.apply(:out_cubic, E.remap(t, 0.60, 0.72))
        sq_x = E.lerp(46.0, 24.0, hop_u)
        hop_arc = hop_u < 1.0 ? Math.sin(hop_u * Math::PI) * 18.0 : 0.0
        sq_y = E.lerp(82.0, 44.0, hop_u) - hop_arc
        sq_lean = -press_pulse * 12.0
        arm_lift = E.window(t, start_s: 0.70, in_s: 0.05, hold_s: 0.08, out_s: 0.12) * -0.18
        arm_reach = 0.85 + press_pulse * 0.35
        sq_shadow = hop_u < 0.15
      end

      ring = if t > 0.78
               ring_u = E.remap(t, 0.78, 1.0)
               W.render_sound_ring(x: 0.0, y: 62.0, radius: 14.0 + ring_u * 85.0,
                                   color: W::BLUSH, opacity: (1.0 - ring_u) * 0.65)
             else
               Asobi.nothing
             end
      click_spark = W.render_sparkle(x: 10.3, y: 40.5, r: 9.0, color: W::SUN_GOLD, opacity: press_pulse)
      note = if t > 0.82
               nu = E.remap(t, 0.82, 1.0)
               W.render_music_note(x: -18.0 - nu * 14.0, y: 28.0 - nu * 26.0,
                                   color: W::NOTE_COLORS[0], scale: 1.0, opacity: 1.0 - nu * 0.3)
             else
               Asobi.nothing
             end

      state = W.deep_merge_state(
        start_state,
        drift:   1.6 + t * 0.3,
        leek:    {
          x: -92.0, y: 78.0, scale: 0.50,
          blink: E.periodic_pulse(t, 0.42, 0.024, 0.026),
          mood: t > 0.78 ? :happy : :calm,
          sway_l: Math.sin(t * E::TAU) * 2.5,
          sway_c: Math.sin(t * E::TAU - 0.6) * 2.0,
          sway_r: Math.sin(t * E::TAU - 1.2) * 2.6
        },
        bunny:   {
          x: 108.0, y: 80.0, scale: 0.72, facing: :left,
          blink: E.periodic_pulse(t, 0.56, 0.022, 0.024),
          ear_perk: t > 0.78 ? 0.65 : 0.25,
          mood: t > 0.78 ? :happy : :calm
        },
        boombox: { x: box_x, y: 82.0, scale: 0.94, beat: beat_pop, press: press_hold, reel_phase:, alpha: 1.0 },
        cool_sq: {
          x: sq_x, y: sq_y, scale: 0.68, facing: :left, rot: sq_lean,
          tail_wag: Math.sin(t * 4.0 * E::TAU) * 6.0,
          arm_lift:, arm_reach:, shadow: sq_shadow, alpha: 1.0
        }
      )

      W.render_state(state, leek_parts: @leek_parts, extra_back: ring, extra_front: click_spark + note)
    end
  end
end
