# frozen_string_literal: true

require_relative "../rig_world"

module RgbFairyStrandsSymphony
  # Custom transition bridge keeping the 11 draped wires and 110 unlit glass beads
  # 100% locked without double-drawing, while blending or snapping per-bulb brightness.
  #
  # Options:
  # - `mode:` (`:blend` | `:blackout`) — smooth brightness crossfade or hardware blackout dip.
  # - `ease:` (`:in_out_cubic`) — easing curve applied to `u`.
  # - `freeze_from:` (`nil` or Float `t`) — optional fixed phase for non-periodic outgoing scenes.
  # - `freeze_to:` (`nil` or Float `t`) — optional fixed phase for non-periodic incoming scenes.
  class LightBridge < Studio::Sequence::Transition
    def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
      mode = (options[:mode] || :blend).to_sym
      ease_name = options.fetch(:ease, :in_out_cubic)
      eval_from_t = options.key?(:freeze_from) ? Float(options[:freeze_from]) : t_from
      eval_to_t = options.key?(:freeze_to) ? Float(options[:freeze_to]) : t_to

      rig = Rig.for(stage)
      pic = rig.render_frame do |dot|
        b_from = from_scene.brightness_for(dot, eval_from_t)
        b_to = to_scene.brightness_for(dot, eval_to_t)

        if mode == :blackout
          if u < 0.36
            fade_out = 1.0 - Studio::Ease.smoothstep(Studio::Ease.remap(u, 0.0, 0.36, 0.0, 1.0))
            b_from * fade_out
          elsif u < 0.64
            0.0
          else
            fade_in = Studio::Ease.smoothstep(Studio::Ease.remap(u, 0.64, 1.0, 0.0, 1.0))
            b_to * fade_in
          end
        else
          e = Studio::Ease.apply(ease_name, u)
          Studio::Ease.lerp(b_from, b_to, e)
        end
      end

      { picture: pic, background: BG_COLOR }
    end
  end
end
