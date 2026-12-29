# frozen_string_literal: true

module Studio
  module Voxel
    # Projects face-local `(u, v)` coordinates (`[-0.5, 0.5]`, `+u` right, `+v` up)
    # onto an angled 3D box face so 2D paths and character features lie genuinely flat in 3D space.
    class FaceProjector
      FACE_NAMES = %i[front back right left top bottom].freeze

      attr_reader :camera, :center, :u_axis, :v_axis, :normal

      def initialize(camera:, center:, u_axis:, v_axis:, normal:)
        @camera = camera
        @center = center.map { |coord| Float(coord) }.freeze
        @u_axis = u_axis.map { |coord| Float(coord) }.freeze
        @v_axis = v_axis.map { |coord| Float(coord) }.freeze
        @normal = normal.map { |coord| Float(coord) }.freeze
        freeze
      end

      def world_point(pos_u, pos_v)
        fu = Float(pos_u)
        fv = Float(pos_v)
        [
          @center[0] + fu * @u_axis[0] + fv * @v_axis[0],
          @center[1] + fu * @u_axis[1] + fv * @v_axis[1],
          @center[2] + fu * @u_axis[2] + fv * @v_axis[2]
        ]
      end

      def point(pos_u, pos_v)
        @camera.project(*world_point(pos_u, pos_v))
      end

      def points(uv_points)
        uv_points.map { |pos_u, pos_v| point(pos_u, pos_v) }
      end

      def polygon(uv_points, smooth: false, closed: true)
        Studio::Geometry.world_path(points(uv_points), smooth:, closed:)
      end
    end
  end
end
