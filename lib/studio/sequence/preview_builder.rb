# frozen_string_literal: true

require "cgi"
require "digest"
require "erb"
require "fileutils"
require "json"

module Studio
  class Sequence
    # Builds the self-contained chunked Timeline Player HTML (`exports/sequences/<slug>/preview.html`),
    # gallery embed player (`player.html`), pure-Ruby SVG hero still (`preview.svg`), and
    # compiled metadata (`.preview-meta.json`), caching segments in `.cache/<seg_id>_<digest>.json`.
    module PreviewBuilder
      TEMPLATE_PATH = File.join(Studio::ROOT, "templates", "sequence", "preview.html.erb")
      META_FILENAME = ".preview-meta.json"
      PREVIEW_CACHE_VERSION = "preview-v1"

      Result = Data.define(
        :slug,
        :html_path,
        :player_path,
        :svg_path,
        :total_frames,
        :total_duration,
        :segments_count,
        :scene_count,
        :cached
      )

      module_function

      # Compiles `sequence`, renders any uncached segments, and writes `preview.html`,
      # `player.html`, `preview.svg`, and `.preview-meta.json`.
      # Pass `force: true` to ignore cached preview outputs and `.cache/*.json` segments.
      def build(sequence, out_root: File.join(Studio::EXPORTS_DIR, "sequences"), force: false)
        compiled = sequence.compile
        stage = sequence.stage
        out_dir = File.join(out_root, sequence.slug)
        cache_dir = File.join(out_dir, ".cache")
        FileUtils.mkdir_p(cache_dir)

        segment_entries = compiled.segments.map do |seg|
          digest = FrameRenderer.segment_digest(seg, sequence:)
          [seg, digest, "#{seg.id}_#{digest}.json"]
        end

        html_path = File.join(out_dir, "preview.html")
        player_path = File.join(out_dir, "player.html")
        svg_path = File.join(out_dir, "preview.svg")
        meta_path = File.join(out_dir, META_FILENAME)
        scene_count = compiled.scene_segments.size
        digest = preview_digest(sequence:, stage:, segment_entries:)

        prune_segment_cache!(cache_dir, valid_filenames: segment_entries.map { |(_, _, filename)| filename })

        if !force && valid_preview_cache?(meta_path:, digest:, outputs: [html_path, player_path, svg_path])
          return Result.new(
            slug:           sequence.slug,
            html_path:,
            player_path:,
            svg_path:,
            total_frames:   compiled.total_frames,
            total_duration: compiled.total_duration,
            segments_count: compiled.segments.size,
            scene_count:,
            cached:         true
          )
        end

        rendered_segments = segment_entries.map do |seg, _seg_digest, filename|
          cache_path = File.join(cache_dir, filename)

          if !force && File.file?(cache_path)
            JSON.parse(File.read(cache_path, encoding: "UTF-8"))
          else
            data = FrameRenderer.render_segment(seg, stage:)
            File.write(cache_path, JSON.generate(data), encoding: "UTF-8")
            data
          end
        end

        hoisted_segments, shared_defs = Studio::Materials::SvgComposer.extract_shared_media_from_segments(
          rendered_segments
        )

        payload = {
          "slug"         => sequence.slug,
          "title"        => sequence.title,
          "fps"          => stage.fps,
          "total_frames" => compiled.total_frames,
          "segments"     => hoisted_segments
        }

        # Escape `<` so SVG payloads inside inline `<script>` JSON cannot close the tag prematurely.
        payload_json = JSON.generate(payload).gsub("<", "\\u003c")

        studio_html = render_template(sequence:, stage:, compiled:, payload_json:, mode: :studio)
        gallery_html = render_template(sequence:, stage:, compiled:, payload_json:, mode: :gallery)
        unless shared_defs.empty?
          studio_html = Studio::Materials::SvgComposer.inject_shared_media_defs(studio_html, shared_defs)
          gallery_html = Studio::Materials::SvgComposer.inject_shared_media_defs(gallery_html, shared_defs)
        end

        File.write(html_path, studio_html, encoding: "UTF-8")
        File.write(player_path, gallery_html, encoding: "UTF-8")

        render_poster_svg(sequence, svg_path)

        meta = {
          "preview_digest" => digest,
          "slug"           => sequence.slug,
          "title"          => sequence.title,
          "preset"         => stage.preset&.to_s,
          "fps"            => stage.fps,
          "output_width"   => stage.output_width,
          "output_height"  => stage.output_height,
          "paper"          => stage.paper,
          "scene_count"    => scene_count,
          "segments_count" => compiled.segments.size,
          "total_frames"   => compiled.total_frames,
          "total_duration" => compiled.total_duration,
          "loop"           => sequence.loop?
        }
        File.write(meta_path, "#{JSON.pretty_generate(meta)}\n", encoding: "UTF-8")

        Result.new(
          slug:           sequence.slug,
          html_path:,
          player_path:,
          svg_path:,
          total_frames:   compiled.total_frames,
          total_duration: compiled.total_duration,
          segments_count: compiled.segments.size,
          scene_count:,
          cached:         false
        )
      end

      def preview_digest(sequence:, stage:, segment_entries:)
        sha = Digest::SHA256.new
        poster = sequence.poster_spec
        sha.update("#{PREVIEW_CACHE_VERSION}|#{sequence.slug}|#{sequence.title}|")
        sha.update("preset=#{stage.preset}|paper=#{stage.paper.join('x')}|scale=#{stage.scale}|")
        sha.update("fps=#{stage.fps}|grain=#{stage.grain}|loop=#{sequence.loop?}|")
        sha.update("fx=#{stage.canvas_effect.cache_key}|") if stage.canvas_effect
        sha.update("poster=#{poster[:scene_entry][:name]}@#{format('%.6f', poster[:t])}\n")

        segment_entries.each do |seg, seg_digest, _filename|
          sha.update("#{seg.id}:#{seg_digest}\n")
        end

        [TEMPLATE_PATH, __FILE__].each do |file|
          next unless File.file?(file)

          sha.update(file.sub("#{Studio::ROOT}/", ""))
          sha.update("\0")
          sha.file(file)
          sha.update("\0")
        end

        sha.hexdigest
      end

      def valid_preview_cache?(meta_path:, digest:, outputs:)
        return false unless File.file?(meta_path)
        return false unless outputs.all? { |path| File.file?(path) }

        meta = JSON.parse(File.read(meta_path, encoding: "UTF-8"))
        meta["preview_digest"] == digest
      rescue JSON::ParserError
        false
      end

      def prune_segment_cache!(cache_dir, valid_filenames:)
        return [] unless Dir.exist?(cache_dir)

        valid = valid_filenames.to_h { |name| [name, true] }
        removed = []

        Dir.children(cache_dir).sort.each do |entry|
          next unless entry.end_with?(".json")
          next if valid[entry]

          FileUtils.rm_f(File.join(cache_dir, entry))
          removed << entry
        end

        removed
      end

      def render_poster_svg(sequence, svg_path)
        stage = sequence.stage
        spec = sequence.poster_spec
        scene = spec[:scene_entry][:scene]
        pic = Asobi::Memo.during { scene.render(spec[:t]) }
        svg_opts = {
          on:    scene.background,
          paper: stage.paper,
          grain: stage.grain || nil
        }.compact
        if stage.canvas_effect
          svg = Studio::Effects::SvgCompositor.apply(
            Asobi::SVG.document(Asobi.art(pic), **svg_opts),
            stage.canvas_effect,
            view_box: stage.view_box,
            t:        spec[:t],
            frame:    0
          )
          File.write(svg_path, svg, encoding: "UTF-8")
        else
          Asobi.art(pic).save(svg_path, **svg_opts)
        end
        svg_path
      end

      def prune!(valid_slugs:, out_root: File.join(Studio::EXPORTS_DIR, "sequences"))
        return [] unless Dir.exist?(out_root)

        valid = valid_slugs.map(&:to_s)
        removed = []

        Dir.children(out_root).sort.each do |entry|
          next if entry.start_with?(".")

          full_path = File.join(out_root, entry)
          next unless File.directory?(full_path)
          next if valid.include?(entry)

          FileUtils.rm_rf(full_path)
          removed << entry
        end

        removed
      end

      def render_template(sequence:, stage:, compiled:, payload_json:, mode: :studio)
        ctx = TemplateContext.new(sequence:, stage:, compiled:, payload_json:, mode:)
        template = File.read(TEMPLATE_PATH, encoding: "UTF-8")
        ERB.new(template, trim_mode: "-").result(ctx.template_binding)
      end

      # Isolated ERB evaluation scope exposing template locals and HTML escaping helper `#h`.
      class TemplateContext
        def initialize(locals)
          locals.each do |key, value|
            define_singleton_method(key) { value }
          end
        end

        def h(value)
          CGI.escapeHTML(value.to_s)
        end

        def template_binding = binding
      end
    end
  end
end
