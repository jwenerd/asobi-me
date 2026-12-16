# frozen_string_literal: true

module Studio
  module Materials
    # Hooks `Asobi::Drawing.draw` so `Studio::Materials::Node` renders via `SvgComposer`.
    module DrawingHook
      def draw(node, painter)
        if node.is_a?(Studio::Materials::Node)
          return node.to_svg_fragment if painter == Asobi::SVG::Writer
          return super(node.items.first.art, painter) if node.items.size == 1

          return super(Asobi::Many.new(node.items.map(&:art)), painter)
        end

        super
      end
    end

    # Hooks `Asobi::SVG` so `<defs>` containing `mat-` material IDs are hoisted and deduplicated.
    module SvgHook
      def fragment(node)
        svg = super
        return svg unless svg.include?("mat-")

        Studio::Materials::SvgComposer.hoist_defs(svg).freeze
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
