# frozen_string_literal: true

require "fileutils"
require "json"
require "minitest/autorun"
require "tmpdir"
require_relative "../lib/studio"

class LoopRendererTest < Minitest::Test
  def test_resolve_sketch_dimensions_for_presets_and_legacy_sizes
    assert_equal [1080, 1920], Studio::LoopRenderer.resolve_sketch_dimensions([270, 480])
    assert_equal [1920, 1080], Studio::LoopRenderer.resolve_sketch_dimensions([480, 270])
    assert_equal [1080, 1080], Studio::LoopRenderer.resolve_sketch_dimensions([360, 360])
    assert_equal [1200, 900],  Studio::LoopRenderer.resolve_sketch_dimensions([400, 300])
    assert_equal [880, 880],   Studio::LoopRenderer.resolve_sketch_dimensions([220, 220])

    # Legacy sizes scale cleanly up to >=1080px short edge, capped <=1920, always even
    assert_equal [1200, 1200], Studio::LoopRenderer.resolve_sketch_dimensions([240, 240])
    assert_equal [1300, 1300], Studio::LoopRenderer.resolve_sketch_dimensions([260, 260])
    assert_equal [1280, 1280], Studio::LoopRenderer.resolve_sketch_dimensions([320, 320])
    w, h = Studio::LoopRenderer.resolve_sketch_dimensions([301, 201])
    assert_operator w, :<=, 1920
    assert_operator h, :<=, 1920
    assert_equal 0, w % 2
    assert_equal 0, h % 2
  end

  def test_discover_targets_and_digest_ignores_spec_and_site_files
    targets = Studio::LoopRenderer.discover_targets
    refute_empty targets
    assert(targets.any? { |t| t[:key] == "sketch/17-snowman-wave" })
    assert(targets.any? { |t| t[:key] == "sequence/01-solar-greenhouse" })
    targets.each do |t|
      assert_match(/\A[0-9a-f]{16}\z/, t[:digest])
    end

    Dir.mktmpdir do |tmp|
      sketches_dir = File.join(tmp, "sketches")
      sketch_dir = File.join(sketches_dir, "01-test-loop")
      FileUtils.mkdir_p(sketch_dir)
      sketch_path = File.join(sketch_dir, "sketch.rb")
      spec_path = File.join(sketch_dir, "SPEC.md")

      File.write(sketch_path, "show circle(10)\n", encoding: "UTF-8")
      File.write(spec_path, "# Test\n", encoding: "UTF-8")
      digest_before = Studio::LoopRenderer.digest_for(kind: "sketch", slug: "01-test-loop", source_path: sketch_path)

      # Changing SPEC.md must not invalidate MP4 render digest
      File.write(spec_path, "# Test updated docs\n", encoding: "UTF-8")
      digest_after_spec = Studio::LoopRenderer.digest_for(kind: "sketch", slug: "01-test-loop",
                                                          source_path: sketch_path)
      assert_equal digest_before, digest_after_spec

      # Changing sketch.rb must change MP4 render digest
      File.write(sketch_path, "show circle(20)\n", encoding: "UTF-8")
      digest_after_code = Studio::LoopRenderer.digest_for(kind: "sketch", slug: "01-test-loop",
                                                          source_path: sketch_path)
      refute_equal digest_before, digest_after_code

      # Only files inside the piece directory (excluding SPEC.md / .DS_Store) are hashed
      sketch_files = Studio::LoopRenderer.render_files_for(kind: "sketch", source_path: sketch_path)
      assert_equal [File.expand_path(sketch_path)], sketch_files
    end
  end

  def test_render_target_skips_static_and_interactive_sketches
    Dir.mktmpdir do |tmp|
      sketches_dir = File.join(tmp, "sketches")
      static_dir = File.join(sketches_dir, "01-static")
      FileUtils.mkdir_p(static_dir)
      File.write(File.join(static_dir, "sketch.rb"), "show circle(30).colored('#1d4ed8')\n", encoding: "UTF-8")

      static_res = Studio::LoopRenderer.render_target(
        kind:         "sketch",
        slug:         "01-static",
        out_path:     File.join(tmp, "static.mp4"),
        sketches_dir:
      )
      assert_equal "skipped", static_res[:status]
      assert_equal "static", static_res[:reason]
      refute File.exist?(File.join(tmp, "static.mp4"))

      interactive_res = Studio::LoopRenderer.render_target(
        kind:     "sketch",
        slug:     "09-luminous-dot-field",
        out_path: File.join(tmp, "interactive.mp4")
      )
      assert_equal "skipped", interactive_res[:status]
      assert_equal "interactive", interactive_res[:reason]
      refute File.exist?(File.join(tmp, "interactive.mp4"))
    end
  end
end
