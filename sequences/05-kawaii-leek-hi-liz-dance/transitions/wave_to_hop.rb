# frozen_string_literal: true

require_relative "../leek_world"

module KawaiiLeekHiLizDance
  # Transition 2 (`say_hi_liz` -> `happy_dance`, 1.6s / 48f):
  # Speech bubble tucks cleanly away into its tail tip as the greeting mouth closes and
  # the leek dips into an anticipation crouch (lowering its waving arm symmetrically) ->
  # cutesy hop up (`24px` peak) popping out stubby legs mid-air as rootlets tuck away ->
  # cushioned standing landing into `^ ^` eyes right onto Frame 0 of `HappyDance`.
  class WaveToHopTransition < Studio::Sequence::Transition
    Ease = Studio::Ease

    def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
      _ = from_scene, to_scene, t_from, t_to, stage

      jump_y = hop_height(u)
      squash = hop_squash(u)

      # Speech bubble and greeting mouth tuck cleanly away during the anticipation crouch.
      bubble_tuck = Ease.clamp(u / 0.26, 0.0, 1.0)
      bubble_scale = [1.0 - Ease.apply(:in_cubic, bubble_tuck), 0.0].max

      greet_close = Ease.clamp(u / 0.28, 0.0, 1.0)
      greet_mouth = [1.0 - Ease.apply(:in_out_cubic, greet_close), 0.0].max

      # Stubby legs pop out with `:out_back` mid-air while wispy rootlets tuck away.
      leg_u = Ease.clamp((u - 0.34) / 0.34, 0.0, 1.0)
      leg_reveal = Ease.apply(:out_back, leg_u)
      rootlets_alpha = 1.0 - Ease.smoothstep(Ease.clamp((u - 0.30) / 0.26, 0.0, 1.0))

      # Waving left arm and resting right arm converge symmetrically, fling up on hop,
      # and settle cleanly to 0.0 on landing.
      arm_angle_l, arm_angle_r = hop_arm_angles(u)

      # Face switches happily to `^ ^` smiling eyes near the hop apex.
      happy_mix = Ease.smoothstep(Ease.clamp((u - 0.48) / 0.24, 0.0, 1.0))

      # Leaves trail slightly downward on takeoff and settle cleanly to t = 0 sway.
      leaf_kick = -6.0 * Math.sin(Ease.clamp((u - 0.28) / 0.54, 0.0, 1.0) * Math::PI)

      pose = {
        sway_l:         leaf_kick,
        sway_c:         Math.sin(-0.65) * 2.1,
        sway_r:         -leaf_kick + (Math.sin(-1.35) * 2.8),
        jump_y:,
        squash:,
        leg_reveal:,
        arm_reveal:     1.0,
        arm_angle_l:,
        arm_angle_r:,
        rootlets_alpha:,
        happy_mix:,
        greet_mouth:,
        bubble_scale:,
        glyph_reveal:   1.0
      }

      {
        picture:    World.render_scene(pose),
        background: World::BG_PAPER
      }
    end

    private

    def hop_height(u)
      return 0.0 if u < 0.30 || u > 0.82

      arc_u = (u - 0.30) / 0.52
      24.0 * 4.0 * arc_u * (1.0 - arc_u)
    end

    def hop_squash(u)
      if u < 0.30
        0.095 * Math.sin((u / 0.30) * Math::PI)
      elsif u < 0.82
        arc_u = (u - 0.30) / 0.52
        -0.065 * Math.sin(arc_u * Math::PI)
      else
        land_u = (u - 0.82) / 0.18
        0.075 * Math.sin(land_u * Math::PI)
      end
    end

    def hop_arm_angles(u)
      if u < 0.30
        crouch_u = Ease.apply(:in_out_cubic, u / 0.30)
        [Ease.lerp(46.0, -14.0, crouch_u), Ease.lerp(4.0, -14.0, crouch_u)]
      elsif u < 0.82
        arc_u = (u - 0.30) / 0.52
        angle = Ease.lerp(-14.0, 0.0, arc_u) + (28.0 * Math.sin(arc_u * Math::PI))
        [angle, angle]
      else
        [0.0, 0.0]
      end
    end
  end
end
