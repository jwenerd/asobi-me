# frozen_string_literal: true

require_relative "../leek_world"

module KawaiiLeekDance
  # Transition 1 (`idle_blinks` -> `happy_dance`):
  # Anticipation squish -> cutesy hop up -> stubby creamy-white legs & arms pop out
  # mid-air as wispy rootlets tuck away -> soft standing landing into the happy groove.
  class HopRevealTransition < Studio::Sequence::Transition
    Ease = Studio::Ease

    def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
      _ = from_scene, to_scene, t_from, t_to, stage

      jump_y = hop_height(u)
      squash = hop_squash(u)

      # Springy `:out_back` reveal of stubby legs & arms right as the leek lifts off.
      reveal_u = Ease.clamp((u - 0.28) / 0.36, 0.0, 1.0)
      limb_reveal = Ease.apply(:out_back, reveal_u)
      rootlets_alpha = 1.0 - Ease.smoothstep(Ease.clamp((u - 0.24) / 0.28, 0.0, 1.0))

      # Arms fling joyfully up at apex, then settle into neutral ready pose on landing.
      arm_flare = Math.sin(Ease.clamp((u - 0.30) / 0.65, 0.0, 1.0) * Math::PI)
      arm_angle = 26.0 * arm_flare

      # Face flips happily to `^ ^` smiling eyes near the apex of the hop.
      happy_mix = Ease.smoothstep(Ease.clamp((u - 0.42) / 0.26, 0.0, 1.0))
      mouth_open = Ease.smoothstep(Ease.clamp((u - 0.48) / 0.28, 0.0, 1.0)) * 0.45

      # Leaves trail slightly downward on takeoff and bounce softly on landing.
      leaf_kick = -6.0 * Math.sin(Ease.clamp((u - 0.20) / 0.60, 0.0, 1.0) * Math::PI)

      pose = {
        sway_l:         leaf_kick,
        sway_c:         Math.sin(-0.65) * 2.1,
        sway_r:         -leaf_kick + (Math.sin(-1.35) * 2.8),
        jump_y:,
        squash:,
        leg_reveal:     limb_reveal,
        arm_reveal:     limb_reveal,
        arm_angle:,
        rootlets_alpha:,
        happy_mix:,
        mouth_open:
      }

      {
        picture:    World.render_scene(pose),
        background: World::BG_PAPER
      }
    end

    private

    def hop_height(u)
      return 0.0 if u < 0.24 || u > 0.78

      arc_u = (u - 0.24) / 0.54
      # Smooth parabolic hop peaking at 24px above standing height (safe inside 360x360).
      24.0 * 4.0 * arc_u * (1.0 - arc_u)
    end

    def hop_squash(u)
      if u < 0.24
        # Anticipation crouch before hop.
        0.095 * Math.sin((u / 0.24) * Math::PI)
      elsif u < 0.78
        # Slight upward stretch at takeoff & descent.
        arc_u = (u - 0.24) / 0.54
        -0.065 * Math.sin(arc_u * Math::PI)
      else
        # Soft cushioned landing squish settling smoothly back to 0.0.
        land_u = (u - 0.78) / 0.22
        0.075 * Math.sin(land_u * Math::PI)
      end
    end
  end
end
