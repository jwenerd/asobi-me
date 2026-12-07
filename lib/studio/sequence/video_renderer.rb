# frozen_string_literal: true

require "fileutils"
require "json"
require "open3"

module Studio
  class Sequence
    # Deterministic video exporter using persistent Headless Chrome (`chrome_rasterizer.mjs`)
    # and lossless per-segment SHA256 MKV caching stitched into H.264 MP4 via `ffmpeg`.
    #
    # Requires Node.js (>= 22 for built-in WebSocket), Google Chrome/Chromium (or `CHROME_BIN`),
    # and `ffmpeg` on `PATH`.
    module VideoRenderer
      RASTERIZER_SCRIPT = File.join(__dir__, "chrome_rasterizer.mjs")

      SegmentStatus = Data.define(:id, :kind, :label, :frames, :loops, :cached, :mkv_path)
      Result = Data.define(:slug, :mp4_path, :total_frames, :total_duration, :segments)

      module_function

      # Rasterizes uncached segments to `.cache/<seg_id>_<digest>.mkv` (one loop per scene),
      # builds `concat.txt` repeating each scene by `loops` (and the full timeline by `repeat`),
      # and stitches an H.264 `yuv420p` MP4 (`+faststart`) via an atomic `.tmp.mp4` rename.
      def render(sequence, out_root: File.join(Studio::EXPORTS_DIR, "sequences"), out_path: nil,
                 force: false, repeat: 1, crf: 16, preset: "slow")
        repeat_count = Integer(repeat)
        raise ArgumentError, "repeat must be a positive integer" unless repeat_count.positive?

        compiled = sequence.compile
        stage = sequence.stage
        seq_dir = File.join(out_root, sequence.slug)
        cache_dir = File.join(seq_dir, ".cache")
        FileUtils.mkdir_p(cache_dir)

        segment_statuses = compiled.segments.map do |seg|
          digest = FrameRenderer.segment_digest(seg, sequence:)
          mkv_path = File.join(cache_dir, "#{seg.id}_#{digest}.mkv")
          cached = !force && File.file?(mkv_path) && File.size(mkv_path).positive?

          unless cached
            rendered = FrameRenderer.render_segment(seg, stage:)
            manifest_path = File.join(cache_dir, "#{seg.id}_#{digest}.manifest.json")
            manifest = {
              width:    stage.output_width,
              height:   stage.output_height,
              fps:      stage.fps,
              viewBox:  stage.view_box,
              grainSvg: stage.grain_svg,
              frames:   rendered["frames"],
              outPath:  mkv_path
            }
            File.write(manifest_path, JSON.generate(manifest), encoding: "UTF-8")
            run_cmd("node", RASTERIZER_SCRIPT, manifest_path)
            FileUtils.rm_f(manifest_path)
          end

          SegmentStatus.new(
            id:       seg.id,
            kind:     seg.kind,
            label:    seg.label,
            frames:   seg.frame_count_for_render,
            loops:    seg.loops,
            cached:,
            mkv_path:
          )
        end

        # Repeat single-loop scene MKVs `status.loops` times instead of re-rasterizing duplicate frames.
        concat_path = File.join(cache_dir, "concat.txt")
        lines = []
        repeat_count.times do
          segment_statuses.each do |status|
            escaped = status.mkv_path.gsub("'", "'\\''")
            status.loops.times { lines << "file '#{escaped}'" }
          end
        end
        File.write(concat_path, "#{lines.join("\n")}\n", encoding: "UTF-8")

        final_mp4 = out_path ? File.expand_path(out_path) : File.join(seq_dir, "#{sequence.slug}.mp4")
        FileUtils.mkdir_p(File.dirname(final_mp4))
        tmp_mp4 = "#{final_mp4}.tmp.mp4"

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
        FileUtils.mv(tmp_mp4, final_mp4)

        Result.new(
          slug:           sequence.slug,
          mp4_path:       final_mp4,
          total_frames:   compiled.total_frames * repeat_count,
          total_duration: compiled.total_duration * repeat_count,
          segments:       segment_statuses
        )
      end

      def run_cmd(*cmd)
        stdout, stderr, status = Open3.capture3(*cmd)
        return if status.success?

        raise "Command failed (#{cmd.join(' ')}):\n#{stderr}\n#{stdout}"
      end
    end
  end
end
