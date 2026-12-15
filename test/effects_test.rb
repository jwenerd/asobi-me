# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "../lib/studio"

class EffectsTest < Minitest::Test
  # Custom effect validating extensibility hooks for CRT (`screen`) & Risograph (`artwork_wrap`).
  class MockScreenWrapEffect < Studio::Effects::Base
    def static? = false

    def cache_key = "mock-screen-wrap"

    def render(width:, height:, x: 0.0, y: 0.0, t: 0.0, frame: 0)
      y_pos = Float(y) + Float(height) * Float(t)
      Studio::Effects::LayerSet.new(
        defs_svg:      %(<filter id="mock-glow-f#{frame}" x="#{fmt(x)}" y="#{fmt(y)}" ) +
                       %(width="#{fmt(width)}" height="#{fmt(height)}"><feGaussianBlur stdDeviation="2"/></filter>),
        substrate_svg: %(<rect x="#{fmt(x)}" y="#{fmt(y)}" width="#{fmt(width)}" ) +
                       %(height="#{fmt(height)}" fill="#090C10"/>),
        artwork_attrs: { "style" => "mix-blend-mode:screen;", "filter" => "url(#mock-glow-f#{frame})" },
        artwork_wrap:  ->(inner) { %(<g data-plate="cyan">#{inner}</g><g data-plate="magenta">#{inner}</g>) },
        overlay_svg:   %(<line x1="#{fmt(x)}" y1="#{fmt(y_pos)}" x2="#{fmt(Float(x) + Float(width))}" ) +
                       %(y2="#{fmt(y_pos)}" stroke="#FFFFFF" opacity="0.2"/>)
      )
    end
  end

  class SampleScene < Studio::Sequence::Scene
    def background = "#ffffff"

    def render(t)
      circle(30 + 5 * Math.sin(2.0 * Math::PI * t)).colored("#C85A3A")
    end
  end

  def test_resolve_presets_instances_and_errors
    assert_nil Studio::Effects.resolve(nil)

    Studio::Effects.preset_names.each do |preset|
      fx = Studio::Effects.resolve(preset)
      assert_instance_of Studio::Effects::Paper, fx
      assert_equal fx, Studio::Effects.resolve(fx)
      assert_instance_of Studio::Effects::Paper, Studio::Effects.resolve(preset.to_s)
    end

    custom = Studio::Effects.paper(stock: "#abcdef", discoloration: 0.5, crumple: 0.4, grain: 0.2, seed: 99)
    assert_equal "#ABCDEF", custom.stock_hex
    assert_equal custom, Studio::Effects.resolve(custom)

    assert_raises(ArgumentError) { Studio::Effects.resolve(:unknown_effect) }
    assert_raises(ArgumentError) { Studio::Effects.resolve(123) }
    assert_raises(ArgumentError) { Studio::Effects.paper(stock: :cardboard) }
    assert_raises(ArgumentError) { Studio::Effects.paper(stock: "not-hex") }
    assert_raises(ArgumentError) { Studio::Effects.paper(discoloration: 1.5) }
    assert_raises(ArgumentError) { Studio::Effects.paper(crumple: -0.1) }
    assert_raises(ArgumentError) { Studio::Effects.paper(grain: "0.5") }
    assert_raises(ArgumentError) { Studio::Effects.paper(boil: -2) }
  end

  def test_noop_when_canvas_effect_is_nil
    art = Asobi.circle(30).colored("#C85A3A")
    raw_svg = Asobi::SVG.document(art, on: :white, paper: [360, 360])
    raw_frag = Asobi::SVG.fragment(art)

    assert_equal raw_svg, Studio::Effects::SvgCompositor.apply(raw_svg, nil)
    assert_equal raw_frag,
                 Studio::Effects::SvgCompositor.apply_fragment(raw_frag, nil, view_box: [-180, -180, 360, 360])

    Dir.mktmpdir do |tmpdir|
      out_root = File.join(tmpdir, "exports")
      plain_dir = File.join(tmpdir, "98-plain")
      nil_fx_dir = File.join(tmpdir, "99-nil-fx")
      FileUtils.mkdir_p(plain_dir)
      FileUtils.mkdir_p(nil_fx_dir)

      plain_path = File.join(plain_dir, "sketch.rb")
      nil_fx_path = File.join(nil_fx_dir, "sketch.rb")

      File.write(plain_path, <<~RUBY, encoding: "UTF-8")
        # frozen_string_literal: true
        require_relative "#{File.join(Studio::ROOT, 'lib', 'studio')}"
        Studio.sketch(preset: :square, seed: 11) { |_s| circle(40).colored("#1E1B18") }
      RUBY

      File.write(nil_fx_path, <<~RUBY, encoding: "UTF-8")
        # frozen_string_literal: true
        require_relative "#{File.join(Studio::ROOT, 'lib', 'studio')}"
        Studio.sketch(preset: :square, seed: 11, canvas_effect: nil) { |_s| circle(40).colored("#1E1B18") }
      RUBY

      res_a = Studio::Exporter.export(plain_path, out_root:)
      res_b = Studio::Exporter.export(nil_fx_path, out_root:)

      svg_a = File.read(res_a.outputs.first, encoding: "UTF-8")
      svg_b = File.read(res_b.outputs.first, encoding: "UTF-8")
      assert_equal svg_a, svg_b
    end
  end

  def test_paper_determinism_and_boil_seed_stepping
    paper_a = Studio::Effects.paper(stock: :cream, discoloration: 0.45, crumple: 0.55, grain: 0.35, seed: 77)
    paper_b = Studio::Effects.paper(stock: :cream, discoloration: 0.45, crumple: 0.55, grain: 0.35, seed: 77)

    assert paper_a.static?
    layers_f0 = paper_a.render(x: -180, y: -180, width: 360, height: 360, frame: 0)
    layers_f0_b = paper_b.render(x: -180, y: -180, width: 360, height: 360, frame: 0)
    layers_f12 = paper_a.render(x: -180, y: -180, width: 360, height: 360, frame: 12)

    assert_equal layers_f0, layers_f0_b
    assert_equal layers_f0, layers_f12

    boiling = Studio::Effects.paper(boil: 3, seed: 10)
    refute boiling.static?
    assert_equal 10, boiling.effective_seed(0)
    assert_equal 10, boiling.effective_seed(2)
    assert_equal 11, boiling.effective_seed(3)

    b0 = boiling.render(x: -180, y: -180, width: 360, height: 360, frame: 0)
    b2 = boiling.render(x: -180, y: -180, width: 360, height: 360, frame: 2)
    b3 = boiling.render(x: -180, y: -180, width: 360, height: 360, frame: 3)

    assert_equal b0, b2
    refute_equal b0, b3
    assert_includes b0.defs_svg, "asobi-fx-paper-ink-s10"
    assert_includes b3.defs_svg, "asobi-fx-paper-ink-s11"
  end

  def test_svg_compositor_preserves_defs_strips_bg_and_orders_layers
    art = Asobi.circle(50).colored("#C85A3A").glowing(2)
    doc = Asobi::SVG.document(art, on: :white, paper: [360, 360])
    paper = Studio::Effects.paper(stock: :cream, discoloration: 0.5, crumple: 0.6, grain: 0.35, seed: 3901)

    out = Studio::Effects::SvgCompositor.apply(doc, paper)

    # Preserves original artwork filter inside hoisted <defs>
    assert_includes out, "<feGaussianBlur"
    assert_equal 1, out.scan("<defs>").size

    # Uses centered viewBox coordinates in filters and clipPath
    assert_includes out, '<clipPath id="asobi-fx-clip-m180_m180_360_360">'
    assert_includes out, '<rect x="-180" y="-180" width="360" height="360"/>'
    expected_region = 'filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB" ' \
                      'x="-180" y="-180" width="360" height="360"'
    assert_includes out, expected_region

    # Strips Asobi's solid white root background rect so paper substrate is visible
    refute_includes out, 'fill="white"'

    # Verifies exact z-order: defs -> substrate -> coupled artwork -> pointer-events="none" overlay
    defs_idx = out.index("<defs>")
    sub_idx = out.index('data-asobi-fx="substrate"')
    art_idx = out.index('data-asobi-fx="artwork"')
    ovl_idx = out.index('data-asobi-fx="overlay" pointer-events="none"')

    assert defs_idx && sub_idx && art_idx && ovl_idx
    assert_operator defs_idx, :<, sub_idx
    assert_operator sub_idx, :<, art_idx
    assert_operator art_idx, :<, ovl_idx

    # Verifies ink coupling attributes on artwork wrapper
    assert_includes out, 'style="mix-blend-mode:multiply;"'
    assert_includes out, 'filter="url(#asobi-fx-paper-ink-s3901)"'
  end

  def test_extensibility_hooks_screen_blend_and_artwork_wrap
    fx = MockScreenWrapEffect.new
    refute fx.static?
    frag = '<circle r="20" fill="#ff0044"/>'
    out = Studio::Effects::SvgCompositor.apply_fragment(frag, fx, view_box: [-100, -100, 200, 200], t: 0.25, frame: 5)

    assert_includes out, 'data-asobi-fx="substrate"'
    assert_includes out, 'fill="#090C10"'
    assert_includes out, 'style="mix-blend-mode:screen;"'
    assert_includes out, 'filter="url(#mock-glow-f5)"'
    assert_includes out, '<g data-plate="cyan"><circle r="20" fill="#ff0044"/></g>'
    assert_includes out, '<g data-plate="magenta"><circle r="20" fill="#ff0044"/></g>'
    assert_includes out, 'y1="-50"'
  end

  def test_stage_and_sequence_integration_and_digests
    stage = Studio::Stage.new(preset: :square, canvas_effect: :aged_paper)
    assert_instance_of Studio::Effects::Paper, stage.canvas_effect

    seq_plain = Studio::Sequence.define(slug: "plain-seq", preset: :square, fps: 10) do
      scene :one, SampleScene, duration: 1.0
    end
    seq_fx = Studio::Sequence.define(slug: "fx-seq", preset: :square, fps: 10, canvas_effect: :newsprint) do
      scene :one, SampleScene, duration: 1.0
    end

    assert_nil seq_plain.stage.canvas_effect
    assert_instance_of Studio::Effects::Paper, seq_fx.stage.canvas_effect

    seg_plain = seq_plain.compile.segments.first
    seg_fx = seq_fx.compile.segments.first

    d_plain = Studio::Sequence::FrameRenderer.segment_digest(seg_plain, sequence: seq_plain)
    d_fx = Studio::Sequence::FrameRenderer.segment_digest(seg_fx, sequence: seq_fx)
    refute_equal d_plain, d_fx

    rendered = Studio::Sequence::FrameRenderer.render_segment(seg_fx, stage: seq_fx.stage)
    assert_equal 10, rendered["frames"].size
    assert_includes rendered["frames"].first["svg"], 'data-asobi-fx="substrate"'
    assert_includes rendered["frames"].first["svg"], "#EAE4D7"
  end
end
