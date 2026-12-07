# frozen_string_literal: true

require "digest"
require "fileutils"
require "json"
require "open3"
require "tmpdir"

module Studio
  # Vector typography shaper backed by `opentype.js` (`lib/studio/typography/shaper.mjs`).
  # Shapes local fonts (`Studio::Fonts`) into `Asobi::Path` outlines, per-glyph centroid-centered
  # `local_art`, exact bounding boxes, and evenly sampled contour points, caching shaped JSON
  # by SHA-256 `(text, font_path, font_mtime, size, tracking)` so Node runs at most once per phrase.
  module Typography
    SHAPER_SCRIPT  = File.join(__dir__, "typography", "shaper.mjs")
    CACHE_VERSION  = "typo-v2"
    DISK_CACHE_DIR = File.join(Dir.tmpdir, "asobi-typography-v2")

    Glyph = Data.define(
      :char, :index, :x, :y, :cx, :cy, :width, :height, :advance, :local_art, :art
    ) do
      def whitespace?
        width.zero? && height.zero?
      end
    end

    TextLayout = Data.define(
      :text, :font, :size, :tracking, :align, :valign,
      :width, :height, :ascent, :descent, :x_height, :cap_height,
      :box, :glyphs, :art
    )

    VALID_ALIGNS  = %i[left center right].freeze
    VALID_VALIGNS = %i[baseline center cap_center].freeze

    @raw_shape_cache = {}
    @layout_cache = {}

    module_function

    # Validates a font file with `opentype.js` and returns its header summary hash.
    def inspect_font(font_path)
      expanded = File.expand_path(font_path.to_s)
      raise ArgumentError, "Font file not found: #{expanded}" unless File.file?(expanded)

      run_shaper({ action: "inspect", fontPath: expanded })
    end

    # Shapes `text` into a memoized `TextLayout` with combined `art` and per-glyph `Glyph`s.
    def shape(text, font: :cute, size: 18.0, tracking: 0.0, align: :center, valign: :center)
      str = text.to_s
      spec = Studio::Fonts.resolve(font)
      f_size = Float(size)
      raise ArgumentError, "Typography size must be positive" unless f_size.positive?

      f_track = Float(tracking)
      align_sym = align.to_sym
      valign_sym = valign.to_sym
      unless VALID_ALIGNS.include?(align_sym)
        raise ArgumentError, "Unknown align #{align.inspect} (expected #{VALID_ALIGNS.join(', ')})"
      end
      unless VALID_VALIGNS.include?(valign_sym)
        raise ArgumentError, "Unknown valign #{valign.inspect} (expected #{VALID_VALIGNS.join(', ')})"
      end

      mtime = Float(File.mtime(spec.path))
      shaper_mtime = Float(File.mtime(SHAPER_SCRIPT))
      layout_key = [str, spec.path, mtime, shaper_mtime, f_size, f_track, align_sym, valign_sym]
      return @layout_cache[layout_key] if @layout_cache.key?(layout_key)

      @layout_cache.clear if @layout_cache.size > 512
      raw = fetch_raw_shape(str, spec.path, mtime, shaper_mtime, f_size, f_track)
      @layout_cache[layout_key] = build_layout(str, spec, f_size, f_track, align_sym, valign_sym, raw)
    end

    # Returns a single combined `Asobi::Path` (or `Asobi.nothing` when empty) for `text`.
    def text(text, font: :cute, size: 18.0, tracking: 0.0, align: :center, valign: :center)
      shape(text, font:, size:, tracking:, align:, valign:).art
    end

    # Returns an Array of `Glyph` structs (`g.local_art` pivots around `[0, 0]`; place at `g.cx, g.cy`).
    def glyphs(text, **)
      shape(text, **).glyphs
    end

    # Samples evenly spaced `[x, y]` points along every glyph outline in `text`.
    def sample_points(text, step: 2.0, **)
      step_len = Float(step)
      raise ArgumentError, "step must be positive" unless step_len.positive?

      art = shape(text, **).art
      return [] unless art.is_a?(Asobi::Path)

      contours = flatten_contours(art.commands)
      contours.flat_map { |pts| resample_closed_contour(pts, step_len) }
    end

    def fetch_raw_shape(str, font_path, mtime, shaper_mtime, f_size, f_track)
      mem_key = [str, font_path, mtime, shaper_mtime, f_size, f_track]
      return @raw_shape_cache[mem_key] if @raw_shape_cache.key?(mem_key)

      @raw_shape_cache.clear if @raw_shape_cache.size > 512
      digest = Digest::SHA256.hexdigest(
        "#{CACHE_VERSION}|#{font_path}|#{mtime}|#{shaper_mtime}|" \
        "#{format('%.6f', f_size)}|#{format('%.6f', f_track)}|#{str}"
      )
      cache_path = File.join(DISK_CACHE_DIR, "#{digest}.json")

      data = if File.file?(cache_path)
               JSON.parse(File.read(cache_path, encoding: "UTF-8"))
             else
               shaped = run_shaper(
                 action:   "shape",
                 fontPath: font_path,
                 text:     str,
                 size:     f_size,
                 tracking: f_track
               )
               FileUtils.mkdir_p(DISK_CACHE_DIR)
               tmp_path = "#{cache_path}.tmp.#{Process.pid}"
               File.write(tmp_path, JSON.generate(shaped), encoding: "UTF-8")
               FileUtils.mv(tmp_path, cache_path)
               shaped
             end

      @raw_shape_cache[mem_key] = data
    end

    def run_shaper(payload)
      stdout, stderr, status = Open3.capture3("node", SHAPER_SCRIPT, stdin_data: JSON.generate(payload))
      raise "Studio::Typography shaper failed:\n#{stderr}\n#{stdout}" unless status.success?

      JSON.parse(stdout)
    end

    def build_layout(str, spec, f_size, f_track, align_sym, valign_sym, raw)
      ascent = Float(raw.fetch("ascent"))
      descent = Float(raw.fetch("descent"))
      x_height = Float(raw.fetch("xHeight"))
      cap_height = Float(raw.fetch("capHeight"))
      total_advance = Float(raw.fetch("totalAdvance"))

      raw_entries = raw.fetch("glyphs").map do |entry|
        cmds = entry.fetch("commands").map do |cmd|
          name, *nums = cmd
          [name.to_sym, *nums.map { |v| Float(v) }]
        end
        {
          char:    entry.fetch("char"),
          index:   Integer(entry.fetch("index")),
          pen_x:   Float(entry.fetch("penX")),
          advance: Float(entry.fetch("advance")),
          cmds:
        }
      end

      all_raw_cmds = raw_entries.flat_map { |entry| entry[:cmds] }
      raw_box = if all_raw_cmds.empty?
                  Asobi::Box.new(0.0, -cap_height, total_advance, 0.0)
                else
                  Asobi::Path.new(commands: all_raw_cmds, fill_rule: :nonzero).box(Asobi::IDENTITY)
                end

      shift_x = case align_sym
                when :left then 0.0
                when :center then -raw_box.cx
                when :right then -total_advance
                end
      shift_y = case valign_sym
                when :baseline then 0.0
                when :center then -raw_box.cy
                when :cap_center then cap_height * 0.5
                end

      all_shifted_cmds = []
      glyph_list = raw_entries.map do |entry|
        if entry[:cmds].empty?
          cx = entry[:pen_x] + shift_x + entry[:advance] * 0.5
          cy = shift_y
          Glyph.new(
            char:      entry[:char],
            index:     entry[:index],
            x:         entry[:pen_x] + shift_x,
            y:         shift_y,
            cx:,
            cy:,
            width:     0.0,
            height:    0.0,
            advance:   entry[:advance],
            local_art: Asobi.nothing,
            art:       Asobi.nothing
          )
        else
          shifted_cmds = translate_commands(entry[:cmds], shift_x, shift_y)
          all_shifted_cmds.concat(shifted_cmds)
          shifted_path = Asobi::Path.new(commands: shifted_cmds, fill_rule: :nonzero)
          g_box = shifted_path.box(Asobi::IDENTITY)
          cx = g_box.cx
          cy = g_box.cy
          local_cmds = translate_commands(shifted_cmds, -cx, -cy)
          local_art = Asobi::Path.new(commands: local_cmds, fill_rule: :nonzero)
          art = local_art.move(right: cx, down: cy)

          Glyph.new(
            char:      entry[:char],
            index:     entry[:index],
            x:         g_box.x0,
            y:         g_box.y0,
            cx:,
            cy:,
            width:     g_box.width,
            height:    g_box.height,
            advance:   entry[:advance],
            local_art:,
            art:
          )
        end
      end

      phrase_art = if all_shifted_cmds.empty?
                     Asobi.nothing
                   else
                     Asobi::Path.new(commands: all_shifted_cmds, fill_rule: :nonzero)
                   end
      final_box = if phrase_art == Asobi.nothing
                    Asobi::Box.new(shift_x, shift_y - cap_height, shift_x + total_advance, shift_y)
                  else
                    phrase_art.box(Asobi::IDENTITY)
                  end

      TextLayout.new(
        text:       str,
        font:       spec,
        size:       f_size,
        tracking:   f_track,
        align:      align_sym,
        valign:     valign_sym,
        width:      final_box.width,
        height:     all_shifted_cmds.empty? ? 0.0 : final_box.height,
        ascent:,
        descent:,
        x_height:,
        cap_height:,
        box:        final_box,
        glyphs:     glyph_list.freeze,
        art:        phrase_art
      )
    end

    def translate_commands(commands, shift_x, shift_y)
      commands.map do |cmd|
        name, *nums = cmd
        if name == :close
          [:close]
        else
          shifted = []
          nums.each_slice(2) do |px, py|
            shifted << (px + shift_x)
            shifted << (py + shift_y)
          end
          [name, *shifted]
        end
      end
    end

    def flatten_contours(commands)
      contours = []
      current = []
      cur_pt = [0.0, 0.0]

      commands.each do |name, *nums|
        case name
        when :move
          contours << current if current.size >= 2
          cur_pt = [nums[0], nums[1]]
          current = [cur_pt]
        when :line
          cur_pt = [nums[0], nums[1]]
          current << cur_pt
        when :cubic
          target = [nums[4], nums[5]]
          seg = Studio::Geometry.cubic_bezier(
            cur_pt, [nums[0], nums[1]], [nums[2], nums[3]], target,
            steps: 14, include_start: false
          )
          current.concat(seg)
          cur_pt = target
        when :close
          if current.size >= 2
            first = current.first
            last = current.last
            current << first if Math.hypot(first[0] - last[0], first[1] - last[1]) > 1e-6
            contours << current
          end
          current = []
        end
      end

      contours << current if current.size >= 2
      contours
    end

    def resample_closed_contour(pts, step_len)
      return [] if pts.size < 2

      cum = [0.0]
      (1...pts.length).each do |idx|
        d = Math.hypot(pts[idx][0] - pts[idx - 1][0], pts[idx][1] - pts[idx - 1][1])
        cum << (cum.last + d)
      end

      total = cum.last
      return [pts.first] if total < 1e-6

      count = [(total / step_len).round, 3].max
      spacing = total / count
      sampled = []
      seg_idx = 0

      count.times do |idx|
        target_d = idx * spacing
        seg_idx += 1 while seg_idx < cum.length - 2 && cum[seg_idx + 1] < target_d
        d0 = cum[seg_idx]
        d1 = cum[seg_idx + 1]
        u = d1 > d0 ? (target_d - d0) / (d1 - d0) : 0.0
        a = pts[seg_idx]
        b = pts[seg_idx + 1]
        sampled << [a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u]
      end

      sampled
    end
  end
end
