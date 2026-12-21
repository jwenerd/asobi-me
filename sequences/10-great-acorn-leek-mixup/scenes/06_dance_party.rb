# frozen_string_literal: true

require_relative "../world"

module GreatAcornLeekMixup
  # S6: Happy-ending meadow dance party! Driven by a steady 120 BPM beat pulse,
  # the boom box pumps while the leek, small bunny, perched DJ sunglasses squirrel,
  # and entire squirrel swarm dance amid floating music notes and confetti.
  class DanceParty < Studio::Sequence::Scene
    W = World
    E = Studio::Ease

    # 120 BPM across 7.0s = 14 clean integer beats per loop.
    BEATS = 14.0

    def background
      W::BG_PARTY
    end

    def start_state
      W.deep_merge_state(
        W.default_state,
        sky:       W::BG_PARTY,
        drift:     1.9,
        sun_alpha: 0.72,
        sun_x:     150.0,
        sun_y:     -74.0,
        leek:      { x: -78.0, y: 80.0, scale: 0.50, mood: :happy },
        bunny:     { x: 100.0, y: 80.0, scale: 0.72, facing: :left, ear_perk: 0.35, mood: :happy, alpha: 1.0 },
        boombox:   { x: 0.0, y: 82.0, scale: 0.94, beat: 0.0, press: 0.45, reel_phase: 0.0, alpha: 1.0 },
        cool_sq:   { x: 24.0, y: 44.0, scale: 0.68, facing: :left, rot: 0.0, shadow: false, alpha: 1.0 },
        squirrels: W.party_squirrels_at(alpha: 1.0)
      )
    end

    def end_state
      W.deep_merge_state(start_state, drift: 2.4)
    end

    def render(t)
      @leek_parts ||= W.build_leek_parts

      beat_phase = (t * BEATS) % 1.0
      beat = (1.0 - beat_phase)**2.6
      sway = Math.sin(t * (BEATS / 2.0) * E::TAU)

      rings = (0...2).map do |i|
        rp = (t * 7.0 + i * 0.5) % 1.0
        W.render_sound_ring(
          x: 0.0, y: 63.0,
          radius: 18.0 + rp * 115.0,
          color: i.even? ? W::BLUSH : W::SUN_GOLD,
          opacity: (1.0 - rp) * 0.42
        )
      end.sum(Asobi.nothing)

      squirrels = W::PARTY_SPOTS.map do |p|
        sq_base = W.swarm_roster[p[:id]]
        alt = Math.sin((t * (BEATS / 2.0) + p[:phase]) * E::TAU)
        hop = beat * (p[:layer] == :front ? 10.0 : 7.0)
        {
          id: p[:id], coat: sq_base[:coat],
          x: p[:x], y: p[:y] - hop, scale: p[:scale], facing: p[:facing],
          rot: alt * 5.5,
          tail_wag: sway * 13.0, mood: :happy,
          arm_lift: 0.45 + beat * 0.5, arm_reach: 0.0,
          alpha: 1.0, layer: p[:layer]
        }
      end

      notes = render_floating_notes(t)
      confetti = render_confetti(t)

      state = W.deep_merge_state(
        start_state,
        drift:     1.9 + t * 0.5,
        leek:      {
          x: -78.0 + sway * 5.0, y: 80.0 - beat * 8.0, scale: 0.50,
          rot: sway * 7.5,
          sx: 1.0 + beat * 0.04, sy: 1.0 - beat * 0.04,
          mood: :happy,
          sway_l: sway * 11.0, sway_c: sway * 7.5, sway_r: -sway * 10.0
        },
        boombox:   { x: 0.0, y: 82.0, scale: 0.94, beat:, press: 0.45, reel_phase: t * 8.0, alpha: 1.0 },
        cool_sq:   {
          x: 24.0 + sway * 2.5, y: 44.0 - beat * 5.0, scale: 0.68, facing: :left,
          rot: -sway * 6.0, tail_wag: sway * 14.0,
          arm_lift: 0.55 + beat * 0.45, arm_reach: 0.0, shadow: false, alpha: 1.0
        },
        bunny:     {
          x: 100.0 - sway * 4.0, y: 80.0 - beat * 11.0, scale: 0.72, facing: :left,
          rot: sway * 5.0, ear_perk: 0.35 + beat * 0.45,
          mood: :happy, arm_pose: 0.4 + beat * 0.5
        },
        squirrels:
      )

      W.render_state(state, leek_parts: @leek_parts, extra_back: rings, extra_front: notes + confetti)
    end

    private

    def render_floating_notes(t)
      specs = [
        { x: -162.0, delay: 0.00, double: false, color: W::NOTE_COLORS[0] },
        { x: -40.0,  delay: 0.22, double: true,  color: W::NOTE_COLORS[1] },
        { x: 16.0,   delay: 0.40, double: false, color: W::NOTE_COLORS[2] },
        { x: 84.0,   delay: 0.62, double: true,  color: W::NOTE_COLORS[3] },
        { x: 146.0,  delay: 0.78, double: false, color: W::NOTE_COLORS[0] },
        { x: -128.0, delay: 0.52, double: true,  color: W::NOTE_COLORS[2] }
      ]

      specs.map do |n|
        u = (t * 2.0 + n[:delay]) % 1.0
        y = 32.0 - u * 118.0
        x = n[:x] + Math.sin(u * 2.0 * Math::PI) * 9.0
        alpha = Math.sin(u * Math::PI)
        W.render_music_note(x:, y:, color: n[:color], scale: 1.05, double: n[:double],
                            rot: Math.sin(u * 2.0 * Math::PI) * 10.0, opacity: alpha * 0.92)
      end.sum(Asobi.nothing)
    end

    def render_confetti(t)
      r = stage.rng(:party_confetti_v2)
      (0...22).map do |i|
        base_x = r.rand(-218.0..218.0)
        offset = r.rand(0.0..1.0)
        speed = r.rand(0.7..1.15)
        u = (t * speed + offset) % 1.0
        y = -132.0 + u * 162.0
        x = base_x + Math.sin(u * 2.0 * Math::PI + i) * 10.0
        color = W::CONFETTI_COLORS[i % W::CONFETTI_COLORS.size]
        alpha = Math.sin(u * Math::PI) * 0.85
        Asobi.rect(4.6, 2.6).colored(color).rotate(u * 360.0 + i * 25.0).opacity(alpha).move(right: x, down: y)
      end.sum(Asobi.nothing)
    end
  end
end
