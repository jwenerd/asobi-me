# frozen_string_literal: true

require_relative "../world"

module GreatAcornLeekMixup
  # S7: Quiet signature epilogue matching 19-kawaii-blinking-leek on warm :paper.
  # The plump leek waves its right leaf goodbye, small "The End" appears cleanly
  # via Studio::Typography (:cute / Fredoka SemiBold), and the frame fades to black.
  class TheEndCard < Studio::Sequence::Scene
    W = World
    E = Studio::Ease

    def background
      W::BG_THE_END
    end

    def start_state
      W.deep_merge_state(
        W.default_state,
        sky:          W::BG_THE_END,
        meadow_alpha: 0.0,
        drift:        2.4,
        sun_alpha:    0.0,
        fade_black:   0.0,
        leek:         { x: 0.0, y: 50.0, scale: 0.60, mood: :happy },
        bunny:        { alpha: 0.0 },
        boombox:      { alpha: 0.0 },
        cool_sq:      { alpha: 0.0 },
        squirrels:    W.offscreen_squirrels(alpha: 0.0, party_sides: true)
      )
    end

    def end_state
      W.deep_merge_state(start_state, fade_black: 1.0)
    end

    def render(t)
      @leek_parts ||= W.build_leek_parts
      @title_art ||= Studio::Typography.text(
        "The End",
        font:     :cute,
        size:     16.5,
        tracking: 0.4,
        align:    :center,
        valign:   :center
      ).colored(W::INK)

      breath = Math.sin(t * 2.0 * E::TAU)
      breath_scale = 1.0 + 0.006 * breath
      face_dy = -0.25 * breath
      wave_env = E.window(t, start_s: 0.14, in_s: 0.08, hold_s: 0.40, out_s: 0.12)
      wave_angle = wave_env * Math.sin(t * 5.0 * E::TAU) * 14.0
      sway_r = wave_angle + 4.0 * wave_env

      # Two soft curved wave arcs anchored in the exact right-leaf coordinate frame
      # (tip at [64, -88], pivot [12, -120], leek scale 0.60 at [0, 50]) so they track
      # every single frame of the wave seamlessly and pulse strongest mid-stroke.
      swing_vel = Math.cos(t * 5.0 * E::TAU).abs
      arc_alpha = wave_env * (0.35 + 0.45 * swing_vel)
      wave_arcs = if arc_alpha > 0.02
                    a1 = Studio::Geometry.world_path([[74.0, -96.0], [82.0, -83.0], [79.0, -68.0]],
                                                     smooth: true, closed: false)
                           .outlined(W::LEAF_HIGH, width: 3.0)
                    a2 = Studio::Geometry.world_path([[86.0, -102.0], [96.0, -85.0], [92.0, -66.0]],
                                                     smooth: true, closed: false)
                           .outlined(W::LEAF_HIGH, width: 2.3)
                    (a1 + a2)
                      .rotate(sway_r)
                      .move(right: 12.0, down: -120.0 + face_dy * 0.9)
                      .scale(width: 0.60 * breath_scale, height: 0.60 * breath_scale)
                      .move(right: 0.0, down: 50.0)
                      .opacity(arc_alpha)
                  else
                    Asobi.nothing
                  end

      text_alpha = E.apply(:out_cubic, E.remap(t, 0.18, 0.42))
      title = @title_art.opacity(text_alpha).move(down: 88.0)
      fade_out = E.apply(:smootherstep, E.remap(t, 0.72, 1.0))

      state = W.deep_merge_state(
        start_state,
        fade_black: fade_out,
        leek:       {
          x: 0.0, y: 50.0, scale: 0.60,
          sx: breath_scale, sy: breath_scale,
          blink: E.periodic_pulse(t, 0.46, 0.024, 0.028),
          mood: :happy,
          sway_l: Math.sin(t * E::TAU) * 2.4,
          sway_c: Math.sin(t * E::TAU - 0.5) * 2.0,
          sway_r:,
          face_dy:
        }
      )

      W.render_state(state, leek_parts: @leek_parts, extra_front: wave_arcs + title)
    end
  end
end
