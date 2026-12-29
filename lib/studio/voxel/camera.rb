# frozen_string_literal: true

module Studio
  module Voxel
    # Immutable 3D orthographic (or mild-perspective) camera with OKLab directional shading.
    class Camera
      attr_reader :pitch, :yaw, :scale, :origin, :perspective, :light,
                  :sin_p, :cos_p, :sin_y, :cos_y, :cam_x, :cam_y, :cam_z

      def initialize(pitch: 24.0, yaw: 35.0, scale: 14.0, origin: [0.0, 0.0],
                     perspective: nil, light: [-0.55, 0.50, 0.835])
        scale_val = Float(scale)
        raise ArgumentError, "Camera scale must be positive (got #{scale.inspect})" unless scale_val.positive?

        unless origin.is_a?(Array) && origin.size == 2
          raise ArgumentError, "Camera origin must be a 2-element [x, y] Array"
        end

        persp_val = perspective.nil? ? nil : Float(perspective)
        if !persp_val.nil? && !persp_val.positive?
          raise ArgumentError, "Camera perspective must be positive or nil (got #{perspective.inspect})"
        end

        @pitch = Float(pitch)
        @yaw = Float(yaw)
        @scale = scale_val
        @origin = [Float(origin[0]), Float(origin[1])].freeze
        @perspective = persp_val

        pitch_rad = Studio::Geometry.deg_to_rad(@pitch)
        yaw_rad = Studio::Geometry.deg_to_rad(@yaw)
        @sin_p = Math.sin(pitch_rad)
        @cos_p = Math.cos(pitch_rad)
        @sin_y = Math.sin(yaw_rad)
        @cos_y = Math.cos(yaw_rad)

        # Model-space direction pointing from origin toward the camera.
        @cam_x = @cos_p * @sin_y
        @cam_y = @sin_p
        @cam_z = @cos_p * @cos_y

        raw_lx, raw_ly, raw_lz = normalize_vec3(light)
        @light = [raw_lx, raw_ly, raw_lz].freeze
        @light_x = raw_lx
        @light_y = raw_ly
        @light_z = raw_lz
        freeze
      end

      def project_with_depth(pos_x, pos_y, pos_z)
        fx = Float(pos_x)
        fy = Float(pos_y)
        fz = Float(pos_z)

        rot_x = fx * @cos_y - fz * @sin_y
        rot_z = fx * @sin_y + fz * @cos_y
        cam_depth = fy * @sin_p + rot_z * @cos_p
        factor = @perspective ? (@perspective / [@perspective - cam_depth, 0.5].max) : 1.0

        [
          @origin[0] + rot_x * @scale * factor,
          @origin[1] + (-fy * @cos_p + rot_z * @sin_p) * @scale * factor,
          cam_depth
        ]
      end

      def project(pos_x, pos_y, pos_z)
        screen_x, screen_y, = project_with_depth(pos_x, pos_y, pos_z)
        [screen_x, screen_y]
      end

      def depth(pos_x, pos_y, pos_z)
        _, _, cam_depth = project_with_depth(pos_x, pos_y, pos_z)
        cam_depth
      end

      def facing?(norm_x, norm_y, norm_z)
        (Float(norm_x) * @cam_x + Float(norm_y) * @cam_y + Float(norm_z) * @cam_z) > 1e-4
      end

      def shade_color(palette, norm_x, norm_y, norm_z)
        pal = Studio::Voxel.normalize_palette(palette)
        fnx = Float(norm_x)
        fny = Float(norm_y)
        fnz = Float(norm_z)

        return pal[:top] if fny > 0.99
        return pal[:bottom] || pal[:shade] if fny < -0.99

        rot_nx = fnx * @cos_y - fnz * @sin_y
        rot_nz = fnx * @sin_y + fnz * @cos_y
        dot = rot_nx * @light_x + fny * @light_y + rot_nz * @light_z
        ratio = ((dot + 1.0) * 0.5).clamp(0.0, 1.0)
        base = Studio::Color.lerp(pal[:shade], pal[:lit], ratio, space: :oklab)

        return base unless fny > 0.05

        lift = (fny * 0.55).clamp(0.0, 0.75)
        Studio::Color.lerp(base, pal[:top], lift, space: :oklab)
      end

      def ground_quad(pos_x, pos_z, width:, depth:, ground_y: 0.0)
        cx = Float(pos_x)
        cz = Float(pos_z)
        hw = Float(width) * 0.5
        hd = Float(depth) * 0.5
        gy = Float(ground_y)

        [
          project(cx - hw, gy, cz - hd),
          project(cx + hw, gy, cz - hd),
          project(cx + hw, gy, cz + hd),
          project(cx - hw, gy, cz + hd)
        ]
      end

      private

      def normalize_vec3(vec)
        raise ArgumentError, "Light vector must be a 3-element Array" unless vec.is_a?(Array) && vec.size == 3

        vx = Float(vec[0])
        vy = Float(vec[1])
        vz = Float(vec[2])
        len = Math.sqrt(vx * vx + vy * vy + vz * vz)
        return [0.0, 1.0, 0.0] if len < 1e-9

        [vx / len, vy / len, vz / len]
      end
    end
  end
end
