# frozen_string_literal: true

module Studio
  class Sequence
    # Base class for transition bridges between two live-animating scenes.
    #
    # Custom transitions can live under `sequences/<slug>/transitions/*.rb` and be
    # referenced by class name (`transition MyTransition, duration: 1.5`). Subclasses
    # must implement `#render` returning `{ picture: Asobi::Art, background: "#rrggbb" }`.
    class Transition
      attr_reader :options

      def initialize(**options)
        @options = options.freeze
      end

      # Renders one transition frame at progress `u` in `(0, 1)` with live scene phases
      # `t_from` and `t_to`. Must return `{ picture: Asobi::Art, background: "#rrggbb" }`.
      def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
        raise NotImplementedError, "#{self.class} must implement #render"
      end
    end

    module Transitions
      # Layer-by-layer intro/outro choreography using `Scene#render_exit` and `Scene#render_enter`.
      #
      # Options:
      # - `overlap:`  (0.35, clamped 0.0..0.95) — overlap around `u = 0.5` where both scenes are visible.
      # - `ease:`     (:in_out_cubic) — curve applied to exit/enter local progress.
      # - `bg_ease:`  (defaults to `ease:`) — curve applied to OKLab background interpolation.
      class Choreography < Transition
        def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
          _ = stage
          overlap = Ease.clamp(options.fetch(:overlap, 0.35), 0.0, 0.95)
          ease_name = options.fetch(:ease, :in_out_cubic)
          bg_ease_name = options.fetch(:bg_ease, ease_name)

          # Symmetric exit/enter windows centered on u = 0.5: exit finishes at 0.5 + overlap/2,
          # enter begins at 0.5 - overlap/2.
          exit_end = 0.5 + overlap / 2.0
          enter_start = 0.5 - overlap / 2.0

          exit_u = Ease.apply(ease_name, Ease.remap(u, 0.0, exit_end, 0.0, 1.0))
          enter_u = Ease.apply(ease_name, Ease.remap(u, enter_start, 1.0, 0.0, 1.0))
          bg_u = Ease.apply(bg_ease_name, u)

          bg = Ease.lerp_color(from_scene.background, to_scene.background, bg_u)

          # Skip rendering off-window scenes near boundary thresholds for speed and clean SVG.
          pic_from = exit_u >= 0.999 ? Asobi.nothing : from_scene.render_exit(t_from, exit_u)
          pic_to = enter_u <= 0.001 ? Asobi.nothing : to_scene.render_enter(t_to, enter_u)

          { picture: pic_from + pic_to, background: bg }
        end
      end

      # Spatial camera continuity: vertical/horizontal pan or focal zoom across live scenes.
      #
      # Options:
      # - `mode:`      (:pan) — `:pan`, `:zoom_in`, or `:zoom_out`.
      # - `direction:` (:up) — pan travel direction (`:up`, `:down`, `:left`, `:right`).
      # - `zoom:`      (3.0) — max scale multiplier for `:zoom_in` / `:zoom_out`.
      # - `focal:`     ([0.0, 0.0]) — zoom pivot `[x, y]` in stage coordinates.
      # - `ease:`      (:in_out_cubic) — curve applied to camera travel `u`.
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

          # Pan direction refers to camera travel: `:up` shifts both scene layers down (`+h`)
          # as the new scene enters from the top edge (`-h` -> `0`).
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

          # Scrolling backdrop plates (`+4px` overscan prevents sub-pixel edge cracks) plus a
          # 160px native linear gradient seam so adjacent sky colors glide smoothly.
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

          # Opacity handoff concentrated in `e in [0.25, 0.85]` so scale momentum is felt first.
          alpha_to = Ease.smoothstep(Ease.remap(e, 0.25, 0.85, 0.0, 1.0))
          alpha_from = 1.0 - alpha_to

          # Shift focal point to origin before scaling, then relax pivot back toward `[0, 0]`.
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

      # Element-to-element particle swarm morph using `Scene#elements_at(t)`.
      # Falls back to `Crossfade` if either scene returns an empty element list.
      #
      # Options:
      # - `ease:`      (:in_out_cubic) — curve for per-element progress and background blend.
      # - `swirl:`     (0.35) — perpendicular arc deflection factor relative to travel distance.
      # - `stagger:`   (0.30, clamped 0.0..0.7) — max departure delay across indexed elements.
      # - `edge_fade:` (0.18) — fraction at `[0, edge_fade]` and `[1 - edge_fade, 1]` where full
      #   scene layers softly dissolve so non-element details blend cleanly.
      class SwarmMorph < Transition
        def render(from_scene:, to_scene:, t_from:, t_to:, u:, stage:)
          ease_name = options.fetch(:ease, :in_out_cubic)
          swirl = Float(options.fetch(:swirl, 0.35))
          stagger = Ease.clamp(options.fetch(:stagger, 0.30), 0.0, 0.7)

          bg_u = Ease.apply(ease_name, u)
          bg = Ease.lerp_color(from_scene.background, to_scene.background, bg_u)

          from_els = from_scene.elements_at(t_from)
          to_els = to_scene.elements_at(t_to)

          # Graceful fallback when a scene has not opted into Tier 3 `elements_at`.
          if from_els.empty? || to_els.empty?
            return Crossfade.new(ease: ease_name).render(
              from_scene:, to_scene:, t_from:, t_to:, u:, stage:
            )
          end

          count = [from_els.size, to_els.size].max
          morphed = Array.new(count) do |i|
            src = from_els[i % from_els.size]
            dst = to_els[i % to_els.size]

            # Excess duplicates gently shrink/fade in or out so mismatched counts balance naturally.
            src = src.with(opacity: 0.0, radius: [src.radius * 0.4, 1.0].max) if i >= from_els.size
            dst = dst.with(opacity: 0.0, radius: [dst.radius * 0.4, 1.0].max) if i >= to_els.size

            delay = count > 1 ? stagger * (Float(i) / (count - 1)) : 0.0
            span = [1.0 - stagger, 0.2].max
            local_u = Ease.apply(ease_name, Ease.clamp((u - delay) / span))
            # Alternate swirl arc handedness between adjacent particles.
            dir = i.even? ? 1.0 : -1.0

            Element.interpolate(src, dst, local_u, swirl:, dir:).to_art
          end.sum(Asobi.nothing)

          # Softly dissolve full scene layers at extreme edges so non-element details blend invisibly.
          edge_fade = Float(options.fetch(:edge_fade, 0.18))
          from_alpha = 1.0 - Ease.smoothstep(Ease.remap(u, 0.0, edge_fade, 0.0, 1.0))
          to_alpha = Ease.smoothstep(Ease.remap(u, 1.0 - edge_fade, 1.0, 0.0, 1.0))

          base = Asobi.nothing
          base += from_scene.render(t_from).opacity(from_alpha) if from_alpha > 0.01
          base += to_scene.render(t_to).opacity(to_alpha) if to_alpha > 0.01

          { picture: base + morphed, background: bg }
        end
      end

      # Smooth optical opacity crossfade (`ease:` defaults to `:in_out_cubic`).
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

      # Instant hard cut switching scenes at `u = 0.5`.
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

      # Maps transition symbol names used in `Sequence#transition` to classes.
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
