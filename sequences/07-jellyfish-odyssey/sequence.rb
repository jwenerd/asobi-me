# frozen_string_literal: true

require_relative "../../lib/studio"
require_relative "ocean_world"

# 5-chapter circular ocean odyssey expanding 26-jellyfish-drift (42.0s / 1260 frames at 30 fps).
Studio::Sequence.define(
  slug:   "07-jellyfish-odyssey",
  title:  "Jellyfish Odyssey",
  preset: :reel,
  fps:    30,
  grain:  0.03,
  seed:   4207,
  loop:   true,
  poster: { scene: :ribbon_school, t: 0.45 }
) do
  scene :sanctuary, JellyfishOdyssey::SanctuaryScene, duration: 6.0, loops: 1
  transition JellyfishOdyssey::CurrentBridge,
             duration:    2.4,
             motion:      :pan_right,
             from_zoom:   1.0,
             to_zoom:     0.65,
             from_anchor: [0.0, -52.0],
             to_anchor:   [-14.0, -22.0],
             ease:        :in_out_cubic

  scene :kelp_cathedral, JellyfishOdyssey::KelpCathedralScene, duration: 6.0, loops: 1
  transition JellyfishOdyssey::CurrentBridge,
             duration:    2.4,
             motion:      :pan_right,
             from_zoom:   0.65,
             to_zoom:     0.42,
             from_anchor: [-14.0, -22.0],
             to_anchor:   [0.0, -18.0],
             ease:        :in_out_cubic

  scene :ribbon_school, JellyfishOdyssey::RibbonSchoolScene, duration: 6.0, loops: 1
  transition JellyfishOdyssey::CurrentBridge,
             duration:    2.4,
             motion:      :climb_up,
             from_zoom:   0.42,
             to_zoom:     0.50,
             from_anchor: [0.0, -18.0],
             to_anchor:   [4.0, 18.0],
             ease:        :in_out_cubic

  scene :sunbreak, JellyfishOdyssey::SunbreakScene, duration: 6.0, loops: 1
  transition JellyfishOdyssey::CurrentBridge,
             duration:    2.4,
             motion:      :descend_down,
             from_zoom:   0.50,
             to_zoom:     0.58,
             from_anchor: [4.0, 18.0],
             to_anchor:   [0.0, -10.0],
             ease:        :in_out_cubic

  scene :twilight_bloom, JellyfishOdyssey::TwilightBloomScene, duration: 6.0, loops: 1
  transition JellyfishOdyssey::CurrentBridge,
             duration:    2.4,
             motion:      :zoom_home,
             from_zoom:   0.58,
             to_zoom:     1.0,
             from_anchor: [0.0, -10.0],
             to_anchor:   [0.0, -52.0],
             ease:        :in_out_cubic
end
