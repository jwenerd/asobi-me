# frozen_string_literal: true

module Studio
  module Voxel
    # Composable builder and renderer for unit-voxel grids, variable-size 3D solids
    # (boxes, slabs, pillars, wedges, N-sided prisms), flat decals, billboards, and ASCII pixel-art extrusions.
    class Scene
      UNIT_FACES = [
        { normal: [0.0, 1.0, 0.0],
          corners: [[-0.5, 0.5, -0.5], [0.5, 0.5, -0.5], [0.5, 0.5, 0.5], [-0.5, 0.5, 0.5]] }.freeze,
        { normal: [0.0, -1.0, 0.0],
          corners: [[-0.5, -0.5, 0.5], [0.5, -0.5, 0.5], [0.5, -0.5, -0.5], [-0.5, -0.5, -0.5]] }.freeze,
        { normal: [1.0, 0.0, 0.0],
          corners: [[0.5, -0.5, -0.5], [0.5, 0.5, -0.5], [0.5, 0.5, 0.5], [0.5, -0.5, 0.5]] }.freeze,
        { normal: [-1.0, 0.0, 0.0],
          corners: [[-0.5, -0.5, 0.5], [-0.5, 0.5, 0.5], [-0.5, 0.5, -0.5], [-0.5, -0.5, -0.5]] }.freeze,
        { normal: [0.0, 0.0, 1.0],
          corners: [[-0.5, -0.5, 0.5], [0.5, -0.5, 0.5], [0.5, 0.5, 0.5], [-0.5, 0.5, 0.5]] }.freeze,
        { normal: [0.0, 0.0, -1.0],
          corners: [[0.5, -0.5, -0.5], [-0.5, -0.5, -0.5], [-0.5, 0.5, -0.5], [0.5, 0.5, -0.5]] }.freeze
      ].freeze

      WEDGE_FACINGS = %i[pos_z neg_z pos_x neg_x].freeze
      SORT_MODES = %i[auto grid aabb depth].freeze
      PLANES = %i[xy yz xz].freeze
      EPSILON = 1e-6

      attr_reader :grid, :items, :stroke, :stroke_width, :occlusion_color, :tint_amount, :tint_target

      def initialize(stroke: :self, stroke_width: 0.4, occlusion_color: "#7f99bd",
                     tint_amount: 0.24, tint_target: "#3b3230")
        @stroke = stroke
        @stroke_width = Float(stroke_width)
        @occlusion_color = occlusion_color
        @tint_amount = Float(tint_amount)
        @tint_target = tint_target
        @grid = {}
        @items = []
        @offset_stack = [[0.0, 0.0, 0.0]]
        @next_seq = 0
      end

      def initialize_copy(other)
        super
        @grid = other.grid.dup
        @items = other.items.dup
        @offset_stack = [[0.0, 0.0, 0.0]]
      end

      def with_offset(off_x, off_y, off_z)
        cur_x, cur_y, cur_z = current_offset
        @offset_stack.push([cur_x + Float(off_x), cur_y + Float(off_y), cur_z + Float(off_z)])
        yield self
      ensure
        @offset_stack.pop
      end

      # Returns a new Scene combining `self` and `other_scene` without mutating either.
      def merge(other_scene)
        merged = self.class.new(
          stroke: @stroke,
          stroke_width: @stroke_width,
          occlusion_color: @occlusion_color,
          tint_amount: @tint_amount,
          tint_target: @tint_target
        )
        merged_grid = @grid.merge(other_scene.grid)
        seq = 0
        merged_items = (@items + other_scene.items).map do |entry|
          copied = entry.merge(seq:)
          seq += 1
          copied
        end
        merged.send(:load_state, merged_grid, merged_items, seq)
        merged
      end

      def set(grid_x, grid_y, grid_z, color:, occlusion: nil, occlusion_color: nil,
              stroke: nil, stroke_width: nil, opacity: 1.0, opaque: true, tag: nil)
        coord = [Integer(grid_x), Integer(grid_y), Integer(grid_z)]
        @grid[coord] = {
          palette: Studio::Voxel.normalize_palette(color),
          occlusion: occlusion.nil? ? nil : Float(occlusion),
          occlusion_color: occlusion_color || @occlusion_color,
          stroke:,
          stroke_width: stroke_width.nil? ? nil : Float(stroke_width),
          opacity: Float(opacity),
          opaque: !!opaque,
          tag:
        }
        self
      end
      alias voxel set

      def box(pos_x, pos_y, pos_z, width: 1.0, height: 1.0, depth: 1.0, color:, anchor: :center,
              occlusion: nil, occlusion_color: nil, stroke: nil, stroke_width: nil,
              opacity: 1.0, sort_bias: 0.0, tag: nil)
        box_w = Float(width)
        box_h = Float(height)
        box_d = Float(depth)
        cx, cy, cz = resolve_center(pos_x, pos_y, pos_z, box_h, anchor)
        hw = box_w * 0.5
        hh = box_h * 0.5
        hd = box_d * 0.5
        x0 = cx - hw
        x1 = cx + hw
        y0 = cy - hh
        y1 = cy + hh
        z0 = cz - hd
        z1 = cz + hd

        faces = UNIT_FACES.map do |spec|
          corners = spec[:corners].map { |ux, uy, uz| [cx + ux * box_w, cy + uy * box_h, cz + uz * box_d] }
          { normal: spec[:normal], corners: }
        end

        append_item(
          kind: :solid,
          faces:,
          bounds: [x0, x1, y0, y1, z0, z1],
          center: [cx, cy, cz],
          palette: Studio::Voxel.normalize_palette(color),
          occlusion: occlusion.nil? ? nil : Float(occlusion),
          occlusion_color: occlusion_color || @occlusion_color,
          stroke:,
          stroke_width: stroke_width.nil? ? nil : Float(stroke_width),
          opacity: Float(opacity),
          sort_bias: Float(sort_bias),
          tag:
        )
      end

      def slab(pos_x, pos_y, pos_z, width:, depth:, height: 0.5, anchor: :bottom, **opts)
        box(pos_x, pos_y, pos_z, width:, height:, depth:, anchor:, **opts)
      end

      def pillar(pos_x, pos_y, pos_z, height:, size: 1.0, width: size, depth: size, anchor: :bottom, **opts)
        box(pos_x, pos_y, pos_z, width:, height:, depth:, anchor:, **opts)
      end

      def wedge(pos_x, pos_y, pos_z, width: 1.0, height: 1.0, depth: 1.0, facing: :pos_z, color:, anchor: :bottom,
                occlusion: nil, occlusion_color: nil, stroke: nil, stroke_width: nil,
                opacity: 1.0, sort_bias: 0.0, tag: nil)
        facing_sym = facing.to_sym
        unless WEDGE_FACINGS.include?(facing_sym)
          raise ArgumentError, "Unknown wedge facing #{facing.inspect} (expected #{WEDGE_FACINGS.join(', ')})"
        end

        box_w = Float(width)
        box_h = Float(height)
        box_d = Float(depth)
        cx, cy, cz = resolve_center(pos_x, pos_y, pos_z, box_h, anchor)
        hw = box_w * 0.5
        hh = box_h * 0.5
        hd = box_d * 0.5
        bounds = [cx - hw, cx + hw, cy - hh, cy + hh, cz - hd, cz + hd]
        faces = build_wedge_faces(bounds, box_w, box_h, box_d, facing_sym)

        append_item(
          kind: :solid,
          faces:,
          bounds:,
          center: [cx, cy, cz],
          palette: Studio::Voxel.normalize_palette(color),
          occlusion: occlusion.nil? ? nil : Float(occlusion),
          occlusion_color: occlusion_color || @occlusion_color,
          stroke:,
          stroke_width: stroke_width.nil? ? nil : Float(stroke_width),
          opacity: Float(opacity),
          sort_bias: Float(sort_bias),
          tag:
        )
      end

      def prism(pos_x, pos_y, pos_z, radius:, height:, sides: 8, rotation_deg: 0.0, color:, anchor: :bottom,
                occlusion: nil, occlusion_color: nil, stroke: nil, stroke_width: nil,
                opacity: 1.0, sort_bias: 0.0, tag: nil)
        count = Integer(sides)
        raise ArgumentError, "Prism sides must be >= 3 (got #{count})" if count < 3

        rad = Float(radius)
        box_h = Float(height)
        cx, cy, cz = resolve_center(pos_x, pos_y, pos_z, box_h, anchor)
        y0 = cy - box_h * 0.5
        y1 = cy + box_h * 0.5
        base_deg = Float(rotation_deg)

        ring = Array.new(count) do |idx|
          angle = Studio::Geometry.deg_to_rad(base_deg + (360.0 * idx) / count)
          [cx + Math.cos(angle) * rad, cz + Math.sin(angle) * rad]
        end

        faces = build_prism_faces(ring, y0, y1)
        xs = ring.map(&:first)
        zs = ring.map(&:last)

        append_item(
          kind: :solid,
          faces:,
          bounds: [xs.min, xs.max, y0, y1, zs.min, zs.max],
          center: [cx, cy, cz],
          palette: Studio::Voxel.normalize_palette(color),
          occlusion: occlusion.nil? ? nil : Float(occlusion),
          occlusion_color: occlusion_color || @occlusion_color,
          stroke:,
          stroke_width: stroke_width.nil? ? nil : Float(stroke_width),
          opacity: Float(opacity),
          sort_bias: Float(sort_bias),
          tag:
        )
      end

      def quad(corners, color:, normal: nil, stroke: nil, stroke_width: nil, opacity: 1.0,
               shaded: false, cull: true, sort_bias: 0.0, tag: nil)
        ox, oy, oz = current_offset
        shifted = corners.map { |px, py, pz| [Float(px) + ox, Float(py) + oy, Float(pz) + oz] }
        face_normal = normal ? normalize_triple(normal) : compute_normal(shifted)
        xs = shifted.map(&:first)
        ys = shifted.map { |pt| pt[1] }
        zs = shifted.map(&:last)
        cx = (xs.min + xs.max) * 0.5
        cy = (ys.min + ys.max) * 0.5
        cz = (zs.min + zs.max) * 0.5

        append_item(
          kind: :quad,
          corners: shifted,
          normal: face_normal,
          shaded:,
          cull:,
          bounds: [xs.min, xs.max, ys.min, ys.max, zs.min, zs.max],
          center: [cx, cy, cz],
          palette: Studio::Voxel.normalize_palette(color),
          flat_color: color.is_a?(String) ? color : Studio::Voxel.normalize_palette(color)[:top],
          stroke:,
          stroke_width: stroke_width.nil? ? nil : Float(stroke_width),
          opacity: Float(opacity),
          sort_bias: Float(sort_bias),
          tag:
        )
      end

      def box_decal(pos_x, pos_y, pos_z, width:, height:, depth:, face:,
                    center_u: 0.0, center_v: 0.0, span_u: 0.25, span_v: 0.25,
                    color:, anchor: :center, offset: 0.015, stroke: :none,
                    stroke_width: 0.0, opacity: 1.0, shaded: false, sort_bias: 0.02, tag: nil)
        basis = face_basis(pos_x, pos_y, pos_z, width:, height:, depth:, face:, anchor:, offset:)
        half_u = Float(span_u) * 0.5
        half_v = Float(span_v) * 0.5
        cu = Float(center_u)
        cv = Float(center_v)
        uv_corners = [
          [cu - half_u, cv - half_v],
          [cu + half_u, cv - half_v],
          [cu + half_u, cv + half_v],
          [cu - half_u, cv + half_v]
        ]
        # Basis centers already include current_offset, so temporarily push inverse offset.
        ox, oy, oz = current_offset
        corners_3d = uv_corners.map { |pu, pv| basis_world_point(basis, pu, pv) }
        with_offset(-ox, -oy, -oz) do
          quad(
            corners_3d,
            color:,
            normal: basis[:normal],
            stroke:,
            stroke_width:,
            opacity:,
            shaded:,
            cull: true,
            sort_bias:,
            tag:
          )
        end
      end

      def face_projector(pos_x, pos_y, pos_z, width:, height:, depth:, face:, camera:, anchor: :center, offset: 0.02)
        basis = face_basis(pos_x, pos_y, pos_z, width:, height:, depth:, face:, anchor:, offset:)
        return nil unless camera.facing?(*basis[:normal])

        FaceProjector.new(
          camera:,
          center: basis[:center],
          u_axis: basis[:u_axis],
          v_axis: basis[:v_axis],
          normal: basis[:normal]
        )
      end

      def billboard(pos_x, pos_y, pos_z, art = nil, sort_bias: 0.0, tag: nil, &block)
        ox, oy, oz = current_offset
        bx = Float(pos_x) + ox
        by = Float(pos_y) + oy
        bz = Float(pos_z) + oz
        append_item(
          kind: :billboard,
          art:,
          builder: block,
          bounds: [bx, bx, by, by, bz, bz],
          center: [bx, by, bz],
          sort_bias: Float(sort_bias),
          tag:
        )
      end

      def ground_shadow(pos_x, pos_z, width:, depth:, ground_y: 0.0, color:,
                        opacity: 0.55, spread: 0.0, sort_bias: -50.0, tag: nil)
        cx = Float(pos_x)
        cz = Float(pos_z)
        pad = Float(spread)
        hw = Float(width) * 0.5 + pad
        hd = Float(depth) * 0.5 + pad
        gy = Float(ground_y)
        corners = [
          [cx - hw, gy, cz - hd],
          [cx + hw, gy, cz - hd],
          [cx + hw, gy, cz + hd],
          [cx - hw, gy, cz + hd]
        ]
        quad(
          corners,
          color:,
          normal: [0.0, 1.0, 0.0],
          stroke: :none,
          opacity:,
          shaded: false,
          cull: false,
          sort_bias:,
          tag:
        )
      end

      def pixel_art(rows, origin: [0.0, 0.0, 0.0], plane: :xy, size: 1.0, depth: size, palette:, gap: 0.0, **opts)
        plane_sym = plane.to_sym
        raise ArgumentError, "Unknown pixel_art plane #{plane.inspect}" unless PLANES.include?(plane_sym)
        return self if rows.empty?

        cell = Float(size)
        cell_fill = [cell - Float(gap), 0.02].max
        extrude = Float(depth)
        ox = Float(origin[0])
        oy = Float(origin[1])
        oz = Float(origin[2])
        row_count = rows.length
        col_count = rows.map(&:length).max || 0
        mid_row = (row_count - 1) * 0.5
        mid_col = (col_count - 1) * 0.5

        rows.each_with_index do |line, r_idx|
          line.each_char.with_index do |ch, c_idx|
            next if ch == " " || ch == "."

            color = palette.key?(ch) ? palette[ch] : palette[ch.to_sym]
            next unless color

            place_pixel_cell(plane_sym, ox, oy, oz, c_idx - mid_col, mid_row - r_idx, cell, cell_fill, extrude,
                             color, opts)
          end
        end
        self
      end

      def render(camera, sort: :auto)
        return Asobi.nothing if @grid.empty? && @items.empty?

        sort_sym = sort.to_sym
        raise ArgumentError, "Unknown sort mode #{sort.inspect} (expected #{SORT_MODES.join(', ')})" unless
          SORT_MODES.include?(sort_sym)

        mode = sort_sym == :auto ? (@items.empty? ? :grid : :aabb) : sort_sym
        return render_grid_fast(camera) if mode == :grid && @items.empty?

        renderables = build_renderables(camera)
        return Asobi.nothing if renderables.empty?

        ordered = mode == :aabb ? topo_sort_aabb(renderables, camera) : sort_by_depth(renderables)
        Studio.compose(ordered.map { |rec| rec[:art] })
      end

      private

      def load_state(grid, items, next_seq)
        @grid = grid
        @items = items
        @next_seq = next_seq
      end

      def current_offset
        @offset_stack.last
      end

      def resolve_center(pos_x, pos_y, pos_z, box_h, anchor)
        ox, oy, oz = current_offset
        cx = Float(pos_x) + ox
        cy = Float(pos_y) + oy
        cz = Float(pos_z) + oz
        case anchor.to_sym
        when :center
          [cx, cy, cz]
        when :bottom
          [cx, cy + box_h * 0.5, cz]
        else
          raise ArgumentError, "Unknown anchor #{anchor.inspect} (expected :center or :bottom)"
        end
      end

      def append_item(entry)
        @items << entry.merge(seq: @next_seq)
        @next_seq += 1
        self
      end

      def face_basis(pos_x, pos_y, pos_z, width:, height:, depth:, face:, anchor:, offset:)
        box_w = Float(width)
        box_h = Float(height)
        box_d = Float(depth)
        cx, cy, cz = resolve_center(pos_x, pos_y, pos_z, box_h, anchor)
        hw = box_w * 0.5
        hh = box_h * 0.5
        hd = box_d * 0.5
        off = Float(offset)

        case face.to_sym
        when :front
          { center: [cx, cy, cz + hd + off], u_axis: [box_w, 0.0, 0.0],
            v_axis: [0.0, box_h, 0.0], normal: [0.0, 0.0, 1.0] }
        when :back
          { center: [cx, cy, cz - hd - off], u_axis: [-box_w, 0.0, 0.0],
            v_axis: [0.0, box_h, 0.0], normal: [0.0, 0.0, -1.0] }
        when :right
          { center: [cx + hw + off, cy, cz], u_axis: [0.0, 0.0, -box_d],
            v_axis: [0.0, box_h, 0.0], normal: [1.0, 0.0, 0.0] }
        when :left
          { center: [cx - hw - off, cy, cz], u_axis: [0.0, 0.0, box_d],
            v_axis: [0.0, box_h, 0.0], normal: [-1.0, 0.0, 0.0] }
        when :top
          { center: [cx, cy + hh + off, cz], u_axis: [box_w, 0.0, 0.0],
            v_axis: [0.0, 0.0, -box_d], normal: [0.0, 1.0, 0.0] }
        when :bottom
          { center: [cx, cy - hh - off, cz], u_axis: [box_w, 0.0, 0.0],
            v_axis: [0.0, 0.0, box_d], normal: [0.0, -1.0, 0.0] }
        else
          raise ArgumentError, "Unknown face #{face.inspect} (expected #{FaceProjector::FACE_NAMES.join(', ')})"
        end
      end

      def basis_world_point(basis, pos_u, pos_v)
        center = basis[:center]
        u_axis = basis[:u_axis]
        v_axis = basis[:v_axis]
        [
          center[0] + pos_u * u_axis[0] + pos_v * v_axis[0],
          center[1] + pos_u * u_axis[1] + pos_v * v_axis[1],
          center[2] + pos_u * u_axis[2] + pos_v * v_axis[2]
        ]
      end

      def place_pixel_cell(plane, ox, oy, oz, col_off, row_off, cell, cell_fill, extrude, color, opts)
        case plane
        when :xy
          box(ox + col_off * cell, oy + row_off * cell, oz,
              width: cell_fill, height: cell_fill, depth: extrude, color:, anchor: :center, **opts)
        when :yz
          box(ox, oy + row_off * cell, oz + col_off * cell,
              width: extrude, height: cell_fill, depth: cell_fill, color:, anchor: :center, **opts)
        when :xz
          box(ox + col_off * cell, oy, oz - row_off * cell,
              width: cell_fill, height: extrude, depth: cell_fill, color:, anchor: :center, **opts)
        end
      end

      def build_wedge_faces(bounds, box_w, box_h, box_d, facing)
        x0, x1, y0, y1, z0, z1 = bounds
        case facing
        when :pos_z
          [
            { normal: [0.0, -1.0, 0.0], corners: [[x0, y0, z0], [x1, y0, z0], [x1, y0, z1], [x0, y0, z1]] },
            { normal: [0.0, 0.0, -1.0], corners: [[x1, y0, z0], [x0, y0, z0], [x0, y1, z0], [x1, y1, z0]] },
            { normal: [-1.0, 0.0, 0.0], corners: [[x0, y0, z1], [x0, y0, z0], [x0, y1, z0]] },
            { normal: [1.0, 0.0, 0.0],  corners: [[x1, y0, z0], [x1, y0, z1], [x1, y1, z0]] },
            { normal: normalize_triple([0.0, box_d, box_h]),
              corners: [[x0, y0, z1], [x1, y0, z1], [x1, y1, z0], [x0, y1, z0]] }
          ]
        when :neg_z
          [
            { normal: [0.0, -1.0, 0.0], corners: [[x0, y0, z0], [x1, y0, z0], [x1, y0, z1], [x0, y0, z1]] },
            { normal: [0.0, 0.0, 1.0],  corners: [[x0, y0, z1], [x1, y0, z1], [x1, y1, z1], [x0, y1, z1]] },
            { normal: [-1.0, 0.0, 0.0], corners: [[x0, y0, z0], [x0, y0, z1], [x0, y1, z1]] },
            { normal: [1.0, 0.0, 0.0],  corners: [[x1, y0, z1], [x1, y0, z0], [x1, y1, z1]] },
            { normal: normalize_triple([0.0, box_d, -box_h]),
              corners: [[x1, y0, z0], [x0, y0, z0], [x0, y1, z1], [x1, y1, z1]] }
          ]
        when :pos_x
          [
            { normal: [0.0, -1.0, 0.0], corners: [[x0, y0, z0], [x1, y0, z0], [x1, y0, z1], [x0, y0, z1]] },
            { normal: [-1.0, 0.0, 0.0], corners: [[x0, y0, z0], [x0, y0, z1], [x0, y1, z1], [x0, y1, z0]] },
            { normal: [0.0, 0.0, 1.0],  corners: [[x0, y0, z1], [x1, y0, z1], [x0, y1, z1]] },
            { normal: [0.0, 0.0, -1.0], corners: [[x1, y0, z0], [x0, y0, z0], [x0, y1, z0]] },
            { normal: normalize_triple([box_h, box_w, 0.0]),
              corners: [[x1, y0, z1], [x1, y0, z0], [x0, y1, z0], [x0, y1, z1]] }
          ]
        when :neg_x
          [
            { normal: [0.0, -1.0, 0.0], corners: [[x0, y0, z0], [x1, y0, z0], [x1, y0, z1], [x0, y0, z1]] },
            { normal: [1.0, 0.0, 0.0],  corners: [[x1, y0, z1], [x1, y0, z0], [x1, y1, z0], [x1, y1, z1]] },
            { normal: [0.0, 0.0, 1.0],  corners: [[x0, y0, z1], [x1, y0, z1], [x1, y1, z1]] },
            { normal: [0.0, 0.0, -1.0], corners: [[x1, y0, z0], [x0, y0, z0], [x1, y1, z0]] },
            { normal: normalize_triple([-box_h, box_w, 0.0]),
              corners: [[x0, y0, z0], [x0, y0, z1], [x1, y1, z1], [x1, y1, z0]] }
          ]
        end
      end

      def build_prism_faces(ring, y0, y1)
        count = ring.length
        top_corners = ring.map { |px, pz| [px, y1, pz] }
        bottom_corners = ring.reverse.map { |px, pz| [px, y0, pz] }
        faces = [
          { normal: [0.0, 1.0, 0.0], corners: top_corners },
          { normal: [0.0, -1.0, 0.0], corners: bottom_corners }
        ]

        count.times do |idx|
          pt0 = ring[idx]
          pt1 = ring[(idx + 1) % count]
          edge_x = pt1[0] - pt0[0]
          edge_z = pt1[1] - pt0[1]
          # For CW ring in XZ looking down (x = cos, z = sin), outward normal is [edge_z, 0, -edge_x]
          normal = normalize_triple([edge_z, 0.0, -edge_x])
          faces << {
            normal:,
            corners: [[pt0[0], y0, pt0[1]], [pt1[0], y0, pt1[1]], [pt1[0], y1, pt1[1]], [pt0[0], y1, pt0[1]]]
          }
        end

        faces
      end

      def render_grid_fast(camera)
        coords = @grid.keys
        xs = coords.map(&:first).minmax
        ys = coords.map { |pt| pt[1] }.minmax
        zs = coords.map(&:last).minmax

        x_order = camera.cam_x >= 0.0 ? (xs[0]..xs[1]).to_a : (xs[0]..xs[1]).to_a.reverse
        z_order = camera.cam_z >= 0.0 ? (zs[0]..zs[1]).to_a : (zs[0]..zs[1]).to_a.reverse
        y_order = camera.cam_y >= 0.0 ? (ys[0]..ys[1]).to_a : (ys[0]..ys[1]).to_a.reverse

        shapes = []
        x_order.each do |gx|
          z_order.each do |gz|
            y_order.each do |gy|
              entry = @grid[[gx, gy, gz]]
              next unless entry

              art = render_grid_voxel(gx, gy, gz, entry, camera)
              shapes << art if art
            end
          end
        end

        Studio.compose(shapes)
      end

      def render_grid_voxel(gx, gy, gz, entry, camera)
        face_arts = []
        UNIT_FACES.each do |spec|
          nx, ny, nz = spec[:normal]
          neighbor = @grid[[gx + nx.round, gy + ny.round, gz + nz.round]]
          next if neighbor && neighbor[:opaque]
          next unless camera.facing?(nx, ny, nz)

          pts = spec[:corners].map { |ux, uy, uz| camera.project(gx + ux, gy + uy, gz + uz) }
          face_arts << build_face_art(pts, entry, nx, ny, nz, camera)
        end
        return nil if face_arts.empty?

        Studio.compose(face_arts)
      end

      def build_renderables(camera)
        records = []
        seq_base = @items.length

        @grid.each_with_index do |((gx, gy, gz), entry), idx|
          art = render_grid_voxel(gx, gy, gz, entry, camera)
          next unless art

          records << make_record(
            art:,
            bounds: [gx - 0.5, gx + 0.5, gy - 0.5, gy + 0.5, gz - 0.5, gz + 0.5],
            center: [Float(gx), Float(gy), Float(gz)],
            sort_bias: 0.0,
            seq: seq_base + idx,
            camera:
          )
        end

        @items.each do |item|
          art = render_item(item, camera)
          next unless art

          records << make_record(
            art:,
            bounds: item[:bounds],
            center: item[:center],
            sort_bias: item[:sort_bias],
            seq: item[:seq],
            camera:
          )
        end

        records
      end

      def render_item(item, camera)
        case item[:kind]
        when :solid
          render_solid_item(item, camera)
        when :quad
          render_quad_item(item, camera)
        when :billboard
          art = if item[:builder]
                  sx, sy = camera.project(*item[:center])
                  item[:builder].call(sx, sy)
                else
                  item[:art]
                end
          art.nil? || art == Asobi.nothing ? nil : art
        end
      end

      def render_solid_item(item, camera)
        face_arts = []
        item[:faces].each do |face|
          nx, ny, nz = face[:normal]
          next unless camera.facing?(nx, ny, nz)

          pts = face[:corners].map { |pt| camera.project(*pt) }
          face_arts << build_face_art(pts, item, nx, ny, nz, camera)
        end
        return nil if face_arts.empty?

        Studio.compose(face_arts)
      end

      def render_quad_item(item, camera)
        nx, ny, nz = item[:normal]
        return nil if item[:cull] && !camera.facing?(nx, ny, nz)

        pts = item[:corners].map { |pt| camera.project(*pt) }
        fill = item[:shaded] ? camera.shade_color(item[:palette], nx, ny, nz) : item[:flat_color]
        poly = Studio::Geometry.world_path(pts, smooth: false, closed: true)
        style_face(
          poly,
          fill:,
          stroke: item[:stroke],
          stroke_width: item[:stroke_width],
          opacity: item[:opacity],
          palette: item[:shaded] ? item[:palette] : nil
        )
      end

      def build_face_art(pts, entry, nx, ny, nz, camera)
        fill = camera.shade_color(entry[:palette], nx, ny, nz)
        if ny > 0.99 && entry[:occlusion]
          fill = Studio::Color.lerp(fill, entry[:occlusion_color], entry[:occlusion], space: :oklab)
        end
        poly = Studio::Geometry.world_path(pts, smooth: false, closed: true)
        style_face(
          poly,
          fill:,
          stroke: entry[:stroke],
          stroke_width: entry[:stroke_width],
          opacity: entry[:opacity],
          palette: entry[:palette]
        )
      end

      def style_face(poly, fill:, stroke:, stroke_width:, opacity:, palette: nil)
        raw_stroke = stroke.nil? ? @stroke : stroke
        stroke_color = case raw_stroke
                       when :self then fill
                       when :tinted
                         base_shade = palette ? palette[:shade] : fill
                         Studio::Color.shade(base_shade, @tint_amount, target: @tint_target)
                       when :none, false, nil then nil
                       else raw_stroke
                       end
        eff_width = stroke_width.nil? ? @stroke_width : stroke_width

        art = if stroke_color && eff_width.positive?
                poly.colored(fill).stroke(stroke_color, width: eff_width)
              else
                poly.colored(fill)
              end
        opacity < 0.999 ? art.opacity(opacity) : art
      end

      def make_record(art:, bounds:, center:, sort_bias:, seq:, camera:)
        box = art.bounds
        {
          art:,
          bounds:,
          screen: [box.x0, box.x1, box.y0, box.y1],
          depth_key: camera.depth(*center) + sort_bias,
          seq:
        }
      end

      def sort_by_depth(records)
        records.sort_by { |rec| [rec[:depth_key], rec[:seq]] }
      end

      def topo_sort_aabb(records, camera)
        count = records.length
        return records if count <= 1

        edges = Array.new(count) { [] }
        in_degree = Array.new(count, 0)

        (0...(count - 1)).each do |idx_a|
          rec_a = records[idx_a]
          scr_a = rec_a[:screen]
          bnd_a = rec_a[:bounds]

          ((idx_a + 1)...count).each do |idx_b|
            rec_b = records[idx_b]
            next unless screen_overlap?(scr_a, rec_b[:screen])

            bnd_b = rec_b[:bounds]
            a_behind = strictly_behind?(bnd_a, bnd_b, camera)
            b_behind = strictly_behind?(bnd_b, bnd_a, camera)

            if a_behind && !b_behind
              edges[idx_a] << idx_b
              in_degree[idx_b] += 1
            elsif b_behind && !a_behind
              edges[idx_b] << idx_a
              in_degree[idx_a] += 1
            end
          end
        end

        kahn_order(records, edges, in_degree)
      end

      def screen_overlap?(scr_a, scr_b)
        scr_a[0] < scr_b[1] - EPSILON &&
          scr_b[0] < scr_a[1] - EPSILON &&
          scr_a[2] < scr_b[3] - EPSILON &&
          scr_b[2] < scr_a[3] - EPSILON
      end

      def strictly_behind?(bnd_a, bnd_b, camera)
        axis_behind?(bnd_a[0], bnd_a[1], bnd_b[0], bnd_b[1], camera.cam_x) ||
          axis_behind?(bnd_a[2], bnd_a[3], bnd_b[2], bnd_b[3], camera.cam_y) ||
          axis_behind?(bnd_a[4], bnd_a[5], bnd_b[4], bnd_b[5], camera.cam_z)
      end

      def axis_behind?(a_min, a_max, b_min, b_max, cam_comp)
        if cam_comp > EPSILON
          a_max <= b_min + EPSILON
        elsif cam_comp < -EPSILON
          a_min >= b_max - EPSILON
        else
          false
        end
      end

      def kahn_order(records, edges, in_degree)
        remaining = Array.new(records.length, true)
        ordered = []

        records.length.times do
          best_idx = nil
          best_key = nil

          records.each_with_index do |rec, idx|
            next unless remaining[idx] && in_degree[idx].zero?

            key = [rec[:depth_key], rec[:seq]]
            if best_idx.nil? || (key <=> best_key).negative?
              best_idx = idx
              best_key = key
            end
          end

          # Deterministic cycle breaker for intentionally intersecting boxes.
          if best_idx.nil?
            records.each_with_index do |rec, idx|
              next unless remaining[idx]

              key = [in_degree[idx], rec[:depth_key], rec[:seq]]
              if best_idx.nil? || (key <=> best_key).negative?
                best_idx = idx
                best_key = key
              end
            end
          end

          remaining[best_idx] = false
          ordered << records[best_idx]
          edges[best_idx].each { |target| in_degree[target] -= 1 if remaining[target] }
        end

        ordered
      end

      def compute_normal(corners)
        pt0, pt1, pt2 = corners
        e1x = pt1[0] - pt0[0]
        e1y = pt1[1] - pt0[1]
        e1z = pt1[2] - pt0[2]
        e2x = pt2[0] - pt0[0]
        e2y = pt2[1] - pt0[1]
        e2z = pt2[2] - pt0[2]
        normalize_triple([
          e1y * e2z - e1z * e2y,
          e1z * e2x - e1x * e2z,
          e1x * e2y - e1y * e2x
        ])
      end

      def normalize_triple(vec)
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
