# frozen_string_literal: true

module Studio
  module Materials
    # Internal control-flow error triggering automatic fallback from Canvas 2D to SVG reels
    # whenever a sketch contains a `Studio::Materials::Node`.
    class SvgRequired < StandardError; end

    # Hooks `Asobi::Drawing.draw` so `Studio::Materials::Node` renders via `SvgComposer`
    # on SVG writers and triggers SVG-reel fallback on `Asobi::Canvas::Builder`.
    module DrawingHook
      def draw(node, painter)
        if node.is_a?(Studio::Materials::Node)
          return node.to_svg_fragment if painter == Asobi::SVG::Writer

          if defined?(Asobi::Canvas::Builder) && painter.is_a?(Asobi::Canvas::Builder)
            raise Studio::Materials::SvgRequired
          end
          return super(node.items.first.art, painter) if node.items.size == 1

          return super(Asobi::Many.new(node.items.map(&:art)), painter)
        end

        super
      end
    end

    # Retries `Asobi::Reel::Steps#step` as an SVG reel when a material node is encountered.
    module StepsHook
      def step(seconds = nil)
        super
      rescue Studio::Materials::SvgRequired
        @canvas = false
        @build = nil
        Asobi::Screen.no_svg!(@screen)
        Asobi::Reel.svg_draws!(@motion) if @motion
        retry
      end
    end

    # Retries `Asobi::Reel.preview` with `renderer: :svg` on material sketches and permits
    # hoisted `mat-img-*` texture `<image>` elements inside SVG motion frames.
    module ReelHook
      def preview(thing, **options)
        super
      rescue Studio::Materials::SvgRequired
        super(thing, **options.merge(renderer: :svg))
      end

      def svg_frame(picture)
        svg = picture.svg
        stripped = svg.include?("mat-img-") ? svg.gsub(Studio::Materials::SvgComposer::MAT_IMAGE_RE, "") : svg
        raise Asobi::Messages.error(ArgumentError, :svg_image) if stripped.include?("<image ")

        svg
      end
    end

    # Hooks `Asobi::SVG` so `<defs>` containing `mat-` material IDs are hoisted and deduplicated,
    # and deferred `mat-img-*` texture images are injected once at the outer document/frame boundary.
    module SvgHook
      def fragment(node)
        svg = super
        return svg unless svg.include?("mat-")

        hoisted = Studio::Materials::SvgComposer.hoist_defs(svg).freeze
        if !hoisted.equal?(svg) && (notes = Asobi::Memo.shelf(:svg)) && notes[node].equal?(svg)
          notes[node] = hoisted
          written = Asobi::Memo.shelf(:written)
          written[:all] += hoisted.bytesize - svg.bytesize if written && written[:all]
        end
        hoisted
      end

      def with_photos(svg)
        result = super
        return result unless result.include?("mat-img-")

        shelf = Asobi::Memo.shelf(:studio_mat_images)
        by_id = shelf && shelf[:by_id]
        return result if by_id.nil? || by_id.empty?

        ids = result.scan(/href="#(mat-img-[^"]+)"/).flatten.uniq
        imgs = ids.filter_map { |id| by_id[id] unless result.include?(%(id="#{id}")) }
        return result if imgs.empty?

        if result.start_with?("<defs>")
          "<defs>#{imgs.join}#{result[6..]}"
        else
          "<defs>#{imgs.join}</defs>#{result}"
        end
      end

      def page(page)
        svg = super
        return svg unless svg.include?("mat-")

        Studio::Materials::SvgComposer.hoist_defs(svg)
      end
    end

    # Hooks `Asobi.transform` so `:world`-space material nodes keep textures pinned to the canvas.
    module TransformHook
      def transform(node, matrix)
        return node.transformed(matrix) if node.is_a?(Studio::Materials::Node) && node.material.space == :world

        super
      end
    end
  end
end

Asobi::Art.class_eval do
  # Applies a `Studio::Materials::Base` surface material to this picture.
  def with_material(material, **)
    Studio::Materials.apply(self, material, **)
  end
  alias_method :filled_with, :with_material
end

Asobi::Drawing.singleton_class.prepend(Studio::Materials::DrawingHook)
Asobi::SVG.singleton_class.prepend(Studio::Materials::SvgHook)
Asobi.singleton_class.prepend(Studio::Materials::TransformHook)
Asobi::Reel::Steps.prepend(Studio::Materials::StepsHook)
Asobi::Reel.singleton_class.prepend(Studio::Materials::ReelHook)
