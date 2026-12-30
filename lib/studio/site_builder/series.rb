# frozen_string_literal: true

module Studio
  module SiteBuilder
    SERIES_LINE_RE = /^\s*(?:-\s+)?(?:\*\*)?Series(?::\*\*|\*\*:|:)\s*(.+)$/i
    SERIES_MEMBER_LINE_RE = /^\s*(?:\d+\.|[-*])\s+`?([a-z0-9][a-z0-9_-]*)`?/i

    SeriesMembership = Data.define(:slug, :title, :index, :count, :prev_entry, :next_entry)

    SeriesEntry = Data.define(
      :slug,
      :title,
      :collections,
      :created,
      :updated,
      :modified_at,
      :status,
      :concept,
      :spec_markdown,
      :plates,
      :member_slugs,
      :shared_source_code,
      :shared_rel_path
    ) do
      def entry_type = "series"

      def sequence? = false

      def series? = true

      def collection_slugs
        return collections.map(&:slug) unless collections.empty?

        derived = plates.flat_map { |m| m.collections.map(&:slug) }.uniq
        derived.empty? ? [OTHER_COLLECTION_SLUG] : derived
      end

      def collection_filter_tokens = collection_slugs.join(" ")

      def modified_at_epoch
        modified_at ? modified_at.tv_sec : 0
      end

      def modified_date
        modified_at&.utc&.strftime("%Y-%m-%d")
      end

      def updated_after_creation?
        modified_date && created && modified_date > created
      end

      def footer_date_label
        return "Updated #{modified_date}" if updated_after_creation?

        modified_date || created || status || "Studio"
      end

      def plate_count = member_slugs.empty? ? plates.size : member_slugs.size

      def plate_count_label = "#{plate_count} #{plate_count == 1 ? 'plate' : 'plates'}"

      def aspect_ratios
        plates.filter_map do |m|
          next unless m.canvas_width && m.canvas_height && m.canvas_height.positive?

          (Float(m.canvas_width) / m.canvas_height).round(2)
        end.uniq
      end

      def mixed_aspect?
        aspect_ratios.size > 1
      end

      def layout_mode
        return :mixed if mixed_aspect?
        return :portrait_strip if plates.all?(&:portrait?)
        return :wide_grid if plates.all? do |m|
          m.canvas_width && m.canvas_height && m.canvas_width > m.canvas_height * 1.2
        end

        :square_grid
      end

      def dimensions_label
        return "Mixed aspect" if mixed_aspect?

        first = plates.first
        return nil unless first&.canvas_width && first.canvas_height

        "#{first.canvas_width}×#{first.canvas_height}"
      end

      def url_path = "series/#{slug}/"

      def thumb_items(prefix: ".")
        plates.select(&:has_svg).first(4).map do |m|
          wide = m.canvas_width && m.canvas_height && m.canvas_width > m.canvas_height * 1.2
          { src: "#{prefix}/sketches/#{m.slug}/preview.svg", wide: !wide.nil? && wide != false }
        end
      end

      def footer_meta
        [plate_count_label, dimensions_label].compact.join(" · ")
      end

      def spec_html
        SiteBuilder.render_spec_markdown(spec_markdown)
      end

      def shared_code?
        !shared_source_code.nil? && !shared_source_code.empty?
      end

      def highlighted_shared_source
        SiteBuilder.highlight_ruby(shared_source_code)
      end

      def palette_colors
        texts = plates.flat_map { |m| [m.source_code, m.spec_markdown] }
        texts << shared_source_code if shared_code?
        texts << spec_markdown
        SiteBuilder.extract_palette_colors(*texts)
      end
    end

    module_function

    def parse_series_label(spec_text)
      header = spec_text.split(/^##\s/, 2).first.to_s
      raw = header[SERIES_LINE_RE, 1]
      return nil unless raw

      cleaned = raw.strip.gsub(/\A[`"'*_\s]+|[`"'*_\s]+\z/, "")
      cleaned.empty? ? nil : cleaned
    end

    def parse_series_members(spec_text)
      block = spec_text[/^##\s+Members\s*\n+(.+?)(?=\n##\s+|\z)/m, 1]
      return [] unless block

      block.each_line.filter_map do |line|
        match = line.match(SERIES_MEMBER_LINE_RE)
        match ? match[1].strip : nil
      end.uniq
    end

    def load_series_entries(series_dir:, sketches_by_slug:, canonical_collection_names:, git_times:, only_slug:, now:)
      return [] unless series_dir && Dir.exist?(series_dir)

      manifest_paths = Dir.glob(File.join(series_dir, "*", "SERIES.md"))
      partial = !only_slug.nil? && !only_slug.strip.empty?

      loaded = manifest_paths.filter_map do |manifest_path|
        entry_dir = File.dirname(manifest_path)
        slug = File.basename(entry_dir)
        spec_text = File.read(manifest_path, encoding: "UTF-8")
        meta = parse_spec(spec_text, slug:, now:)
        member_slugs = parse_series_members(spec_text)

        raise "Series '#{slug}' (#{manifest_path}) has no entries under `## Members`." if member_slugs.empty?

        plates = member_slugs.filter_map do |member_slug|
          sketch = sketches_by_slug[member_slug]
          raise "Series '#{slug}' references missing or unexported sketch '#{member_slug}'." if sketch.nil? && !partial

          if sketch
            spec_series = parse_series_label(sketch.spec_markdown)
            if spec_series && spec_series != meta[:title]
              warn "[site] warning: '#{member_slug}/SPEC.md' lists Series '#{spec_series}' " \
                   "(expected '#{meta[:title]}' from series/#{slug}/SERIES.md)"
            end
          end

          sketch
        end

        next if partial && plates.empty?

        shared_path = File.join(entry_dir, "shared.rb")
        shared_source_code = File.file?(shared_path) ? File.read(shared_path, encoding: "UTF-8") : nil
        shared_rel_path = File.file?(shared_path) ? "series/#{slug}/shared.rb" : nil

        own_modified_at = resolve_modified_at(meta:, piece_dir: entry_dir, git_times:, now:)
        modified_at = [own_modified_at, *plates.map(&:modified_at)].compact.max

        raw_cols = meta[:collections].empty? ? plates.flat_map(&:collections).uniq(&:slug) : meta[:collections]
        collections = raw_cols.map do |c|
          CollectionRef.new(slug: c.slug, name: canonical_collection_names.fetch(c.slug, c.name))
        end

        SeriesEntry.new(
          slug:,
          title: meta[:title],
          collections:,
          created: meta[:created],
          updated: meta[:updated],
          modified_at:,
          status: meta[:status],
          concept: meta[:concept],
          spec_markdown: spec_text,
          plates:,
          member_slugs:,
          shared_source_code:,
          shared_rel_path:
        )
      end

      loaded.sort_by { |s| [s.modified_at_epoch, s.created || "", s.slug] }.reverse
    end

    def build_series_membership_map(series_entries, sketches_by_slug: {})
      map = {}
      series_entries.each do |series_entry|
        slugs = series_entry.member_slugs.empty? ? series_entry.plates.map(&:slug) : series_entry.member_slugs
        count = slugs.size
        slugs.each_with_index do |member_slug, idx|
          next unless series_entry.plates.any? { |p| p.slug == member_slug }

          if map.key?(member_slug)
            existing = map[member_slug]
            raise "Sketch '#{member_slug}' belongs to multiple series: '#{existing.slug}' and '#{series_entry.slug}'."
          end

          prev_slug = idx.positive? ? slugs[idx - 1] : nil
          next_slug = idx < count - 1 ? slugs[idx + 1] : nil
          map[member_slug] = SeriesMembership.new(
            slug: series_entry.slug,
            title: series_entry.title,
            index: idx + 1,
            count:,
            prev_entry: prev_slug ? sketches_by_slug[prev_slug] : nil,
            next_entry: next_slug ? sketches_by_slug[next_slug] : nil
          )
        end
      end
      map
    end
  end
end
