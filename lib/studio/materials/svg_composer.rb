# frozen_string_literal: true

require "cgi"
require "digest"
require "strscan"

module Studio
  module Materials
    # Hybrid SVG `<defs>` + `<clipPath>` composer for per-shape and compound-group materials.
    class SvgComposer
      STROKE_KEYS = %i[
        stroke
        stroke_width
        stroke_dasharray
        stroke_linecap
        stroke_linejoin
        stroke_opacity
      ].freeze

      STROKE_ATTR_NAMES = {
        stroke:           "stroke",
        stroke_width:     "stroke-width",
        stroke_dasharray: "stroke-dasharray",
        stroke_linecap:   "stroke-linecap",
        stroke_linejoin:  "stroke-linejoin",
        stroke_opacity:   "stroke-opacity"
      }.freeze

      LETTERS = { move: "M", line: "L", cubic: "C", close: "Z" }.freeze
      DEFS_RE = %r{<defs>(.*?)</defs>}m
      SVG_OPEN_RE = %r{\A(\s*<svg\b[^>]*>)(.*)(</svg>\s*)\z}m
      LEADING_BG_RECT_RE = %r{\A<rect\s+x="[^"]+"\s+y="[^"]+"\s+width="[^"]+"\s+height="[^"]+"\s+fill="[^"]+"\s*/>}
      MAT_IMAGE_RE = %r{<image\b[^>]*\bid="(mat-img-[^"]+)"[^>]*/>}

      attr_reader :width, :height, :view_box, :time, :defs_by_id

      def initialize(width: 360.0, height: 360.0, view_box: nil, time: 0.0)
        @width = Float(width)
        @height = Float(height)
        @view_box = (view_box || [0.0, 0.0, @width, @height]).map { |v| Float(v) }.freeze
        @time = Float(time)
        @defs_by_id = {}
        @clip_seq = 0
      end

      def canvas_size
        [@view_box[2], @view_box[3]]
      end

      def register_def(id, markup)
        return if markup.nil? || markup.empty?

        @defs_by_id[id] ||= markup
      end

      def defs_markup
        return "" if @defs_by_id.empty?

        "<defs>#{@defs_by_id.values.join}</defs>"
      end

      # Imperative single-shape composition returning an SVG fragment (with defs registered).
      def render_shape(shape_or_art, material:, stroke_mode: :separate, stroke_attrs: nil, time: @time, opacity: 1.0)
        item = normalize_shape_item(shape_or_art, extra_stroke: stroke_attrs)
        compose_items([item], material:, stroke_mode:, time:, opacity:, register_into: self)
      end

      # Imperative compound-group composition returning an SVG fragment (with defs registered).
      def render_group(shapes, material:, stroke_mode: :separate, group_stroke_attrs: nil, time: @time, opacity: 1.0)
        items = Array(shapes).map { |entry| normalize_shape_item(entry, extra_stroke: group_stroke_attrs) }
        compose_items(items, material:, stroke_mode:, time:, opacity:, register_into: self)
      end

      # Renders a `Studio::Materials::Node` as a self-contained SVG fragment (with inline `<defs>`
      # that `Asobi::SVG.fragment` / `hoist_defs` deduplicate and hoist to the document root).
      def self.compose_node(node)
        vb = node.view_box || default_view_box_for(node)
        cs = node.canvas_size || [vb[2], vb[3]]
        composer = new(width: cs[0], height: cs[1], view_box: vb, time: 0.0)
        body = composer.send(
          :compose_items_with_step,
          node.items,
          material:      node.material,
          stroke_mode:   node.stroke_mode,
          step:          node.step,
          opacity:       node.opacity,
          register_into: composer
        )
        "#{composer.defs_markup}#{body}"
      end

      def self.default_view_box_for(node)
        box = node.box(Asobi::IDENTITY)
        return [0.0, 0.0, 360.0, 360.0] unless box

        pad = 24.0
        [box.x0 - pad, box.y0 - pad, box.width + pad * 2.0, box.height + pad * 2.0]
      end

      # Extracts all `<defs>...</defs>` blocks from a full `<svg>` or SVG fragment,
      # deduplicates top-level definitions by `id`, and emits one clean `<defs>` at the top.
      def self.hoist_defs(svg)
        return svg unless svg.include?("<defs>")

        if (match = SVG_OPEN_RE.match(svg))
          open_tag = match[1]
          inner = match[2]
          close_tag = match[3]

          bg_prefix = +""
          if (bg = LEADING_BG_RECT_RE.match(inner))
            bg_prefix << bg[0]
            inner = inner[bg[0].length..]
          end

          hoisted = hoist_fragment_defs(inner)
          "#{open_tag}#{bg_prefix}#{hoisted}#{close_tag}"
        else
          hoist_fragment_defs(svg)
        end
      end

      def self.hoist_fragment_defs(fragment)
        if fragment.start_with?("<defs>") && !fragment.index("<defs>", 6)
          close_idx = fragment.index("</defs>")
          if close_idx
            ids = fragment[6...close_idx].scan(/\bid="([^"]+)"/).flatten
            return fragment if ids.size == ids.uniq.size
          end
        end

        raw_defs = []
        stripped = fragment.gsub(DEFS_RE) do
          raw_defs << Regexp.last_match(1)
          ""
        end
        return fragment if raw_defs.empty?

        deduped = deduplicate_defs_elements(raw_defs.join)
        return stripped if deduped.empty?

        "<defs>#{deduped}</defs>#{stripped}"
      end

      def self.extract_shared_media_defs(reel)
        return [reel, ""] unless reel.is_a?(Hash) && reel["asobi"] != "canvas"

        shared = {}
        strip_images = lambda do |frag|
          return frag unless frag.is_a?(String) && frag.include?("mat-img-")

          frag.gsub(MAT_IMAGE_RE) do |tag|
            shared[Regexp.last_match(1)] ||= tag
            ""
          end
        end

        out = reel.dup
        out["frames"] = reel["frames"].map(&strip_images) if reel["frames"].is_a?(Array)
        if reel["parts"].is_a?(Hash)
          out["parts"] = reel["parts"].transform_values do |part|
            if part.is_a?(Hash) && part["frames"].is_a?(Array)
              part.merge("frames" => part["frames"].map(&strip_images))
            else
              part
            end
          end
        end
        [out, shared.values.join]
      end

      def self.extract_shared_media_from_segments(segments)
        return [segments, ""] unless segments.is_a?(Array)

        shared = {}
        hoisted = segments.map do |seg|
          frames = seg["frames"]
          next seg unless frames.is_a?(Array)

          new_frames = frames.map do |frame|
            svg = frame["svg"]
            next frame unless svg.is_a?(String) && svg.include?("mat-img-")

            clean_svg = svg.gsub(MAT_IMAGE_RE) do |tag|
              shared[Regexp.last_match(1)] ||= tag
              ""
            end
            frame.merge("svg" => clean_svg)
          end
          seg.merge("frames" => new_frames)
        end
        [hoisted, shared.values.join]
      end

      def self.inject_shared_media_defs(html, shared_defs)
        return html if shared_defs.nil? || shared_defs.empty?

        vault = [
          '<svg aria-hidden="true" width="0" height="0" ',
          %(style="position:absolute;overflow:hidden"><defs>#{shared_defs}</defs></svg>)
        ].join
        html.sub("<body>", "<body>\n#{vault}")
      end

      def self.deduplicate_defs_elements(xml)
        seen = {}
        anonymous = []
        split_top_level_elements(xml).each do |element|
          if (id_match = /\A<[A-Za-z_:][\w:.-]*\b[^>]*\bid="([^"]+)"/.match(element))
            seen[id_match[1]] ||= element
          else
            anonymous << element unless anonymous.include?(element)
          end
        end
        (seen.values + anonymous).join
      end

      def self.split_top_level_elements(xml)
        elements = []
        scanner = StringScanner.new(xml)
        until scanner.eos?
          scanner.skip(/\s+/)
          break if scanner.eos?

          start_pos = scanner.pos
          unless scanner.scan(/<([A-Za-z_:][\w:.-]*)/)
            scanner.getch
            next
          end

          # Consume opening tag up to unquoted `>`
          unless tag_end?(scanner)
            elements << xml[start_pos..]
            break
          end

          if scanner.string[scanner.pos - 2, 2] == "/>"
            elements << xml[start_pos...scanner.pos]
            next
          end

          depth = 1
          while depth.positive? && !scanner.eos?
            break unless scanner.scan_until(/</)

            if scanner.scan(%r{/[A-Za-z_:][\w:.-]*\s*>})
              depth -= 1
            elsif scanner.scan(/[A-Za-z_:][\w:.-]*/)
              tag_end?(scanner)
              depth += 1 unless scanner.string[scanner.pos - 2, 2] == "/>"
            else
              scanner.getch
            end
          end

          elements << xml[start_pos...scanner.pos]
        end
        elements
      end

      def self.tag_end?(scanner)
        !scanner.skip(/(?:[^>"']|"[^"]*"|'[^']*')*>/).nil?
      end

      # Computes `[x, y, width, height]` for an `Asobi::Art`, raw shape Hash, or Array of items.
      def self.bbox_for(subject)
        case subject
        when Array
          boxes = subject.filter_map { |s| box_for_single(s) }
          merged = Asobi::Box.union(boxes)
          merged ? merged.to_a : [0.0, 0.0, 0.0, 0.0]
        else
          box = box_for_single(subject)
          box ? box.to_a : [0.0, 0.0, 0.0, 0.0]
        end
      end

      def self.box_for_single(subject)
        case subject
        when Node::Item then subject.art.box(Asobi::IDENTITY)
        when Asobi::Node then subject.box(Asobi::IDENTITY)
        when Hash
          art = shape_hash_to_art(subject)
          art.box(Asobi::IDENTITY)
        end
      end

      def self.shape_hash_to_art(spec)
        type = spec.fetch(:type).to_sym
        case type
        when :circle
          r = Float(spec.fetch(:r))
          cx = Float(spec.fetch(:cx, 0.0))
          cy = Float(spec.fetch(:cy, 0.0))
          Asobi.circle(r).move(right: cx, down: cy)
        when :ellipse
          rx = Float(spec.fetch(:rx))
          ry = Float(spec.fetch(:ry))
          cx = Float(spec.fetch(:cx, 0.0))
          cy = Float(spec.fetch(:cy, 0.0))
          Asobi.ellipse(rx, ry).move(right: cx, down: cy)
        when :rect
          w = Float(spec.fetch(:width))
          h = Float(spec.fetch(:height))
          rx = Float(spec.fetch(:rx, 0.0))
          ry = Float(spec.fetch(:ry, rx))
          x = spec.key?(:x) ? Float(spec[:x]) + w * 0.5 : Float(spec.fetch(:cx, 0.0))
          y = spec.key?(:y) ? Float(spec[:y]) + h * 0.5 : Float(spec.fetch(:cy, 0.0))
          base = rx.positive? || ry.positive? ? rounded_rect_art(w, h, rx, ry) : Asobi.rect(w, h)
          base.move(right: x, down: y)
        when :polygon
          pts = spec.fetch(:points).map { |px, py| [Float(px), Float(py)] }
          Studio::Geometry.world_path(pts, smooth: false, closed: true)
        when :path
          if spec[:d]
            path_art_from_d(spec[:d])
          else
            pts = spec.fetch(:points).map { |px, py| [Float(px), Float(py)] }
            Studio::Geometry.world_path(
              pts,
              smooth: spec.fetch(:smooth, false),
              closed: spec.fetch(:closed, false)
            )
          end
        else
          raise ArgumentError, "Unsupported shape type: #{type.inspect}"
        end
      end

      # rubocop:disable Naming/MethodParameterName
      def self.rounded_rect_art(width, height, rx, ry)
        # rubocop:enable Naming/MethodParameterName
        rx = [rx, width * 0.5].min
        ry = [ry, height * 0.5].min
        return Asobi.rect(width, height) if rx <= 1e-4 && ry <= 1e-4

        hw = width * 0.5
        hh = height * 0.5
        k = 0.5522847498307936
        kx = rx * k
        ky = ry * k

        commands = [
          [:move, -hw + rx, -hh],
          [:line, hw - rx, -hh],
          [:cubic, hw - rx + kx, -hh, hw, -hh + ry - ky, hw, -hh + ry],
          [:line, hw, hh - ry],
          [:cubic, hw, hh - ry + ky, hw - rx + kx, hh, hw - rx, hh],
          [:line, -hw + rx, hh],
          [:cubic, -hw + rx - kx, hh, -hw, hh - ry + ky, -hw, hh - ry],
          [:line, -hw, -hh + ry],
          [:cubic, -hw, -hh + ry - ky, -hw + rx - kx, -hh, -hw + rx, -hh],
          [:close]
        ]
        Asobi::Path.new(commands:, fill_rule: :nonzero)
      end

      # Parses basic SVG `d` path strings (`M/m`, `L/l`, `H/h`, `V/v`, `C/c`, `Q/q`, `Z/z`) into `Asobi::Path`.
      def self.path_art_from_d(d_string)
        tokens = d_string.to_s.scan(/[MmLlHhVvCcQqZz]|[-+]?(?:\d*\.\d+|\d+)(?:[eE][-+]?\d+)?/)
        commands = []
        idx = 0
        cmd = nil
        cur_x = 0.0
        cur_y = 0.0
        start_x = 0.0
        start_y = 0.0

        next_num = lambda do
          val = Float(tokens[idx])
          idx += 1
          val
        end

        while idx < tokens.size
          if tokens[idx].match?(/\A[A-Za-z]\z/)
            cmd = tokens[idx]
            idx += 1
            if cmd.casecmp("z").zero?
              commands << [:close]
              cur_x = start_x
              cur_y = start_y
            end
            next
          end

          case cmd
          when "M", "m"
            nx = next_num.call + (cmd == "m" ? cur_x : 0.0)
            ny = next_num.call + (cmd == "m" ? cur_y : 0.0)
            commands << [:move, nx, ny]
            cur_x = start_x = nx
            cur_y = start_y = ny
            cmd = cmd == "m" ? "l" : "L"
          when "L", "l"
            nx = next_num.call + (cmd == "l" ? cur_x : 0.0)
            ny = next_num.call + (cmd == "l" ? cur_y : 0.0)
            commands << [:line, nx, ny]
            cur_x = nx
            cur_y = ny
          when "H", "h"
            nx = next_num.call + (cmd == "h" ? cur_x : 0.0)
            commands << [:line, nx, cur_y]
            cur_x = nx
          when "V", "v"
            ny = next_num.call + (cmd == "v" ? cur_y : 0.0)
            commands << [:line, cur_x, ny]
            cur_y = ny
          when "C", "c"
            ox = cmd == "c" ? cur_x : 0.0
            oy = cmd == "c" ? cur_y : 0.0
            x1 = next_num.call + ox
            y1 = next_num.call + oy
            x2 = next_num.call + ox
            y2 = next_num.call + oy
            nx = next_num.call + ox
            ny = next_num.call + oy
            commands << [:cubic, x1, y1, x2, y2, nx, ny]
            cur_x = nx
            cur_y = ny
          when "Q", "q"
            ox = cmd == "q" ? cur_x : 0.0
            oy = cmd == "q" ? cur_y : 0.0
            qx = next_num.call + ox
            qy = next_num.call + oy
            nx = next_num.call + ox
            ny = next_num.call + oy
            c1x = cur_x + (2.0 / 3.0) * (qx - cur_x)
            c1y = cur_y + (2.0 / 3.0) * (qy - cur_y)
            c2x = nx + (2.0 / 3.0) * (qx - nx)
            c2y = ny + (2.0 / 3.0) * (qy - ny)
            commands << [:cubic, c1x, c1y, c2x, c2y, nx, ny]
            cur_x = nx
            cur_y = ny
          else
            raise ArgumentError, "Unsupported SVG path command #{cmd.inspect} in #{d_string.inspect}"
          end
        end

        Asobi::Path.new(commands:, fill_rule: :nonzero)
      end

      private

      def normalize_shape_item(entry, extra_stroke: nil)
        case entry
        when Node::Item
          merged_stroke = entry.stroke_attrs.merge(extract_stroke_attrs(extra_stroke))
          Node::Item.new(art: entry.art, stroke_attrs: merged_stroke.freeze)
        when Asobi::Node
          Node::Item.new(art: entry, stroke_attrs: extract_stroke_attrs(extra_stroke).freeze)
        when Hash
          art = entry.key?(:art) ? Asobi.art(entry[:art]) : self.class.shape_hash_to_art(entry)
          stroke = extract_stroke_attrs(extra_stroke).merge(extract_stroke_attrs(entry))
          Node::Item.new(art:, stroke_attrs: stroke.freeze)
        else
          Node::Item.new(art: Asobi.art(entry), stroke_attrs: extract_stroke_attrs(extra_stroke).freeze)
        end
      end

      def extract_stroke_attrs(hash)
        return {} unless hash.is_a?(Hash)

        out = {}
        STROKE_KEYS.each do |key|
          val = hash[key]
          out[key] = val unless val.nil?
        end
        out
      end

      def compose_items(items, material:, stroke_mode:, time:, opacity:, register_into:)
        step = material.step_for(time)
        compose_items_with_step(items, material:, stroke_mode:, step:, opacity:, register_into:)
      end

      def compose_items_with_step(items, material:, stroke_mode:, step:, opacity:, register_into:)
        return "" if items.empty?

        mode = stroke_mode.to_sym
        unless %i[separate unified].include?(mode)
          raise ArgumentError, "Invalid stroke_mode: #{stroke_mode.inspect} (expected :separate or :unified)"
        end

        def_id = material.def_id(step:, canvas_size:)
        defs_markup = material.build_defs(id: def_id, step:, canvas_size:, view_box: @view_box)
        if defs_markup && !defs_markup.empty?
          self.class.split_top_level_elements(defs_markup).each do |el|
            id_match = /\A<[A-Za-z_:][\w:.-]*\b[^>]*\bid="([^"]+)"/.match(el)
            register_into.register_def(id_match ? id_match[1] : el, el)
          end
        end

        clip_shapes = items.map { |item| extract_clip_shapes(item.art) }.join
        return "" if clip_shapes.empty?

        clip_uid = Digest::SHA256.hexdigest("#{def_id}|#{clip_shapes}")[0, 10]
        clip_id = "mat-clip-#{clip_uid}"
        register_into.register_def(clip_id, %(<clipPath id="#{clip_id}">#{clip_shapes}</clipPath>))

        base_fill = material.base_fill_attr(id: def_id)
        filter_val = material.filter_attr(id: def_id)
        filter_str = filter_val ? %( filter="#{filter_val}") : ""

        edge_wraps_overlay = material.edge_filter_only? && !filter_str.empty?
        fill_filter_str = edge_wraps_overlay ? "" : filter_str

        fill_layer = build_fill_layer(
          items:,
          material:,
          mode:,
          base_fill:,
          filter_str: fill_filter_str,
          clip_id:
        )

        overlay_layer = build_overlay_layer(
          items:,
          material:,
          def_id:,
          step:,
          clip_id:,
          register_into:
        )

        stroke_layer = mode == :separate ? build_stroke_layer(items) : ""

        surface = if edge_wraps_overlay
                    %(<g#{filter_str}>#{fill_layer}#{overlay_layer}</g>)
                  else
                    "#{fill_layer}#{overlay_layer}"
                  end
        inner = "#{surface}#{stroke_layer}"
        if (Float(opacity) - 1.0).abs > 1e-4
          %(<g opacity="#{fmt(opacity)}">#{inner}</g>)
        else
          inner
        end
      end

      def build_fill_layer(items:, material:, mode:, base_fill:, filter_str:, clip_id:)
        if material.space == :world && material.uses_pattern?
          vx, vy, vw, vh = @view_box
          rect_fill = [
            %(<rect x="#{fmt(vx)}" y="#{fmt(vy)}" width="#{fmt(vw)}" height="#{fmt(vh)}" ),
            %(fill="#{base_fill}" clip-path="url(##{clip_id})"/>)
          ].join
          return rect_fill if filter_str.empty? && mode == :separate

          # Apply edge filter over clipped pattern rect, and/or unified strokes on top inside the filter
          unified_strokes = mode == :unified ? build_stroke_layer(items) : ""
          return %(<g#{filter_str}>#{rect_fill}#{unified_strokes}</g>)
        end

        if mode == :unified
          inner_shapes = items.map do |item|
            shape_markup = extract_clip_shapes(item.art)
            stroke_str = format_stroke_attrs(item.stroke_attrs)
            stroke_str.empty? ? shape_markup : %(<g#{stroke_str}>#{shape_markup}</g>)
          end.join
          %(<g fill="#{base_fill}"#{filter_str}>#{inner_shapes}</g>)
        else
          inner_shapes = items.map { |item| extract_clip_shapes(item.art) }.join
          %(<g fill="#{base_fill}" stroke="none"#{filter_str}>#{inner_shapes}</g>)
        end
      end

      def build_overlay_layer(items:, material:, def_id:, step:, clip_id:, register_into:)
        if material.space == :world
          world_id = "mat-world-#{def_id}"
          unless register_into.defs_by_id.key?(world_id)
            world_rng = material.rng_for(step:, salt: :world_overlay)
            world_markup = material.build_clipped_overlay(rng: world_rng, bbox: @view_box, step:, id: def_id)
            if world_markup && !world_markup.empty?
              register_into.register_def(world_id, %(<g id="#{world_id}">#{world_markup}</g>))
            end
          end
          return "" unless register_into.defs_by_id.key?(world_id)

          return %(<use href="##{world_id}" clip-path="url(##{clip_id})"/>)
        end

        bbox = self.class.bbox_for(items)
        obj_rng = material.rng_for(step:, salt: :object_overlay)
        overlay_markup = material.build_clipped_overlay(rng: obj_rng, bbox:, step:, id: def_id)
        return "" if overlay_markup.nil? || overlay_markup.empty?

        %(<g clip-path="url(##{clip_id})">#{overlay_markup}</g>)
      end

      def build_stroke_layer(items)
        stroked_parts = items.filter_map do |item|
          attrs = item.stroke_attrs
          next if attrs.empty? || attrs[:stroke].nil? || attrs[:stroke].to_s == "none"

          normalized = attrs.key?(:stroke_width) ? attrs : attrs.merge(stroke_width: 1.0)
          shape_markup = extract_clip_shapes(item.art)
          %(<g#{format_stroke_attrs(normalized)}>#{shape_markup}</g>)
        end
        return "" if stroked_parts.empty?

        %(<g fill="none">#{stroked_parts.join}</g>)
      end

      def format_stroke_attrs(attrs)
        return "" if attrs.nil? || attrs.empty?

        attrs.filter_map do |key, val|
          attr_name = STROKE_ATTR_NAMES[key]
          next unless attr_name && !val.nil?

          formatted = case key
                      when :stroke_width, :stroke_opacity then fmt(val)
                      when :stroke_dasharray
                        val.is_a?(Array) ? val.map { |v| fmt(v) }.join(" ") : val.to_s
                      else
                        val.to_s
                      end
          %( #{attr_name}="#{CGI.escapeHTML(formatted)}")
        end.join
      end

      # Walks an `Asobi::Art` tree accumulating transforms and emits ONLY direct SVG leaf shapes
      # (no `<g>` wrappers!) so the result is valid inside `<clipPath>` as well as fill/stroke groups.
      def extract_clip_shapes(node, affine = Asobi::IDENTITY)
        case node
        when Asobi::Transformed
          extract_clip_shapes(node.art, affine * node.matrix)
        when Asobi::Styled
          extract_clip_shapes(node.art, affine)
        when Asobi::Many
          node.items.map { |item| extract_clip_shapes(item, affine) }.join
        when Asobi::Circle
          %(<circle r="#{fmt(node.r)}"#{matrix_attr(affine)}/>)
        when Asobi::Ellipse
          %(<ellipse rx="#{fmt(node.rx)}" ry="#{fmt(node.ry)}"#{matrix_attr(affine)}/>)
        when Asobi::Rect
          %(<rect x="#{fmt(-node.w / 2.0)}" y="#{fmt(-node.h / 2.0)}" ) +
            %(width="#{fmt(node.w)}" height="#{fmt(node.h)}"#{matrix_attr(affine)}/>)
        when Asobi::Path
          d = node.commands.map { |name, *nums| [LETTERS[name], *nums.map { |n| fmt(n) }].join(" ") }.join(" ")
          rule = node.fill_rule == :evenodd ? %( fill-rule="evenodd" clip-rule="evenodd") : ""
          %(<path d="#{d}"#{rule}#{matrix_attr(affine)}/>)
        when Asobi::Space
          ""
        else
          # Fallback for custom Asobi::Art objects
          extract_clip_shapes(Asobi.art(node), affine)
        end
      end

      def matrix_attr(affine)
        return "" if affine.identity?

        if affine.translation?
          %( transform="translate(#{fmt(affine.e)} #{fmt(affine.f)})")
        else
          vals = [affine.a, affine.b, affine.c, affine.d, affine.e, affine.f].map { |v| fmt(v) }.join(" ")
          %( transform="matrix(#{vals})")
        end
      end

      def fmt(num)
        str = format("%.3f", Float(num)).sub(/\.?0+\z/, "")
        str == "-0" ? "0" : str
      end
    end
  end
end
