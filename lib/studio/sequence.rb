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
  class Sequence
    attr_reader :slug, :title, :stage, :entries, :source_dir

    def initialize(slug:, title: nil, preset: :reel, paper: nil, scale: nil, fps: 30,
                   grain: false, seed: 42, loop: true, source_dir: nil)
      @slug = slug.to_s
      @title = (title || @slug.split("-").map(&:capitalize).join(" ")).to_s
      @stage = Stage.new(preset:, paper:, scale:, fps:, grain:, seed:)
      @loop = loop ? true : false
      @source_dir = source_dir
      @entries = []
    end

    def loop? = @loop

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

    def compile
      Timeline.compile(self)
    end

    class << self
      def define(slug:, **, &block)
        seq = new(slug:, **)
        seq.instance_eval(&block) if block
        seq
      end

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
  end
end
