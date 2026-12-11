# frozen_string_literal: true

require_relative "../ocean_world"

module JellyfishOdyssey
  # Custom shared-world transition bridge for 07-jellyfish-odyssey.
  # Keeps a single unbroken HeroJellyfish in continuous 10 fps dry-marker boil while
  # outgoing/incoming backdrop and foreground layers glide smoothly across directional
  # ocean currents (:pan_right, :climb_up, :descend_down, :zoom_home).
  class CurrentBridge < Studio::Sequence::Transition
    def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
      _ = stage
      ease_name = options.fetch(:ease, :in_out_cubic)
      e = OceanWorld::Ease.apply(ease_name, u)
      motion = options.fetch(:motion, :pan_right).to_sym
      boil_idx = OceanWorld.boil_index_for_bridge(u)

      bg = OceanWorld::Color.lerp(from_scene.background, to_scene.background, e, space: :oklab)

      from_zoom = Float(options.fetch(:from_zoom, from_scene.hero_zoom))
      to_zoom = Float(options.fetch(:to_zoom, to_scene.hero_zoom))
      zoom = OceanWorld::Ease.lerp(from_zoom, to_zoom, e)

      from_anchor = options.fetch(:from_anchor, from_scene.hero_anchor)
      to_anchor = options.fetch(:to_anchor, to_scene.hero_anchor)
      anchor = [
        OceanWorld::Ease.lerp(Float(from_anchor[0]), Float(to_anchor[0]), e),
        OceanWorld::Ease.lerp(Float(from_anchor[1]), Float(to_anchor[1]), e)
      ]

      # Smoothly blend bright-water palette tinting across chapter boundaries.
      bright_water = OceanWorld::Ease.lerp(from_scene.bright_water, to_scene.bright_water, e)

      # Subtle current lean peaking mid-bridge and relaxing cleanly to each scene's endpoint tilt.
      lean =
        case motion
        when :pan_right    then 10.0 * Math.sin(Math::PI * e)
        when :climb_up     then -3.0 * Math.sin(Math::PI * e)
        when :descend_down then 5.0 * Math.sin(Math::PI * e)
        else 0.0
        end
      tilt_deg = OceanWorld::Ease.lerp(from_scene.hero_tilt(t_from), to_scene.hero_tilt(t_to), e) + lean

      glow_boost = OceanWorld::Ease.lerp(from_scene.hero_glow_boost(t_from), to_scene.hero_glow_boost(t_to), e) +
                   0.12 * Math.sin(Math::PI * e)

      from_fade = 1.0 - OceanWorld::Ease.smoothstep(OceanWorld::Ease.remap(e, 0.12, 0.88, 0.0, 1.0))
      to_fade = OceanWorld::Ease.smoothstep(OceanWorld::Ease.remap(e, 0.12, 0.88, 0.0, 1.0))

      from_dx, from_dy, from_scale, to_dx, to_dy, to_scale = motion_transforms(motion, e)

      from_back = transform_layer(from_scene.render_backdrop(t_from, boil_idx:, fade: from_fade, in_bridge: true),
                                  dx: from_dx, dy: from_dy, scale: from_scale)
      to_back = transform_layer(to_scene.render_backdrop(t_to, boil_idx:, fade: to_fade, in_bridge: true),
                                dx: to_dx, dy: to_dy, scale: to_scale)

      hero = OceanWorld.render_hero_jellyfish(
        pulse_phase:  u,
        drift_phase:  u,
        boil_idx:,
        zoom:,
        anchor:,
        tilt_deg:,
        glow_boost:,
        bright_water:
      )

      from_fore = transform_layer(from_scene.render_foreground(t_from, boil_idx:, fade: from_fade),
                                  dx: from_dx * 1.25, dy: from_dy * 1.25, scale: from_scale)
      to_fore = transform_layer(to_scene.render_foreground(t_to, boil_idx:, fade: to_fade),
                                dx: to_dx * 1.25, dy: to_dy * 1.25, scale: to_scale)

      {
        picture:    Studio.compose(from_back, to_back, hero, from_fore, to_fore),
        background: bg
      }
    end

    private

    def motion_transforms(motion, e)
      case motion
      when :pan_right
        [-130.0 * e, 0.0, OceanWorld::Ease.lerp(1.0, 0.86, e),
         130.0 * (1.0 - e), 0.0, OceanWorld::Ease.lerp(1.12, 1.0, e)]
      when :climb_up
        [0.0, 210.0 * e, 1.0,
         0.0, -210.0 * (1.0 - e), 1.0]
      when :descend_down
        [0.0, -210.0 * e, 1.0,
         0.0, 210.0 * (1.0 - e), 1.0]
      when :zoom_home
        [0.0, 0.0, OceanWorld::Ease.lerp(1.0, 1.38, e),
         0.0, 0.0, OceanWorld::Ease.lerp(0.76, 1.0, e)]
      else
        [0.0, 0.0, 1.0, 0.0, 0.0, 1.0]
      end
    end

    def transform_layer(art, dx:, dy:, scale:)
      return art if art == Asobi.nothing

      layer = (scale - 1.0).abs < 1e-4 ? art : art.scale(scale)
      dx.abs < 1e-4 && dy.abs < 1e-4 ? layer : layer.move(right: dx, down: dy)
    end
  end
end
