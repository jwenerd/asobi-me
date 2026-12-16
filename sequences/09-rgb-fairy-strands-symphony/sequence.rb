# frozen_string_literal: true

require_relative "../../lib/studio"
require_relative "rig_world"

# 10-chapter 90.0s (2,700 frames @ 30fps) 16:10 sequence of 11 motionless fairy-light
# strands cycling through slow, mid, fast, gentle, and harsh RGB controller patterns.
Studio::Sequence.define(
  slug:   "09-rgb-fairy-strands-symphony",
  title:  "RGB Fairy Strands Symphony",
  preset: nil,
  paper:  [480, 300],
  scale:  4,
  fps:    30,
  grain:  0.012,
  seed:   1225,
  loop:   true,
  poster: { scene: :crescendo_curtain_drop, t: 0.65 }
) do
  scene :slow_wake, RgbFairyStrandsSymphony::SlowWakeScene, duration: 8.0, loops: 1
  transition RgbFairyStrandsSymphony::LightBridge, duration: 0.7, mode: :blend

  scene :waterfall_cascade, RgbFairyStrandsSymphony::WaterfallCascadeScene, duration: 4.2, loops: 2
  transition RgbFairyStrandsSymphony::LightBridge, duration: 0.3, mode: :blackout

  scene :rgb_channel_jump, RgbFairyStrandsSymphony::RgbChannelJumpScene, duration: 4.5, loops: 2
  transition RgbFairyStrandsSymphony::LightBridge, duration: 0.4, mode: :blackout

  scene :firefly_dusk, RgbFairyStrandsSymphony::FireflyDuskScene, duration: 8.0, loops: 1
  transition RgbFairyStrandsSymphony::LightBridge, duration: 0.6, mode: :blend

  scene :marquee_sweep, RgbFairyStrandsSymphony::MarqueeSweepScene, duration: 4.0, loops: 2
  transition RgbFairyStrandsSymphony::LightBridge, duration: 0.3, mode: :blackout

  scene :strobe_matrix, RgbFairyStrandsSymphony::StrobeMatrixScene, duration: 4.2, loops: 2
  transition RgbFairyStrandsSymphony::LightBridge, duration: 0.4, mode: :blackout

  scene :diamond_ripples, RgbFairyStrandsSymphony::DiamondRipplesScene, duration: 4.5, loops: 2
  transition RgbFairyStrandsSymphony::LightBridge, duration: 0.6, mode: :blend

  scene :hyper_rain, RgbFairyStrandsSymphony::HyperRainScene, duration: 4.0, loops: 2
  transition RgbFairyStrandsSymphony::LightBridge, duration: 0.7, mode: :blend

  scene :rgb_phase_drift, RgbFairyStrandsSymphony::RgbPhaseDriftScene, duration: 8.5, loops: 1
  transition RgbFairyStrandsSymphony::LightBridge, duration: 0.6, mode: :blend, freeze_to: 0.0

  scene :crescendo_curtain_drop, RgbFairyStrandsSymphony::CrescendoCurtainDropScene, duration: 9.5, loops: 1
  transition RgbFairyStrandsSymphony::LightBridge, duration: 0.6, mode: :blackout, freeze_from: 0.99
end
