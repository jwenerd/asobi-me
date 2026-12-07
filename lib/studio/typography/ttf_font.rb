# frozen_string_literal: true

module Studio
  module Typography
    # Zero-dependency pure-Ruby SFNT TrueType (`.ttf`) reader.
    # Extracts Unicode -> glyph mappings (`cmap`), horizontal metrics (`hmtx`),
    # kerning (`kern` + `GPOS` PairPos), and quadratic-to-cubic elevated SVG/Asobi
    # contour commands (`loca` + `glyf`) for deterministic offline vector typography.
    class TtfFont
      SFNT_TRUETYPE_MAGIC = 0x00010000
      SFNT_APPLE_MAGIC    = 0x74727565 # "true"
      REQUIRED_TABLES     = %w[head hhea maxp cmap hmtx loca glyf].freeze

      # Simple glyph flags
      ON_CURVE_POINT  = 0x01
      X_SHORT_VECTOR  = 0x02
      Y_SHORT_VECTOR  = 0x04
      REPEAT_FLAG     = 0x08
      X_IS_SAME_OR_POS = 0x10
      Y_IS_SAME_OR_POS = 0x20

      # Compound glyph flags
      ARG_1_AND_2_ARE_WORDS     = 0x0001
      ARGS_ARE_XY_VALUES        = 0x0002
      WE_HAVE_A_SCALE           = 0x0008
      MORE_COMPONENTS           = 0x0020
      WE_HAVE_AN_X_AND_Y_SCALE  = 0x0040
      WE_HAVE_A_TWO_BY_TWO      = 0x0080

      # GPOS ValueFormat bits
      GPOS_VALUE_BITS = [0x0001, 0x0002, 0x0004, 0x0008, 0x0010, 0x0020, 0x0040, 0x0080].freeze
      GPOS_X_ADVANCE  = 0x0004

      attr_reader :path, :units_per_em, :ascent, :descent, :line_gap, :num_glyphs

      def initialize(path)
        @path = File.expand_path(path.to_s)
        @data = File.binread(@path).freeze
        @tables = parse_directory
        validate_required_tables!

        @glyf_commands_cache = {}
        @pair_kerns = {}
        @gpos_class_subtables = []

        parse_head
        parse_hhea
        parse_maxp
        parse_os2
        parse_hmtx
        parse_loca
        parse_cmap
        parse_kern
        parse_gpos
      end

      def glyph_id(codepoint)
        @cmap.fetch(Integer(codepoint), 0)
      end

      def advance_width(gid)
        idx = Integer(gid)
        return 0 if idx.negative? || idx >= @advance_widths.length

        @advance_widths[idx]
      end

      def kern(left_gid, right_gid)
        left = Integer(left_gid)
        right = Integer(right_gid)
        return 0 if left.zero? || right.zero?

        val = @pair_kerns[[left, right]]
        return val unless val.nil?

        @gpos_class_subtables.each do |sub|
          next unless sub[:coverage].key?(left)

          c1 = sub[:class1].fetch(left, 0)
          c2 = sub[:class2].fetch(right, 0)
          next if c1 >= sub[:class1_count] || c2 >= sub[:class2_count]

          adj = sub[:matrix][c1 * sub[:class2_count] + c2]
          return adj unless adj.zero?
        end

        0
      end

      def x_height
        @x_height ||= measure_glyph_height("x".ord) || (@units_per_em * 0.5).round
      end

      def cap_height
        @cap_height ||= measure_glyph_height("H".ord) || @ascent
      end

      # Returns `Asobi::Path` commands scaled to `scale` and flipped to `+y` down.
      def glyph_commands(gid, scale: 1.0, offset_x: 0.0, offset_y: 0.0)
        raw = raw_glyph_commands(Integer(gid))
        return [] if raw.empty?

        s = Float(scale)
        ox = Float(offset_x)
        oy = Float(offset_y)

        raw.map do |cmd|
          name, *nums = cmd
          if name == :close
            [:close]
          else
            transformed = []
            nums.each_slice(2) do |px, py|
              transformed << (ox + px * s)
              transformed << (oy - py * s)
            end
            [name, *transformed]
          end
        end
      end

      private

      def parse_directory
        raise ArgumentError, "Truncated font file: #{@path}" if @data.bytesize < 12

        sfnt = u32(0)
        unless [SFNT_TRUETYPE_MAGIC, SFNT_APPLE_MAGIC].include?(sfnt)
          raise ArgumentError, "Unsupported SFNT font format in #{@path} (TrueType .ttf outlines required)"
        end

        num_tables = u16(4)
        raise ArgumentError, "Corrupt SFNT table directory in #{@path}" if @data.bytesize < 12 + num_tables * 16

        tables = {}
        num_tables.times do |idx|
          rec = 12 + idx * 16
          tag = @data.byteslice(rec, 4)
          tables[tag] = [u32(rec + 8), u32(rec + 12)]
        end
        tables
      end

      def validate_required_tables!
        missing = REQUIRED_TABLES.reject { |tag| @tables.key?(tag) }
        return if missing.empty?

        raise ArgumentError, "Font #{@path} missing required TrueType table(s): #{missing.join(', ')}"
      end

      def table_offset(tag)
        @tables.fetch(tag).first
      end

      def table_length(tag)
        @tables.fetch(tag).last
      end

      def parse_head
        off = table_offset("head")
        @units_per_em = u16(off + 18)
        @index_to_loc_format = s16(off + 50)
      end

      def parse_hhea
        off = table_offset("hhea")
        @ascent = s16(off + 4)
        @descent = s16(off + 6)
        @line_gap = s16(off + 8)
        @num_h_metrics = u16(off + 34)
      end

      def parse_maxp
        off = table_offset("maxp")
        @num_glyphs = u16(off + 4)
      end

      def parse_os2
        @x_height = nil
        @cap_height = nil
        return unless @tables.key?("OS/2")

        off = table_offset("OS/2")
        len = table_length("OS/2")
        version = u16(off)
        return unless version >= 2 && len >= 90

        xh = s16(off + 86)
        ch = s16(off + 88)
        @x_height = xh if xh.positive?
        @cap_height = ch if ch.positive?
      end

      def parse_hmtx
        off = table_offset("hmtx")
        @advance_widths = Array.new(@num_glyphs, 0)
        @lsbs = Array.new(@num_glyphs, 0)
        last_adv = 0

        @num_h_metrics.times do |idx|
          break if idx >= @num_glyphs

          last_adv = u16(off + idx * 4)
          @advance_widths[idx] = last_adv
          @lsbs[idx] = s16(off + idx * 4 + 2)
        end

        extra_start = off + @num_h_metrics * 4
        (@num_h_metrics...@num_glyphs).each do |idx|
          @advance_widths[idx] = last_adv
          lsb_off = extra_start + (idx - @num_h_metrics) * 2
          @lsbs[idx] = lsb_off + 2 <= @data.bytesize ? s16(lsb_off) : 0
        end
      end

      def parse_loca
        off = table_offset("loca")
        @loca_offsets = Array.new(@num_glyphs + 1, 0)

        if @index_to_loc_format.zero?
          (@num_glyphs + 1).times { |idx| @loca_offsets[idx] = u16(off + idx * 2) * 2 }
        else
          (@num_glyphs + 1).times { |idx| @loca_offsets[idx] = u32(off + idx * 4) }
        end
      end

      def parse_cmap
        off = table_offset("cmap")
        num_subtables = u16(off + 2)
        candidates = []

        num_subtables.times do |idx|
          rec = off + 4 + idx * 8
          platform_id = u16(rec)
          encoding_id = u16(rec + 2)
          sub_off = off + u32(rec + 4)
          fmt = u16(sub_off)
          next unless [4, 12].include?(fmt)

          score = cmap_priority(platform_id, encoding_id, fmt)
          candidates << [score, fmt, sub_off] if score.positive?
        end

        raise ArgumentError, "Font #{@path} lacks a supported Unicode cmap (format 4 or 12)" if candidates.empty?

        _, fmt, sub_off = candidates.max_by(&:first)
        @cmap = fmt == 12 ? parse_cmap_format12(sub_off) : parse_cmap_format4(sub_off)
      end

      def cmap_priority(platform_id, encoding_id, fmt)
        fmt_bonus = fmt == 12 ? 10 : 0
        if platform_id == 3 && encoding_id == 10
          100 + fmt_bonus
        elsif platform_id.zero?
          80 + fmt_bonus
        elsif platform_id == 3 && encoding_id == 1
          60 + fmt_bonus
        else
          0
        end
      end

      def parse_cmap_format12(sub_off)
        map = {}
        num_groups = u32(sub_off + 12)
        num_groups.times do |idx|
          grp = sub_off + 16 + idx * 12
          start_code = u32(grp)
          end_code = u32(grp + 4)
          start_gid = u32(grp + 8)
          (start_code..end_code).each_with_index do |cp, delta|
            map[cp] = start_gid + delta
          end
        end
        map
      end

      def parse_cmap_format4(sub_off)
        map = {}
        seg_count = u16(sub_off + 6) / 2
        end_codes_off = sub_off + 14
        start_codes_off = end_codes_off + seg_count * 2 + 2
        id_deltas_off = start_codes_off + seg_count * 2
        id_range_off = id_deltas_off + seg_count * 2

        seg_count.times do |idx|
          end_code = u16(end_codes_off + idx * 2)
          start_code = u16(start_codes_off + idx * 2)
          next if start_code == 0xFFFF && end_code == 0xFFFF

          id_delta = s16(id_deltas_off + idx * 2)
          range_slot_off = id_range_off + idx * 2
          range_offset = u16(range_slot_off)

          (start_code..end_code).each do |cp|
            gid = if range_offset.zero?
                    (cp + id_delta) & 0xFFFF
                  else
                    glyph_addr = range_slot_off + range_offset + (cp - start_code) * 2
                    raw_gid = u16(glyph_addr)
                    raw_gid.zero? ? 0 : (raw_gid + id_delta) & 0xFFFF
                  end
            map[cp] = gid if gid.positive?
          end
        end
        map
      end

      def parse_kern
        return unless @tables.key?("kern")

        off = table_offset("kern")
        version = u16(off)
        return unless version.zero?

        n_tables = u16(off + 2)
        pos = off + 4
        n_tables.times do
          sub_len = u16(pos + 2)
          coverage = u16(pos + 4)
          fmt = coverage >> 8
          horizontal = coverage.anybits?(0x01)
          cross_stream = coverage.anybits?(0x04)

          if fmt.zero? && horizontal && !cross_stream
            n_pairs = u16(pos + 6)
            pairs_pos = pos + 14
            n_pairs.times do |idx|
              rec = pairs_pos + idx * 6
              left = u16(rec)
              right = u16(rec + 2)
              value = s16(rec + 4)
              @pair_kerns[[left, right]] = value if value != 0
            end
          end

          pos += sub_len
        end
      end

      def parse_gpos
        return unless @tables.key?("GPOS")

        off = table_offset("GPOS")
        lookup_list_off = off + u16(off + 8)
        lookup_count = u16(lookup_list_off)

        lookup_count.times do |idx|
          lookup_off = lookup_list_off + u16(lookup_list_off + 2 + idx * 2)
          lookup_type = u16(lookup_off)
          sub_count = u16(lookup_off + 4)

          sub_count.times do |sub_idx|
            sub_off = lookup_off + u16(lookup_off + 6 + sub_idx * 2)
            actual_type = lookup_type
            actual_off = sub_off

            if lookup_type == 9 && u16(sub_off) == 1
              actual_type = u16(sub_off + 2)
              actual_off = sub_off + u32(sub_off + 4)
            end

            parse_gpos_pair_pos(actual_off) if actual_type == 2
          end
        end
      end

      def parse_gpos_pair_pos(sub_off)
        pos_format = u16(sub_off)
        coverage = parse_coverage(sub_off + u16(sub_off + 2))
        vf1 = u16(sub_off + 4)
        vf2 = u16(sub_off + 6)
        return if vf1.nobits?(GPOS_X_ADVANCE)

        v1_size = value_record_size(vf1)
        v2_size = value_record_size(vf2)

        case pos_format
        when 1
          pair_set_count = u16(sub_off + 8)
          coverage.each_with_index do |(left_gid, cov_idx), _idx|
            break if cov_idx >= pair_set_count

            pset_off = sub_off + u16(sub_off + 10 + cov_idx * 2)
            pair_count = u16(pset_off)
            rec_off = pset_off + 2
            pair_count.times do
              right_gid = u16(rec_off)
              x_adv = read_x_advance(rec_off + 2, vf1)
              @pair_kerns[[left_gid, right_gid]] ||= x_adv if x_adv != 0
              rec_off += 2 + v1_size + v2_size
            end
          end
        when 2
          class1 = parse_class_def(sub_off + u16(sub_off + 8))
          class2 = parse_class_def(sub_off + u16(sub_off + 10))
          c1_count = u16(sub_off + 12)
          c2_count = u16(sub_off + 14)
          matrix = Array.new(c1_count * c2_count, 0)
          rec_off = sub_off + 16
          c1_count.times do |c1|
            c2_count.times do |c2|
              matrix[c1 * c2_count + c2] = read_x_advance(rec_off, vf1)
              rec_off += v1_size + v2_size
            end
          end
          @gpos_class_subtables << {
            coverage:,
            class1:,
            class2:,
            class1_count: c1_count,
            class2_count: c2_count,
            matrix:
          }
        end
      end

      def value_record_size(value_format)
        GPOS_VALUE_BITS.count { |bit| value_format.anybits?(bit) } * 2
      end

      def read_x_advance(rec_off, value_format)
        return 0 if value_format.nobits?(GPOS_X_ADVANCE)

        offset = rec_off
        offset += 2 if value_format.anybits?(0x0001)
        offset += 2 if value_format.anybits?(0x0002)
        s16(offset)
      end

      def parse_coverage(cov_off)
        map = {}
        fmt = u16(cov_off)
        if fmt == 1
          count = u16(cov_off + 2)
          count.times { |idx| map[u16(cov_off + 4 + idx * 2)] = idx }
        elsif fmt == 2
          range_count = u16(cov_off + 2)
          range_count.times do |idx|
            rec = cov_off + 4 + idx * 6
            start_gid = u16(rec)
            end_gid = u16(rec + 2)
            start_cov = u16(rec + 4)
            (start_gid..end_gid).each_with_index { |gid, delta| map[gid] = start_cov + delta }
          end
        end
        map
      end

      def parse_class_def(cd_off)
        map = {}
        fmt = u16(cd_off)
        if fmt == 1
          start_gid = u16(cd_off + 2)
          count = u16(cd_off + 4)
          count.times { |idx| map[start_gid + idx] = u16(cd_off + 6 + idx * 2) }
        elsif fmt == 2
          range_count = u16(cd_off + 2)
          range_count.times do |idx|
            rec = cd_off + 4 + idx * 6
            start_gid = u16(rec)
            end_gid = u16(rec + 2)
            cls = u16(rec + 4)
            (start_gid..end_gid).each { |gid| map[gid] = cls }
          end
        end
        map
      end

      def raw_glyph_commands(gid)
        return @glyf_commands_cache[gid] if @glyf_commands_cache.key?(gid)
        return @glyf_commands_cache[gid] = [] if gid.negative? || gid >= @num_glyphs

        start_off = @loca_offsets[gid]
        end_off = @loca_offsets[gid + 1]
        return @glyf_commands_cache[gid] = [] if start_off >= end_off

        glyf_off = table_offset("glyf") + start_off
        num_contours = s16(glyf_off)

        cmds = if num_contours >= 0
                 parse_simple_glyph(glyf_off, num_contours)
               else
                 parse_compound_glyph(glyf_off + 10)
               end
        @glyf_commands_cache[gid] = cmds.freeze
      end

      def parse_simple_glyph(glyf_off, num_contours)
        return [] if num_contours.zero?

        pos = glyf_off + 10
        end_pts = Array.new(num_contours) { |idx| u16(pos + idx * 2) }
        pos += num_contours * 2

        total_pts = end_pts.last + 1
        instr_len = u16(pos)
        pos += 2 + instr_len

        flags = []
        while flags.length < total_pts
          flag = u8(pos)
          pos += 1
          flags << flag
          next unless flag.anybits?(REPEAT_FLAG)

          repeat_count = u8(pos)
          pos += 1
          repeat_count.times { flags << flag }
        end

        xs, pos = decode_delta_coords(pos, flags, X_SHORT_VECTOR, X_IS_SAME_OR_POS)
        ys,     = decode_delta_coords(pos, flags, Y_SHORT_VECTOR, Y_IS_SAME_OR_POS)

        commands = []
        contour_start = 0
        end_pts.each do |contour_end|
          pts = (contour_start..contour_end).map do |idx|
            [Float(xs[idx]), Float(ys[idx]), flags[idx].anybits?(ON_CURVE_POINT)]
          end
          append_contour_commands(commands, pts)
          contour_start = contour_end + 1
        end
        commands
      end

      def decode_delta_coords(pos, flags, short_bit, same_or_pos_bit)
        coords = Array.new(flags.length, 0)
        cur = 0
        flags.each_with_index do |flag, idx|
          if flag.anybits?(short_bit)
            mag = u8(pos)
            pos += 1
            delta = flag.nobits?(same_or_pos_bit) ? -mag : mag
          elsif flag.anybits?(same_or_pos_bit)
            delta = 0
          else
            delta = s16(pos)
            pos += 2
          end
          cur += delta
          coords[idx] = cur
        end
        [coords, pos]
      end

      def append_contour_commands(commands, pts)
        return if pts.size < 2

        first_on = pts.index { |pt| pt[2] }
        ordered = if first_on
                    pts.rotate(first_on)
                  else
                    first = pts.first
                    last = pts.last
                    start_mid = [(last[0] + first[0]) * 0.5, (last[1] + first[1]) * 0.5, true]
                    [start_mid, *pts]
                  end

        cur_x = ordered[0][0]
        cur_y = ordered[0][1]
        commands << [:move, cur_x, cur_y]

        idx = 1
        len = ordered.length
        while idx < len
          px, py, on_curve = ordered[idx]
          if on_curve
            commands << [:line, px, py]
            cur_x = px
            cur_y = py
            idx += 1
            next
          end

          nxt_idx = idx + 1
          if nxt_idx >= len
            end_x = ordered[0][0]
            end_y = ordered[0][1]
            append_quad_as_cubic(commands, cur_x, cur_y, px, py, end_x, end_y)
            cur_x = end_x
            cur_y = end_y
            idx += 1
            next
          end

          nx, ny, nxt_on = ordered[nxt_idx]
          if nxt_on
            append_quad_as_cubic(commands, cur_x, cur_y, px, py, nx, ny)
            cur_x = nx
            cur_y = ny
            idx += 2
          else
            mx = (px + nx) * 0.5
            my = (py + ny) * 0.5
            append_quad_as_cubic(commands, cur_x, cur_y, px, py, mx, my)
            cur_x = mx
            cur_y = my
            idx += 1
          end
        end

        commands << [:close]
      end

      def append_quad_as_cubic(commands, start_x, start_y, ctrl_x, ctrl_y, end_x, end_y)
        c1x = start_x + (2.0 / 3.0) * (ctrl_x - start_x)
        c1y = start_y + (2.0 / 3.0) * (ctrl_y - start_y)
        c2x = end_x + (2.0 / 3.0) * (ctrl_x - end_x)
        c2y = end_y + (2.0 / 3.0) * (ctrl_y - end_y)
        commands << [:cubic, c1x, c1y, c2x, c2y, end_x, end_y]
      end

      def parse_compound_glyph(pos)
        commands = []
        loop do
          flags = u16(pos)
          comp_gid = u16(pos + 2)
          pos += 4

          if flags.nobits?(ARG_1_AND_2_ARE_WORDS)
            arg1 = s8(pos)
            arg2 = s8(pos + 1)
            pos += 2
          else
            arg1 = s16(pos)
            arg2 = s16(pos + 2)
            pos += 4
          end

          dx, dy = flags.nobits?(ARGS_ARE_XY_VALUES) ? [0.0, 0.0] : [Float(arg1), Float(arg2)]

          m_a = 1.0
          m_b = 0.0
          m_c = 0.0
          m_d = 1.0
          if flags.anybits?(WE_HAVE_A_SCALE)
            m_a = f2dot14(pos)
            m_d = m_a
            pos += 2
          elsif flags.anybits?(WE_HAVE_AN_X_AND_Y_SCALE)
            m_a = f2dot14(pos)
            m_d = f2dot14(pos + 2)
            pos += 4
          elsif flags.anybits?(WE_HAVE_A_TWO_BY_TWO)
            m_a = f2dot14(pos)
            m_b = f2dot14(pos + 2)
            m_c = f2dot14(pos + 4)
            m_d = f2dot14(pos + 6)
            pos += 8
          end

          raw_glyph_commands(comp_gid).each do |cmd|
            name, *nums = cmd
            if name == :close
              commands << [:close]
            else
              transformed = []
              nums.each_slice(2) do |px, py|
                transformed << (m_a * px + m_c * py + dx)
                transformed << (m_b * px + m_d * py + dy)
              end
              commands << [name, *transformed]
            end
          end

          break if flags.nobits?(MORE_COMPONENTS)
        end
        commands
      end

      def measure_glyph_height(codepoint)
        gid = glyph_id(codepoint)
        return nil if gid.zero?

        cmds = raw_glyph_commands(gid)
        return nil if cmds.empty?

        ys = []
        cmds.each do |name, *nums|
          next if name == :close

          nums.each_slice(2) { |_px, py| ys << py }
        end
        return nil if ys.empty?

        (ys.max - ys.min).round
      end

      def u8(offset)
        @data.getbyte(offset)
      end

      def s8(offset)
        val = @data.getbyte(offset)
        val >= 128 ? val - 256 : val
      end

      def u16(offset)
        @data.byteslice(offset, 2).unpack1("n")
      end

      def s16(offset)
        @data.byteslice(offset, 2).unpack1("s>")
      end

      def u32(offset)
        @data.byteslice(offset, 4).unpack1("N")
      end

      def f2dot14(offset)
        Float(s16(offset)) / 16_384.0
      end
    end
  end
end
