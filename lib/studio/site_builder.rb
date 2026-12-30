# frozen_string_literal: true

require "cgi"
require "date"
require "erb"
require "fileutils"
require "json"
require "kramdown"
require "kramdown-parser-gfm"
require "open3"
require "rouge"
require "time"

module Studio
  # Assembles a self-contained static gallery site in `_site/` from
  # `sketches/<slug>/{sketch.rb,SPEC.md}`, `sequences/<slug>/{sequence.rb,SPEC.md}`,
  # and exported assets in `exports/`.
  module SiteBuilder
    DEFAULT_MEDIA_MANIFEST_URL = "https://storage.googleapis.com/asobi-me-agent-media/manifest.json"
    DEFAULT_REPO_URL = "https://github.com/jwenerd/asobi-me"
    BULK_COMMIT_PIECE_LIMIT = 3
    OTHER_COLLECTION_SLUG = "other"
    OTHER_COLLECTION_NAME = "Other"
    INTERACTIVE_SOURCE_RE = /
      \b(?:when_clicked|while_hovered|when_hovered|when_pressed|on_beat|on_osc|send_osc)\b
      |\.\s*by\s*\(
      |^\s*play\s+["']
    /x
    COLLECTIONS_LINE_RE = /^\s*(?:-\s+)?(?:\*\*)?Collections?(?::\*\*|\*\*:|:)\s*(.+)$/i
    IGNORED_COLLECTION_TOKENS = %w[none n/a - other].freeze

    CollectionRef = Data.define(:slug, :name)

    CollectionSummary = Data.define(:slug, :name, :count, :latest_epoch, :latest_created, :other) do
      def other? = other
    end

    # Shared helpers mixed into both entry structs.
    module CollectionHelpers
      def entry_type = sequence? ? "sequence" : "sketch"

      def collection_slugs
        collections.empty? ? [OTHER_COLLECTION_SLUG] : collections.map(&:slug)
      end

      def collection_filter_tokens = collection_slugs.join(" ")
    end

    SketchEntry = Data.define(
      :slug,
      :title,
      :collections,
      :created,
      :updated,
      :modified_at,
      :status,
      :canvas_width,
      :canvas_height,
      :concept,
      :spec_markdown,
      :source_code,
      :has_html,
      :has_svg,
      :html_size_kb,
      :svg_size_kb,
      :interactive
    ) do
      include CollectionHelpers

      def sequence? = false

      def interactive? = interactive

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

      def portrait?
        canvas_width && canvas_height && canvas_height > canvas_width
      end

      def aspect_ratio_css
        return "1 / 1" unless canvas_width && canvas_height

        "#{canvas_width} / #{canvas_height}"
      end

      def kind_label
        has_html ? "Animated" : "Static SVG"
      end

      def plate_number
        match = slug.match(/\A(\d+)/)
        match ? match[1].rjust(2, "0") : "--"
      end

      def dimensions_label
        return nil unless canvas_width && canvas_height

        "#{canvas_width}×#{canvas_height}"
      end

      def url_path = "sketches/#{slug}/"

      def thumb_path = "./sketches/#{slug}/preview.svg"

      def ref_label = "FIG. #{plate_number}"

      def stage_label = "PLATE #{plate_number}"

      def footer_meta
        [dimensions_label, kind_label.downcase].compact.join(" · ")
      end

      def mp4_key = "sketch/#{slug}"

      def mp4_eligible?
        has_html && !interactive?
      end

      def spec_html
        SiteBuilder.render_spec_markdown(spec_markdown)
      end

      def highlighted_source_code
        SiteBuilder.highlight_ruby(source_code)
      end

      def palette_colors
        SiteBuilder.extract_palette_colors(source_code, spec_markdown)
      end
    end

    SequenceEntry = Data.define(
      :slug,
      :title,
      :collections,
      :created,
      :updated,
      :modified_at,
      :status,
      :canvas_width,
      :canvas_height,
      :concept,
      :spec_markdown,
      :source_files,
      :scene_count,
      :total_duration,
      :total_frames,
      :fps,
      :has_player,
      :has_svg,
      :player_size_kb,
      :svg_size_kb
    ) do
      include CollectionHelpers

      def sequence? = true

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

      def portrait?
        canvas_width && canvas_height && canvas_height > canvas_width
      end

      def aspect_ratio_css
        return "1 / 1" unless canvas_width && canvas_height

        "#{canvas_width} / #{canvas_height}"
      end

      def plate_number
        match = slug.match(/\A(\d+)/)
        match ? match[1].rjust(2, "0") : "--"
      end

      def dimensions_label
        return nil unless canvas_width && canvas_height

        "#{canvas_width}×#{canvas_height}"
      end

      def duration_label
        total_duration ? format("%.1fs", total_duration) : nil
      end

      def kind_label
        parts = []
        parts << "#{scene_count} #{scene_count == 1 ? 'scene' : 'scenes'}" if scene_count
        parts << duration_label if duration_label
        parts.empty? ? "Sequence" : parts.join(" · ")
      end

      def url_path = "sequences/#{slug}/"

      def thumb_path = "./sequences/#{slug}/preview.svg"

      def ref_label = "SEQ. #{plate_number}"

      def stage_label = "SEQUENCE #{plate_number}"

      def footer_meta
        [kind_label, dimensions_label].compact.join(" · ")
      end

      def mp4_key = "sequence/#{slug}"

      def mp4_eligible? = true

      def spec_html
        SiteBuilder.render_spec_markdown(spec_markdown)
      end

      def palette_colors
        SiteBuilder.extract_palette_colors(*source_files.map { |f| f[:content] }, spec_markdown)
      end
    end

    BuildResult = Data.define(:out_dir, :entries, :sketches, :sequences, :series, :collections)

    module_function

    def build(
      out_dir: Studio::SITE_DIR,
      sketches_dir: Studio::SKETCHES_DIR,
      sequences_dir: Studio::SEQUENCES_DIR,
      series_dir: nil,
      exports_dir: Studio::EXPORTS_DIR,
      templates_dir: File.join(Studio::TEMPLATES_DIR, "site"),
      only_slug: nil,
      media_manifest_url: ENV.fetch("ASOBI_MEDIA_MANIFEST_URL", DEFAULT_MEDIA_MANIFEST_URL),
      repo_url: default_repo_url,
      now: Time.now
    )
      series_dir ||=
        if File.expand_path(sketches_dir) == File.expand_path(Studio::SKETCHES_DIR)
          Studio::SERIES_DIR
        else
          File.join(File.dirname(sketches_dir), "series")
        end

      sketch_paths = Dir.glob(File.join(sketches_dir, "*", "sketch.rb"))
      sequence_paths = Dir.glob(File.join(sequences_dir, "*", "sequence.rb"))

      if only_slug && !only_slug.strip.empty?
        target = only_slug.strip
        sketch_paths = sketch_paths.select { |path| Studio::Exporter.slug_for(path) == target }
        sequence_paths = sequence_paths.select { |path| File.basename(File.dirname(path)) == target }
        if sketch_paths.empty? && sequence_paths.empty?
          raise ArgumentError, "Unknown sketch or sequence slug: #{target}"
        end
      end

      git_times = collect_git_modified_times(sketches_dir:, sequences_dir:, series_dir:)
      sketches = sketch_paths.map { |path| load_entry(path, exports_dir:, git_times:, now:) }
      sequences = sequence_paths.map { |path| load_sequence_entry(path, exports_dir:, git_times:, now:) }

      entries, canonical_collection_names = normalize_collection_names_with_map(sketches + sequences)
      sequences, sketches = entries.partition(&:sequence?)
      entries = entries.sort_by { |e| [e.modified_at_epoch, e.created || "", e.slug] }.reverse

      sketches_by_slug = sketches.to_h { |s| [s.slug, s] }
      series = load_series_entries(
        series_dir:,
        sketches_by_slug:,
        canonical_collection_names:,
        git_times:,
        only_slug:,
        now:
      )
      series_by_sketch_slug = build_series_membership_map(series, sketches_by_slug:)

      FileUtils.rm_rf(out_dir)
      FileUtils.mkdir_p(File.join(out_dir, "assets"))
      FileUtils.mkdir_p(File.join(out_dir, "sketches"))
      FileUtils.mkdir_p(File.join(out_dir, "sequences")) unless sequences.empty?
      FileUtils.mkdir_p(File.join(out_dir, "series")) unless series.empty?

      # Prevent GitHub Pages from running Jekyll on the pre-built site.
      File.write(File.join(out_dir, ".nojekyll"), "", encoding: "UTF-8")

      # Copy stylesheet
      FileUtils.cp(
        File.join(templates_dir, "style.css"),
        File.join(out_dir, "assets", "style.css")
      )

      built_at = Time.now.utc.strftime("%Y-%m-%d %H:%M UTC")
      named_collections, other_collection = summarize_collections(entries)
      collections = named_collections + [other_collection].compact

      # Render gallery index
      index_html = render_template(
        File.join(templates_dir, "index.html.erb"),
        entries:,
        series:,
        collections:,
        named_collections:,
        other_collection:,
        has_sequences: !sequences.empty?,
        has_series: !series.empty?,
        built_at:,
        media_manifest_url:,
        repo_url:
      )
      File.write(File.join(out_dir, "index.html"), index_html, encoding: "UTF-8")

      # Render dedicated Series directory and live polyptych pages
      unless series.empty?
        series_index_html = render_template(
          File.join(templates_dir, "series_index.html.erb"),
          series:,
          built_at:,
          repo_url:
        )
        File.write(File.join(out_dir, "series", "index.html"), series_index_html, encoding: "UTF-8")

        series.each_with_index do |series_entry, idx|
          prev_series = idx.positive? ? series[idx - 1] : nil
          next_series = idx < series.length - 1 ? series[idx + 1] : nil
          dest_dir = File.join(out_dir, "series", series_entry.slug)
          FileUtils.mkdir_p(dest_dir)

          page_html = render_template(
            File.join(templates_dir, "series.html.erb"),
            entry: series_entry,
            prev_series:,
            next_series:,
            built_at:,
            repo_url:
          )
          File.write(File.join(dest_dir, "index.html"), page_html, encoding: "UTF-8")
        end
      end

      # Copy per-entry assets and render viewer shell pages
      entries.each_with_index do |entry, idx|
        prev_entry = idx.positive? ? entries[idx - 1] : nil
        next_entry = idx < entries.length - 1 ? entries[idx + 1] : nil

        if entry.sequence?
          dest_dir = File.join(out_dir, "sequences", entry.slug)
          FileUtils.mkdir_p(dest_dir)

          export_dir = File.join(exports_dir, "sequences", entry.slug)
          FileUtils.cp(File.join(export_dir, "player.html"), File.join(dest_dir, "player.html")) if entry.has_player
          FileUtils.cp(File.join(export_dir, "preview.svg"), File.join(dest_dir, "preview.svg")) if entry.has_svg

          template_name = "sequence.html.erb"
          extra_locals = {}
        else
          dest_dir = File.join(out_dir, "sketches", entry.slug)
          FileUtils.mkdir_p(dest_dir)

          export_dir = File.join(exports_dir, entry.slug)
          svg_src = File.join(export_dir, "#{entry.slug}.svg")
          html_src = File.join(export_dir, "#{entry.slug}.html")

          FileUtils.cp(svg_src, File.join(dest_dir, "preview.svg")) if entry.has_svg
          write_gallery_html(html_src, File.join(dest_dir, "art.html")) if entry.has_html

          template_name = "sketch.html.erb"
          extra_locals = { series_membership: series_by_sketch_slug[entry.slug] }
        end

        page_html = render_template(
          File.join(templates_dir, template_name),
          entry:,
          prev_entry:,
          next_entry:,
          built_at:,
          media_manifest_url:,
          repo_url:,
          **extra_locals
        )
        File.write(File.join(dest_dir, "index.html"), page_html, encoding: "UTF-8")
      end

      BuildResult.new(out_dir:, entries:, sketches:, sequences:, series:, collections:)
    end

    def default_repo_url(env: ENV, repo_dir: Studio::ROOT)
      override = env["ASOBI_REPO_URL"].to_s.strip
      return normalize_repo_url(override) || override unless override.empty?

      gh_repo = env["GITHUB_REPOSITORY"].to_s.strip
      unless gh_repo.empty?
        server = env["GITHUB_SERVER_URL"].to_s.strip
        server = "https://github.com" if server.empty?
        return "#{server.chomp('/')}/#{gh_repo}"
      end

      if repo_dir && Dir.exist?(repo_dir)
        out, _err, status = Open3.capture3("git", "-C", repo_dir, "remote", "get-url", "origin")
        normalized = status.success? ? normalize_repo_url(out) : nil
        return normalized if normalized
      end

      DEFAULT_REPO_URL
    end

    def normalize_repo_url(raw)
      text = raw.to_s.strip
      return nil if text.empty?

      url =
        case text
        when %r{\Agit@([^:/\s]+):(.+?)\z}, %r{\Assh://(?:[^@\s]+@)?([^/\s]+)(?::\d+)?/(.+?)\z}
          "https://#{Regexp.last_match(1)}/#{Regexp.last_match(2)}"
        when %r{\A(https?://)(?:[^/\s@]+@)?(.+)\z}
          "#{Regexp.last_match(1)}#{Regexp.last_match(2)}"
        else
          return nil
        end

      url.chomp("/").delete_suffix(".git")
    end

    def load_entry(sketch_path, exports_dir:, git_times: {}, now: Time.now)
      sketch_dir = File.dirname(sketch_path)
      slug = Studio::Exporter.slug_for(sketch_path)
      spec_path = File.join(sketch_dir, "SPEC.md")

      spec_text = File.file?(spec_path) ? File.read(spec_path, encoding: "UTF-8") : ""
      source_code = File.read(sketch_path, encoding: "UTF-8")
      meta = parse_spec(spec_text, slug:, now:)
      modified_at = resolve_modified_at(meta:, piece_dir: sketch_dir, git_times:, now:)

      export_dir = File.join(exports_dir, slug)
      svg_path = File.join(export_dir, "#{slug}.svg")
      html_path = File.join(export_dir, "#{slug}.html")

      has_svg = File.file?(svg_path)
      has_html = File.file?(html_path)

      raise "Missing exported files for '#{slug}' in #{export_dir}. Run `bin/export` first." unless has_svg || has_html

      SketchEntry.new(
        slug:,
        title: meta[:title],
        collections: meta[:collections],
        created: meta[:created],
        updated: meta[:updated],
        modified_at:,
        status: meta[:status],
        canvas_width: meta[:canvas_width],
        canvas_height: meta[:canvas_height],
        concept: meta[:concept],
        spec_markdown: spec_text,
        source_code:,
        has_html:,
        has_svg:,
        html_size_kb: has_html ? (File.size(html_path) / 1024.0).round(1) : nil,
        svg_size_kb: has_svg ? (File.size(svg_path) / 1024.0).round(1) : nil,
        interactive: detect_interactive(export_dir, source_code)
      )
    end

    def load_sequence_entry(sequence_path, exports_dir:, git_times: {}, now: Time.now)
      seq_dir = File.dirname(sequence_path)
      slug = File.basename(seq_dir)
      spec_path = File.join(seq_dir, "SPEC.md")

      spec_text = File.file?(spec_path) ? File.read(spec_path, encoding: "UTF-8") : ""
      meta = parse_spec(spec_text, slug:, now:)
      modified_at = resolve_modified_at(meta:, piece_dir: seq_dir, git_times:, now:)

      export_dir = File.join(exports_dir, "sequences", slug)
      player_path = File.join(export_dir, "player.html")
      svg_path = File.join(export_dir, "preview.svg")
      meta_path = File.join(export_dir, Studio::Sequence::PreviewBuilder::META_FILENAME)

      has_player = File.file?(player_path)
      has_svg = File.file?(svg_path)
      unless has_player && File.file?(meta_path)
        raise "Missing exported sequence files for '#{slug}' in #{export_dir}. Run `bin/export` first."
      end

      compiled_meta = JSON.parse(File.read(meta_path, encoding: "UTF-8"))

      rb_paths = [sequence_path]
      %w[scenes transitions].each do |subdir|
        rb_paths.concat(Dir.glob(File.join(seq_dir, subdir, "**", "*.rb")))
      end
      source_files = rb_paths.uniq.map do |path|
        content = File.read(path, encoding: "UTF-8")
        {
          rel_path:            "sequences/#{slug}/#{path.sub("#{seq_dir}/", '')}",
          content:,
          highlighted_content: highlight_ruby(content)
        }
      end

      title = spec_text.empty? ? (compiled_meta["title"] || meta[:title]) : meta[:title]

      SequenceEntry.new(
        slug:,
        title:,
        collections:    meta[:collections],
        created:        meta[:created],
        updated:        meta[:updated],
        modified_at:,
        status:         meta[:status],
        canvas_width:   compiled_meta["output_width"] || meta[:canvas_width],
        canvas_height:  compiled_meta["output_height"] || meta[:canvas_height],
        concept:        meta[:concept],
        spec_markdown:  spec_text,
        source_files:,
        scene_count:    compiled_meta["scene_count"],
        total_duration: compiled_meta["total_duration"],
        total_frames:   compiled_meta["total_frames"],
        fps:            compiled_meta["fps"],
        has_player:,
        has_svg:,
        player_size_kb: has_player ? (File.size(player_path) / 1024.0).round(1) : nil,
        svg_size_kb:    has_svg ? (File.size(svg_path) / 1024.0).round(1) : nil
      )
    end

    def parse_spec(spec_text, slug:, now: Time.now)
      title = spec_text[/^#\s+(.+)$/, 1]&.strip || slug.split("-").map(&:capitalize).join(" ")
      created_raw = spec_text[/^-\s+\*\*Created\*\*:\s*`?([^`\n]+)`?/i, 1]&.strip
      created = created_raw&.[](/\A(\d{4}-\d{2}-\d{2})/, 1)
      updated_raw = spec_text[/^-\s+\*\*Updated\*\*:\s*`?([^`\n]+)`?/i, 1]&.strip
      updated_at = parse_spec_timestamp(updated_raw, now:, end_of_day: true, allow_future: false)
      updated = updated_at&.utc&.strftime("%Y-%m-%d")
      status = spec_text[/^-\s+\*\*Status\*\*:\s*`?([^`\n]+)`?/i, 1]&.strip

      canvas_match = spec_text.match(%r{^-\s+\*\*Canvas(?:\s*/\s*Paper)?\*\*:\s*.*?\[(\d+)\s*,\s*(\d+)\]}i)
      canvas_width = canvas_match ? Integer(canvas_match[1], 10) : nil
      canvas_height = canvas_match ? Integer(canvas_match[2], 10) : nil

      concept_block = spec_text[/^##\s+Concept\s*\n+(.+?)(?=\n##\s+|\z)/m, 1]&.strip || ""
      concept = strip_markdown(concept_block.split(/\n\s*\n/).first.to_s)

      {
        title:,
        collections: parse_collections(spec_text),
        series: parse_series_label(spec_text),
        created:,
        created_raw:,
        updated:,
        updated_at:,
        status:,
        canvas_width:,
        canvas_height:,
        concept:
      }
    end

    def parse_collections(spec_text)
      header = spec_text.split(/^##\s/, 2).first.to_s
      raw = header[COLLECTIONS_LINE_RE, 1]
      return [] unless raw

      raw.split(",").filter_map do |token|
        name = token.strip.gsub(/\A[`"'*_\s]+|[`"'*_\s]+\z/, "")
        next if name.empty? || IGNORED_COLLECTION_TOKENS.include?(name.downcase)

        slug = slugify_collection(name)
        slug.empty? ? nil : CollectionRef.new(slug:, name:)
      end.uniq(&:slug)
    end

    def slugify_collection(name)
      name.to_s.downcase.gsub("&", " and ").gsub(/[^a-z0-9]+/, "-").gsub(/\A-+|-+\z/, "")
    end

    def detect_interactive(export_dir, source_code)
      meta_path = File.join(export_dir, Studio::Exporter::META_FILENAME)
      if File.file?(meta_path)
        meta = JSON.parse(File.read(meta_path, encoding: "UTF-8"))
        return meta["interactive"] == true if meta.is_a?(Hash) && meta.key?("interactive")
      end
      source_code.match?(INTERACTIVE_SOURCE_RE)
    rescue JSON::ParserError
      source_code.match?(INTERACTIVE_SOURCE_RE)
    end

    # Pick one canonical display name per slug across all pieces and rebuild refs.
    def build_canonical_collection_map(entries)
      spellings = Hash.new { |h, k| h[k] = Hash.new(0) }
      entries.each { |e| e.collections.each { |c| spellings[c.slug][c.name] += 1 } }
      spellings.transform_values do |counts|
        best = counts.min_by { |name, n| [-n, name.match?(/[A-Z]/) ? 0 : 1, name] }.first
        best == best.downcase ? best.split(/(\s+)/).map(&:capitalize).join : best
      end
    end

    def normalize_collection_names_with_map(entries)
      canonical = build_canonical_collection_map(entries)
      normalized = entries.map do |e|
        e.with(collections: e.collections.map { |c| CollectionRef.new(slug: c.slug, name: canonical[c.slug]) })
      end
      [normalized, canonical]
    end

    def normalize_collection_names(entries)
      normalize_collection_names_with_map(entries).first
    end

    def summarize_collections(entries)
      groups = Hash.new { |h, k| h[k] = [] }
      names = {}
      entries.each do |e|
        e.collections.each do |c|
          groups[c.slug] << e
          names[c.slug] = c.name
        end
      end
      named = groups.map do |slug, members|
        CollectionSummary.new(
          slug:, name: names[slug], count: members.size,
          latest_epoch: members.map(&:modified_at_epoch).max || 0,
          latest_created: members.map { |m| m.created || "" }.max || "",
          other: false
        )
      end
      named = named.sort_by do |c|
        created_num = c.latest_created.empty? ? 0 : Integer(c.latest_created.delete("-"), 10)
        [-c.latest_epoch, -created_num, -c.count, c.slug]
      end
      untagged = entries.count { |e| e.collections.empty? }
      other =
        if untagged.positive?
          CollectionSummary.new(
            slug: OTHER_COLLECTION_SLUG, name: OTHER_COLLECTION_NAME,
            count: untagged, latest_epoch: 0, latest_created: "", other: true
          )
        end
      [named, other]
    end

    DATE_ONLY_RE = /\A(\d{4}-\d{2}-\d{2})\z/
    ISO_TIMESTAMP_RE = /\A\d{4}-\d{2}-\d{2}[T\s]\d{2}:\d{2}/

    def parse_spec_timestamp(raw, now: Time.now, end_of_day: false, allow_future: false)
      return nil if raw.nil? || raw.empty?

      if raw.match?(DATE_ONLY_RE)
        date = Date.iso8601(raw)
        return nil if !allow_future && date > now.to_date

        if end_of_day
          eod = Time.utc(date.year, date.month, date.day, 23, 59, 59)
          return allow_future ? eod : [eod, now.utc].min
        end
        return Time.utc(date.year, date.month, date.day, 0, 0, 0)
      end

      return nil unless raw.match?(ISO_TIMESTAMP_RE)

      parsed = Time.parse(raw).utc
      return nil if !allow_future && parsed > now.utc

      parsed
    rescue ArgumentError
      nil
    end

    def resolve_modified_at(meta:, piece_dir:, git_times:, now: Time.now)
      return meta[:updated_at] if meta[:updated_at]

      real_dir = File.exist?(piece_dir) ? File.realpath(piece_dir) : piece_dir
      return git_times[real_dir] if git_times[real_dir]

      parse_spec_timestamp(meta[:created_raw] || meta[:created], now:, end_of_day: false, allow_future: true)
    end

    def collect_git_modified_times(sketches_dir:, sequences_dir:, series_dir: nil, bulk_limit: BULK_COMMIT_PIECE_LIMIT)
      probe_dir = [sketches_dir, sequences_dir, series_dir, File.dirname(sketches_dir)].find { |d| d && Dir.exist?(d) }
      return {} unless probe_dir

      top_out, _err, status = Open3.capture3("git", "-C", probe_dir, "rev-parse", "--show-toplevel")
      return {} unless status.success?

      repo_root = File.realpath(top_out.strip)
      rel_roots = [sketches_dir, sequences_dir, series_dir].filter_map do |dir|
        next unless dir && Dir.exist?(dir)

        real = File.realpath(dir)
        prefix = "#{repo_root}/"
        real.start_with?(prefix) ? real.delete_prefix(prefix) : nil
      end
      return {} if rel_roots.empty?

      times = git_log_modified_times(repo_root:, rel_roots:, bulk_limit:)
      merge_dirty_working_tree_times!(times, repo_root:, rel_roots:)
      times
    end

    def git_log_modified_times(repo_root:, rel_roots:, bulk_limit:)
      log_out, _err, status = Open3.capture3(
        "git", "-C", repo_root,
        "log", "--format=COMMIT %ct", "--name-only", "--", *rel_roots
      )
      return {} unless status.success?

      filtered = {}
      unfiltered = {}
      current_time = nil
      commit_pieces = {}

      flush_commit = lambda do
        return if current_time.nil? || commit_pieces.empty?

        pieces = commit_pieces.keys
        pieces.each { |piece_dir| unfiltered[piece_dir] ||= current_time }
        pieces.each { |piece_dir| filtered[piece_dir] ||= current_time } if pieces.size <= bulk_limit
      end

      log_out.each_line do |line|
        stripped = line.strip
        next if stripped.empty?

        if stripped.start_with?("COMMIT ")
          flush_commit.call
          epoch = Integer(stripped.delete_prefix("COMMIT "), 10)
          current_time = Time.at(epoch).utc
          commit_pieces = {}
        elsif (piece_dir = piece_dir_for_rel_path(stripped, repo_root:, rel_roots:))
          commit_pieces[piece_dir] = true
        end
      end
      flush_commit.call

      unfiltered.merge(filtered)
    rescue ArgumentError
      {}
    end

    def merge_dirty_working_tree_times!(times, repo_root:, rel_roots:)
      status_out, _err, status = Open3.capture3(
        "git", "-C", repo_root,
        "status", "--porcelain", "-uall", "--", *rel_roots
      )
      return unless status.success?

      status_out.each_line do |line|
        next if line.length < 4

        rel_path = line[3..].strip
        rel_path = rel_path.split(" -> ").last if rel_path.include?(" -> ")
        piece_dir = piece_dir_for_rel_path(rel_path, repo_root:, rel_roots:)
        next unless piece_dir

        abs_path = File.join(repo_root, rel_path)
        next unless File.file?(abs_path)

        mtime = File.mtime(abs_path).utc
        times[piece_dir] = mtime if times[piece_dir].nil? || mtime > times[piece_dir]
      end
    end

    def piece_dir_for_rel_path(rel_path, repo_root:, rel_roots:)
      root = rel_roots.find { |r| rel_path.start_with?("#{r}/") }
      return nil unless root

      rest = rel_path.delete_prefix("#{root}/")
      slug = rest.split("/", 2).first
      return nil if slug.nil? || slug.empty?

      File.join(repo_root, root, slug)
    end

    PLAYER_MOUNT_PATTERN = 'AsobiPlayer.mount(document.getElementById("stage")).update('
    PLAYER_MOUNT_GALLERY = <<~JS.strip
      const __asobiGalleryPlayer = AsobiPlayer.mount(document.getElementById("stage"), { controls: false, keys: false });
      window.addEventListener("message", function (event) {
        if (event.source !== window.parent || event.origin !== window.location.origin) return;
        const msg = event.data;
        if (msg && msg.type === "clock" && msg.id === "series-wall") __asobiGalleryPlayer.follow(msg);
      });
      __asobiGalleryPlayer.update(
    JS

    def write_gallery_html(src_path, dest_path)
      html = File.read(src_path, encoding: "UTF-8")
      raise "Expected asobi player mount call not found in #{src_path}" unless html.include?(PLAYER_MOUNT_PATTERN)

      patched = html.sub(PLAYER_MOUNT_PATTERN, PLAYER_MOUNT_GALLERY)
      File.write(dest_path, patched, encoding: "UTF-8")
    end

    RUBY_LEXER = Rouge::Lexers::Ruby.new
    ROUGE_FORMATTER = Rouge::Formatters::HTML.new
    HEX_COLOR_RE = /\#(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})/
    SPEC_HEX_CODE_RE = %r{<code>(#{HEX_COLOR_RE})</code>}
    RUBY_HEX_STRING_RE = %r{<span class="(s1|s2)">(["'])(#{HEX_COLOR_RE})\2</span>}

    def highlight_ruby(code)
      return "" if code.nil? || code.empty?

      decorate_ruby_hex_swatches(ROUGE_FORMATTER.format(RUBY_LEXER.lex(code)))
    end

    def render_spec_markdown(text)
      return "" if text.nil? || text.empty?

      html = Kramdown::Document.new(
        text,
        input:              "GFM",
        hard_wrap:          false,
        auto_ids:           false,
        syntax_highlighter: :rouge
      ).to_html

      html = html.gsub(/<a href="([^"]+)">/) do
        url = rewrite_spec_link(Regexp.last_match(1))
        attrs = url.start_with?("http://", "https://") ? ' target="_blank" rel="noopener noreferrer"' : ""
        %(<a href="#{url}"#{attrs}>)
      end

      decorate_spec_hex_swatches(html)
    end

    def hex_swatch_span(hex)
      %(<span class="hex-swatch" style="--swatch: #{hex}" aria-hidden="true"></span>)
    end

    def decorate_spec_hex_swatches(html)
      html.gsub(SPEC_HEX_CODE_RE) do
        hex = Regexp.last_match(1)
        %(<code class="hex-code">#{hex_swatch_span(hex)}#{hex}</code>)
      end
    end

    def decorate_ruby_hex_swatches(html)
      html.gsub(RUBY_HEX_STRING_RE) do
        token_class = Regexp.last_match(1)
        quote = Regexp.last_match(2)
        hex = Regexp.last_match(3)
        %(<span class="#{token_class}">#{hex_swatch_span(hex)}#{quote}#{hex}#{quote}</span>)
      end
    end

    PALETTE_CONST_RE = /\bPalettes::(MIDNIGHT_NEON|SUMI_GOLD|SOLAR_DRIFT|OCEAN_GLASS|BOTANICAL|CYBER_ROSE)\b/
    PALETTE_BG_RE = /\bPalettes\.bg\(\s*:([a-z_]+)\s*\)/
    NEUTRAL_CHROMA_THRESHOLD = 0.045

    def extract_palette_colors(*texts)
      found = []

      texts.compact.each do |text|
        text.scan(/(?<![&#0-9a-fA-F])#([0-9a-fA-F]{6})\b/) do |match|
          found << "##{match[0].downcase}"
        end

        text.scan(PALETTE_CONST_RE) do |match|
          const_name = match[0]
          found.concat(Studio::Palettes.const_get(const_name).map(&:downcase))
        end

        text.scan(PALETTE_BG_RE) do |match|
          bg_hex = Studio::Palettes::BACKGROUNDS[match[0].to_sym]
          found << bg_hex.downcase if bg_hex
        end
      end

      sort_palette_colors(found.uniq)
    end

    def sort_palette_colors(colors)
      colors.sort_by do |hex|
        l, a, b = Studio::Color.rgb_to_oklab(Studio::Color.hex_to_rgb(hex))
        chroma = Math.hypot(a, b)
        if chroma < NEUTRAL_CHROMA_THRESHOLD
          [0, 0, l, 0.0, hex]
        else
          hue_deg = (Math.atan2(b, a) * 180.0 / Math::PI) % 360.0
          hue_bucket = (hue_deg / 30.0).floor
          [1, hue_bucket, l, hue_deg, hex]
        end
      end
    end

    def rewrite_spec_link(url)
      case url
      when %r{\A(\.\./[^/\s#?]+)/SPEC\.md\z}, %r{\A(\.\./[^/\s#?]+)/SERIES\.md\z}
        "#{Regexp.last_match(1)}/"
      when %r{\A(?:\.\./)+((?:sketches|sequences)/[^/\s#?]+)/SPEC\.md\z},
           %r{\A(?:\.\./)+(series/[^/\s#?]+)/SERIES\.md\z}
        "../../#{Regexp.last_match(1)}/"
      else
        url
      end
    end

    def strip_markdown(text)
      text
        .gsub(/\[([^\]]+)\]\([^)]+\)/, '\1')
        .gsub(/`([^`]+)`/, '\1')
        .gsub(/\*\*([^*]+)\*\*/, '\1')
        .gsub(/\*([^*]+)\*/, '\1')
        .gsub(/\s+/, " ")
        .strip
    end

    def render_template(template_path, **locals)
      context = TemplateContext.new(locals, File.dirname(template_path))
      template = File.read(template_path, encoding: "UTF-8")
      ERB.new(template, trim_mode: "-").result(context.template_binding)
    end

    # Clean binding scope for ERB templates with HTML escaping and partial helper.
    class TemplateContext
      def initialize(locals, template_dir = nil)
        @template_dir = template_dir
        locals.each do |key, value|
          define_singleton_method(key) { value }
        end
      end

      def h(value)
        CGI.escapeHTML(value.to_s)
      end

      def render_partial(name, **locals)
        path = File.join(@template_dir, "_#{name}.html.erb")
        SiteBuilder.render_template(path, **locals)
      end

      def template_binding
        binding
      end
    end
  end
end

require_relative "site_builder/series"
