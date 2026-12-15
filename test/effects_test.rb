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

    expected_classes = {
      paper: Studio::Effects::Paper,
      aged_paper: Studio::Effects::Paper,
      crumpled_paper: Studio::Effects::Paper,
      newsprint: Studio::Effects::Paper,
      crt: Studio::Effects::Crt,
      crt_amber: Studio::Effects::Crt,
      crt_green: Studio::Effects::Crt,
      crt_pvm: Studio::Effects::Crt,
      canvas: Studio::Effects::Canvas,
      linen_canvas: Studio::Effects::Canvas,
      raw_canvas: Studio::Effects::Canvas,
      easel_canvas: Studio::Effects::Canvas,
      risograph: Studio::Effects::Risograph,
      riso_zine: Studio::Effects::Risograph,
      screenprint: Studio::Effects::Risograph,
      lenticular: Studio::Effects::Lenticular,
      prismatic_sheet: Studio::Effects::Lenticular,
      lenticular_card: Studio::Effects::Lenticular,
      holo_foil: Studio::Effects::Lenticular,
      cross_stitch: Studio::Effects::CrossStitch,
      linen_aida: Studio::Effects::CrossStitch,
      fine_needlepoint: Studio::Effects::CrossStitch,
      midnight_sampler: Studio::Effects::CrossStitch,
      watercolor: Studio::Effects::Watercolor,
      wet_on_wet: Studio::Effects::Watercolor,
      hot_press_wash: Studio::Effects::Watercolor,
      sumi_wash: Studio::Effects::Watercolor
    }

    assert_equal expected_classes.keys.sort, Studio::Effects.preset_names.sort

    expected_classes.each do |preset, klass|
      fx = Studio::Effects.resolve(preset)
      assert_instance_of klass, fx
      assert_equal fx, Studio::Effects.resolve(fx)
      assert_instance_of klass, Studio::Effects.resolve(preset.to_s)
    end

    custom = Studio::Effects.paper(stock: "#abcdef", discoloration: 0.5, crumple: 0.4, grain: 0.2, seed: 99)
    assert_equal "#ABCDEF", custom.stock_hex
    assert_equal custom, Studio::Effects.resolve(custom)

    custom_crt = Studio::Effects.crt(phosphor: "#ff8822")
    assert_equal "#FF8822", custom_crt.phosphor_hex

    custom_canvas = Studio::Effects.canvas(fabric: "#eeddcc")
    assert_equal "#EEDDCC", custom_canvas.fabric_hex

    custom_riso = Studio::Effects.risograph(stock: "#f0eee9")
    assert_equal "#F0EEE9", custom_riso.stock_hex

    custom_lent = Studio::Effects.lenticular(substrate: "#112233")
    assert_equal "#112233", custom_lent.substrate_hex

    custom_xs = Studio::Effects.cross_stitch(fabric: "#223344")
    assert_equal "#223344", custom_xs.fabric_hex

    custom_wc = Studio::Effects.watercolor(stock: "#f0e8dc")
    assert_equal "#F0E8DC", custom_wc.stock_hex

    assert_raises(ArgumentError) { Studio::Effects.resolve(:unknown_effect) }
    assert_raises(ArgumentError) { Studio::Effects.resolve(123) }
    assert_raises(ArgumentError) { Studio::Effects.paper(stock: :cardboard) }
    assert_raises(ArgumentError) { Studio::Effects.paper(stock: "not-hex") }
    assert_raises(ArgumentError) { Studio::Effects.paper(discoloration: 1.5) }
    assert_raises(ArgumentError) { Studio::Effects.paper(crumple: -0.1) }
    assert_raises(ArgumentError) { Studio::Effects.paper(grain: "0.5") }
    assert_raises(ArgumentError) { Studio::Effects.paper(boil: -2) }
    assert_raises(ArgumentError) { Studio::Effects.crt(phosphor: :blue) }
    assert_raises(ArgumentError) { Studio::Effects.crt(scanlines: 1.2) }
    assert_raises(ArgumentError) { Studio::Effects.crt(hum_bar: -0.2) }
    assert_raises(ArgumentError) { Studio::Effects.canvas(fabric: :velvet) }
    assert_raises(ArgumentError) { Studio::Effects.canvas(thread_scale: 0.2) }
    assert_raises(ArgumentError) { Studio::Effects.canvas(frame: :gold_leaf) }
    assert_raises(ArgumentError) { Studio::Effects.risograph(stock: :glossy) }
    assert_raises(ArgumentError) { Studio::Effects.risograph(misregistration: 1.5) }
    assert_raises(ArgumentError) { Studio::Effects.risograph(boil: -1) }
    assert_raises(ArgumentError) { Studio::Effects.lenticular(pitch: 1.0) }
    assert_raises(ArgumentError) { Studio::Effects.lenticular(parallax: 1.5) }
    assert_raises(ArgumentError) { Studio::Effects.lenticular(dispersion: -0.1) }
    assert_raises(ArgumentError) { Studio::Effects.lenticular(rib_sheen: 2.0) }
    assert_raises(ArgumentError) { Studio::Effects.lenticular(tilt: -0.5) }
    assert_raises(ArgumentError) { Studio::Effects.lenticular(orientation: :diagonal) }
    assert_raises(ArgumentError) { Studio::Effects.lenticular(substrate: :velvet) }
    assert_raises(ArgumentError) { Studio::Effects.cross_stitch(fabric: :velvet) }
    assert_raises(ArgumentError) { Studio::Effects.cross_stitch(pitch: 1.0) }
    assert_raises(ArgumentError) { Studio::Effects.cross_stitch(pitch: 25.0) }
    assert_raises(ArgumentError) { Studio::Effects.cross_stitch(relief: 1.5) }
    assert_raises(ArgumentError) { Studio::Effects.cross_stitch(weave: -0.1) }
    assert_raises(ArgumentError) { Studio::Effects.cross_stitch(aging: 1.2) }
    assert_raises(ArgumentError) { Studio::Effects.cross_stitch(boil: -1) }
    assert_raises(ArgumentError) { Studio::Effects.watercolor(stock: :velvet) }
    assert_raises(ArgumentError) { Studio::Effects.watercolor(stock: "not-hex") }
    assert_raises(ArgumentError) { Studio::Effects.watercolor(pooling: 1.5) }
    assert_raises(ArgumentError) { Studio::Effects.watercolor(bloom: -0.1) }
    assert_raises(ArgumentError) { Studio::Effects.watercolor(granulation: 1.2) }
    assert_raises(ArgumentError) { Studio::Effects.watercolor(tooth: -0.2) }
    assert_raises(ArgumentError) { Studio::Effects.watercolor(aging: 1.5) }
    assert_raises(ArgumentError) { Studio::Effects.watercolor(boil: -1) }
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

  def test_crt_static_determinism_hum_bar_and_compositor
    static_crt = Studio::Effects.crt(hum_bar: 0.0, flicker: 0.0, seed: 40)
    assert static_crt.static?

    hum_only_crt = Studio::Effects.crt(hum_bar: 0.3, flicker: 0.0, seed: 40)
    flicker_only_crt = Studio::Effects.crt(hum_bar: 0.0, flicker: 0.2, seed: 40)
    refute hum_only_crt.static?
    refute flicker_only_crt.static?

    crt = Studio::Effects.crt(phosphor: :rgb, scanlines: 0.55, bloom: 0.5, chromatic: 0.45,
                              hum_bar: 0.35, flicker: 0.15, seed: 4001)
    refute crt.static?

    a = crt.render(x: -180, y: -180, width: 360, height: 360, t: 0.0, frame: 0)
    b = crt.render(x: -180, y: -180, width: 360, height: 360, t: 0.0, frame: 0)
    c = crt.render(x: -180, y: -180, width: 360, height: 360, t: 0.5, frame: 0)
    d = crt.render(x: -180, y: -180, width: 360, height: 360, t: 0.0, frame: 1)

    assert_equal a, b
    refute_equal a.overlay_svg, c.overlay_svg
    refute_equal a.defs_svg, d.defs_svg

    art = Asobi.circle(50).colored("#5CE1E6").glowing(2)
    doc = Asobi::SVG.document(art, on: :white, paper: [360, 360])
    out = Studio::Effects::SvgCompositor.apply(doc, crt, t: 0.25, frame: 3)

    assert_includes out, "<feGaussianBlur"
    assert_equal 1, out.scan("<defs>").size
    assert_includes out, 'filterUnits="userSpaceOnUse"'
    assert_includes out, 'style="mix-blend-mode:screen;"'
    assert_includes out, "asobi-fx-crt-beam-s4001-f3"
    assert_includes out, "asobi-fx-crt-scanlines-s4001-f3"
  end

  def test_canvas_and_risograph_compositing_and_static_contracts
    canvas = Studio::Effects.canvas(fabric: :linen, weave: 0.6, tooth: 0.5, frame: :easel, aging: 0.25, seed: 4101)
    assert canvas.static?

    riso_static = Studio::Effects.risograph(misregistration: 0.5, grain: 0.55, ink_bleed: 0.25, seed: 4201)
    assert riso_static.static?

    riso_boil = Studio::Effects.risograph(boil: 3, seed: 4201)
    refute riso_boil.static?
    assert_equal 4201, riso_boil.effective_seed(0)
    assert_equal 4202, riso_boil.effective_seed(3)

    art = Asobi.circle(50).colored("#FF48B0").glowing(2)
    doc = Asobi::SVG.document(art, on: :white, paper: [360, 360])

    out_canvas = Studio::Effects::SvgCompositor.apply(doc, canvas)
    assert_equal 1, out_canvas.scan("<defs>").size
    assert_includes out_canvas, 'filterUnits="userSpaceOnUse"'
    assert_includes out_canvas, 'style="mix-blend-mode:normal;"'
    assert_includes out_canvas, "asobi-fx-canvas-paint-s4101"
    assert_includes out_canvas, "asobi-fx-canvas-wood-s4101"

    out_riso = Studio::Effects::SvgCompositor.apply(doc, riso_static)
    assert_equal 1, out_riso.scan("<defs>").size
    assert_includes out_riso, 'filterUnits="userSpaceOnUse"'
    assert_includes out_riso, 'style="mix-blend-mode:multiply;"'
    assert_includes out_riso, "asobi-fx-riso-print-s4201"
  end

  def test_non_static_effects_render_per_frame_in_loop_and_sequence
    crt = Studio::Effects.crt(hum_bar: 0.4, flicker: 0.1, seed: 4001)
    loop_frames = Studio::LoopRenderer.build_loop_frames(
      ['<circle r="20" fill="#5CE1E6"/>', '<circle r="20" fill="#5CE1E6"/>'],
      background: "#ffffff",
      view:       [-180, -180, 360, 360],
      effect:     crt
    )
    assert_equal 2, loop_frames.size
    refute_equal loop_frames[0][:svg], loop_frames[1][:svg]

    seq_crt = Studio::Sequence.define(slug: "crt-seq", preset: :square, fps: 10, canvas_effect: :crt) do
      scene :one, SampleScene, duration: 1.0
    end
    rendered_crt = Studio::Sequence::FrameRenderer.render_segment(seq_crt.compile.segments.first, stage: seq_crt.stage)
    assert_equal 10, rendered_crt["frames"].size
    refute_equal rendered_crt["frames"][0]["svg"], rendered_crt["frames"][5]["svg"]

    seq_riso = Studio::Sequence.define(slug: "riso-seq", preset: :square, fps: 10, canvas_effect: :riso_zine) do
      scene :one, SampleScene, duration: 1.0
    end
    rendered_riso = Studio::Sequence::FrameRenderer.render_segment(seq_riso.compile.segments.first,
                                                                   stage: seq_riso.stage)
    assert_includes rendered_riso["frames"][0]["svg"], "asobi-fx-riso-print-s1"
    assert_includes rendered_riso["frames"][2]["svg"], "asobi-fx-riso-print-s1"
    assert_includes rendered_riso["frames"][3]["svg"], "asobi-fx-riso-print-s2"

    lent = Studio::Effects.resolve(:lenticular)
    lent_frames = Studio::LoopRenderer.build_loop_frames(
      ['<circle r="20" fill="#F7F5EE"/>', '<circle r="20" fill="#F7F5EE"/>'],
      background: "#0B0D14",
      view:       [-180, -180, 360, 360],
      effect:     lent
    )
    assert_equal 2, lent_frames.size
    refute_equal lent_frames[0][:svg], lent_frames[1][:svg]

    seq_lent = Studio::Sequence.define(slug: "lent-seq", preset: :square, fps: 10, canvas_effect: :lenticular) do
      scene :one, SampleScene, duration: 1.0
    end
    rendered_lent = Studio::Sequence::FrameRenderer.render_segment(seq_lent.compile.segments.first,
                                                                   stage: seq_lent.stage)
    assert_equal 10, rendered_lent["frames"].size
    refute_equal rendered_lent["frames"][0]["svg"], rendered_lent["frames"][5]["svg"]
  end

  def test_lenticular_transparency_substrate_static_and_compositor
    static_lent = Studio::Effects.lenticular(tilt: 0.0, seed: 55)
    assert static_lent.static?

    animated_lent = Studio::Effects.lenticular(tilt: 0.25, seed: 55)
    refute animated_lent.static?

    a = animated_lent.render(x: -180, y: -180, width: 360, height: 360, t: 0.25, frame: 45)
    b = animated_lent.render(x: -180, y: -180, width: 360, height: 360, t: 0.25, frame: 45)
    c = animated_lent.render(x: -180, y: -180, width: 360, height: 360, t: 0.75, frame: 135)
    assert_equal a, b
    refute_equal a.overlay_svg, c.overlay_svg
    refute_equal a.defs_svg, c.defs_svg

    assert_empty a.substrate_svg

    art = Asobi.circle(50).colored("#F7F5EE")
    doc = Asobi::SVG.document(art, on: "#0B0D14", paper: [360, 360])

    out_transparent = Studio::Effects::SvgCompositor.apply(doc, animated_lent, t: 0.25, frame: 45)
    assert_equal 1, out_transparent.scan("<defs>").size
    assert_includes out_transparent, 'filterUnits="userSpaceOnUse"'
    assert_includes out_transparent, 'fill="#0B0D14"'
    refute_includes out_transparent, 'data-asobi-fx="substrate"'
    assert_includes out_transparent, "<feDisplacementMap"
    assert_includes out_transparent, "<feTile"

    card_fx = Studio::Effects.resolve(:lenticular_card)
    out_card = Studio::Effects::SvgCompositor.apply(doc, card_fx, t: 0.5, frame: 90)
    assert_includes out_card, 'data-asobi-fx="substrate"'
    assert_includes out_card, "#0B0E16"
    refute_includes out_card, 'fill="#0B0D14"'
  end

  def test_cross_stitch_quantization_boil_and_compositor
    static_xs = Studio::Effects.cross_stitch(fabric: :ivory, pitch: 7.5, relief: 0.65, weave: 0.55, seed: 59)
    assert static_xs.static?
    assert_includes static_xs.cache_key, "cross_stitch(fabric=#F4EFE2"

    a = static_xs.render(x: -180, y: -180, width: 360, height: 360, frame: 0)
    b = static_xs.render(x: -180, y: -180, width: 360, height: 360, frame: 0)
    c = static_xs.render(x: -180, y: -180, width: 360, height: 360, frame: 18)
    assert_equal a, b
    assert_equal a, c

    boiling_xs = Studio::Effects.cross_stitch(boil: 3, seed: 59)
    refute boiling_xs.static?
    assert_equal 59, boiling_xs.effective_seed(0)
    assert_equal 59, boiling_xs.effective_seed(2)
    assert_equal 60, boiling_xs.effective_seed(3)

    b0 = boiling_xs.render(x: -180, y: -180, width: 360, height: 360, frame: 0)
    b3 = boiling_xs.render(x: -180, y: -180, width: 360, height: 360, frame: 3)
    refute_equal b0, b3
    assert_includes b0.defs_svg, "asobi-fx-xstitch-stitch-s59"
    assert_includes b3.defs_svg, "asobi-fx-xstitch-stitch-s60"

    art = Asobi.circle(50).colored("#C85A3A")
    doc = Asobi::SVG.document(art, on: :white, paper: [360, 360])
    out = Studio::Effects::SvgCompositor.apply(doc, static_xs)

    assert_equal 1, out.scan("<defs>").size
    assert_includes out, 'filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB"'
    assert_includes out, 'data-asobi-fx="substrate"'
    assert_includes out, 'style="mix-blend-mode:normal;"'
    assert_includes out, "<feMorphology"
    assert_includes out, "<feTile"
    assert_includes out, "<feImage"
    refute_includes out, 'fill="white"'

    loop_frames = Studio::LoopRenderer.build_loop_frames(
      ['<circle r="20" fill="#C85A3A"/>', '<circle r="20" fill="#C85A3A"/>'],
      background: "#ffffff",
      view:       [-180, -180, 360, 360],
      effect:     boiling_xs
    )
    assert_equal 2, loop_frames.size
    assert_equal loop_frames[0][:svg], loop_frames[1][:svg]

    loop_frames_stepped = Studio::LoopRenderer.build_loop_frames(
      Array.new(4, '<circle r="20" fill="#C85A3A"/>'),
      background: "#ffffff",
      view:       [-180, -180, 360, 360],
      effect:     boiling_xs
    )
    refute_equal loop_frames_stepped[0][:svg], loop_frames_stepped[3][:svg]

    seq_xs = Studio::Sequence.define(slug: "xs-seq", preset: :square, fps: 10, canvas_effect: boiling_xs) do
      scene :one, SampleScene, duration: 1.0
    end
    rendered_xs = Studio::Sequence::FrameRenderer.render_segment(seq_xs.compile.segments.first, stage: seq_xs.stage)
    assert_includes rendered_xs["frames"][0]["svg"], "asobi-fx-xstitch-stitch-s59"
    assert_includes rendered_xs["frames"][3]["svg"], "asobi-fx-xstitch-stitch-s60"
  end

  def test_watercolor_pooling_bloom_granulation_boil_and_compositor
    static_wc = Studio::Effects.watercolor(stock: :cold_press, pooling: 0.55, bloom: 0.45,
                                           granulation: 0.45, tooth: 0.5, aging: 0.18, seed: 63)
    assert static_wc.static?
    assert_includes static_wc.cache_key, "watercolor(stock=#F7F3EA"

    a = static_wc.render(x: -180, y: -180, width: 360, height: 360, frame: 0)
    b = static_wc.render(x: -180, y: -180, width: 360, height: 360, frame: 0)
    c = static_wc.render(x: -180, y: -180, width: 360, height: 360, frame: 18)
    assert_equal a, b
    assert_equal a, c

    sumi_wc = Studio::Effects.resolve(:sumi_wash)
    refute sumi_wc.static?
    assert_equal 1, sumi_wc.effective_seed(0)
    assert_equal 1, sumi_wc.effective_seed(3)
    assert_equal 2, sumi_wc.effective_seed(4)

    b0 = sumi_wc.render(x: -180, y: -180, width: 360, height: 360, frame: 0)
    b4 = sumi_wc.render(x: -180, y: -180, width: 360, height: 360, frame: 4)
    refute_equal b0, b4
    assert_includes b0.defs_svg, "asobi-fx-wc-wash-s1"
    assert_includes b4.defs_svg, "asobi-fx-wc-wash-s2"

    art = Asobi.circle(50).colored("#C85A3A").glowing(2)
    doc = Asobi::SVG.document(art, on: :white, paper: [360, 360])
    out = Studio::Effects::SvgCompositor.apply(doc, static_wc)

    assert_equal 1, out.scan("<defs>").size
    assert_includes out, 'filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB"'
    assert_includes out, 'data-asobi-fx="substrate"'
    assert_includes out, 'style="mix-blend-mode:multiply;"'
    assert_includes out, "<feMorphology"
    assert_includes out, "<feDisplacementMap"
    assert_includes out, "<feGaussianBlur"
    assert_includes out, "<feTurbulence"
    refute_includes out, 'fill="white"'

    loop_frames = Studio::LoopRenderer.build_loop_frames(
      Array.new(5, '<circle r="20" fill="#2A2B2E"/>'),
      background: "#ffffff",
      view:       [-180, -180, 360, 360],
      effect:     sumi_wc
    )
    assert_equal 5, loop_frames.size
    assert_equal loop_frames[0][:svg], loop_frames[3][:svg]
    refute_equal loop_frames[0][:svg], loop_frames[4][:svg]

    seq_wc = Studio::Sequence.define(slug: "wc-seq", preset: :square, fps: 10, canvas_effect: sumi_wc) do
      scene :one, SampleScene, duration: 1.0
    end
    rendered_wc = Studio::Sequence::FrameRenderer.render_segment(seq_wc.compile.segments.first, stage: seq_wc.stage)
    assert_includes rendered_wc["frames"][0]["svg"], "asobi-fx-wc-wash-s1"
    assert_includes rendered_wc["frames"][3]["svg"], "asobi-fx-wc-wash-s1"
    assert_includes rendered_wc["frames"][4]["svg"], "asobi-fx-wc-wash-s2"
  end
end
