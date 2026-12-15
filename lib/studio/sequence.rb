# frozen_string_literal: true

require "studio/sequence/ease"
require "studio/sequence/stage"
require "studio/sequence/element"
require "studio/sequence/scene"
require "studio/sequence/transitions"
require "studio/sequence/timeline"
require "studio/sequence/frame_renderer"
require "studio/sequence/preview_builder"
require "studio/sequence/video_renderer"

module Studio
  # Multi-scene sequence container, storyboard DSL, and loader.
  #
  # A sequence locks one immutable `Stage` (paper, scale, fps, grain, seed) and
  # collects an ordered list of `#scene` and `#transition` entries via
  # `Studio::Sequence.define`. Call `#compile` to quantize durations into an
  # exact integer-frame `Timeline` (auto-wrapping closing transitions when
  # `loop: true`).
  class Sequence
    attr_reader :slug, :title, :stage, :entries, :source_dir, :poster

    # Creates a sequence and locks its immutable `Stage`.
    # When `paper:` or `scale:` is omitted, dimensions resolve from `Stage::PRESETS[preset]`.
    # `poster:` selects the hero frame for gallery SVG thumbnails (`nil`, `t`, `:scene`, or `{ scene:, t: }`).
    def initialize(slug:, title: nil, preset: :reel, paper: nil, scale: nil, fps: 30,
                   grain: false, seed: 42, canvas_effect: nil, loop: true, source_dir: nil, poster: nil)
      @slug = slug.to_s
      @title = (title || @slug.split("-").map(&:capitalize).join(" ")).to_s
      @stage = Stage.new(preset:, paper:, scale:, fps:, grain:, seed:, canvas_effect:)
      @loop = loop ? true : false
      @source_dir = source_dir
      @poster = poster
      @entries = []
    end

    def loop? = @loop

    # Resolves `poster` (`nil`, `Numeric` time `t`, scene `Symbol`/`String`, or `{ scene:, t: }`)
    # into `{ scene_entry:, t: }` for rendering a hero still SVG.
    def poster_spec
      scenes = @entries.select { |e| e[:kind] == :scene }
      raise ArgumentError, "Sequence '#{slug}' must declare at least one scene" if scenes.empty?

      case @poster
      when nil
        { scene_entry: scenes.first, t: 0.0 }
      when Numeric
        { scene_entry: scenes.first, t: Float(@poster) % 1.0 }
      when Symbol, String
        { scene_entry: find_poster_scene(scenes, @poster), t: 0.0 }
      when Hash
        scene_key = @poster.fetch(:scene, @poster["scene"])
        t_val = @poster.fetch(:t, @poster.fetch("t", 0.0))
        entry = scene_key.nil? ? scenes.first : find_poster_scene(scenes, scene_key)
        { scene_entry: entry, t: Float(t_val) % 1.0 }
      else
        raise ArgumentError, "Invalid poster specification for '#{slug}': #{@poster.inspect}"
      end
    end

    # Appends a `Scene` entry. `duration:` is quantized to integer frames (`loop_frames`);
    # `loops:` repeats that pre-rendered loop without re-evaluating frames; any extra
    # keyword arguments are forwarded to `scene_class.new(stage, **)` via `scene.options`.
    def scene(name, scene_class, duration:, loops: 1, **)
      unless scene_class.is_a?(Class) && scene_class <= Scene
        raise ArgumentError, "Expected a Studio::Sequence::Scene subclass for :#{name}, got #{scene_class.inspect}"
      end

      unless duration.is_a?(Numeric) && duration.positive?
        raise ArgumentError, "Scene :#{name} duration must be positive"
      end
      unless loops.is_a?(Integer) && loops.positive?
        raise ArgumentError, "Scene :#{name} loops must be a positive integer"
      end

      instance = scene_class.new(@stage, **)
      @entries << {
        kind:     :scene,
        name:     name.to_sym,
        scene:    instance,
        duration: Float(duration),
        loops:
      }
      self
    end

    # Appends a `Transition` bridge between adjacent scenes. Must follow a scene
    # (never first or consecutive). Extra keyword arguments are forwarded to
    # `Transitions.build(kind_or_class, **)` (stored in `transition.options`).
    def transition(kind_or_class, duration: 1.5, **)
      raise ArgumentError, "Transition cannot appear before the first scene" if @entries.empty?
      if @entries.last[:kind] == :transition
        raise ArgumentError, "Two transitions cannot appear consecutively without a scene between them"
      end
      raise ArgumentError, "Transition duration must be positive" unless duration.is_a?(Numeric) && duration.positive?

      instance = Transitions.build(kind_or_class, **)
      label = kind_or_class.is_a?(Class) ? kind_or_class.name.split("::").last.to_sym : kind_or_class.to_sym
      @entries << {
        kind:       :transition,
        name:       label,
        transition: instance,
        duration:   Float(duration)
      }
      self
    end

    # Compiles entries into exact integer-frame `SceneSegment` and `BridgeSegment` entries.
    def compile
      Timeline.compile(self)
    end

    class << self
      # Evaluates a sequence DSL block (`scene`, `transition`) and returns the Sequence.
      def define(slug:, **, &block)
        seq = new(slug:, **)
        seq.instance_eval(&block) if block
        seq
      end

      # Loads `sequences/<slug>/sequence.rb` (or an explicit file path).
      #
      # Auto-loads all `scenes/**/*.rb` and `transitions/**/*.rb` files in the sequence
      # directory via `Kernel.load` into the global namespace before evaluating
      # `sequence.rb` against `TOPLEVEL_BINDING`. Keep scene/transition class names
      # distinct across sequences if multiple sequences are loaded in one process.
      # Sets `@source_dir` so `FrameRenderer.segment_digest` hashes all local `.rb` files.
      def load(slug_or_path)
        path = resolve_sequence_path(slug_or_path)
        dir = File.dirname(path)

        # Auto-load scenes/*.rb and transitions/*.rb inside the sequence folder
        %w[scenes transitions].each do |subdir|
          Dir.glob(File.join(dir, subdir, "**", "*.rb")).each do |file|
            Kernel.load(file)
          end
        end

        result = eval_sequence_file(path)
        unless result.is_a?(Sequence)
          raise "Sequence file #{path} must evaluate to a Studio::Sequence (via Studio::Sequence.define)"
        end

        result.instance_variable_set(:@source_dir, dir)
        result
      end

      def resolve_sequence_path(slug_or_path)
        raw = slug_or_path.to_s
        return File.expand_path(raw) if File.file?(raw)

        candidate = File.join(Studio::SEQUENCES_DIR, raw, "sequence.rb")
        return candidate if File.file?(candidate)

        raise ArgumentError, "Sequence not found: #{slug_or_path.inspect}"
      end

      private

      def eval_sequence_file(path)
        code = File.read(path, encoding: "UTF-8")
        TOPLEVEL_BINDING.eval(code, path, 1)
      end
    end

    private

    def find_poster_scene(scenes, name)
      target = name.to_sym
      found = scenes.find { |e| e[:name] == target }
      return found if found

      available = scenes.map { |e| ":#{e[:name]}" }.join(", ")
      raise ArgumentError, "Unknown poster scene #{target.inspect} in '#{slug}' (available: #{available})"
    end
  end
end
