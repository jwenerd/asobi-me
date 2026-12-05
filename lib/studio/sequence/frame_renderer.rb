# frozen_string_literal: true

require "digest"

module Studio
  class Sequence
    # Evaluates Timeline segments into SVG frame fragments inside Asobi::Memo.during
    # and computes deterministic per-segment SHA256 cache fingerprints.
    module FrameRenderer
      CACHE_VERSION = "seq-v1"

      module_function

      def render_segment(segment, stage:)
        frames = Asobi::Memo.during do
          count = segment.frame_count_for_render
          Array.new(count) do |idx|
            spec = Timeline.frame_spec(segment, idx)
            if segment.kind == :scene
              pic = segment.scene.render(spec[:t])
              {
                "bg"  => segment.scene.background,
                "svg" => Asobi::SVG.fragment(Asobi.art(pic))
              }
            else
              res = segment.transition.render(
                from_scene: segment.from_scene,
                to_scene:   segment.to_scene,
                t_from:     spec[:t_from],
                t_to:       spec[:t_to],
                u:          spec[:u],
                stage:
              )
              {
                "bg"  => res.fetch(:background),
                "svg" => Asobi::SVG.fragment(Asobi.art(res.fetch(:picture)))
              }
            end
          end
        end

        {
          "id"           => segment.id,
          "kind"         => segment.kind.to_s,
          "label"        => segment.label,
          "loops"        => segment.loops,
          "total_frames" => segment.total_frames,
          "start_frame"  => segment.start_frame,
          "end_frame"    => segment.end_frame,
          "frames"       => frames
        }
      end

      def segment_digest(segment, sequence:)
        sha = Digest::SHA256.new
        sha.update("#{CACHE_VERSION}|#{sequence.slug}|#{segment.id}|")
        sha.update("paper=#{sequence.stage.paper.join('x')}|scale=#{sequence.stage.scale}|")
        sha.update("fps=#{sequence.stage.fps}|grain=#{sequence.stage.grain}|seed=#{sequence.stage.seed}|")
        sha.update("frames=#{segment.frame_count_for_render}|loops=#{segment.loops}\n")

        if segment.kind == :bridge
          sha.update("transition=#{segment.transition.class.name}|opts=#{segment.transition.options.inspect}|")
          sha.update("from=#{segment.from_scene.class.name}(#{segment.from_scene.options.inspect})|")
          sha.update("to=#{segment.to_scene.class.name}(#{segment.to_scene.options.inspect})\n")
        else
          sha.update("scene=#{segment.scene.class.name}|opts=#{segment.scene.options.inspect}\n")
        end

        source_files_for(sequence).each do |file|
          sha.update(file.sub("#{Studio::ROOT}/", ""))
          sha.update("\0")
          sha.file(file)
          sha.update("\0")
        end

        sha.hexdigest[0, 16]
      end

      def source_files_for(sequence)
        files = []
        lockfile = File.join(Studio::ROOT, "Gemfile.lock")
        files << lockfile if File.file?(lockfile)
        files.concat(Dir.glob(File.join(Studio::ROOT, "lib", "studio", "sequence", "**", "*.rb")))
        files << File.join(Studio::ROOT, "lib", "studio", "sequence.rb")

        if sequence.source_dir && Dir.exist?(sequence.source_dir)
          files.concat(Dir.glob(File.join(sequence.source_dir, "**", "*.rb")))
        end

        files.select { |f| File.file?(f) }.uniq.sort
      end
    end
  end
end
