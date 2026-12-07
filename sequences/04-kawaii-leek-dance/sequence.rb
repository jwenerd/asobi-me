# frozen_string_literal: true

require_relative "../../lib/studio"
require_relative "leek_world"

# 2-scene shared-world kawaii leek mega-loop (15.0s / 450 frames at 30 fps):
# serene idle blinks -> cutesy hop-up revealing stubby arms & legs ->
# in-place bouncy groove with pastel musical notes -> bigger tuck-in jump back to Frame 0.
Studio::Sequence.define(
  slug:   "04-kawaii-leek-dance",
  title:  "Kawaii Leek Dance",
  preset: :square,
  fps:    30,
  grain:  false,
  seed:   404,
  loop:   true,
  poster: { scene: :happy_dance, t: 0.24 }
) do
  scene :idle_blinks, KawaiiLeekDance::IdleBlinksScene, duration: 5.0, loops: 1
  transition KawaiiLeekDance::HopRevealTransition, duration: 1.4

  scene :happy_dance, KawaiiLeekDance::HappyDanceScene, duration: 7.0, loops: 1
  transition KawaiiLeekDance::TuckJumpTransition, duration: 1.6
end
