# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/studio"

class TypographyTest < Minitest::Test
  def test_fonts_resolve_catalog_alias_stem_and_errors
    cute = Studio::Fonts.resolve(:cute)
    fredoka = Studio::Fonts.resolve(:fredoka)
    by_stem = Studio::Fonts.resolve("Fredoka-SemiBold")
    by_family = Studio::Fonts.resolve("Fredoka")

    assert_equal cute.path, fredoka.path
    assert_equal cute.path, by_stem.path
    assert_equal cute.path, by_family.path
    assert File.file?(cute.path)

    available = Studio::Fonts.available
    assert(available.any? { |spec| spec.path == cute.path })

    err = assert_raises(ArgumentError) { Studio::Fonts.resolve(:missing_font_xyz) }
    assert_includes err.message, "bin/fetch-font"
  end

  def test_fonts_google_helpers_and_font_face_css
    assert_equal "Fredoka-SemiBold.ttf", Studio::Fonts.target_filename("Fredoka", weight: 600)
    assert_equal "SpaceMono-BoldItalic.ttf", Studio::Fonts.target_filename("Space Mono", weight: 700, italic: true)
    assert_equal "Gaegu-Regular.ttf", Studio::Fonts.target_filename("gaegu", weight: 400)

    css = <<~CSS
      @font-face {
        font-family: 'Fredoka';
        src: url(https://fonts.gstatic.com/s/fredoka/v17/test.ttf) format('truetype');
      }
    CSS
    assert_equal "https://fonts.gstatic.com/s/fredoka/v17/test.ttf", Studio::Fonts.extract_google_ttf_url(css)
    assert_raises(ArgumentError) { Studio::Fonts.extract_google_ttf_url("no font here") }

    multi_subset_css = <<~CSS
      /* cyrillic */
      @font-face {
        font-family: 'Fredoka';
        src: url(https://fonts.gstatic.com/s/fredoka/v17/cyrillic.ttf) format('truetype');
      }
      /* latin */
      @font-face {
        font-family: 'Fredoka';
        src: url(https://fonts.gstatic.com/s/fredoka/v17/latin.ttf) format('truetype');
      }
    CSS
    assert_equal "https://fonts.gstatic.com/s/fredoka/v17/latin.ttf",
                 Studio::Fonts.extract_google_ttf_url(multi_subset_css)

    assert_raises(ArgumentError) { Studio::Fonts.fetch_google_font("Fredoka", weight: 50) }
    assert_raises(ArgumentError) { Studio::Fonts.fetch_google_font("Fredoka", weight: 950) }

    embedded = Studio::Fonts.font_face_css(:cute)
    assert_includes embedded, "@font-face"
    assert_includes embedded, "font-family: 'Fredoka'"
    assert_includes embedded, "data:font/ttf;base64,"
  end

  def test_typography_shape_per_glyph_centroids_and_nonzero_counters
    layout = Studio::Typography.shape("hi liz", font: :cute, size: 20.0, tracking: 0.4)
    assert_equal 6, layout.glyphs.size
    assert_operator layout.width, :>, 25.0
    assert_operator layout.height, :>, 10.0
    assert_operator layout.x_height, :>, 0.0
    assert_operator layout.cap_height, :>, 0.0

    assert_in_delta 0.0, layout.box.cx, 1e-6
    assert_in_delta 0.0, layout.box.cy, 1e-6

    space_glyph = layout.glyphs[2]
    assert_equal " ", space_glyph.char
    assert space_glyph.whitespace?
    assert_equal Asobi.nothing, space_glyph.local_art

    non_space = layout.glyphs.reject(&:whitespace?)
    assert_equal %w[h i l i z], non_space.map(&:char)
    non_space.each do |glyph|
      refute glyph.whitespace?
      assert_instance_of Asobi::Path, glyph.local_art
      assert_equal :nonzero, glyph.local_art.fill_rule
      local_box = glyph.local_art.box(Asobi::IDENTITY)
      assert_in_delta 0.0, local_box.cx, 1e-6
      assert_in_delta 0.0, local_box.cy, 1e-6
      assert_includes glyph.local_art.colored("#2b2d42").to_svg, "<path"
    end

    # Letter with counter hole ('o') should preserve multiple closed contours via :nonzero fill_rule
    o_path = Studio::Typography.text("o", font: :cute, size: 24.0)
    assert_instance_of Asobi::Path, o_path
    assert_equal :nonzero, o_path.fill_rule
    assert_operator o_path.commands.count { |cmd| cmd.first == :close }, :>=, 2
  end

  def test_typography_tracking_and_sample_points
    tight = Studio::Typography.shape("hi", font: :cute, size: 20.0, tracking: 0.0)
    wide = Studio::Typography.shape("hi", font: :cute, size: 20.0, tracking: 6.0)
    assert_operator wide.width, :>, tight.width + 5.0

    pts1 = Studio::Typography.sample_points("hi", font: :cute, size: 20.0, step: 3.0)
    pts2 = Studio::Typography.sample_points("hi", font: :cute, size: 20.0, step: 3.0)
    assert_equal pts1, pts2
    assert_operator pts1.size, :>, 15
    assert(pts1.all? { |pt| pt.is_a?(Array) && pt.size == 2 && pt.all?(Float) })
  end

  def test_sequence_frame_renderer_hashes_fonts_and_shaper
    seq = Studio::Sequence.new(slug: "font-cache-test", preset: :square)
    rel_paths = Studio::Sequence::FrameRenderer.source_files_for(seq).map { |p| p.sub("#{Studio::ROOT}/", "") }

    assert_includes rel_paths, "assets/fonts/Fredoka-SemiBold.ttf"
    assert_includes rel_paths, "lib/studio/fonts.rb"
    assert_includes rel_paths, "lib/studio/typography.rb"
    assert_includes rel_paths, "lib/studio/typography/shaper.mjs"
  end
end
