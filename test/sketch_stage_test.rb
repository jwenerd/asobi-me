# frozen_string_literal: true

# Unit and integration suite for `Studio::Stage`, `Studio::Sequence::Stage`,
# `Studio::Sketch::Stage`, `Studio.sketch` DSL + headless export, and `SPEC.md.erb`.
# Run with: `bundle exec rake test` (or `ruby test/sketch_stage_test.rb`).

require "erb"
require "minitest/autorun"
require "tmpdir"
require_relative "../lib/studio"

class SketchStageTest < Minitest::Test
  def test_shared_stage_base_presets_and_subclasses
    assert_equal %i[reel widescreen square landscape classic], Studio::Stage.preset_names
    assert_operator Studio::Sequence::Stage, :<, Studio::Stage
    assert_operator Studio::Sketch::Stage, :<, Studio::Stage

    seq_stage = Studio::Sequence::Stage.new
    assert_equal :reel, seq_stage.preset
    assert_equal [270.0, 480.0], seq_stage.paper
    assert_equal [1080, 1920], [seq_stage.output_width, seq_stage.output_height]

    sketch_stage = Studio::Sketch::Stage.new(on: "#11131c", grain: true, controls: false)
    assert_equal :square, sketch_stage.preset
    assert_equal [360.0, 360.0], sketch_stage.paper
    assert_equal [1080, 1080], [sketch_stage.output_width, sketch_stage.output_height]
    assert_equal "#11131c", sketch_stage.on
    assert_equal "#11131c", sketch_stage.background
    assert_equal false, sketch_stage.controls
    assert_equal({ on: "#11131c", paper: [360.0, 360.0], grain: true, controls: false }, sketch_stage.show_options)

    landscape = Studio::Stage.new(preset: :landscape)
    assert_equal [400.0, 300.0], landscape.paper
    assert_equal [1200, 900], [landscape.output_width, landscape.output_height]

    classic = Studio::Stage.new(preset: :classic)
    assert_equal [220.0, 220.0], classic.paper
    assert_equal [880, 880], [classic.output_width, classic.output_height]

    assert_raises(ArgumentError) { Studio::Stage.new(preset: :square, bogus: 1) }
  end

  def test_studio_sketch_dsl_calls_show_and_exports_headlessly
    assert_raises(ArgumentError) { Studio.sketch(preset: :reel) }

    previous_live = ENV.fetch("ASOBI_LIVE", nil)
    ENV["ASOBI_LIVE"] = "0"

    piece = Studio.sketch(preset: :reel, on: "#07060f", grain: true, seed: 99, controls: false) do |stage|
      assert_instance_of Studio::Sketch::Stage, stage
      assert stage.frozen?
      assert_equal 135.0, stage.half_w
      assert_equal 240.0, stage.half_h

      r1 = stage.rng(:dots).rand
      r2 = stage.rng(:dots).rand
      assert_equal r1, r2

      circle(24).colored("#ffbe0b").spin(every: 4)
    end

    shown = Asobi::Sketch.shown
    refute_nil shown
    assert_equal piece, shown.thing
    assert_equal "#07060f", shown.on
    assert_equal [270.0, 480.0], shown.paper
    assert_equal true, shown.grain
    assert_equal false, shown.controls

    clipped_svg = piece.at(0.0).to_svg(paper: [270, 480])
    assert_includes clipped_svg, '<rect x="-135" y="-240" width="270" height="480"/></mask>'

    unclipped = Studio.sketch(preset: :reel, clip: false) { |_s| circle(24).colored("#ffbe0b") }
    refute_includes unclipped.to_svg(paper: [270, 480]), "</mask>"

    Dir.mktmpdir do |tmpdir|
      sketch_dir = File.join(tmpdir, "99-dsl-smoke")
      out_root = File.join(tmpdir, "exports")
      FileUtils.mkdir_p(sketch_dir)
      sketch_path = File.join(sketch_dir, "sketch.rb")

      File.write(sketch_path, <<~RUBY, encoding: "UTF-8")
        # frozen_string_literal: true

        require_relative "#{File.join(Studio::ROOT, 'lib', 'studio')}"

        Studio.sketch(preset: :reel, on: Studio::Palettes.bg(:night), grain: true, seed: 7) do |stage|
          ring(stage.half_w * 0.5, 4).colored("#00f5d4").spin(every: 2)
        end
      RUBY

      result = Studio::Exporter.export(sketch_path, out_root:)
      assert_equal "99-dsl-smoke", result.slug
      assert_equal 2, result.outputs.size
      assert(result.outputs.all? { |p| File.file?(p) })
    end
  ensure
    ENV["ASOBI_LIVE"] = previous_live
  end

  def test_spec_template_parses_with_site_builder
    spec_template = File.read(File.join(Studio::TEMPLATES_DIR, "SPEC.md.erb"), encoding: "UTF-8")
    preset = "reel"
    spec = Studio::Stage.preset_spec(preset)
    paper_w, paper_h = spec[:paper]
    scale = spec[:scale]
    output_w = paper_w * scale
    output_h = paper_h * scale
    title = "Preset Reel Test"
    slug = "99-preset-reel-test"
    collections_line = "Botanical, Space"
    date = "2026-12-04"

    rendered = ERB.new(spec_template, trim_mode: "-").result(binding)
    parsed = Studio::SiteBuilder.parse_spec(rendered, slug:)
    assert_equal 270, parsed[:canvas_width]
    assert_equal 480, parsed[:canvas_height]
    assert_equal %w[botanical space], parsed[:collections].map(&:slug)
  end

  def test_interactive_reel_detection_and_canvas_effect_svg_renderer
    fx_stage = Studio::Sketch::Stage.new(preset: :square, canvas_effect: :paper)
    assert_equal :svg, fx_stage.show_options[:renderer]

    plain_stage = Studio::Sketch::Stage.new(preset: :square)
    refute plain_stage.show_options.key?(:renderer)

    plain_canvas = { "asobi" => "canvas", "scene" => ["group", [["draw", 0, 0]]] }
    refute Studio::Exporter.interactive_reel?(plain_canvas)
    assert Studio::Exporter.interactive_reel?(plain_canvas, song: Object.new)
    assert Studio::Exporter.interactive_reel?(plain_canvas.merge("values" => { "sliders" => [] }))
    assert Studio::Exporter.interactive_reel?(plain_canvas.merge("sends" => []))
    assert Studio::Exporter.interactive_reel?({ "asobi" => "canvas", "scene" => ["react", {}, ["draw", 0, 0]] })
    assert Studio::Exporter.interactive_reel?({ "frames" => ["<circle/>"], "parts" => {} })
    refute Studio::Exporter.interactive_reel?({ "frames" => ["<circle/>"] })
  end
end
