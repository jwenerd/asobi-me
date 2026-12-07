# frozen_string_literal: true

require_relative "../leek_world"

module KawaiiLeekHiLizDance
  # Transition 1 (`idle_blinks` -> `say_hi_liz`, 0.8s / 24f):
  # Cheerful perk-up: stubby creamy-white arms spring out (`:out_back`) with the left arm
  # lifting into a wave-ready pose, the mouth opens into the rosy "D" greeting smile,
  # the unified white speech bubble pops open from its tail tip, and "hi liz" letters bounce in.
  class GreetOpenTransition < Studio::Sequence::Transition
    Ease = Studio::Ease

    def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
      _ = from_scene, to_scene, t_from, t_to, stage

      # Subtle happy anticipation dip then buoyant perk-up settling cleanly to 0.0.
      squash = perk_squash(u)

      # Stubby arms pop out with `:out_back` while the left arm lifts into its wave pose.
      arm_u = Ease.clamp(u / 0.55, 0.0, 1.0)
      arm_reveal = Ease.apply(:out_back, arm_u)
      arm_lift = Ease.apply(:in_out_cubic, Ease.clamp((u - 0.15) / 0.70, 0.0, 1.0))
      arm_angle_l = Ease.lerp(-10.0, 46.0, arm_lift)
      arm_angle_r = Ease.lerp(-8.0, 4.0, arm_lift)

      # Rosy "D" greeting mouth springs open smoothly.
      mouth_u = Ease.clamp((u - 0.06) / 0.44, 0.0, 1.0)
      greet_mouth = Ease.apply(:out_back, mouth_u)

      # Speech bubble springs out from the tail tip, followed by staggered "hi liz" glyphs.
      bubble_u = Ease.clamp((u - 0.10) / 0.52, 0.0, 1.0)
      bubble_scale = Ease.apply(:out_back, bubble_u)
      glyph_reveal = Ease.clamp((u - 0.24) / 0.72, 0.0, 1.0)

      # Leaves perk up lightly on the pop and settle back to SayHiLiz Frame 0.
      leaf_perk = 2.4 * Math.sin(u * Math::PI)

      pose = {
        sway_l:         -leaf_perk,
        sway_c:         Math.sin(-0.65) * 2.1,
        sway_r:         (Math.sin(-1.35) * 2.8) + leaf_perk,
        squash:,
        arm_reveal:,
        arm_angle_l:,
        arm_angle_r:,
        rootlets_alpha: 1.0,
        greet_mouth:,
        bubble_scale:,
        glyph_reveal:
      }

      {
        picture:    World.render_scene(pose),
        background: World::BG_PAPER
      }
    end

    private

    def perk_squash(u)
      if u < 0.28
        0.045 * Math.sin((u / 0.28) * Math::PI)
      elsif u < 0.72
        -0.032 * Math.sin(((u - 0.28) / 0.44) * Math::PI)
      else
        0.0
      end
    end
  end
end
