# frozen_string_literal: true

require "digest"

module Studio
  class Sequence
    # Evaluates `Timeline` segments into SVG frame fragments inside `Asobi::Memo.during`
    # and computes deterministic per-segment SHA256 cache fingerprints.
    module FrameRenderer
      CACHE_VERSION = "seq-v1"
      IGNORED_FONT_FILES = %w[.gitkeep .DS_Store].freeze
      EXCLUDED_STUDIO_FILES = %w[
        lib/studio/site_builder.rb
        lib/studio/exporter.rb
        lib/studio/loop_renderer.rb
        lib/studio/sketch.rb
        lib/studio/sequence/video_renderer.rb
        lib/studio/sequence/preview_builder.rb
      ].freeze
      EXCLUDED_STUDIO_PREFIXES = %w[
        lib/studio/site_builder/
      ].freeze

      module_function

      # Renders every unique frame in `segment` (`loop_frames` for scenes, `total_frames` for bridges).
      # Uses `Asobi::Memo.during` to share SVG defs/filters across the segment, and
      # `Asobi::SVG.fragment` to emit inner SVG markup for fast DOM swapping on a fixed `<svg>` stage.
      def render_segment(segment, stage:)
        effect = stage.canvas_effect
        view_box = stage.view_box
        static_layer = if effect&.static?
                         effect.render(x: view_box[0], y: view_box[1], width: view_box[2], height: view_box[3],
                                       t: 0.0, frame: 0)
                       end

        frames = Asobi::Memo.during do
          count = segment.frame_count_for_render
          Array.new(count) do |idx|
            spec = Timeline.frame_spec(segment, idx)
            if segment.kind == :scene
              pic = segment.scene.render(spec[:t])
              frag = Asobi::SVG.with_photos(Asobi::SVG.fragment(Asobi.art(pic)))
              frag = Studio::Effects::SvgCompositor.apply_fragment(
                frag,
                effect,
                view_box:,
                t:         spec[:t],
                frame:     segment.start_frame + idx,
                layer_set: static_layer
              )
              {
                "bg"  => segment.scene.background,
                "svg" => frag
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
              frag = Asobi::SVG.with_photos(Asobi::SVG.fragment(Asobi.art(res.fetch(:picture))))
              frag = Studio::Effects::SvgCompositor.apply_fragment(
                frag,
                effect,
                view_box:,
                t:         spec[:u],
                frame:     segment.start_frame + idx,
                layer_set: static_layer
              )
              {
                "bg"  => res.fetch(:background),
                "svg" => frag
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

      # Computes a 16-char SHA256 cache key scoped to segment id, stage settings,
      # scene/transition classes + options, and source files. Editing files outside
      # `source_files_for` (e.g. `chrome_rasterizer.mjs` or `templates/sequence/preview.html.erb`)
      # requires passing `--force` to bypass cached `.json` / `.mkv` segments.
      def segment_digest(segment, sequence:)
        sha = Digest::SHA256.new
        sha.update("#{CACHE_VERSION}|#{sequence.slug}|#{segment.id}|")
        sha.update("paper=#{sequence.stage.paper.join('x')}|scale=#{sequence.stage.scale}|")
        sha.update("fps=#{sequence.stage.fps}|grain=#{sequence.stage.grain}|seed=#{sequence.stage.seed}|")
        sha.update("fx=#{sequence.stage.canvas_effect.cache_key}|") if sequence.stage.canvas_effect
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

      # Lists files hashed into `segment_digest` (`Gemfile.lock`, `package-lock.json`,
      # `lib/studio.rb`, `lib/studio/**/*.rb`, `lib/studio/typography/*.mjs`, `assets/fonts/**`,
      # and the sequence's own `*.rb` files). Intentionally omits `chrome_rasterizer.mjs` and
      # `templates/sequence/preview.html.erb`.
      def source_files_for(sequence)
        files = []
        %w[Gemfile.lock package-lock.json].each do |name|
          lockfile = File.join(Studio::ROOT, name)
          files << lockfile if File.file?(lockfile)
        end
        files << File.join(Studio::ROOT, "lib", "studio.rb")
        Dir.glob(File.join(Studio::ROOT, "lib", "studio", "**", "*.rb")).each do |file|
          rel = file.sub("#{Studio::ROOT}/", "")
          next if EXCLUDED_STUDIO_FILES.include?(rel)
          next if EXCLUDED_STUDIO_PREFIXES.any? { |prefix| rel.start_with?(prefix) }

          files << file
        end
        files.concat(Dir.glob(File.join(Studio::ROOT, "lib", "studio", "typography", "*.mjs")))
        %w[fonts textures].each do |asset_sub|
          asset_dir = File.join(Studio::ASSETS_DIR, asset_sub)
          next unless Dir.exist?(asset_dir)

          files.concat(
            Dir.glob(File.join(asset_dir, "**", "*")).reject do |f|
              IGNORED_FONT_FILES.include?(File.basename(f))
            end
          )
        end

        if sequence.source_dir && Dir.exist?(sequence.source_dir)
          files.concat(Dir.glob(File.join(sequence.source_dir, "**", "*.rb")))
        end

        files.select { |f| File.file?(f) }.uniq.sort
      end
    end
  end
end
