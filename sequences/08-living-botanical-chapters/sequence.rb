# frozen_string_literal: true

require_relative "../../lib/studio"
require_relative "conservatory_world"

# 4-chapter Ligne Claire + Energy Rings shared-world botanical conservatory Reel loop
# (22.0s / 660 frames at 30 fps).
Studio::Sequence.define(
  slug:   "08-living-botanical-chapters",
  title:  "Living Botanical Chapters",
  preset: :reel,
  fps:    30,
  grain:  0.025,
  seed:   4207,
  loop:   true,
  poster: { scene: :golden_wind, t: 0.45 }
) do
  scene :morning_mist, LivingBotanicalChapters::MorningMistScene, duration: 4.0, loops: 1
  transition LivingBotanicalChapters::BreathBridge, duration: 1.5, zoom_peak: 1.05

  scene :sunbreak, LivingBotanicalChapters::SunbreakScene, duration: 4.0, loops: 1
  transition LivingBotanicalChapters::BreathBridge, duration: 1.5, zoom_peak: 1.04

  scene :golden_wind, LivingBotanicalChapters::GoldenWindScene, duration: 4.0, loops: 1
  transition LivingBotanicalChapters::BreathBridge, duration: 1.5, zoom_peak: 0.99

  scene :starlit_dew, LivingBotanicalChapters::StarlitDewScene, duration: 4.0, loops: 1
  transition LivingBotanicalChapters::BreathBridge, duration: 1.5, zoom_peak: 1.02
end
