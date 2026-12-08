# frozen_string_literal: true

require_relative "../../lib/studio"
require_relative "dragonfruit_world"

# 3-scene shared-world kawaii halved-dragonfruit mega-loop (18.3s / 549 frames at 30 fps):
# serene idle blinks -> stubby arms pop out & "hi liz" bubble springs open ->
# cheerful waving greeting -> bubble tucks away into a leg-revealing hop ->
# in-place bouncy groove with pastel musical notes -> celebratory tuck-in jump back to Frame 0.
Studio::Sequence.define(
  slug:   "06-kawaii-dragonfruit-hi-liz-dance",
  title:  "Kawaii Dragonfruit Hi Liz Dance",
  preset: :square,
  fps:    30,
  grain:  false,
  seed:   606,
  loop:   true,
  poster: { scene: :say_hi_liz, t: 0.45 }
) do
  scene :idle_blinks, KawaiiDragonfruitHiLizDance::IdleBlinksScene, duration: 3.5, loops: 1
  transition KawaiiDragonfruitHiLizDance::GreetOpenTransition, duration: 0.8

  scene :say_hi_liz, KawaiiDragonfruitHiLizDance::SayHiLizScene, duration: 3.8, loops: 1
  transition KawaiiDragonfruitHiLizDance::WaveToHopTransition, duration: 1.6

  scene :happy_dance, KawaiiDragonfruitHiLizDance::HappyDanceScene, duration: 7.0, loops: 1
  transition KawaiiDragonfruitHiLizDance::TuckJumpTransition, duration: 1.6
end
