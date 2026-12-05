# frozen_string_literal: true

require "cgi"
require "erb"
require "fileutils"
require "json"

module Studio
  class Sequence
    # Builds the self-contained chunked Timeline Player HTML (`exports/sequences/<slug>/preview.html`).
    # Caches rendered segment SVG frames per SHA256 digest in `.cache/<seg_id>_<digest>.json`.
    module PreviewBuilder
      TEMPLATE_PATH = File.join(Studio::ROOT, "templates", "sequence", "preview.html.erb")

      Result = Data.define(:slug, :html_path, :total_frames, :total_duration, :segments_count)

      module_function

      # Compiles `sequence`, renders any uncached segments, and writes `preview.html`.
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
        html = render_template(sequence:, stage:, compiled:, payload_json:)
        html_path = File.join(out_dir, "preview.html")
        File.write(html_path, html, encoding: "UTF-8")

        Result.new(
          slug:           sequence.slug,
          html_path:,
          total_frames:   compiled.total_frames,
          total_duration: compiled.total_duration,
          segments_count: compiled.segments.size
        )
      end

      def render_template(sequence:, stage:, compiled:, payload_json:)
        ctx = TemplateContext.new(sequence:, stage:, compiled:, payload_json:)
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
