# frozen_string_literal: true

require "cgi"
require "erb"
require "fileutils"
require "json"
require "kramdown"
require "kramdown-parser-gfm"
require "rouge"
require "time"

module Studio
  # Assembles a self-contained static gallery site in `_site/` from
  # `sketches/<slug>/{sketch.rb,SPEC.md}`, `sequences/<slug>/{sequence.rb,SPEC.md}`,
  # and exported assets in `exports/`.
  module SiteBuilder
    DEFAULT_MEDIA_MANIFEST_URL = "https://storage.googleapis.com/asobi-me-agent-media/manifest.json"

    SketchEntry = Data.define(
      :slug,
      :title,
      :category,
      :created,
      :status,
      :canvas_width,
      :canvas_height,
      :concept,
      :spec_markdown,
      :source_code,
      :has_html,
      :has_svg,
      :html_size_kb,
      :svg_size_kb
    ) do
      def sequence? = false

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
        has_html && category != "interactive"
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
      :category,
      :created,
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
      def sequence? = true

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

    BuildResult = Data.define(:out_dir, :entries, :sketches, :sequences)

    module_function

    def build(
      out_dir: Studio::SITE_DIR,
      sketches_dir: Studio::SKETCHES_DIR,
      sequences_dir: Studio::SEQUENCES_DIR,
      exports_dir: Studio::EXPORTS_DIR,
      templates_dir: File.join(Studio::TEMPLATES_DIR, "site"),
      only_slug: nil,
      media_manifest_url: ENV.fetch("ASOBI_MEDIA_MANIFEST_URL", DEFAULT_MEDIA_MANIFEST_URL)
    )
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

      sketches = sketch_paths.map { |path| load_entry(path, exports_dir:) }
      sequences = sequence_paths.map { |path| load_sequence_entry(path, exports_dir:) }

      entries = (sketches + sequences).sort_by { |e| [e.created || "", e.slug] }.reverse

      FileUtils.rm_rf(out_dir)
      FileUtils.mkdir_p(File.join(out_dir, "assets"))
      FileUtils.mkdir_p(File.join(out_dir, "sketches"))
      FileUtils.mkdir_p(File.join(out_dir, "sequences")) unless sequences.empty?

      # Prevent GitHub Pages from running Jekyll on the pre-built site.
      File.write(File.join(out_dir, ".nojekyll"), "", encoding: "UTF-8")

      # Copy stylesheet
      FileUtils.cp(
        File.join(templates_dir, "style.css"),
        File.join(out_dir, "assets", "style.css")
      )

      built_at = Time.now.utc.strftime("%Y-%m-%d %H:%M UTC")
      categories = entries.map(&:category).uniq.sort

      # Render gallery index
      index_html = render_template(
        File.join(templates_dir, "index.html.erb"),
        entries:,
        categories:,
        has_sequences: !sequences.empty?,
        built_at:,
        media_manifest_url:
      )
      File.write(File.join(out_dir, "index.html"), index_html, encoding: "UTF-8")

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
        else
          dest_dir = File.join(out_dir, "sketches", entry.slug)
          FileUtils.mkdir_p(dest_dir)

          export_dir = File.join(exports_dir, entry.slug)
          svg_src = File.join(export_dir, "#{entry.slug}.svg")
          html_src = File.join(export_dir, "#{entry.slug}.html")

          FileUtils.cp(svg_src, File.join(dest_dir, "preview.svg")) if entry.has_svg
          write_gallery_html(html_src, File.join(dest_dir, "art.html")) if entry.has_html

          template_name = "sketch.html.erb"
        end

        page_html = render_template(
          File.join(templates_dir, template_name),
          entry:,
          prev_entry:,
          next_entry:,
          built_at:,
          media_manifest_url:
        )
        File.write(File.join(dest_dir, "index.html"), page_html, encoding: "UTF-8")
      end

      BuildResult.new(out_dir:, entries:, sketches:, sequences:)
    end

    def load_entry(sketch_path, exports_dir:)
      sketch_dir = File.dirname(sketch_path)
      slug = Studio::Exporter.slug_for(sketch_path)
      spec_path = File.join(sketch_dir, "SPEC.md")

      spec_text = File.file?(spec_path) ? File.read(spec_path, encoding: "UTF-8") : ""
      source_code = File.read(sketch_path, encoding: "UTF-8")
      meta = parse_spec(spec_text, slug:)

      export_dir = File.join(exports_dir, slug)
      svg_path = File.join(export_dir, "#{slug}.svg")
      html_path = File.join(export_dir, "#{slug}.html")

      has_svg = File.file?(svg_path)
      has_html = File.file?(html_path)

      raise "Missing exported files for '#{slug}' in #{export_dir}. Run `bin/export` first." unless has_svg || has_html

      SketchEntry.new(
        slug:,
        title: meta[:title],
        category: meta[:category],
        created: meta[:created],
        status: meta[:status],
        canvas_width: meta[:canvas_width],
        canvas_height: meta[:canvas_height],
        concept: meta[:concept],
        spec_markdown: spec_text,
        source_code:,
        has_html:,
        has_svg:,
        html_size_kb: has_html ? (File.size(html_path) / 1024.0).round(1) : nil,
        svg_size_kb: has_svg ? (File.size(svg_path) / 1024.0).round(1) : nil
      )
    end

    def load_sequence_entry(sequence_path, exports_dir:)
      seq_dir = File.dirname(sequence_path)
      slug = File.basename(seq_dir)
      spec_path = File.join(seq_dir, "SPEC.md")

      spec_text = File.file?(spec_path) ? File.read(spec_path, encoding: "UTF-8") : ""
      meta = parse_spec(spec_text, slug:)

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
        category:       "sequence",
        created:        meta[:created],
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

    def parse_spec(spec_text, slug:)
      title = spec_text[/^#\s+(.+)$/, 1]&.strip || slug.split("-").map(&:capitalize).join(" ")
      category = spec_text[/^-\s+\*\*Category\*\*:\s*`?([^`\n]+)`?/i, 1]&.strip&.downcase || "sketch"
      created = spec_text[/^-\s+\*\*Created\*\*:\s*(\d{4}-\d{2}-\d{2})/i, 1]
      status = spec_text[/^-\s+\*\*Status\*\*:\s*`?([^`\n]+)`?/i, 1]&.strip

      canvas_match = spec_text.match(%r{^-\s+\*\*Canvas(?:\s*/\s*Paper)?\*\*:\s*.*?\[(\d+)\s*,\s*(\d+)\]}i)
      canvas_width = canvas_match ? Integer(canvas_match[1], 10) : nil
      canvas_height = canvas_match ? Integer(canvas_match[2], 10) : nil

      concept_block = spec_text[/^##\s+Concept\s*\n+(.+?)(?=\n##\s+|\z)/m, 1]&.strip || ""
      concept = strip_markdown(concept_block.split(/\n\s*\n/).first.to_s)

      {
        title:,
        category:,
        created:,
        status:,
        canvas_width:,
        canvas_height:,
        concept:
      }
    end

    PLAYER_MOUNT_PATTERN = 'AsobiPlayer.mount(document.getElementById("stage")).update('
    PLAYER_MOUNT_GALLERY =
      'AsobiPlayer.mount(document.getElementById("stage"), { controls: false, keys: false }).update('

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
      when %r{\A(\.\./[^/\s#?]+)/SPEC\.md\z}
        "#{Regexp.last_match(1)}/"
      when %r{\A(?:\.\./)+((?:sketches|sequences)/[^/\s#?]+)/SPEC\.md\z}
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
      context = TemplateContext.new(locals)
      template = File.read(template_path, encoding: "UTF-8")
      ERB.new(template, trim_mode: "-").result(context.template_binding)
    end

    # Clean binding scope for ERB templates with HTML escaping helper.
    class TemplateContext
      def initialize(locals)
        locals.each do |key, value|
          define_singleton_method(key) { value }
        end
      end

      def h(value)
        CGI.escapeHTML(value.to_s)
      end

      def template_binding
        binding
      end
    end
  end
end
