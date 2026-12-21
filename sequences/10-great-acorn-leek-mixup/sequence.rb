# frozen_string_literal: true

require_relative "../../lib/studio"
require_relative "world"

# 10 — The Great Acorn-Leek Mix-Up (~45.3s @ 30fps, :widescreen 16:9).
# Seamless shared-world storybook sequence using MeadowBridge continuous state
# transitions (zero crossfade ghosts or position jumps) and a pure black wrap.
Studio::Sequence.define(
  slug:   "10-great-acorn-leek-mixup",
  title:  "The Great Acorn-Leek Mix-Up",
  preset: :widescreen,
  fps:    30,
  grain:  false,
  seed:   1020,
  loop:   true,
  poster: { scene: :dance_party, t: 0.42 }
) do
  scene :morning_intro, GreatAcornLeekMixup::MorningIntro, duration: 6.5, loops: 1
  transition GreatAcornLeekMixup::MeadowBridge, duration: 0.45

  scene :squirrel_swarm, GreatAcornLeekMixup::SquirrelSwarm, duration: 5.5, loops: 1
  transition GreatAcornLeekMixup::MeadowBridge, duration: 0.65, squirrel_dash: true

  scene :leek_heist, GreatAcornLeekMixup::LeekHeist, duration: 6.5, loops: 1
  transition GreatAcornLeekMixup::MeadowBridge, duration: 0.65, bunny_hop: true

  scene :acorn_rescue, GreatAcornLeekMixup::AcornRescue, duration: 7.0, loops: 1
  transition GreatAcornLeekMixup::MeadowBridge, duration: 0.70, leek_hop: true, bunny_hop: true

  scene :boombox_entrance, GreatAcornLeekMixup::BoomboxEntrance, duration: 5.5, loops: 1
  transition GreatAcornLeekMixup::MeadowBridge, duration: 0.35

  scene :dance_party, GreatAcornLeekMixup::DanceParty, duration: 7.0, loops: 1
  transition GreatAcornLeekMixup::MeadowBridge, duration: 0.90, fade_non_leek: true

  scene :the_end, GreatAcornLeekMixup::TheEndCard, duration: 4.5, loops: 1
  transition GreatAcornLeekMixup::BlackCut, duration: 0.10
end
