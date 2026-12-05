# frozen_string_literal: true

module Studio
  class Sequence
    # Base class for transition bridges between two live-animating scenes.
    class Transition
      attr_reader :options

      def initialize(**options)
        @options = options.freeze
      end

      def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
        raise NotImplementedError, "#{self.class} must implement #render"
      end
    end

    module Transitions
      # Layer-by-layer intro/outro choreography using Scene#render_exit and Scene#render_enter.
      class Choreography < Transition
        def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
          _ = stage
          overlap = Ease.clamp(options.fetch(:overlap, 0.35), 0.0, 0.95)
          ease_name = options.fetch(:ease, :in_out_cubic)
          bg_ease_name = options.fetch(:bg_ease, ease_name)

          exit_end = 0.5 + overlap / 2.0
          enter_start = 0.5 - overlap / 2.0

          exit_u = Ease.apply(ease_name, Ease.remap(u, 0.0, exit_end, 0.0, 1.0))
          enter_u = Ease.apply(ease_name, Ease.remap(u, enter_start, 1.0, 0.0, 1.0))
          bg_u = Ease.apply(bg_ease_name, u)

          bg = Ease.lerp_color(from_scene.background, to_scene.background, bg_u)

          pic_from = exit_u >= 0.999 ? Asobi.nothing : from_scene.render_exit(t_from, exit_u)
          pic_to = enter_u <= 0.001 ? Asobi.nothing : to_scene.render_enter(t_to, enter_u)

          { picture: pic_from + pic_to, background: bg }
        end
      end

      # Spatial camera continuity: vertical/horizontal pan or focal zoom across live scenes.
      class Camera < Transition
        DIRECTIONS = %i[up down left right].freeze

        def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
          mode = (options[:mode] || :pan).to_sym
          ease_name = options.fetch(:ease, :in_out_cubic)
          e = Ease.apply(ease_name, u)

          pic_from = from_scene.render(t_from)
          pic_to = to_scene.render(t_to)

          if %i[zoom_in zoom_out].include?(mode)
            render_zoom(from_scene:, to_scene:, pic_from:, pic_to:, e:, mode:, stage:)
          else
            render_pan(from_scene:, to_scene:, pic_from:, pic_to:, e:, stage:)
          end
        end

        private

        def render_pan(from_scene:, to_scene:, pic_from:, pic_to:, e:, stage:)
          direction = options.fetch(:direction, :up).to_sym
          raise ArgumentError, "Unknown camera direction: #{direction.inspect}" unless DIRECTIONS.include?(direction)

          w = stage.width
          h = stage.height
          dx, dy =
            case direction
            when :up    then [0.0, h]
            when :down  then [0.0, -h]
            when :left  then [w, 0.0]
            when :right then [-w, 0.0]
            end

          from_x = dx * e
          from_y = dy * e
          to_x = -dx * (1.0 - e)
          to_y = -dy * (1.0 - e)

          bg_from = from_scene.background
          bg_to = to_scene.background

          # Scrolling backdrop plates + native linear gradient seam so sky color glides smoothly
          pad = 4.0
          plate_from = Asobi.rect(w + pad, h + pad).colored(bg_from).move(right: from_x, down: from_y)
          plate_to = Asobi.rect(w + pad, h + pad).colored(bg_to).move(right: to_x, down: to_y)

          seam_x = (from_x + to_x) / 2.0
          seam_y = (from_y + to_y) / 2.0
          band_size = 160.0
          seam =
            case direction
            when :up
              Asobi.rect(w + pad, band_size).colored(from: bg_to, to: bg_from, angle: 0)
            when :down
              Asobi.rect(w + pad, band_size).colored(from: bg_from, to: bg_to, angle: 0)
            when :left
              Asobi.rect(band_size, h + pad).colored(from: bg_to, to: bg_from, angle: 270)
            when :right
              Asobi.rect(band_size, h + pad).colored(from: bg_from, to: bg_to, angle: 270)
            end.move(right: seam_x, down: seam_y)

          layer_from = pic_from.move(right: from_x, down: from_y)
          layer_to = pic_to.move(right: to_x, down: to_y)

          {
            picture:    plate_from + plate_to + seam + layer_from + layer_to,
            background: Ease.lerp_color(bg_from, bg_to, e)
          }
        end

        def render_zoom(from_scene:, to_scene:, pic_from:, pic_to:, e:, mode:, stage:)
          max_zoom = Float(options.fetch(:zoom, 3.0))
          focal = options.fetch(:focal, [0.0, 0.0])
          fx = Float(focal[0])
          fy = Float(focal[1])

          if mode == :zoom_in
            s_from = Ease.lerp(1.0, max_zoom, e)
            s_to = Ease.lerp(1.0 / max_zoom, 1.0, e)
          else
            s_from = Ease.lerp(1.0, 1.0 / max_zoom, e)
            s_to = Ease.lerp(max_zoom, 1.0, e)
          end

          alpha_to = Ease.smoothstep(Ease.remap(e, 0.25, 0.85, 0.0, 1.0))
          alpha_from = 1.0 - alpha_to

          # Keep zoom centered around focal point
          from_layer = pic_from.move(left: fx, up: fy).scale(s_from).move(right: fx * (1.0 - e), down: fy * (1.0 - e))
          from_layer = from_layer.opacity(alpha_from) if alpha_from < 0.995

          to_layer = pic_to.scale(s_to)
          to_layer = to_layer.opacity(alpha_to) if alpha_to < 0.995

          _ = stage
          {
            picture:    from_layer + to_layer,
            background: Ease.lerp_color(from_scene.background, to_scene.background, e)
          }
        end
      end

      # Element-to-element particle swarm morph using Scene#elements_at(t).
      class SwarmMorph < Transition
        def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
          ease_name = options.fetch(:ease, :in_out_cubic)
          swirl = Float(options.fetch(:swirl, 0.35))
          stagger = Ease.clamp(options.fetch(:stagger, 0.30), 0.0, 0.7)

          bg_u = Ease.apply(ease_name, u)
          bg = Ease.lerp_color(from_scene.background, to_scene.background, bg_u)

          from_els = from_scene.elements_at(t_from)
          to_els = to_scene.elements_at(t_to)

          if from_els.empty? || to_els.empty?
            return Crossfade.new(ease: ease_name).render(
              from_scene:, to_scene:, t_from:, t_to:, u:, stage:
            )
          end

          count = [from_els.size, to_els.size].max
          morphed = Array.new(count) do |i|
            src = from_els[i % from_els.size]
            dst = to_els[i % to_els.size]

            # Excess duplicates gently shrink/fade in or out so counts balance naturally
            src = src.with(opacity: 0.0, radius: [src.radius * 0.4, 1.0].max) if i >= from_els.size
            dst = dst.with(opacity: 0.0, radius: [dst.radius * 0.4, 1.0].max) if i >= to_els.size

            delay = count > 1 ? stagger * (Float(i) / (count - 1)) : 0.0
            span = [1.0 - stagger, 0.2].max
            local_u = Ease.apply(ease_name, Ease.clamp((u - delay) / span))
            dir = i.even? ? 1.0 : -1.0

            Element.interpolate(src, dst, local_u, swirl:, dir:).to_art
          end.sum(Asobi.nothing)

          # Softly dissolve full scene layers at extreme edges so non-element details blend invisibly
          edge_fade = Float(options.fetch(:edge_fade, 0.18))
          from_alpha = 1.0 - Ease.smoothstep(Ease.remap(u, 0.0, edge_fade, 0.0, 1.0))
          to_alpha = Ease.smoothstep(Ease.remap(u, 1.0 - edge_fade, 1.0, 0.0, 1.0))

          base = Asobi.nothing
          base += from_scene.render(t_from).opacity(from_alpha) if from_alpha > 0.01
          base += to_scene.render(t_to).opacity(to_alpha) if to_alpha > 0.01

          { picture: base + morphed, background: bg }
        end
      end

      # Smooth optical crossfade fallback.
      class Crossfade < Transition
        def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
          _ = stage
          e = Ease.apply(options.fetch(:ease, :in_out_cubic), u)
          bg = Ease.lerp_color(from_scene.background, to_scene.background, e)
          pic_from = from_scene.render(t_from).opacity(1.0 - e)
          pic_to = to_scene.render(t_to).opacity(e)
          { picture: pic_from + pic_to, background: bg }
        end
      end

      # Instant hard cut fallback.
      class Cut < Transition
        def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
          _ = stage
          if u < 0.5
            { picture: from_scene.render(t_from), background: from_scene.background }
          else
            { picture: to_scene.render(t_to), background: to_scene.background }
          end
        end
      end

      REGISTRY = {
        choreography: Choreography,
        camera:       Camera,
        swarm_morph:  SwarmMorph,
        crossfade:    Crossfade,
        cut:          Cut
      }.freeze

      module_function

      def build(kind_or_class, **)
        klass =
          if kind_or_class.is_a?(Class)
            kind_or_class
          else
            REGISTRY.fetch(kind_or_class.to_sym) do
              raise ArgumentError, "Unknown transition: #{kind_or_class.inspect} (known: #{REGISTRY.keys.join(', ')})"
            end
          end

        klass.new(**)
      end
    end
  end
end
