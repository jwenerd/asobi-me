# frozen_string_literal: true

require "digest"
require "fileutils"
require "json"
require "open3"
require "tmpdir"

module Studio
  # Deterministic cloud/headless 2x-looping MP4 renderer for non-interactive
  # animated sketches (`sketches/*/sketch.rb`) and multi-scene sequences
  # (`sequences/*/sequence.rb`), keyed by content-addressed SHA256 digests.
  module LoopRenderer
    CACHE_VERSION    = "mp4-v1"
    DEFAULT_REPEAT   = 2
    DEFAULT_CRF      = 18
    DEFAULT_PRESET   = "medium"
    RASTERIZER_SCRIPT = File.join(__dir__, "sequence", "chrome_rasterizer.mjs")

    IGNORED_PIECE_FILES = %w[SPEC.md .DS_Store].freeze

    module_function

    def discover_targets(
      sketches_dir: Studio::SKETCHES_DIR,
      sequences_dir: Studio::SEQUENCES_DIR,
      repeat: DEFAULT_REPEAT,
      crf: DEFAULT_CRF,
      preset: DEFAULT_PRESET
    )
      targets = []

      Dir.glob(File.join(sketches_dir, "*", "sketch.rb")).each do |path|
        slug = Studio::Exporter.slug_for(path)
        targets << build_target(kind: "sketch", slug:, source_path: path, repeat:, crf:, preset:)
      end

      Dir.glob(File.join(sequences_dir, "*", "sequence.rb")).each do |path|
        slug = File.basename(File.dirname(path))
        targets << build_target(kind: "sequence", slug:, source_path: path, repeat:, crf:, preset:)
      end

      targets.sort_by { |t| [t[:kind], t[:slug]] }
    end

    def build_target(kind:, slug:, source_path:, repeat: DEFAULT_REPEAT, crf: DEFAULT_CRF, preset: DEFAULT_PRESET)
      {
        kind:        kind.to_s,
        slug:        slug.to_s,
        key:         "#{kind}/#{slug}",
        source_path: File.expand_path(source_path),
        digest:      digest_for(kind:, slug:, source_path:, repeat:, crf:, preset:)
      }
    end

    def digest_for(kind:, slug:, source_path:, repeat: DEFAULT_REPEAT, crf: DEFAULT_CRF, preset: DEFAULT_PRESET)
      sha = Digest::SHA256.new
      header = "#{CACHE_VERSION}|kind=#{kind}|slug=#{slug}|" \
               "repeat=#{Integer(repeat)}|crf=#{Integer(crf)}|preset=#{preset}\n"
      sha.update(header)

      render_files_for(source_path:).each do |file|
        rel = file.sub("#{Studio::ROOT}/", "")
        sha.update(rel)
        sha.update("\0")
        sha.file(file)
        sha.update("\0")
      end

      sha.hexdigest[0, 16]
    end

    def render_files_for(source_path:, kind: nil) # rubocop:disable Lint/UnusedMethodArgument
      piece_dir = File.dirname(File.expand_path(source_path))
      Dir.glob(File.join(piece_dir, "**", "*")).select do |f|
        File.file?(f) && !IGNORED_PIECE_FILES.include?(File.basename(f))
      end.uniq.sort
    end

    def resolve_sketch_dimensions(paper)
      w = Float(paper[0])
      h = Float(paper[1])
      raise ArgumentError, "Invalid paper dimensions: #{paper.inspect}" unless w.positive? && h.positive?

      preset_match = Studio::Stage::PRESETS.values.find do |spec|
        (spec[:paper][0] - w).abs < 1e-6 && (spec[:paper][1] - h).abs < 1e-6
      end

      if preset_match
        out_w = (w * preset_match[:scale]).round
        out_h = (h * preset_match[:scale]).round
      else
        scale = (1080.0 / [w, h].min).ceil
        out_w = w * scale
        out_h = h * scale
        max_dim = [out_w, out_h].max
        if max_dim > 1920.0
          factor = 1920.0 / max_dim
          out_w *= factor
          out_h *= factor
        end
      end

      [even_px(out_w), even_px(out_h)]
    end

    def even_px(value)
      [(Float(value) / 2.0).round * 2, 2].max
    end

    def resolve_target(target_ref, sketches_dir: Studio::SKETCHES_DIR, sequences_dir: Studio::SEQUENCES_DIR)
      ref = target_ref.to_s.strip
      if ref.include?("/")
        kind, slug = ref.split("/", 2)
        source_path = case kind
                      when "sketch" then File.join(sketches_dir, slug, "sketch.rb")
                      when "sequence" then File.join(sequences_dir, slug, "sequence.rb")
                      else raise ArgumentError, "Unknown target kind: #{kind.inspect}"
                      end
        raise ArgumentError, "Target not found: #{ref}" unless File.file?(source_path)

        return [kind, slug, File.expand_path(source_path)]
      end

      sketch_path = File.join(sketches_dir, ref, "sketch.rb")
      seq_path = File.join(sequences_dir, ref, "sequence.rb")
      return ["sketch", ref, File.expand_path(sketch_path)] if File.file?(sketch_path)
      return ["sequence", ref, File.expand_path(seq_path)] if File.file?(seq_path)

      raise ArgumentError, "Unknown sketch or sequence target: #{target_ref.inspect}"
    end

    def render_target(
      kind:,
      slug:,
      out_path:,
      repeat: DEFAULT_REPEAT,
      crf: DEFAULT_CRF,
      preset: DEFAULT_PRESET,
      sketches_dir: Studio::SKETCHES_DIR,
      sequences_dir: Studio::SEQUENCES_DIR
    )
      repeat_count = Integer(repeat)
      crf_val = Integer(crf)
      raise ArgumentError, "repeat must be a positive integer" unless repeat_count.positive?

      kind_str = kind.to_s
      source_path = case kind_str
                    when "sketch" then File.join(sketches_dir, slug, "sketch.rb")
                    when "sequence" then File.join(sequences_dir, slug, "sequence.rb")
                    else raise ArgumentError, "Unsupported kind: #{kind.inspect}"
                    end
      raise ArgumentError, "Target source not found: #{source_path}" unless File.file?(source_path)

      digest = digest_for(kind: kind_str, slug:, source_path:, repeat: repeat_count, crf: crf_val, preset:)
      key = "#{kind_str}/#{slug}"

      if kind_str == "sequence"
        render_sequence(slug:, source_path:, out_path:, digest:, repeat: repeat_count, crf: crf_val, preset:)
      else
        render_sketch(slug:, key:, source_path:, out_path:, digest:, repeat: repeat_count, crf: crf_val, preset:)
      end
    end

    def render_sketch(slug:, key:, source_path:, out_path:, digest:, repeat:, crf:, preset:)
      previous_live = ENV.fetch("ASOBI_LIVE", nil)
      ENV["ASOBI_LIVE"] = "0"
      Studio::Sketch.reset_stage!

      preview_reel = Asobi::Sketch.evaluate(source_path, preview: true)
      if preview_reel.is_a?(Hash) && preview_reel["error"]
        raise "Sketch error in #{source_path}: #{preview_reel['error']}"
      end

      shown = Asobi::Sketch.shown
      raise "Sketch #{source_path} did not call `show`" unless shown

      effect = Studio::Sketch.last_stage&.canvas_effect

      is_motion = Asobi::Reel.motion?(shown.thing)
      is_interactive = Studio::Exporter.interactive_reel?(preview_reel, song: Asobi::Sketch.song)

      return { status: "skipped", reason: "interactive", kind: "sketch", slug:, key:, digest: } if is_interactive
      return { status: "skipped", reason: "static", kind: "sketch", slug:, key:, digest: } unless is_motion

      reel_opts = shown.options.merge(renderer: :svg, song: Asobi::Sketch.song)
      reel = Asobi::Reel.of(shown.thing, **reel_opts)
      frames = reel.fetch("frames")
      raise "Sketch #{source_path} produced no frames" if frames.nil? || frames.empty?

      fps = Integer(reel["fps"] || 30)
      view = reel.fetch("view")
      bg = reel["background"] || "#ffffff"
      width, height = resolve_sketch_dimensions([view[2], view[3]])

      expanded_out = File.expand_path(out_path)
      FileUtils.mkdir_p(File.dirname(expanded_out))

      Dir.mktmpdir("asobi-loop-") do |tmp_dir|
        single_mkv = File.join(tmp_dir, "#{slug}.mkv")
        manifest_path = File.join(tmp_dir, "#{slug}.manifest.json")
        rendered_frames = build_loop_frames(frames, background: bg, view:, effect:)
        manifest = {
          width:,
          height:,
          fps:,
          viewBox:  view,
          # `Asobi::Sketch.evaluate` already bakes `grain:` into `reel["frames"]`;
          # passing `grainSvg` again duplicates the filter ID and crashes Chrome.
          grainSvg: "",
          frames:   rendered_frames,
          outPath:  single_mkv
        }
        File.write(manifest_path, JSON.generate(manifest), encoding: "UTF-8")
        run_cmd("node", RASTERIZER_SCRIPT, manifest_path)

        concat_path = File.join(tmp_dir, "concat.txt")
        escaped = single_mkv.gsub("'", "'\\''")
        lines = Array.new(repeat) { "file '#{escaped}'" }
        File.write(concat_path, "#{lines.join("\n")}\n", encoding: "UTF-8")

        tmp_mp4 = "#{expanded_out}.tmp.mp4"
        run_cmd(
          "ffmpeg", "-y", "-loglevel", "error",
          "-f", "concat", "-safe", "0", "-i", concat_path,
          "-c:v", "libx264",
          "-pix_fmt", "yuv420p",
          "-crf", crf.to_s,
          "-preset", preset.to_s,
          "-movflags", "+faststart",
          tmp_mp4
        )
        FileUtils.mv(tmp_mp4, expanded_out)
      end

      {
        status:      "rendered",
        kind:        "sketch",
        slug:,
        key:,
        digest:,
        width:,
        height:,
        fps:,
        frame_count: frames.size,
        duration:    (Float(frames.size) / fps * repeat).round(2),
        loops:       repeat,
        crf:,
        preset:      preset.to_s,
        size_bytes:  File.size(expanded_out),
        mp4_path:    expanded_out
      }
    ensure
      ENV["ASOBI_LIVE"] = previous_live
    end

    def render_sequence(slug:, source_path:, out_path:, digest:, repeat:, crf:, preset:)
      sequence = Studio::Sequence.load(source_path)
      expanded_out = File.expand_path(out_path)

      result = Dir.mktmpdir("asobi-seq-loop-") do |tmp_dir|
        Studio::Sequence::VideoRenderer.render(
          sequence,
          out_root: tmp_dir,
          out_path: expanded_out,
          force:    false,
          repeat:,
          crf:,
          preset:
        )
      end

      {
        status: "rendered",
        kind: "sequence",
        slug:,
        key: "sequence/#{slug}",
        digest:,
        width: sequence.stage.output_width,
        height: sequence.stage.output_height,
        fps: sequence.stage.fps,
        frame_count: result.total_frames,
        duration: result.total_duration.round(2),
        loops: repeat,
        crf:,
        preset: preset.to_s,
        size_bytes: File.size(expanded_out),
        mp4_path: expanded_out
      }
    end

    def build_loop_frames(frames, background:, view:, effect:)
      return frames.map { |svg| { bg: background, svg: } } if effect.nil?

      static_layer = if effect.static?
                       effect.render(x: view[0], y: view[1], width: view[2], height: view[3], t: 0.0, frame: 0)
                     end
      total = [frames.size, 1].max

      frames.each_with_index.map do |svg, idx|
        composited = Studio::Effects::SvgCompositor.apply_fragment(
          svg,
          effect,
          view_box:  view,
          t:         Float(idx) / total,
          frame:     idx,
          layer_set: static_layer
        )
        { bg: background, svg: composited }
      end
    end

    def run_cmd(*cmd)
      stdout, stderr, status = Open3.capture3(*cmd)
      return if status.success?

      raise "Command failed (#{cmd.join(' ')}):\n#{stderr}\n#{stdout}"
    end
  end
end
