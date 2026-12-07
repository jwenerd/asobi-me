# frozen_string_literal: true

require_relative "../../lib/studio"
require_relative "leek_world"

# 3-scene shared-world kawaii leek mega-loop (18.3s / 549 frames at 30 fps):
# serene idle blinks -> stubby arms pop out & "hi liz" bubble springs open ->
# cheerful waving greeting -> bubble tucks away into a leg-revealing hop ->
# in-place bouncy groove with pastel musical notes -> celebratory tuck-in jump back to Frame 0.
Studio::Sequence.define(
  slug:   "05-kawaii-leek-hi-liz-dance",
  title:  "Kawaii Leek Hi Liz Dance",
  preset: :square,
  fps:    30,
  grain:  false,
  seed:   505,
  loop:   true,
  poster: { scene: :say_hi_liz, t: 0.45 }
) do
  scene :idle_blinks, KawaiiLeekHiLizDance::IdleBlinksScene, duration: 3.5, loops: 1
  transition KawaiiLeekHiLizDance::GreetOpenTransition, duration: 0.8

  scene :say_hi_liz, KawaiiLeekHiLizDance::SayHiLizScene, duration: 3.8, loops: 1
  transition KawaiiLeekHiLizDance::WaveToHopTransition, duration: 1.6

  scene :happy_dance, KawaiiLeekHiLizDance::HappyDanceScene, duration: 7.0, loops: 1
  transition KawaiiLeekHiLizDance::TuckJumpTransition, duration: 1.6
end
