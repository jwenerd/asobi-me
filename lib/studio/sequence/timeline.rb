# frozen_string_literal: true

module Studio
  class Sequence
    # Compiles a `Sequence` into exact integer-frame `SceneSegment` and `BridgeSegment` entries.
    module Timeline
      # Contiguous block for one scene. Renders `loop_frames` frames once and repeats
      # them `loops` times during playback (`total_frames = loop_frames * loops`).
      SceneSegment = Data.define(
        :id, :index, :name, :scene, :duration, :loops,
        :loop_frames, :total_frames, :start_frame, :end_frame
      ) do
        def kind = :scene
        def label = name.to_s
        def frame_count_for_render = loop_frames
      end

      # Transition span connecting `from_scene` to `to_scene` over `total_frames` frames.
      BridgeSegment = Data.define(
        :id, :index, :name, :transition, :from_scene, :to_scene,
        :from_loop_frames, :to_loop_frames, :duration, :total_frames,
        :start_frame, :end_frame
      ) do
        def kind = :bridge
        def loops = 1
        def label = name.to_s
        def frame_count_for_render = total_frames
      end

      Compiled = Data.define(:sequence, :segments, :total_frames, :fps) do
        def total_duration = Float(total_frames) / fps

        def scene_segments
          segments.select { |s| s.kind == :scene }
        end

        def bridge_segments
          segments.select { |s| s.kind == :bridge }
        end
      end

      module_function

      # Quantizes every entry duration to an exact positive frame count (`[(duration * fps).round, 1].max`),
      # computes `[start_frame, end_frame)` offsets, and handles sequence closing behavior:
      # - `loop: true`: a trailing transition wraps back to `scenes.first`; if omitted and >1 scenes
      #   exist, appends a default `1.5s` `:choreography` closing bridge.
      # - `loop: false`: any trailing transition after the final scene is skipped.
      def compile(sequence)
        fps = sequence.stage.fps
        entries = sequence.entries
        scenes = entries.select { |e| e[:kind] == :scene }
        raise ArgumentError, "Sequence '#{sequence.slug}' must declare at least one scene" if scenes.empty?

        segments = []
        cursor = 0
        scene_count = 0
        bridge_count = 0

        entries.each_with_index do |entry, idx|
          if entry[:kind] == :scene
            scene_count += 1
            loop_frames = [(Float(entry[:duration]) * fps).round, 1].max
            total_frames = loop_frames * entry[:loops]
            seg = SceneSegment.new(
              id:           format("s%02d_%s", scene_count, entry[:name]),
              index:        segments.size,
              name:         entry[:name],
              scene:        entry[:scene],
              # Exact normalized duration derived from quantized integer frames.
              duration:     Float(loop_frames) / fps,
              loops:        entry[:loops],
              loop_frames:,
              total_frames:,
              start_frame:  cursor,
              end_frame:    cursor + total_frames
            )
            segments << seg
            cursor += total_frames
          elsif entry[:kind] == :transition
            prev_scene_entry = find_adjacent_scene(entries, idx - 1, -1)
            next_scene_entry = find_adjacent_scene(entries, idx + 1, 1)

            # Closing transition after final scene wraps back to first scene when loop: true
            if next_scene_entry.nil?
              next unless sequence.loop?

              next_scene_entry = scenes.first
            end

            raise ArgumentError, "Transition at index #{idx} has no preceding scene" unless prev_scene_entry

            bridge_count += 1
            seg = build_bridge(
              index:         segments.size,
              bridge_number: bridge_count,
              entry:,
              from_entry:    prev_scene_entry,
              to_entry:      next_scene_entry,
              fps:,
              cursor:
            )
            segments << seg
            cursor += seg.total_frames
          end
        end

        # If loop: true and user omitted a closing transition after the final scene,
        # append a default :choreography bridge wrapping back to Scene 1.
        if sequence.loop? && scenes.size > 1 && entries.last[:kind] == :scene
          bridge_count += 1
          default_entry = {
            kind:       :transition,
            name:       :choreography,
            transition: Transitions.build(:choreography),
            duration:   1.5
          }
          seg = build_bridge(
            index:         segments.size,
            bridge_number: bridge_count,
            entry:         default_entry,
            from_entry:    scenes.last,
            to_entry:      scenes.first,
            fps:,
            cursor:
          )
          segments << seg
          cursor += seg.total_frames
        end

        Compiled.new(sequence:, segments: segments.freeze, total_frames: cursor, fps:)
      end

      def build_bridge(index:, bridge_number:, entry:, from_entry:, to_entry:, fps:, cursor:)
        total_frames = [(Float(entry[:duration]) * fps).round, 1].max
        from_loop_frames = [(Float(from_entry[:duration]) * fps).round, 1].max
        to_loop_frames = [(Float(to_entry[:duration]) * fps).round, 1].max

        BridgeSegment.new(
          id:               format("b%02d_%s_to_%s", bridge_number, from_entry[:name], to_entry[:name]),
          index:,
          name:             "#{from_entry[:name]} → #{to_entry[:name]} (#{entry[:name]})",
          transition:       entry[:transition],
          from_scene:       from_entry[:scene],
          to_scene:         to_entry[:scene],
          from_loop_frames:,
          to_loop_frames:,
          duration:         Float(total_frames) / fps,
          total_frames:,
          start_frame:      cursor,
          end_frame:        cursor + total_frames
        )
      end

      def find_adjacent_scene(entries, start_idx, step)
        i = start_idx
        while i >= 0 && i < entries.size
          return entries[i] if entries[i][:kind] == :scene

          i += step
        end
        nil
      end

      # Returns the normalized phase spec for local frame index `idx` (`0...frame_count_for_render`)
      # inside `segment`:
      #
      # - `SceneSegment`: `{ t: [0, 1) }` where `t = (idx % n) / n` (stops 1 step before `1.0`
      #   so frame `n - 1` steps cleanly into frame `0` on loop repeat).
      # - `BridgeSegment` (`b` frames, `idx = 0..b-1`): `{ u: (0, 1), t_from: [0, 1), t_to: [0, 1) }`:
      #   - `u = (idx + 1) / (b + 1)` stays strictly inside `(0, 1)` so bridge endpoints never
      #     duplicate the outgoing final frame (`u = 0`) or incoming first frame (`u = 1`).
      #   - `t_from = ((idx + 1) % na) / na` continues the outgoing scene via live post-roll,
      #     advancing from `1 / na` at the outgoing scene's exact loop rate without repeating `t = 0.0`.
      #   - `t_to = (-(b - idx) % nb) / nb` leads the incoming scene via live pre-roll so the
      #     last bridge frame (`idx = b - 1`) lands on `(nb - 1) / nb` — exactly one frame before
      #     the incoming scene's first frame (`t = 0.0`).
      #
      # Example (`b = 30`, `na = 60`, `nb = 90`):
      #   idx = 0  -> u = 1/31,  t_from = 1/60,  t_to = 60/90
      #   idx = 29 -> u = 30/31, t_from = 30/60, t_to = 89/90 (followed by scene frame 0 at t = 0)
      def frame_spec(segment, idx)
        if segment.kind == :scene
          n = segment.loop_frames
          { t: Float(idx % n) / n }
        else
          b = segment.total_frames
          na = segment.from_loop_frames
          nb = segment.to_loop_frames
          {
            u:      Float(idx + 1) / (b + 1),
            t_from: Float((idx + 1) % na) / na,
            t_to:   Float((-(b - idx)) % nb) / nb
          }
        end
      end
    end
  end
end
