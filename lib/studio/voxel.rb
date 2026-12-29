# frozen_string_literal: true

require "studio/voxel/camera"
require "studio/voxel/face_projector"
require "studio/voxel/scene"

module Studio
  # Pure-Ruby 3D orthographic/perspective voxel and variable-size solid engine.
  # Supports unit integer grids (6-neighbor occlusion culling + O(N) 3-axis sort),
  # variable-size boxes/slabs/pillars/wedges/prisms (exact pairwise AABB topological sort),
  # flat decals, skewed 3D face projection, billboards, ground shadows, and ASCII pixel-art extrusion.
  module Voxel
    module_function

    def camera(pitch: 24.0, yaw: 35.0, scale: 14.0, origin: [0.0, 0.0],
               perspective: nil, light: [-0.55, 0.50, 0.835])
      Camera.new(pitch:, yaw:, scale:, origin:, perspective:, light:)
    end

    def tones(hex, top_tint: 0.16, lit_tint: 0.0, shade_amount: 0.34, shade_target: "#1b2436")
      base = hex.to_s
      {
        top: top_tint.positive? ? Studio::Color.tint(base, top_tint) : base,
        lit: lit_tint.positive? ? Studio::Color.tint(base, lit_tint) : base,
        shade: Studio::Color.shade(base, shade_amount, target: shade_target)
      }.freeze
    end

    # Accepts `{ top:, lit:, shade: }`, a 5-key `Studio::Color.ramp` hash, or a bare `#hex` string.
    def normalize_palette(color)
      if color.is_a?(Hash)
        return color if color.key?(:top) && color.key?(:lit) && color.key?(:shade)

        if color.key?(:base) && color.key?(:shade) && color.key?(:rim)
          return {
            top: color[:rim],
            lit: color[:base],
            shade: color[:shade],
            bottom: color[:deep] || color[:shade]
          }.freeze
        end

        raise ArgumentError, "Invalid voxel palette hash keys: #{color.keys.inspect}"
      end

      return tones(color) if color.is_a?(String)

      raise ArgumentError, "Voxel color must be a hex String or palette Hash (got #{color.class})"
    end

    def scene(stroke: :self, stroke_width: 0.4, occlusion_color: "#7f99bd",
              tint_amount: 0.24, tint_target: "#3b3230")
      instance = Scene.new(stroke:, stroke_width:, occlusion_color:, tint_amount:, tint_target:)
      yield(instance) if block_given?
      instance
    end
  end
end
