# frozen_string_literal: true

require "digest"
require "fileutils"
require "json"
require "time"
require "asobi"

module Studio
  # Evaluates any standard asobi sketch headlessly and writes SVG and/or
  # standalone HTML files into exports/<slug>/, with per-sketch digest caching.
  module Exporter
    META_FILENAME = ".export-meta.json"
    CACHE_VERSION = "v1"
    ROOT = File.expand_path("../..", __dir__)
    IGNORED_ASSET_FILES = %w[.gitkeep .DS_Store].freeze
    IGNORED_SKETCH_FILES = %w[SPEC.md .DS_Store].freeze
    RESERVED_EXPORT_DIRS = %w[sequences series].freeze
    EXCLUDED_LIB_FILES = %w[
      lib/studio/site_builder.rb
      lib/studio/loop_renderer.rb
    ].freeze
    EXCLUDED_LIB_PREFIXES = %w[
      lib/studio/sequence/
      lib/studio/site_builder/
    ].freeze

    Result = Data.define(:slug, :sketch_path, :outputs, :cached)

    module_function

    def export(sketch_path, out_root: File.expand_path("../../exports", __dir__), at: nil, svg_still: true,
               force: false)
      path = File.expand_path(sketch_path)
      raise ArgumentError, "Sketch not found: #{path}" unless File.file?(path)

      slug = slug_for(path)
      out_dir = File.join(out_root, slug)
      FileUtils.mkdir_p(out_dir)

      digest = fingerprint(path, at:, svg_still:)
      meta_path = File.join(out_dir, META_FILENAME)

      if !force && (cached_outputs = read_valid_cache(meta_path, out_dir, digest))
        return Result.new(slug:, sketch_path: path, outputs: cached_outputs, cached: true)
      end

      previous_live = ENV.fetch("ASOBI_LIVE", nil)
      ENV["ASOBI_LIVE"] = "0"
      Studio::Sketch.reset_stage!

      reel = Asobi::Sketch.evaluate(path)
      raise "Sketch error in #{path}: #{reel['error']}" if reel.is_a?(Hash) && reel["error"]

      shown = Asobi::Sketch.shown
      raise "Sketch #{path} did not call `show`" unless shown

      effect = Studio::Sketch.last_stage&.canvas_effect

      # Clear previous primary outputs before writing fresh ones so switching
      # between static and motion sketches does not leave stale files behind.
      if at.nil?
        [File.join(out_dir, "#{slug}.html"), File.join(out_dir, "#{slug}.svg")].each do |old|
          FileUtils.rm_f(old)
        end
      end

      outputs = []
      svg_opts = { on: shown.on, paper: shown.paper, grain: shown.grain }.compact
      is_motion = Asobi::Reel.motion?(shown.thing)
      is_interactive = interactive_reel?(reel, song: Asobi::Sketch.song)

      if is_motion || is_interactive
        html_path = File.join(out_dir, "#{slug}.html")
        base_reel = if effect
                      apply_effect_to_reel(reel, effect)
                    elsif Asobi::Reel.reel?(reel)
                      reel
                    else
                      reel_opts = shown.options.merge(song: Asobi::Sketch.song)
                      reel_opts[:sends] = Asobi::Sketch.sends if Asobi::Sketch.respond_to?(:sends)
                      Asobi::Reel.of(shown.thing, **reel_opts)
                    end
        hoisted_reel, shared_defs = Studio::Materials::SvgComposer.extract_shared_media_defs(base_reel)
        html = Asobi::Reel.html(hoisted_reel, song: Asobi::Sketch.song)
        html = Studio::Materials::SvgComposer.inject_shared_media_defs(html, shared_defs) unless shared_defs.empty?
        File.write(html_path, html, encoding: "UTF-8")
        outputs << html_path
      end

      if !is_motion
        svg_path = File.join(out_dir, "#{slug}.svg")
        if effect
          svg = Studio::Effects::SvgCompositor.apply(
            Asobi::SVG.document(shown.thing, **svg_opts),
            effect,
            t:     0.0,
            frame: 0
          )
          File.write(svg_path, svg, encoding: "UTF-8")
        else
          shown.thing.save(svg_path, **svg_opts)
        end
        outputs << svg_path
      elsif svg_still || !at.nil?
        frame_time = at.nil? ? 0 : Float(at)
        suffix = at.nil? ? "" : "_at_#{format('%.2f', frame_time)}s"
        svg_path = File.join(out_dir, "#{slug}#{suffix}.svg")
        if effect
          every = shown.thing.respond_to?(:every) ? Float(shown.thing.every) : 0.0
          norm_t = every.positive? ? (frame_time / every) % 1.0 : 0.0
          fps = Integer(reel["fps"] || Studio::Sketch.last_stage&.fps || 30)
          frame_idx = frame_time.zero? ? 0 : (frame_time * fps).round
          svg = Studio::Effects::SvgCompositor.apply(
            Asobi::SVG.document(shown.thing.at(frame_time), **svg_opts),
            effect,
            t:     norm_t,
            frame: frame_idx
          )
          File.write(svg_path, svg, encoding: "UTF-8")
        else
          shown.thing.at(frame_time).save(svg_path, **svg_opts)
        end
        outputs << svg_path
      end

      write_cache_meta(meta_path, digest, outputs, interactive: is_interactive)

      Result.new(slug:, sketch_path: path, outputs:, cached: false)
    ensure
      ENV["ASOBI_LIVE"] = previous_live
    end

    def prune!(valid_slugs:, out_root: File.expand_path("../../exports", __dir__))
      return [] unless Dir.exist?(out_root)

      valid = valid_slugs.map(&:to_s)
      removed = []

      Dir.children(out_root).sort.each do |entry|
        next if entry.start_with?(".") || RESERVED_EXPORT_DIRS.include?(entry)

        full_path = File.join(out_root, entry)
        next unless File.directory?(full_path)
        next if valid.include?(entry)

        FileUtils.rm_rf(full_path)
        removed << entry
      end

      removed
    end

    def fingerprint(sketch_path, at: nil, svg_still: true)
      sha = Digest::SHA256.new
      sha.update("#{CACHE_VERSION}|at=#{at.nil? ? 'nil' : format('%.6f', Float(at))}|svg_still=#{svg_still}\n")

      source_files_for(sketch_path).each do |file|
        rel = file.sub("#{ROOT}/", "")
        sha.update(rel)
        sha.update("\0")
        sha.file(file)
        sha.update("\0")
      end

      sha.hexdigest
    end

    def source_files_for(sketch_path, root: ROOT)
      sketch_dir = File.dirname(File.expand_path(sketch_path))
      files = []

      %w[Gemfile.lock package-lock.json].each do |name|
        lockfile = File.join(root, name)
        files << lockfile if File.file?(lockfile)
      end

      studio_entry = File.join(root, "lib", "studio.rb")
      files << studio_entry if File.file?(studio_entry)

      Dir.glob(File.join(root, "lib", "studio", "**", "*.rb")).each do |file|
        rel = file.sub("#{root}/", "")
        next if EXCLUDED_LIB_FILES.include?(rel)
        next if EXCLUDED_LIB_PREFIXES.any? { |prefix| rel.start_with?(prefix) }

        files << file
      end

      files.concat(Dir.glob(File.join(root, "lib", "studio", "typography", "*.mjs")))
      files.concat(
        Dir.glob(File.join(root, "assets", "**", "*")).select do |f|
          File.file?(f) && !IGNORED_ASSET_FILES.include?(File.basename(f))
        end
      )
      files.concat(
        Dir.glob(File.join(sketch_dir, "**", "*")).select do |f|
          File.file?(f) && !IGNORED_SKETCH_FILES.include?(File.basename(f))
        end
      )
      files.concat(series_dependencies_for(sketch_path, root:))

      files.select { |f| File.file?(f) }.uniq.sort
    end

    REQUIRE_RELATIVE_RE = /^\s*require_relative(?:\s+|\s*\(\s*)["']([^"']+)["']\s*\)?/

    def series_dependencies_for(sketch_path, root: ROOT)
      series_root = File.join(root, "series")
      return [] unless Dir.exist?(series_root)

      real_series_root = "#{File.realpath(series_root)}/"
      visited = {}
      queue = [File.expand_path(sketch_path)]
      deps = []

      while (current = queue.shift)
        next unless File.file?(current)

        real_current = File.realpath(current)
        next if visited[real_current]

        visited[real_current] = true
        base_dir = File.dirname(real_current)

        File.read(real_current, encoding: "UTF-8").scan(REQUIRE_RELATIVE_RE) do |match|
          raw = match[0]
          candidate = File.expand_path(raw.end_with?(".rb") ? raw : "#{raw}.rb", base_dir)
          next unless File.file?(candidate)

          real_candidate = File.realpath(candidate)
          next unless real_candidate.start_with?(real_series_root)

          deps << real_candidate
          queue << real_candidate
        end
      end

      deps.uniq
    end

    def read_valid_cache(meta_path, out_dir, expected_digest)
      return nil unless File.file?(meta_path)

      meta = JSON.parse(File.read(meta_path, encoding: "UTF-8"))
      return nil unless meta["digest"] == expected_digest

      names = meta["outputs"]
      return nil unless names.is_a?(Array) && !names.empty?

      paths = names.map { |name| File.join(out_dir, name) }
      paths.all? { |p| File.file?(p) } ? paths : nil
    rescue JSON::ParserError
      nil
    end

    def write_cache_meta(meta_path, digest, outputs, interactive: is_interactive)
      payload = {
        "version" => CACHE_VERSION,
        "digest" => digest,
        "outputs" => outputs.map { |p| File.basename(p) },
        "interactive" => interactive,
        "exported_at" => Time.now.utc.iso8601
      }
      File.write(meta_path, "#{JSON.pretty_generate(payload)}\n", encoding: "UTF-8")
    end

    def slug_for(path)
      dir = File.basename(File.dirname(path))
      base = File.basename(path, ".rb")
      base == "sketch" ? dir : base
    end

    def interactive_reel?(reel, song: nil)
      return true unless song.nil?
      return false unless reel.is_a?(Hash)
      return true if reel.key?("parts") || reel.key?("song") || reel.key?("values") || reel.key?("sends")
      return false unless reel["asobi"] == "canvas"

      canvas_node_reacts?(reel["scene"]) ||
        canvas_node_reacts?(reel["shared"]) ||
        canvas_node_reacts?(reel["frames"])
    end

    def canvas_node_reacts?(node)
      case node
      when Array
        return true if node.first == "react"

        node.any? { |item| canvas_node_reacts?(item) }
      when Hash
        node.each_value.any? { |val| canvas_node_reacts?(val) }
      else
        false
      end
    end

    def apply_effect_to_reel(reel, effect)
      frames = reel.fetch("frames")
      view = reel.fetch("view")
      static_layer = if effect.static?
                       effect.render(x: view[0], y: view[1], width: view[2], height: view[3], t: 0.0, frame: 0)
                     end
      total = [frames.size, 1].max

      transformed = frames.each_with_index.map do |frag, idx|
        Studio::Effects::SvgCompositor.apply_fragment(
          frag,
          effect,
          view_box:  view,
          t:         Float(idx) / total,
          frame:     idx,
          layer_set: static_layer
        )
      end

      reel.merge("frames" => transformed)
    end
  end
end
