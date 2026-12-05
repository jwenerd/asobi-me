# frozen_string_literal: true

module Studio
  class Sequence
    # Compiles a Sequence into exact integer-frame SceneSegment and BridgeSegment entries.
    module Timeline
      SceneSegment = Data.define(
        :id, :index, :name, :scene, :duration, :loops,
        :loop_frames, :total_frames, :start_frame, :end_frame
      ) do
        def kind = :scene
        def label = name.to_s
        def frame_count_for_render = loop_frames
      end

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

      # Returns phase spec for frame index `idx` within `segment`:
      # - SceneSegment: { t: [0, 1) }
      # - BridgeSegment: { u: (0, 1), t_from: [0, 1), t_to: [0, 1) } with live post-roll & pre-roll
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
