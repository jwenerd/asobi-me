# frozen_string_literal: true

module Studio
  class Sequence
    # Base class for all sequence scenes. Receives a locked `Stage` from its parent
    # `Sequence` and cannot override canvas dimensions or call top-level `show`.
    #
    # Subclasses inherit global `asobi` DSL words (loaded by `lib/studio.rb`) and
    # opt into transition capabilities progressively across three tiers:
    # - Tier 1 (required): `#background` and `#render(t)` for `t` in `[0.0, 1.0)`.
    # - Tier 2 (optional, for `:choreography`): `#render_enter(t, u)` and `#render_exit(t, u)`.
    # - Tier 3 (optional, for `:swarm_morph`): `#elements_at(t)` returning `Element` descriptors.
    class Scene
      attr_reader :stage, :options

      # Receives the sequence's locked `Stage` and any extra `**options` passed to `scene(...)`.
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

      def grid(cols:, rows:, margin_x: 0.0, margin_y: 0.0)
        stage.grid(cols:, rows:, margin_x:, margin_y:)
      end

      def stratified_grid(cols:, rows:, key: :scatter, rng: nil, jitter: 0.72, fill: 1.0,
                          margin_x: 0.0, margin_y: 0.0)
        stage.stratified_grid(
          cols:, rows:, rng: rng || self.rng(key), jitter:, fill:, margin_x:, margin_y:
        )
      end

      # Deterministic `::Random` scoped to this scene class (and optional `subkey`).
      def rng(subkey = nil)
        key = subkey ? "#{self.class.name}:#{subkey}" : self.class.name
        stage.rng(key)
      end

      # Solid 6-digit hex background color for this scene (required by OKLab blending).
      def background = "#ffffff"

      # Returns an `Asobi::Art` picture for normalized loop time `t` in `[0.0, 1.0)`.
      # Keep periodic expressions seam-free across `t = 0.0` and `t -> 1.0` so loops repeat cleanly.
      def render(_t)
        raise NotImplementedError, "#{self.class} must implement #render(t)"
      end

      # Progressive opt-in intro choreography (`u`: `0.0 -> 1.0`, while `t` advances live).
      def render_enter(t, u)
        render(t).opacity(Ease.smoothstep(u))
      end

      # Progressive opt-in outro choreography (`u`: `0.0 -> 1.0`, while `t` advances live).
      def render_exit(t, u)
        render(t).opacity(1.0 - Ease.smoothstep(u))
      end

      # Progressive opt-in geometric `Element` list for `:swarm_morph` transitions at phase `t`.
      # Returning `[]` causes `SwarmMorph` to fall back gracefully to `Crossfade`.
      def elements_at(_t)
        []
      end

      private

      # Guard against sketch-style top-level `show` calls inside reusable sequence scenes.
      def show(*)
        raise "Scenes inside a Sequence must return Asobi::Art from #render(t), never call `show`."
      end
    end
  end
end
