# frozen_string_literal: true

require_relative "../world"

module GreatAcornLeekMixup
  # S4: 4-beat comedic rescue (7.0s):
  #   1. Bunny shouts with radiating comic lines to get the squirrels' attention
  #   2. Squirrels freeze & turn around in a staggered ripple with `?` pops
  #   3. Bunny winds up & throws golden acorns in a high arc overhead to the left
  #   4. Squirrels whip back left & chase them; leek drops upright with happy blink
  class AcornRescue < Studio::Sequence::Scene
    W = World
    E = Studio::Ease

    def background
      W::BG_RESCUE
    end

    def start_state
      W.deep_merge_state(
        W.default_state,
        sky:       W::BG_RESCUE,
        drift:     1.25,
        sun_alpha: 0.32,
        sun_x:     158.0,
        sun_y:     -78.0,
        leek:      { x: -108.0, y: 44.0, scale: 0.50, rot: -16.0, mood: :surprised, shadow: false },
        bunny:     { x: 132.0, y: 78.0, scale: 0.74, facing: :left, ear_perk: 0.4, mood: :brave, alpha: 1.0 },
        squirrels: W.heist_squirrels_at(-108.0)
      )
    end

    def end_state
      W.deep_merge_state(
        start_state,
        drift:     1.6,
        leek:      { x: -38.0, y: 76.0, scale: 0.50, rot: 0.0, mood: :happy, shadow: true },
        bunny:     { x: 46.0, y: 78.0, scale: 0.74, facing: :left, ear_perk: 0.4, mood: :happy, alpha: 1.0 },
        boombox:   { x: 292.0, y: 82.0, scale: 0.94, beat: 0.0, press: 0.0, reel_phase: 0.0, alpha: 1.0 },
        cool_sq:   { x: 338.0, y: 82.0, scale: 0.68, facing: :left, rot: 0.0, shadow: true, alpha: 1.0 },
        squirrels: W.offscreen_squirrels(alpha: 0.0)
      )
    end

    def render(t)
      @leek_parts ||= W.build_leek_parts

      # Beat 1: Bunny shouts (0.04..0.24)
      shout_env = E.window(t, start_s: 0.04, in_s: 0.03, hold_s: 0.14, out_s: 0.06)
      shout_prog = E.remap(t, 0.04, 0.25)

      # Beat 3: Wind-up (0.36..0.44) & forward toss snap (0.44..0.52)
      windup = E.window(t, start_s: 0.35, in_s: 0.05, hold_s: 0.04, out_s: 0.05)
      toss_snap = E.window(t, start_s: 0.43, in_s: 0.03, hold_s: 0.05, out_s: 0.08)

      # Beat 4: Freed leek drops upright after squirrels turn to chase (0.60..0.82)
      drop_u = E.apply(:out_back, E.remap(t, 0.60, 0.80))
      slide_u = E.apply(:out_cubic, E.remap(t, 0.62, 0.86))
      leek_x = E.lerp(-108.0, -38.0, slide_u)
      leek_y = t < 0.60 ? 44.0 : E.lerp(44.0, 76.0, E.clamp(drop_u, 0.0, 1.0))
      leek_rot = E.lerp(-16.0, 0.0, E.apply(:out_back, E.remap(t, 0.60, 0.84)))
      squash_pulse = E.window(t, start_s: 0.74, in_s: 0.04, hold_s: 0.02, out_s: 0.09)
      leek_blink = [
        E.periodic_pulse(t, 0.86, 0.02, 0.022),
        E.periodic_pulse(t, 0.92, 0.02, 0.022)
      ].max

      # Bunny hops beside leek after toss lands (0.68..0.94)
      hop_back_u = E.apply(:out_cubic, E.remap(t, 0.68, 0.94))
      bunny_x = E.lerp(132.0, 46.0, hop_back_u)
      bunny_hop = hop_back_u.positive? && hop_back_u < 1.0 ? Math.sin(hop_back_u * 3.0 * Math::PI).abs * 15.0 : 0.0
      bunny_rot = -shout_env * 8.0 + windup * 12.0 - toss_snap * 14.0
      bunny_mood = if shout_env > 0.25
                     :shout
                   elsif t > 0.66
                     :happy
                   else
                     :brave
                   end

      squirrels = render_rescue_squirrels(t)
      shout_fx = W.render_shout_lines(x: bunny_x - 16.0, y: 50.0, progress: shout_prog, opacity: shout_env)
      q_fx = render_question_pops(t)
      acorn_fx = render_tossed_acorns(t)
      held_acorn = render_held_acorn(t, bunny_x, bunny_rot)
      relief_sparkle = W.render_sparkle(
        x: -10.0, y: 12.0, r: 7.0, color: W::SUN_GOLD,
        opacity: E.window(t, start_s: 0.82, in_s: 0.05, hold_s: 0.12, out_s: 0.06)
      )

      state = W.deep_merge_state(
        start_state,
        drift:     1.25 + t * 0.35,
        leek:      {
          x: leek_x, y: leek_y, scale: 0.50, rot: leek_rot,
          sx: 1.0 + squash_pulse * 0.12, sy: 1.0 - squash_pulse * 0.10,
          blink: leek_blink, mood: t > 0.74 ? :happy : :surprised,
          shadow: t > 0.66,
          sway_l: Math.sin(t * 2.5 * E::TAU) * 3.0,
          sway_c: Math.sin(t * 2.5 * E::TAU - 0.5) * 2.5,
          sway_r: Math.sin(t * 2.5 * E::TAU - 1.0) * 3.2
        },
        bunny:     {
          x: bunny_x, y: 78.0 - bunny_hop - shout_env * 4.0,
          scale: 0.74, facing: :left,
          ear_perk: 0.4 + shout_env * 0.55 + windup * 0.2,
          arm_pose: shout_env * 0.85 + windup * 0.45 + toss_snap * 0.95,
          rot: bunny_rot,
          mood: bunny_mood,
          blink: E.periodic_pulse(t, 0.94, 0.02, 0.02)
        },
        squirrels:
      )

      extra_front = Studio.compose(shout_fx, q_fx, held_acorn, acorn_fx, relief_sparkle)
      W.render_state(state, leek_parts: @leek_parts, extra_front:)
    end

    private

    def render_rescue_squirrels(t)
      W::HEIST_OFFSETS.map do |o|
        sq_base = W.swarm_roster[o[:id]]
        start_x = -108.0 + o[:dx]

        # Beat 2: Staggered turn-around to face the shouting bunny on the right!
        turn_time = 0.20 + o[:phase] * 0.10
        chase_start = 0.54 + o[:phase] * 0.14
        chase_u = E.apply(:in_cubic, E.remap(t, chase_start, chase_start + 0.30))

        facing = if t < turn_time
                   o[:facing]
                 elsif t < chase_start
                   :right
                 else
                   :left
                 end

        # Little surprised startle hop right when they hear the shout.
        startle = E.window(t, start_s: turn_time, in_s: 0.03, hold_s: 0.02, out_s: 0.05) * 6.0
        chase_hop = chase_u.positive? && chase_u < 1.0 ? Math.sin(chase_u * 4.0 * Math::PI).abs * 12.0 : 0.0
        x = E.lerp(start_x, -272.0, chase_u)

        # Calm alert pause during Beats 2 & 3 while watching the flying acorns.
        wag = if t < turn_time
                Math.sin(t * 7.0 * E::TAU + o[:id]) * 10.0
              elsif t < chase_start
                Math.sin(t * 2.0 * E::TAU + o[:id]) * 3.0
              else
                Math.sin(t * 9.0 * E::TAU + o[:id]) * 15.0
              end

        {
          id: o[:id], coat: sq_base[:coat],
          x:, y: o[:y] - startle - chase_hop, scale: o[:scale],
          facing:, rot: 0.0,
          tail_wag: wag,
          arm_lift: t < chase_start ? 0.25 : 0.65,
          arm_reach: t >= chase_start ? 0.65 : 0.15,
          mood: t < chase_start ? :curious : :excited,
          alpha: chase_u >= 1.0 ? 0.0 : 1.0,
          # Keep fleeing squirrels behind the dropping leek so its face stays readable!
          layer: t >= 0.60 ? :back : o[:layer]
        }
      end
    end

    def render_question_pops(t)
      alpha = E.window(t, start_s: 0.24, in_s: 0.04, hold_s: 0.14, out_s: 0.06)
      return Asobi.nothing if alpha <= 0.01

      Studio.compose(
        W.render_question_mark(x: -146.0, y: 18.0, scale: 0.92, opacity: alpha),
        W.render_question_mark(x: -66.0, y: 16.0, scale: 0.86, opacity: alpha * 0.95),
        W.render_question_mark(x: -194.0, y: 32.0, scale: 0.82, opacity: alpha * 0.92)
      )
    end

    # Visible golden acorn held clearly outside the bunny's silhouette during wind-up.
    def render_held_acorn(t, bunny_x, bunny_rot)
      return Asobi.nothing unless t >= 0.34 && t < 0.45

      lift = E.apply(:out_cubic, E.remap(t, 0.34, 0.42))
      W.render_acorn(
        x: bunny_x + 22.0 + lift * 4.0,
        y: 52.0 - lift * 16.0,
        scale: 0.96,
        rot: bunny_rot + 28.0
      )
    end

    # Beat 3: High joyful parabolic acorn toss right over the squirrels to far left!
    def render_tossed_acorns(t)
      specs = [
        { delay: 0.44, end_x: -248.0, end_y: 86.0, peak_y: -58.0, scale: 1.04, dur: 0.34 },
        { delay: 0.46, end_x: -222.0, end_y: 92.0, peak_y: -44.0, scale: 0.92, dur: 0.33 },
        { delay: 0.48, end_x: -262.0, end_y: 80.0, peak_y: -66.0, scale: 0.86, dur: 0.36 },
        { delay: 0.50, end_x: -206.0, end_y: 84.0, peak_y: -38.0, scale: 0.96, dur: 0.32 }
      ]

      # Delicate dotted pastel motion arc following the lead acorn.
      trail_dots = if t >= 0.46 && t < 0.74
                     (1..6).map do |i|
                       du = E.clamp(E.remap(t, 0.44, 0.78) - i * 0.08, 0.0, 1.0)
                       next Asobi.nothing if du <= 0.02

                       tx, ty = toss_point(du, end_x: -248.0, end_y: 86.0, peak_y: -58.0)
                       Asobi.circle(2.9 - i * 0.28).colored("#e09f3e").opacity(0.82 - i * 0.10)
                         .move(right: tx, down: ty)
                     end.sum(Asobi.nothing)
                   else
                     Asobi.nothing
                   end

      acorns = specs.map do |a|
        u = E.remap(t, a[:delay], a[:delay] + a[:dur])
        next Asobi.nothing if u <= 0.0 || u >= 1.0

        x, y = toss_point(u, end_x: a[:end_x], end_y: a[:end_y], peak_y: a[:peak_y])
        shadow_alpha = E.clamp((y - 20.0) / 70.0, 0.08, 0.26)
        shadow = W.contact_shadow(rx: 10.0 * a[:scale], ry: 2.8 * a[:scale], x:, y: a[:end_y] + 10.0 * a[:scale],
                                  opacity: shadow_alpha)
        shadow + W.render_acorn(x:, y:, scale: a[:scale], rot: -u * 660.0)
      end.sum(Asobi.nothing)

      trail_dots + acorns
    end

    def toss_point(u, end_x:, end_y:, peak_y:)
      start_x = 122.0
      start_y = 44.0
      x = E.lerp(start_x, end_x, u)
      # Smooth quadratic Bézier arc sailing high over the squirrels' heads.
      mid_x = (start_x + end_x) * 0.5
      ctrl_y = 2.0 * peak_y - 0.5 * (start_y + end_y)
      _ = mid_x
      y = ((1.0 - u)**2) * start_y + 2.0 * (1.0 - u) * u * ctrl_y + (u**2) * end_y
      [x, y]
    end
  end
end
