# frozen_string_literal: true

module Studio
  module Materials
    # Immutable `Asobi::Art` node wrapping one or more shapes rendered with a `Studio::Materials::Base`.
    class Node
      include Asobi::Art
      include Asobi::Node

      Item = Data.define(:art, :stroke_attrs)

      attr_reader :items, :material, :stroke_mode, :step, :view_box, :canvas_size, :opacity

      def initialize(items:, material:, stroke_mode: :separate, step: 0, view_box: nil, canvas_size: nil, opacity: 1.0)
        @items = items.map do |entry|
          if entry.is_a?(Item)
            entry
          else
            Item.new(art: Asobi.art(entry.fetch(:art)), stroke_attrs: (entry[:stroke_attrs] || {}).freeze)
          end
        end.freeze
        @material = material
        @stroke_mode = stroke_mode.to_sym
        @step = Integer(step)
        @view_box = view_box&.map { |v| Float(v) }&.freeze
        @canvas_size = canvas_size&.map { |v| Float(v) }&.freeze
        @opacity = Float(opacity)
        freeze
      end

      def box(affine)
        Asobi::Box.union(@items.map { |item| item.art.box(affine) })
      end

      # Applies an affine transform inside this node (used for `:world`-space materials).
      def transformed(matrix)
        return self if matrix.identity?

        shifted = @items.map do |item|
          Item.new(art: Asobi.transform(item.art, matrix), stroke_attrs: item.stroke_attrs)
        end
        self.class.new(
          items:       shifted,
          material:    @material,
          stroke_mode: @stroke_mode,
          step:        @step,
          view_box:    @view_box,
          canvas_size: @canvas_size,
          opacity:     @opacity
        )
      end

      def to_svg_fragment
        SvgComposer.compose_node(self)
      end

      def ==(other)
        other.instance_of?(self.class) &&
          @items == other.items &&
          @material == other.material &&
          @stroke_mode == other.stroke_mode &&
          @step == other.step &&
          @view_box == other.view_box &&
          @canvas_size == other.canvas_size &&
          @opacity == other.opacity
      end
      alias eql? ==

      def hash
        [self.class, @items, @material, @stroke_mode, @step, @view_box, @canvas_size, @opacity].hash
      end
    end
  end
end
