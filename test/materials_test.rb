# frozen_string_literal: true

require "minitest/autorun"
require "rexml/document"
require_relative "../lib/studio"

class MaterialsTest < Minitest::Test
  def test_namespace_alias_factories_and_option_validation
    assert_same Studio::Materials, Studio::Fills

    assert_instance_of Studio::Materials::Clay, Studio::Materials.clay
    assert_instance_of Studio::Materials::Snow, Studio::Materials.snow
    assert_instance_of Studio::Materials::Terrazzo, Studio::Materials.terrazzo
    assert_instance_of Studio::Materials::Halftone, Studio::Materials.halftone
    assert_instance_of Studio::Materials::Felt, Studio::Materials.felt

    assert_raises(ArgumentError) { Studio::Materials.clay(color: "not-a-hex") }
    assert_raises(ArgumentError) { Studio::Materials.clay(space: :screen) }
    assert_raises(ArgumentError) { Studio::Materials.clay(quality: :ultra) }
    assert_raises(ArgumentError) { Studio::Materials.clay(seed: "42") }
    assert_raises(ArgumentError) { Studio::Materials.clay(edge_roughness: 1.5) }
    assert_raises(ArgumentError) { Studio::Materials.halftone(dot_size: 0.99) }
    assert_raises(ArgumentError) { Studio::Materials.clay(bogus: 123) }
  end

  def test_defs_deduplication_across_twenty_circles
    clay = Studio::Materials.clay(color: "#C96A4B", seed: 42)

    composer = Studio::Materials::SvgComposer.new(width: 360, height: 360, view_box: [-180, -180, 360, 360])
    20.times do |idx|
      composer.render_shape(
        { type: :circle, cx: -120 + idx * 12, cy: (idx % 4) * 25, r: 14 },
        material: clay
      )
    end
    filter_ids = composer.defs_markup.scan(/<filter\s+id="(mat-clay-[^"]+)"/).flatten
    assert_equal 1, filter_ids.size, "Expected 1 <filter> in SvgComposer defs, got #{filter_ids.inspect}"

    stage = Studio::Stage.new(preset: :square, seed: 42)
    circles = Array.new(20) do |idx|
      stage.circle(cx: -120 + idx * 12, cy: (idx % 4) * 25, r: 14, fill: clay)
    end
    svg = Studio.compose(*circles).to_svg(paper: stage.paper)
    doc = REXML::Document.new(svg)
    filters = doc.elements.to_a("//defs/filter")
    assert_equal 1, filters.size, "Expected exactly 1 <filter> in SVG document <defs>"
  end

  def test_valid_xml_across_all_materials_in_object_and_world_space
    stage = Studio::Stage.new(preset: :square, seed: 7)
    materials = [
      Studio::Materials.clay(seed: 1),
      Studio::Materials.snow(seed: 2),
      Studio::Materials.terrazzo(seed: 3),
      Studio::Materials.halftone(seed: 5, angle: 22.5),
      Studio::Materials.felt(seed: 6)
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
          else
            assert_includes svg, "filterUnits=\"userSpaceOnUse\""
            assert_includes svg, "<use href=\"#mat-world-"
          end
        elsif mat.uses_pattern?
          assert_includes svg, "patternUnits=\"userSpaceOnUse\""
        else
          assert_includes svg, "filterUnits=\"objectBoundingBox\""
        end
      end
    end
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
    assert_equal "none", filtered_groups.first.attributes["stroke"]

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

    std_speckles = std_doc.elements.to_a("//svg/g[@clip-path]/circle").size
    lgt_speckles = lgt_doc.elements.to_a("//svg/g[@clip-path]/circle").size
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

    # World-space transform pushes into Node items so <use> stays pinned to viewBox
    assert_includes world_svg, "<use href=\"#mat-world-"
    assert_includes world_svg, "translate(50 -20)"
    # Object-space wraps Node in outer <g transform="translate(50 -20)">
    assert_includes obj_svg, "<g transform=\"translate(50 -20)\">"

    # Full Studio.sketch integration (clip: true wraps in mask)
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
end
