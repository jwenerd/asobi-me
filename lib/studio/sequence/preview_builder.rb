# frozen_string_literal: true

require "cgi"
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

      Result = Data.define(
        :slug,
        :html_path,
        :player_path,
        :svg_path,
        :total_frames,
        :total_duration,
        :segments_count,
        :scene_count
      )

      module_function

      # Compiles `sequence`, renders any uncached segments, and writes `preview.html`,
      # `player.html`, `preview.svg`, and `.preview-meta.json`.
      # Pass `force: true` to ignore `.cache/*.json` segments.
      def build(sequence, out_root: File.join(Studio::EXPORTS_DIR, "sequences"), force: false)
        compiled = sequence.compile
        stage = sequence.stage
        out_dir = File.join(out_root, sequence.slug)
        cache_dir = File.join(out_dir, ".cache")
        FileUtils.mkdir_p(cache_dir)

        rendered_segments = compiled.segments.map do |seg|
          digest = FrameRenderer.segment_digest(seg, sequence:)
          cache_path = File.join(cache_dir, "#{seg.id}_#{digest}.json")

          if !force && File.file?(cache_path)
            JSON.parse(File.read(cache_path, encoding: "UTF-8"))
          else
            data = FrameRenderer.render_segment(seg, stage:)
            File.write(cache_path, JSON.generate(data), encoding: "UTF-8")
            data
          end
        end

        payload = {
          "slug"         => sequence.slug,
          "title"        => sequence.title,
          "fps"          => stage.fps,
          "total_frames" => compiled.total_frames,
          "segments"     => rendered_segments
        }

        # Escape `<` so SVG payloads inside inline `<script>` JSON cannot close the tag prematurely.
        payload_json = JSON.generate(payload).gsub("<", "\\u003c")

        html_path = File.join(out_dir, "preview.html")
        File.write(
          html_path,
          render_template(sequence:, stage:, compiled:, payload_json:, mode: :studio),
          encoding: "UTF-8"
        )

        player_path = File.join(out_dir, "player.html")
        File.write(
          player_path,
          render_template(sequence:, stage:, compiled:, payload_json:, mode: :gallery),
          encoding: "UTF-8"
        )

        svg_path = File.join(out_dir, "preview.svg")
        render_poster_svg(sequence, svg_path)

        scene_count = compiled.scene_segments.size
        meta = {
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
        File.write(File.join(out_dir, META_FILENAME), "#{JSON.pretty_generate(meta)}\n", encoding: "UTF-8")

        Result.new(
          slug:           sequence.slug,
          html_path:,
          player_path:,
          svg_path:,
          total_frames:   compiled.total_frames,
          total_duration: compiled.total_duration,
          segments_count: compiled.segments.size,
          scene_count:
        )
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
        Asobi.art(pic).save(svg_path, **svg_opts)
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
