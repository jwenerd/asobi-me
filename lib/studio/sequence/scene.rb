# frozen_string_literal: true

module Studio
  class Sequence
    # Base class for all sequence scenes. Receives a locked Stage from its parent
    # Sequence and cannot override canvas dimensions or call top-level `show`.
    class Scene
      attr_reader :stage, :options

      def initialize(stage, **options)
        raise ArgumentError, "Scene requires a Studio::Sequence::Stage, got #{stage.inspect}" unless stage.is_a?(Stage)

        @stage = stage
        @options = options.freeze
      end

      def width = stage.width
      def height = stage.height
      def half_w = stage.half_w
      def half_h = stage.half_h
      def fps = stage.fps

      def world_path(points, smooth: false, closed: false)
        stage.world_path(points, smooth:, closed:)
      end

      def rng(subkey = nil)
        key = subkey ? "#{self.class.name}:#{subkey}" : self.class.name
        stage.rng(key)
      end

      # Solid hex background color for this scene.
      def background = "#ffffff"

      # Returns an Asobi::Art picture for normalized loop time t in [0, 1).
      def render(_t)
        raise NotImplementedError, "#{self.class} must implement #render(t)"
      end

      # Progressive opt-in intro choreography (u: 0.0 -> 1.0).
      def render_enter(t, u)
        render(t).opacity(Ease.smoothstep(u))
      end

      # Progressive opt-in outro choreography (u: 0.0 -> 1.0).
      def render_exit(t, u)
        render(t).opacity(1.0 - Ease.smoothstep(u))
      end

      # Progressive opt-in element descriptor list for SwarmMorph transitions.
      def elements_at(_t)
        []
      end

      private

      def show(*)
        raise "Scenes inside a Sequence must return Asobi::Art from #render(t), never call `show`."
      end
    end
  end
end
