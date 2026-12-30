# frozen_string_literal: true

require "minitest/autorun"
require "rexml/document"
require "tmpdir"
require_relative "../lib/studio"

class MaterialsTest < Minitest::Test
  def test_namespace_alias_factories_and_option_validation
    assert_same Studio::Materials, Studio::Fills

    assert_instance_of Studio::Materials::Clay, Studio::Materials.clay
    assert_instance_of Studio::Materials::Snow, Studio::Materials.snow
    assert_instance_of Studio::Materials::Terrazzo, Studio::Materials.terrazzo
    assert_instance_of Studio::Materials::Halftone, Studio::Materials.halftone
    assert_instance_of Studio::Materials::Felt, Studio::Materials.felt
    assert_instance_of Studio::Materials::Texture, Studio::Materials.texture(:terracotta_raw)
    assert_instance_of Studio::Materials::Texture, Studio::Materials.image(:denim)
    assert_operator Studio::Materials::Clay, :<, Studio::Materials::Texture

    assert_raises(ArgumentError) { Studio::Materials.clay(color: "not-a-hex") }
    assert_raises(ArgumentError) { Studio::Materials.clay(space: :screen) }
    assert_raises(ArgumentError) { Studio::Materials.clay(quality: :ultra) }
    assert_raises(ArgumentError) { Studio::Materials.clay(seed: "42") }
    assert_raises(ArgumentError) { Studio::Materials.clay(edge_roughness: 1.5) }
    assert_raises(ArgumentError) { Studio::Materials.halftone(dot_size: 0.99) }
    assert_raises(ArgumentError) { Studio::Materials.texture }
    assert_raises(ArgumentError) { Studio::Materials.texture(:nonexistent_texture_xyz) }
    assert_raises(ArgumentError) { Studio::Materials.texture(:cork, blend: :xor) }
    assert_raises(ArgumentError) { Studio::Materials.clay(bogus: 123) }
  end

  def test_textures_registry_catalog_aliases_and_data_uri
    available = Studio::Textures.available
    assert_equal 26, available.size

    assert_equal :clay_plaster, Studio::Textures.resolve(:clay).key
    assert_equal :clay_raw_sculpt, Studio::Textures.resolve(:clay_sculpt).key
    assert_equal :foil_crumpled, Studio::Textures.resolve(:foil).key
    assert_equal :concrete_smooth, Studio::Textures.resolve(:concrete).key
    assert_equal :cardboard_fluted, Studio::Textures.resolve(:cardboard).key
    assert_equal :moss_botanical, Studio::Textures.resolve(:moss).key
    assert_equal :wicker_woven, Studio::Textures.resolve(:wicker).key
    assert_equal :terracotta_raw, Studio::Textures.resolve(:terracotta).key
    assert_equal :wood_oak_grain, Studio::Textures.resolve(:oak).key
    assert_equal :wool_felt, Studio::Textures.resolve("wool-felt.jpg").key

    spec = Studio::Textures.resolve(:clay_plaster)
    uri = Studio::Textures.data_uri(spec)
    assert_operator uri, :start_with?, "data:image/jpeg;base64,"
    assert_operator Studio::Textures.asset_id(spec), :start_with?, "mat-img-"
    assert_raises(ArgumentError) { Studio::Textures.resolve("does-not-exist-anywhere") }
  end

  def test_defs_deduplication_across_twenty_circles
    snow = Studio::Materials.snow(seed: 42)
    composer = Studio::Materials::SvgComposer.new(width: 360, height: 360, view_box: [-180, -180, 360, 360])
    20.times do |idx|
      composer.render_shape(
        { type: :circle, cx: -120 + idx * 12, cy: (idx % 4) * 25, r: 14 },
        material: snow
      )
    end
    filter_ids = composer.defs_markup.scan(/<filter\s+id="(mat-snow-[^"]+)"/).flatten
    assert_equal 1, filter_ids.size, "Expected 1 <filter> in SvgComposer defs, got #{filter_ids.inspect}"

    stage = Studio::Stage.new(preset: :square, seed: 42)
    clay = Studio::Materials.clay(color: "#C96A4B", seed: 42)
    circles = Array.new(20) do |idx|
      stage.circle(cx: -120 + idx * 12, cy: (idx % 4) * 25, r: 14, fill: clay)
    end
    svg = Studio.compose(*circles).to_svg(paper: stage.paper)
    doc = REXML::Document.new(svg)
    assert_equal 1, doc.elements.to_a("//defs/image").size, "Expected exactly 1 <image> in SVG <defs>"
    assert_equal 1, doc.elements.to_a("//defs/pattern").size, "Expected exactly 1 <pattern> in SVG <defs>"
    clay_filters = doc.elements.to_a("//defs/filter").select { |el| el.attributes["id"].start_with?("mat-clay-") }
    assert_equal 1, clay_filters.size, "Expected exactly 1 clay edge <filter> in SVG <defs>"
  end

  def test_valid_xml_across_all_materials_in_object_and_world_space
    stage = Studio::Stage.new(preset: :square, seed: 7)
    materials = [
      Studio::Materials.clay(seed: 1),
      Studio::Materials.snow(seed: 2),
      Studio::Materials.terrazzo(seed: 3),
      Studio::Materials.halftone(seed: 5, angle: 22.5),
      Studio::Materials.felt(seed: 6),
      Studio::Materials.texture(:terracotta_raw, seed: 7),
      Studio::Materials.texture(:wool_felt, color: "#4A7C59", blend: :soft_light, lighting: 0.35, seed: 8)
    ]

    %i[object world].each do |space|
      materials.each do |base_mat|
        mat = base_mat.class.new(**base_mat.options, space:)
        shape = stage.rect(cx: 15, cy: -10, width: 120, height: 80, rx: 12, fill: mat, stroke: "#222222",
                           stroke_width: 2)
        svg = shape.to_svg(paper: stage.paper)
        doc = REXML::Document.new(svg)
        assert_equal "svg", doc.root.name

        if space == :world
          if mat.uses_pattern?
            assert_includes svg, "patternUnits=\"userSpaceOnUse\""
            assert_includes svg, "clip-path=\"url(#mat-clip-"
          elsif mat.edge_filter_only?
            assert_includes svg, "<use href=\"#mat-world-"
          else
            assert_includes svg, "filterUnits=\"userSpaceOnUse\""
            assert_includes svg, "<use href=\"#mat-world-"
          end
        elsif mat.uses_pattern?
          assert_includes svg, "patternUnits=\"userSpaceOnUse\""
        elsif !mat.edge_filter_only?
          assert_includes svg, "filterUnits=\"objectBoundingBox\""
        end
      end
    end
  end

  def test_texture_direct_vs_tinted_lighting_desaturate_and_boil
    stage = Studio::Stage.new(preset: :square, seed: 9)

    direct = Studio::Materials.texture(:terracotta_raw, tile_size: 100.0, seed: 9)
    assert direct.direct_fill?
    refute direct.desaturate_active?
    direct_svg = stage.circle(cx: 0, cy: 0, r: 50, fill: direct).to_svg(paper: stage.paper)
    refute_includes direct_svg, "mat-desat"
    assert_includes direct_svg, "fill=\"url(#mat-texture-"

    tinted = Studio::Materials.texture(
      :clay_plaster,
      color:          "#D99B38",
      blend:          :soft_light,
      desaturate:     :auto,
      lighting:       0.45,
      edge_roughness: 0.30,
      boil_fps:       6,
      seed:           9
    )
    refute tinted.direct_fill?
    assert tinted.desaturate_active?

    svg_t0 = stage.circle(cx: 0, cy: 0, r: 50, fill: tinted, time: 0.0).to_svg(paper: stage.paper)
    svg_t02 = stage.circle(cx: 0, cy: 0, r: 50, fill: tinted, time: 0.2).to_svg(paper: stage.paper)
    assert_includes svg_t0, "mat-desat"
    assert_includes svg_t0, "mix-blend-mode:soft-light"
    assert_includes svg_t0, "-light)"
    refute_equal svg_t0, svg_t02
  end

  def test_stroke_mode_separate_vs_unified
    stage = Studio::Stage.new(preset: :square, seed: 10)
    clay = Studio::Materials.clay(color: "#C96A4B", seed: 10, edge_roughness: 0.3)

    separate_shape = stage.circle(
      cx: 0, cy: 0, r: 60,
      fill: clay, stroke: "#2A1E1A", stroke_width: 4, stroke_dasharray: "6 4",
      stroke_mode: :separate
    )
    sep_svg = separate_shape.to_svg(paper: stage.paper)
    sep_doc = REXML::Document.new(sep_svg)
    filtered_groups = sep_doc.elements.to_a("//svg/g[@filter]")
    assert_equal 1, filtered_groups.size
    assert_equal "none", filtered_groups.first.elements["./g"].attributes["stroke"]

    stroke_groups = sep_doc.elements.to_a("//svg/g[@fill='none']/g[@stroke='#2A1E1A']")
    assert_equal 1, stroke_groups.size
    assert_equal "4", stroke_groups.first.attributes["stroke-width"]
    assert_equal "6 4", stroke_groups.first.attributes["stroke-dasharray"]

    unified_shape = stage.circle(
      cx: 0, cy: 0, r: 60,
      fill: clay, stroke: "#2A1E1A", stroke_width: 4,
      stroke_mode: :unified
    )
    uni_svg = unified_shape.to_svg(paper: stage.paper)
    uni_doc = REXML::Document.new(uni_svg)
    assert_equal 0, uni_doc.elements.to_a("//svg/g[@fill='none']").size
    assert_equal 1, uni_doc.elements.to_a("//svg/g[@filter]//g[@stroke='#2A1E1A']").size
  end

  def test_with_material_merges_compound_shapes_and_emits_valid_clip_path
    stage = Studio::Stage.new(preset: :square, seed: 7)
    snow = Studio::Materials.snow(color: "#F3F8FC", seed: 7, edge_roughness: 0.25)

    snowman = stage.with_material(snow, stroke_mode: :separate) do |g|
      g.circle(cx: 0, cy: 70, r: 55, stroke: "#8EA8C3", stroke_width: 3)
      g.circle(cx: 0, cy: 5, r: 40, stroke: "#8EA8C3", stroke_width: 3)
      g.circle(cx: 0, cy: -45, r: 28, stroke: "#8EA8C3", stroke_width: 3)
    end

    svg = snowman.to_svg(paper: stage.paper)
    doc = REXML::Document.new(svg)

    clip_paths = doc.elements.to_a("//defs/clipPath")
    assert_equal 1, clip_paths.size, "Expected 1 union <clipPath> for compound group"
    assert_equal 0, clip_paths.first.elements.to_a(".//g").size, "<clipPath> must never contain <g> elements"
    assert_equal 3, clip_paths.first.elements.to_a("./circle").size

    filtered_groups = doc.elements.to_a("//svg/g[@filter]")
    assert_equal 1, filtered_groups.size
    assert_equal 3, filtered_groups.first.elements.to_a("./circle").size

    stroke_circles = doc.elements.to_a("//svg/g[@fill='none']/g[@stroke='#8EA8C3']/circle")
    assert_equal 3, stroke_circles.size
  end

  def test_boil_fps_quantization_and_reel_frame_distinctness
    clay = Studio::Materials.clay(color: "#C96A4B", seed: 42, boil_fps: 6)

    id_t0 = clay.def_id(step: clay.step_for(0.0))
    id_t01 = clay.def_id(step: clay.step_for(0.1))
    id_t02 = clay.def_id(step: clay.step_for(0.2))

    assert_equal id_t0, id_t01
    refute_equal id_t0, id_t02

    stage = Studio::Stage.new(preset: :square, seed: 42)
    motion = Asobi.nothing.animate(every: 1.0) do |_pic, t|
      stage.circle(cx: 0, cy: 0, r: 60, fill: clay, time: t)
    end
    reel = Asobi::Reel.of(motion, fps: 10, paper: stage.paper)
    frames = reel.fetch("frames")
    assert_equal 10, frames.size
    assert_equal frames[0], frames[1], "Frames 0 (t=0.0) and 1 (t=0.1) at boil_fps=6 should share step 0"
    refute_equal frames[0], frames[2], "Frame 2 (t=0.2) at boil_fps=6 should advance to step 1"
  end

  def test_quality_light_reduces_octaves_and_halves_overlay_count
    stage = Studio::Stage.new(preset: :square, seed: 11)
    standard_clay = Studio::Materials.clay(seed: 11, quality: :standard, speckle_density: 0.6)
    light_clay = Studio::Materials.clay(seed: 11, quality: :light, speckle_density: 0.6)

    std_svg = stage.circle(cx: 0, cy: 0, r: 100, fill: standard_clay).to_svg(paper: stage.paper)
    lgt_svg = stage.circle(cx: 0, cy: 0, r: 100, fill: light_clay).to_svg(paper: stage.paper)

    std_doc = REXML::Document.new(std_svg)
    lgt_doc = REXML::Document.new(lgt_svg)

    std_octaves = std_doc.elements.to_a("//defs/filter/feTurbulence").map { |e| Integer(e.attributes["numOctaves"]) }
    lgt_octaves = lgt_doc.elements.to_a("//defs/filter/feTurbulence").map { |e| Integer(e.attributes["numOctaves"]) }
    assert_includes std_octaves, 3
    assert(lgt_octaves.all?(1))

    std_speckles = std_doc.elements.to_a("//svg/g[@filter]/g[@clip-path]/circle").size
    lgt_speckles = lgt_doc.elements.to_a("//svg/g[@filter]/g[@clip-path]/circle").size
    assert_operator std_speckles, :>, 10
    assert_equal (std_speckles * 0.5).round, lgt_speckles
  end

  def test_stacking_materials_with_canvas_effect_produces_no_id_collisions
    stage = Studio::Sketch::Stage.new(preset: :square, seed: 21, on: "#F8F1E5", canvas_effect: :paper)
    clay = Studio::Materials.clay(color: "#C96A4B", seed: 21, boil_fps: 6)
    shape = stage.circle(cx: 0, cy: 0, r: 80, fill: clay, stroke: "#2A1E1A", stroke_width: 3, time: 0.25)

    base_svg = Asobi::SVG.document(shape, on: stage.on, paper: stage.paper)
    composited = Studio::Effects::SvgCompositor.apply(base_svg, stage.canvas_effect, t: 0.25, frame: 7)

    doc = REXML::Document.new(composited)
    ids = doc.elements.to_a("//*[@id]").map { |el| el.attributes["id"] }
    assert_equal ids.uniq.size, ids.size, "Duplicate IDs detected when stacking Materials and Effects: #{ids.inspect}"
    assert(ids.any? { |id| id.start_with?("mat-clay-") })
    assert(ids.any? { |id| id.start_with?("asobi-fx-") })
  end

  def test_world_vs_object_transforms_and_studio_sketch_clipping
    stage = Studio::Stage.new(preset: :square, seed: 5)
    world_tz = Studio::Materials.terrazzo(space: :world, seed: 5)
    obj_tz = Studio::Materials.terrazzo(space: :object, seed: 5)

    moved_world = stage.circle(cx: 0, cy: 0, r: 40, fill: world_tz).move(right: 50, down: -20)
    moved_obj = stage.circle(cx: 0, cy: 0, r: 40, fill: obj_tz).move(right: 50, down: -20)

    world_svg = moved_world.to_svg(paper: stage.paper)
    obj_svg = moved_obj.to_svg(paper: stage.paper)

    assert_includes world_svg, "<use href=\"#mat-world-"
    assert_includes world_svg, "translate(50 -20)"
    assert_includes obj_svg, "<g transform=\"translate(50 -20)\">"

    previous_live = ENV.fetch("ASOBI_LIVE", nil)
    ENV["ASOBI_LIVE"] = "0"
    piece = Studio.sketch(preset: :square, on: "#F8F1E5", canvas_effect: :paper, seed: 5) do |s|
      ht = Studio::Materials.halftone(space: :world, seed: 5)
      s.circle(cx: 10, cy: 10, r: 60, fill: ht)
    end
    svg = Asobi::SVG.document(piece, on: "#F8F1E5", paper: [360, 360])
    composited = Studio::Effects::SvgCompositor.apply(svg, Studio::Effects.paper(seed: 5))
    doc = REXML::Document.new(composited)
    assert_equal "svg", doc.root.name
    assert_equal 1, doc.elements.to_a("//defs/pattern").size
  ensure
    ENV["ASOBI_LIVE"] = previous_live
  end

  def test_exporter_hoists_shared_texture_images_once_in_html_and_keeps_svg_self_contained
    Dir.mktmpdir do |tmpdir|
      sketch_dir = File.join(tmpdir, "98-tex-hoist")
      out_root = File.join(tmpdir, "exports")
      FileUtils.mkdir_p(sketch_dir)
      sketch_path = File.join(sketch_dir, "sketch.rb")

      File.write(sketch_path, <<~RUBY, encoding: "UTF-8")
        # frozen_string_literal: true

        require_relative "#{File.join(Studio::ROOT, 'lib', 'studio')}"

        TEX = Studio::Materials.texture(:cork_fine, tile_size: 120.0, seed: 98)

        Studio.sketch(preset: :square, on: "#EFECE6", fps: 10, seed: 98, controls: false) do |stage|
          disc = stage.circle(cx: 0, cy: 0, r: 60, fill: TEX)
          nothing.animate(every: 1.0) do |_pic, t|
            disc.rotate(t * 360.0)
          end
        end
      RUBY

      result = Studio::Exporter.export(sketch_path, out_root:, force: true)
      html_path = result.outputs.find { |p| p.end_with?(".html") }
      svg_path = result.outputs.find { |p| p.end_with?(".svg") }

      html = File.read(html_path, encoding: "UTF-8")
      svg = File.read(svg_path, encoding: "UTF-8")

      # Base64 JPEG embedded ONCE in HTML (in hidden shared <svg><defs>) and NOT repeated per frame
      assert_equal 1, html.scan("data:image/jpeg;base64,").size
      assert_includes html, 'aria-hidden="true"'
      # Static SVG remains self-contained with its own <image>
      assert_equal 1, svg.scan("data:image/jpeg;base64,").size
    end
  end

  def test_external_texture_path_content_addressed_def_id_and_cloning
    Dir.mktmpdir do |tmpdir|
      src = File.join(Studio::Textures::TEXTURES_DIR, "cork-fine.jpg")
      ext_a = File.join(tmpdir, "custom-tile.jpg")
      FileUtils.cp(src, ext_a)

      mat = Studio::Materials.texture(ext_a, tile_size: 90.0, seed: 12)
      cloned = Studio::Materials.texture(**mat.options, space: :world)
      assert_equal ext_a, cloned.spec.path

      stage = Studio::Stage.new(preset: :square, seed: 12)
      svg = stage.circle(cx: 0, cy: 0, r: 40, fill: cloned).to_svg(paper: stage.paper)
      assert_includes svg, "data:image/jpeg;base64,"

      # Changing file bytes changes def_id (content-addressed)
      id_before = mat.def_id(step: 0)
      ext_b_bytes = File.binread(File.join(Studio::Textures::TEXTURES_DIR, "clay-plaster.jpg"))
      File.binwrite(ext_a, ext_b_bytes)
      mat_updated = Studio::Materials.texture(ext_a, tile_size: 90.0, seed: 12)
      refute_equal id_before, mat_updated.def_id(step: 0)
    end
  end

  def test_clay_grain_option_scales_overlay_opacity
    stage = Studio::Stage.new(preset: :square, seed: 15)
    low_grain = Studio::Materials.clay(color: "#C96A4B", grain: 0.0, intensity: 0.8, seed: 15)
    high_grain = Studio::Materials.clay(color: "#C96A4B", grain: 1.0, intensity: 0.8, seed: 15)

    low_svg = stage.circle(cx: 0, cy: 0, r: 50, fill: low_grain).to_svg(paper: stage.paper)
    high_svg = stage.circle(cx: 0, cy: 0, r: 50, fill: high_grain).to_svg(paper: stage.paper)

    low_op = Float(low_svg[/opacity="([^"]+)" style="mix-blend-mode:soft-light;"/, 1])
    high_op = Float(high_svg[/opacity="([^"]+)" style="mix-blend-mode:soft-light;"/, 1])
    assert_operator low_op, :<, high_op
  end

  def test_sequence_preview_builder_hoists_shared_texture_images
    cork_mat = Studio::Materials.texture(:cork_fine, tile_size: 110.0, seed: 33)
    scene_cls = Class.new(Studio::Sequence::Scene) do
      define_method(:background) { "#EFECE6" }
      define_method(:render) do |t|
        stage.circle(cx: Math.sin(Studio::Ease::TAU * t) * 20.0, cy: 0.0, r: 40.0, fill: cork_mat)
      end
    end
    seq = Studio::Sequence.define(
      slug:   "99-tex-seq-hoist",
      title:  "Texture Seq Hoist",
      preset: :square,
      fps:    10,
      loop:   true
    ) do |s|
      s.scene :main, scene_cls, duration: 0.5
    end

    Dir.mktmpdir do |tmpdir|
      result = Studio::Sequence::PreviewBuilder.build(seq, out_root: tmpdir, force: true)
      preview_html = File.read(result.html_path, encoding: "UTF-8")
      player_html = File.read(result.player_path, encoding: "UTF-8")
      assert_equal 1, preview_html.scan("data:image/jpeg;base64,").size
      assert_equal 1, player_html.scan("data:image/jpeg;base64,").size
      assert_includes preview_html, 'aria-hidden="true"'
    end
  end

  def test_canvas_reel_noop_and_animated_texture_svg_fallback
    canvas_reel = { "asobi" => "canvas", "frames" => [{ "items" => [] }] }
    out_reel, shared = Studio::Materials::SvgComposer.extract_shared_media_defs(canvas_reel)
    assert_equal canvas_reel, out_reel
    assert_equal "", shared

    cork_mat = Studio::Materials.texture(:cork_fine, tile_size: 100.0, seed: 77)
    motion = Asobi.nothing.animate(every: 0.5) do |_pic, t|
      Asobi.circle(30.0).move(right: Math.sin(Studio::Ease::TAU * t) * 10.0).with_material(cork_mat)
    end
    reel = Asobi::Reel.of(motion, fps: 4, paper: [200, 200])
    assert_kind_of Array, reel["frames"]
    assert_equal 2, reel["frames"].size
    assert_includes reel["frames"].first, "mat-img-"
  end

  def test_memo_deferred_texture_images_stay_bounded_and_inject_once
    stage = Studio::Stage.new(preset: :square, seed: 85)
    mats = Array.new(10) do |idx|
      Studio::Materials.texture(
        :wool_felt,
        color:     format("#%02x4488", 60 + idx * 16),
        blend:     :soft_light,
        tile_size: 92.0,
        seed:      850 + idx
      )
    end
    motion = Asobi.nothing.animate(every: 1.0) do |_pic, t|
      layers = mats.each_with_index.map do |mat, idx|
        stage.circle(cx: Math.sin(Studio::Ease::TAU * t + idx) * 20.0, cy: idx * 4.0, r: 24.0, fill: mat)
      end
      Studio.compose(*layers)
    end

    written_bytes = Asobi::Memo.during do
      10.times do |idx|
        Asobi::SVG.fragment(Asobi.art(motion.at(idx / 10.0)))
      end
      Asobi::Memo.shelf(:written)[:all]
    end
    assert_operator written_bytes, :<, 10 * 50_000

    reel = Asobi::Reel.of(motion, fps: 10, paper: [360, 360])
    frames = reel.fetch("frames")
    assert_equal 10, frames.size
    frames.each do |frame|
      assert_equal 1, frame.scan("data:image/jpeg;base64,").size
      assert_equal 1, frame.scan(/<image\b[^>]*\bid="mat-img-/).size
    end

    doc = REXML::Document.new(Asobi::SVG.document(motion.at(0.0), paper: [360, 360]))
    assert_equal 1, doc.elements.to_a("//defs/image").size

    composer = Studio::Materials::SvgComposer.new(width: 360, height: 360, view_box: [-180, -180, 360, 360])
    composer.render_shape({ type: :circle, cx: 0, cy: 0, r: 40 }, material: mats.first)
    assert_includes composer.defs_markup, '<image id="mat-img-'
  end
end
