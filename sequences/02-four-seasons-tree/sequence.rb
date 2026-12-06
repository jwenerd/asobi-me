# frozen_string_literal: true

require_relative "../../lib/studio"
require_relative "tree_world"

# 6-chapter pure flat 2D seasonal tree Reel mega-loop (23.1s / 693 frames at 30 fps).
Studio::Sequence.define(
  slug:   "02-four-seasons-tree",
  title:  "Four Seasons Tree",
  preset: :reel,
  fps:    30,
  grain:  false,
  seed:   42,
  loop:   true,
  poster: { scene: :summer, t: 0.45 }
) do
  scene :summer, FourSeasonsTree::SummerScene, duration: 3.5, loops: 1
  transition FourSeasonsTree::SeasonBridge, duration: 0.6

  scene :autumn, FourSeasonsTree::AutumnScene, duration: 2.5, loops: 1
  transition FourSeasonsTree::SeasonBridge, duration: 0.5

  scene :leaf_fall, FourSeasonsTree::LeafFallScene, duration: 3.5, loops: 1
  transition FourSeasonsTree::SeasonBridge, duration: 0.6

  scene :winter, FourSeasonsTree::WinterScene, duration: 3.5, loops: 1
  transition FourSeasonsTree::SeasonBridge, duration: 0.6

  scene :spring_thaw, FourSeasonsTree::SpringThawScene, duration: 3.0, loops: 1
  transition FourSeasonsTree::SeasonBridge, duration: 0.6

  scene :spring, FourSeasonsTree::SpringScene, duration: 3.5, loops: 1
  transition FourSeasonsTree::SeasonBridge, duration: 0.7
end
