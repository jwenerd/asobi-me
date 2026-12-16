# frozen_string_literal: true

require "studio/materials/base"
require "studio/materials/texture"
require "studio/materials/clay"
require "studio/materials/snow"
require "studio/materials/terrazzo"
require "studio/materials/halftone"
require "studio/materials/felt"
require "studio/materials/node"
require "studio/materials/svg_composer"

module Studio
  # Per-shape and compound-group 2D surface material fills (`Studio::Materials` / `Studio::Fills`).
  module Materials
    module_function

    def texture(source = nil, **options)
      opts = source.nil? ? options : options.merge(source:)
      Texture.new(**opts)
    end

    def image(source = nil, **)
      texture(source, **)
    end

    def clay(**)
      Clay.new(**)
    end

    def snow(**)
      Snow.new(**)
    end

    def terrazzo(**)
      Terrazzo.new(**)
    end

    def halftone(**)
      Halftone.new(**)
    end

    def felt(**)
      Felt.new(**)
    end

    # Wraps an `Asobi::Art` value (or array of items) in a `Studio::Materials::Node`.
    def apply(art, material, stroke_mode: :separate, time: 0.0, view_box: nil, canvas_size: nil,
              stroke: nil, stroke_width: nil, stroke_dasharray: nil, stroke_linecap: nil,
              stroke_linejoin: nil, stroke_opacity: nil, opacity: nil)
      raise ArgumentError, "Expected Studio::Materials::Base, got #{material.inspect}" unless material.is_a?(Base)

      raw_items = art.is_a?(Array) ? art : [art]
      explicit_stroke = {
        stroke:,
        stroke_width:,
        stroke_dasharray:,
        stroke_linecap:,
        stroke_linejoin:,
        stroke_opacity:
      }.compact

      extracted_opacity = opacity
      items = raw_items.map do |entry|
        base_art, inferred_stroke, inferred_op = extract_art_style(Asobi.art(entry))
        extracted_opacity ||= inferred_op
        merged_stroke = inferred_stroke.merge(explicit_stroke)
        Node::Item.new(art: base_art, stroke_attrs: merged_stroke.freeze)
      end

      Node.new(
        items:,
        material:,
        stroke_mode:,
        step:        material.step_for(time),
        view_box:,
        canvas_size:,
        opacity:     extracted_opacity.nil? ? 1.0 : extracted_opacity
      )
    end

    def fill(art, material, **)
      apply(art, material, **)
    end

    def extract_art_style(node)
      case node
      when Asobi::Styled
        inner_art, inner_stroke, inner_op = extract_art_style(node.art)
        style = node.style
        stroke_map = inner_stroke.dup
        if style[:stroke] && style[:stroke] != "none" && !style[:stroke].is_a?(Hash)
          stroke_map[:stroke] = style[:stroke]
          stroke_map[:stroke_width] = style[:stroke_width] if style[:stroke_width]
        end
        op = style[:opacity] || inner_op
        stripped_style = style.except(:fill, :stroke, :stroke_width, :opacity)
        clean_art = stripped_style.empty? ? inner_art : Asobi::Styled.new(inner_art, stripped_style.freeze)
        [clean_art, stroke_map, op]
      else
        [node, {}, nil]
      end
    end
  end

  Fills = Materials
end

# rubocop:disable Style/OneClassPerFile
module Asobi
  module Art
    # Applies a `Studio::Materials::Base` surface material to this picture.
    def with_material(material, **)
      Studio::Materials.apply(self, material, **)
    end
    alias filled_with with_material
  end
end

# Thin hooks integrating `Studio::Materials::Node` with `Asobi::Drawing`, `Asobi::SVG`, and `Asobi.transform`.
module Studio
  module Materials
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

    module TransformHook
      def transform(node, matrix)
        return node.transformed(matrix) if node.is_a?(Studio::Materials::Node) && node.material.space == :world

        super
      end
    end
  end
end
# rubocop:enable Style/OneClassPerFile

Asobi::Drawing.singleton_class.prepend(Studio::Materials::DrawingHook)
Asobi::SVG.singleton_class.prepend(Studio::Materials::SvgHook)
Asobi.singleton_class.prepend(Studio::Materials::TransformHook)
