# frozen_string_literal: true

# Unit and integration suite for `Studio::Sequence` (Stage, Ease/OKLab, Scene enforcement,
# Timeline integer-frame continuity, built-in transitions, and 01-solar-greenhouse preview).
# Run directly with: `ruby test/sequence_test.rb` (minitest is not in Gemfile).

require "minitest/autorun"
require "tmpdir"
require_relative "../lib/studio"

class SequenceTest < Minitest::Test
  Ease = Studio::Sequence::Ease
  Stage = Studio::Sequence::Stage
  Scene = Studio::Sequence::Scene
  Element = Studio::Sequence::Element
  Transitions = Studio::Sequence::Transitions
  Timeline = Studio::Sequence::Timeline

  # Minimal fixture scenes verifying Tier 1 + Tier 3 `elements_at`, plus `show` guard.
  class AlphaScene < Scene
    def background = "#fdf6ec"

    def render(t)
      circle(20 + 4 * Math.sin(2.0 * Math::PI * t)).colored("#ff4d2e")
    end

    def elements_at(t)
      [
        Element.build(x: -30.0, y: 20.0 * Math.sin(2.0 * Math::PI * t), radius: 12.0, color: "#ff4d2e", shape: :circle),
        Element.build(x: 30.0, y: -20.0 * Math.sin(2.0 * Math::PI * t), radius: 10.0, color: "#1d4ed8", shape: :square)
      ]
    end
  end

  class BetaScene < Scene
    def background = "#1d4ed8"

    def render(t)
      square(30).rotate(360.0 * t).colored("#facc15")
    end

    def elements_at(_t)
      [
        Element.build(x: 0.0, y: -40.0, radius: 14.0, color: "#facc15", shape: :pill, width: 32.0, height: 14.0),
        Element.build(x: 0.0, y: 40.0, radius: 12.0, color: "#059669", shape: :arch, width: 24.0, height: 38.0),
        Element.build(x: 40.0, y: 0.0, radius: 8.0, color: "#fdf6ec", shape: :diamond)
      ]
    end
  end

  class BadShowScene < Scene
    def render(_t)
      show circle(10)
    end
  end

  def test_stage_presets_immutability_and_rng_isolation
    stage = Stage.new(preset: :reel, fps: 30, grain: 0.03, seed: 42)
    assert stage.frozen?
    assert_equal [270.0, 480.0], stage.paper
    assert_equal 1080, stage.output_width
    assert_equal 1920, stage.output_height
    assert_equal [-135.0, -240.0, 270.0, 480.0], stage.view_box
    refute_empty stage.grain_svg

    rng_a1 = stage.rng(:alpha)
    rng_a2 = stage.rng(:alpha)
    rng_b = stage.rng(:beta)
    assert_equal rng_a1.rand, rng_a2.rand
    refute_equal stage.rng(:alpha).rand, rng_b.rand

    ws = Stage.new(preset: :widescreen)
    assert_equal [1920, 1080], [ws.output_width, ws.output_height]

    sq = Stage.new(preset: :square)
    assert_equal [1080, 1080], [sq.output_width, sq.output_height]
  end

  def test_stage_world_path_preserves_anchor_coordinates
    stage = Stage.new(preset: :reel)
    pts = [[20.0, 240.0], [32.0, 120.0], [18.0, 0.0]]
    pic = stage.world_path(pts, smooth: true).outlined("#059669", width: 4)
    box = pic.box(Asobi::IDENTITY)
    assert_in_delta 18.0, box.x0, 3.0
    assert_in_delta 32.0, box.x1, 3.0
    assert_in_delta 0.0, box.y0, 3.0
    assert_in_delta 240.0, box.y1, 3.0
  end

  def test_ease_and_oklab_color_interpolation
    assert_equal 0.0, Ease.smoothstep(-0.5)
    assert_equal 1.0, Ease.smoothstep(1.5)
    assert_in_delta 0.5, Ease.in_out_cubic(0.5), 1e-9
    assert_in_delta 1.0, Ease.periodic_pulse(0.5, 0.5, 0.1, 0.2), 1e-9
    assert_equal "#fdf6ec", Ease.lerp_color("#fdf6ec", "#1d4ed8", 0.0)
    assert_equal "#1d4ed8", Ease.lerp_color("#fdf6ec", "#1d4ed8", 1.0)

    mid = Ease.lerp_color("#ff4d2e", "#059669", 0.5)
    assert_match(/\A#[0-9a-f]{6}\z/, mid)
  end

  def test_scene_enforcement
    assert_raises(ArgumentError) { AlphaScene.new("not-a-stage") }

    stage = Stage.new(preset: :reel)
    bad = BadShowScene.new(stage)
    assert_raises(RuntimeError) { bad.render(0.0) }
  end

  def test_timeline_exact_frames_and_boundary_continuity
    seq = Studio::Sequence.define(slug: "test-loop", preset: :reel, fps: 30, loop: true) do
      scene :a, AlphaScene, duration: 2.0, loops: 2
      transition :swarm_morph, duration: 1.0
      scene :b, BetaScene, duration: 3.0, loops: 1
      transition :choreography, duration: 1.0
    end

    compiled = seq.compile
    assert_equal 4, compiled.segments.size
    # 60*2 + 30 + 90 + 30 = 270 frames
    assert_equal 270, compiled.total_frames
    assert_in_delta 9.0, compiled.total_duration, 1e-9

    # Verify `u` excludes 0/1 endpoints and `t_from` / `t_to` advance by 1 frame across bridge boundaries.
    bridge = compiled.segments[1]
    assert_equal :bridge, bridge.kind
    first_spec = Timeline.frame_spec(bridge, 0)
    last_spec = Timeline.frame_spec(bridge, bridge.total_frames - 1)

    # Strictly inside (0, 1) and live post-roll / pre-roll aligned to 1 frame step
    assert_in_delta 1.0 / 31.0, first_spec[:u], 1e-9
    assert_in_delta 30.0 / 31.0, last_spec[:u], 1e-9
    assert_in_delta 1.0 / 60.0, first_spec[:t_from], 1e-9
    assert_in_delta((90 - 1).to_f / 90.0, last_spec[:t_to], 1e-9)

    linear_seq = Studio::Sequence.define(slug: "test-linear", preset: :reel, fps: 30, loop: false) do
      scene :a, AlphaScene, duration: 1.0
      transition :crossfade, duration: 0.5
      scene :b, BetaScene, duration: 1.0
    end
    assert_equal 3, linear_seq.compile.segments.size
    assert_equal 75, linear_seq.compile.total_frames
  end

  def test_all_builtin_transitions_render_valid_art
    stage = Stage.new(preset: :reel, fps: 30)
    from_scene = AlphaScene.new(stage)
    to_scene = BetaScene.new(stage)

    progress_samples = [0.1, 0.5, 0.9]
    [
      Transitions.build(:choreography, overlap: 0.4),
      Transitions.build(:camera, direction: :up),
      Transitions.build(:camera, mode: :zoom_in),
      Transitions.build(:swarm_morph, swirl: 0.4),
      Transitions.build(:crossfade),
      Transitions.build(:cut)
    ].each do |tr|
      progress_samples.each do |u|
        res = tr.render(from_scene:, to_scene:, t_from: 0.25, t_to: 0.75, u:, stage:)
        assert_match(/\A#[0-9a-f]{6}\z/, res[:background])
        svg = Asobi::Memo.during { Asobi::SVG.fragment(Asobi.art(res[:picture])) }
        assert_kind_of String, svg
      end
    end
  end

  def test_solar_greenhouse_pilot_end_to_end_preview
    seq = Studio::Sequence.load("01-solar-greenhouse")
    compiled = seq.compile

    assert_equal 8, compiled.segments.size
    assert_equal 1350, compiled.total_frames
    assert_in_delta 45.0, compiled.total_duration, 1e-9
    assert_equal 1080, seq.stage.output_width
    assert_equal 1920, seq.stage.output_height

    Dir.mktmpdir do |tmpdir|
      result = Studio::Sequence::PreviewBuilder.build(seq, out_root: tmpdir)
      assert File.file?(result.html_path)
      html = File.read(result.html_path, encoding: "UTF-8")
      assert_includes html, "Solar Greenhouse"
      assert_includes html, "\"total_frames\":1350"
    end
  end
end
