# frozen_string_literal: true

require_relative "../leek_world"

module KawaiiLeekDance
  # Transition 2 (`happy_dance` -> `idle_blinks`):
  # Deep anticipation crouch -> bigger celebratory jump -> arms & legs tuck cleanly
  # back into the creamy bulb during descent as wispy rootlets unfold -> soft landing
  # seamlessly back onto Frame 0 of `idle_blinks`.
  class TuckJumpTransition < Studio::Sequence::Transition
    Ease = Studio::Ease

    def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
      _ = from_scene, to_scene, t_from, t_to, stage

      jump_y = jump_height(u)
      squash = jump_squash(u)

      # Arms & legs stay out through launch and apex, then tuck cleanly back in during descent.
      tuck_u = Ease.clamp((u - 0.46) / 0.34, 0.0, 1.0)
      limb_reveal = 1.0 - Ease.apply(:in_back, tuck_u)
      limb_reveal = Ease.clamp(limb_reveal, 0.0, 1.1)

      # Wispy rootlets unfold smoothly as the legs tuck away before landing.
      rootlets_alpha = Ease.smoothstep(Ease.clamp((u - 0.58) / 0.24, 0.0, 1.0))

      # Arms sweep up happily during the big jump, then pull down as they tuck in.
      arm_up = Math.sin(Ease.clamp((u - 0.16) / 0.44, 0.0, 1.0) * Math::PI)
      arm_angle = (34.0 * arm_up) - (18.0 * tuck_u)

      # Joyful expression transitions calmly back to wide-eyed idle before touchdown.
      happy_mix = 1.0 - Ease.smoothstep(Ease.clamp((u - 0.56) / 0.22, 0.0, 1.0))
      mouth_open = happy_mix * 0.55

      # Leaves sweep down slightly at apex for air resistance, settling right back to t = 0 sway.
      air_u = Ease.clamp((u - 0.20) / 0.62, 0.0, 1.0)
      leaf_flare = -9.0 * Math.sin(air_u * Math::PI)
      end_blend = Ease.smoothstep(Ease.clamp((u - 0.78) / 0.22, 0.0, 1.0))

      pose = {
        sway_l:         Ease.lerp(leaf_flare, 0.0, end_blend),
        sway_c:         Math.sin(-0.65) * 2.1,
        sway_r:         Ease.lerp(-leaf_flare, Math.sin(-1.35) * 2.8, end_blend),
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

    def jump_height(u)
      return 0.0 if u < 0.20 || u > 0.82

      arc_u = (u - 0.20) / 0.62
      # Bigger celebratory jump peaking at 36px (keeps tall center leaf safely inside 360x360).
      36.0 * 4.0 * arc_u * (1.0 - arc_u)
    end

    def jump_squash(u)
      if u < 0.20
        # Deeper anticipation crouch for the bigger jump.
        0.115 * Math.sin((u / 0.20) * Math::PI)
      elsif u < 0.82
        # Upward stretch during launch and peak.
        arc_u = (u - 0.20) / 0.62
        -0.08 * Math.sin(arc_u * Math::PI)
      else
        # Cushioned seated landing settling cleanly to 0.0 at Frame 0 of idle_blinks.
        land_u = (u - 0.82) / 0.18
        0.08 * Math.sin(land_u * Math::PI)
      end
    end
  end
end
