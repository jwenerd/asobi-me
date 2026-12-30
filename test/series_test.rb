# frozen_string_literal: true

require "fileutils"
require "json"
require "minitest/autorun"
require "open3"
require "tmpdir"
require_relative "../lib/studio"

class SeriesTest < Minitest::Test
  def test_exporter_prune_preserves_series_directory
    Dir.mktmpdir do |exports_root|
      FileUtils.mkdir_p(File.join(exports_root, "01-valid"))
      FileUtils.mkdir_p(File.join(exports_root, "99-stale"))
      FileUtils.mkdir_p(File.join(exports_root, "series", "demo-series"))

      removed = Studio::Exporter.prune!(valid_slugs: ["01-valid"], out_root: exports_root)

      assert_equal ["99-stale"], removed
      assert Dir.exist?(File.join(exports_root, "series", "demo-series"))
    end
  end

  def test_parse_series_label_and_members
    spec = <<~MD
      # Demo Series

      - **Slug**: `demo-series`
      - **Series**: Demo Series Title
      - **Collections**: Voxel, Print

      ## Members
      1. `10-first-plate` — Opening dawn plate
      2. `11-second-plate` — Noon study
      - `12-third-plate` — Dusk study
    MD

    assert_equal "Demo Series Title", Studio::SiteBuilder.parse_series_label(spec)
    assert_equal %w[10-first-plate 11-second-plate 12-third-plate], Studio::SiteBuilder.parse_series_members(spec)
  end

  def test_write_gallery_html_injects_origin_guarded_follow_bridge
    Dir.mktmpdir do |dir|
      src = File.join(dir, "sketch.html")
      dest = File.join(dir, "art.html")
      File.write(src, '<script>AsobiPlayer.mount(document.getElementById("stage")).update({"frames":[]});</script>')

      Studio::SiteBuilder.write_gallery_html(src, dest)
      out = File.read(dest, encoding: "UTF-8")

      assert_includes out, 'AsobiPlayer.mount(document.getElementById("stage"), { controls: false, keys: false })'
      assert_includes out, "event.source !== window.parent || event.origin !== window.location.origin"
      assert_includes out, 'msg.type === "clock" && msg.id === "series-wall"'
      assert_includes out, "__asobiGalleryPlayer.follow(msg)"
      assert_includes out, '__asobiGalleryPlayer.update({"frames":[]});'
    end
  end

  def test_exporter_tracks_only_required_series_shared_files
    Dir.mktmpdir do |tmp|
      series_dir = File.join(tmp, "series")
      sketch_dir = File.join(tmp, "sketches", "01-demo")
      FileUtils.mkdir_p(File.join(series_dir, "alpha"))
      FileUtils.mkdir_p(File.join(series_dir, "beta"))
      FileUtils.mkdir_p(sketch_dir)

      shared_a = File.join(series_dir, "alpha", "shared.rb")
      helper_a = File.join(series_dir, "alpha", "helper.rb")
      shared_b = File.join(series_dir, "beta", "shared.rb")
      sketch_path = File.join(sketch_dir, "sketch.rb")

      File.write(helper_a, "module Series; module AlphaHelper; end; end\n")
      File.write(shared_a, "require_relative(\"./helper\")\nmodule Series; module Alpha; end; end\n")
      File.write(shared_b, "module Series; module Beta; end; end\n")
      File.write(sketch_path, "require_relative \"../../series/alpha/shared\"\n")

      files = Studio::Exporter.source_files_for(sketch_path, root: tmp)
      assert_includes files, File.realpath(shared_a)
      assert_includes files, File.realpath(helper_a)
      refute_includes files, File.realpath(shared_b)
    end
  end

  def test_site_builder_emits_series_pages_and_member_navigation
    Dir.mktmpdir do |tmp|
      sketches_dir = File.join(tmp, "sketches")
      sequences_dir = File.join(tmp, "sequences")
      series_dir = File.join(tmp, "series")
      exports_dir = File.join(tmp, "exports")
      out_dir = File.join(tmp, "_site")
      FileUtils.mkdir_p([sketches_dir, sequences_dir, series_dir, exports_dir])

      create_fixture_sketch(sketches_dir, exports_dir, "01-dawn", "Dawn Study", [360, 360], "#ffaa66", "Demo Arc")
      create_fixture_sketch(sketches_dir, exports_dir, "02-dusk", "Dusk Study", [480, 270], "#443377", "Demo Arc")

      sdir = File.join(series_dir, "demo-arc")
      FileUtils.mkdir_p(sdir)
      File.write(File.join(sdir, "shared.rb"), "module Series\n  module DemoArc\n    INK = \"#112233\"\n  end\nend\n")
      File.write(
        File.join(sdir, "SERIES.md"),
        <<~MD
          # Demo Arc

          - **Slug**: `demo-arc`
          - **Created**: 2026-12-30
          - **Status**: Active

          ## Concept
          A mixed-aspect two-plate test series.

          ## Members
          1. `01-dawn` — Dawn
          2. `02-dusk` — Dusk
        MD
      )

      result = Studio::SiteBuilder.build(
        out_dir:,
        sketches_dir:,
        sequences_dir:,
        series_dir:,
        exports_dir:,
        media_manifest_url: ""
      )

      assert_equal 1, result.series.size
      entry = result.series.first
      assert entry.mixed_aspect?
      assert_equal :mixed, entry.layout_mode
      assert_equal %w[voxel print], entry.collection_slugs
      assert_includes entry.palette_colors, "#ffaa66"
      assert_includes entry.palette_colors, "#443377"
      assert_includes entry.palette_colors, "#112233"
      thumbs = entry.thumb_items(prefix: ".")
      assert_equal false, thumbs[0][:wide]
      assert_equal true, thumbs[1][:wide]

      series_page = File.read(File.join(out_dir, "series", "demo-arc", "index.html"), encoding: "UTF-8")
      assert_includes series_page, "polyptych-grid--mixed"
      assert_includes series_page, "Pause All"
      assert_includes series_page, "Sync Restart"
      assert_includes series_page, "series/demo-arc/shared.rb"
      assert_includes series_page, "visibilitychange"

      assert File.file?(File.join(out_dir, "series", "index.html"))

      index_html = File.read(File.join(out_dir, "index.html"), encoding: "UTF-8")
      assert_includes index_html, 'data-type-filter="series"'
      assert_includes index_html, 'href="./series/"'
      assert_includes index_html, 'data-type="series"'
      assert_includes index_html, 'data-wide="true"'
      assert_includes index_html, 'id="plate-count-label"'

      first_page = File.read(File.join(out_dir, "sketches", "01-dawn", "index.html"), encoding: "UTF-8")
      assert_includes first_page, "badge--series"
      assert_includes first_page, "Series: Demo Arc (1/2)"
      assert_includes first_page, "Next: Dusk Study →"

      # Partial build with --only preserves true member count (1/2 instead of 1/1)
      partial_out = File.join(tmp, "_site_partial")
      partial = Studio::SiteBuilder.build(
        out_dir: partial_out,
        sketches_dir:,
        sequences_dir:,
        series_dir:,
        exports_dir:,
        only_slug: "01-dawn",
        media_manifest_url: ""
      )
      assert_equal 1, partial.series.first.plates.size
      assert_equal 2, partial.series.first.plate_count
      partial_page = File.read(File.join(partial_out, "sketches", "01-dawn", "index.html"), encoding: "UTF-8")
      assert_includes partial_page, "Series: Demo Arc (1/2)"
    end
  end

  def test_site_builder_raises_on_duplicate_series_membership
    Dir.mktmpdir do |tmp|
      sketches_dir = File.join(tmp, "sketches")
      sequences_dir = File.join(tmp, "sequences")
      series_dir = File.join(tmp, "series")
      exports_dir = File.join(tmp, "exports")
      FileUtils.mkdir_p([sketches_dir, sequences_dir, series_dir, exports_dir])

      create_fixture_sketch(sketches_dir, exports_dir, "01-shared", "Shared", [360, 360], "#ffaa66", "Alpha")
      %w[alpha beta].each do |slug|
        sdir = File.join(series_dir, slug)
        FileUtils.mkdir_p(sdir)
        File.write(File.join(sdir, "SERIES.md"), "# #{slug.capitalize}\n\n## Members\n1. `01-shared`\n")
      end

      err = assert_raises(RuntimeError) do
        Studio::SiteBuilder.build(
          out_dir: File.join(tmp, "_site"),
          sketches_dir:,
          sequences_dir:,
          series_dir:,
          exports_dir:,
          media_manifest_url: ""
        )
      end
      assert_includes err.message, "multiple series"
    end
  end

  def test_series_sheet_fails_loudly_on_missing_at_keyframe
    _out, err, status = Open3.capture3("bin/series-sheet", "googie-24-hours", "--at", "99.0")
    refute status.success?
    assert_includes err, "Missing keyframe SVG"
  end

  def test_site_builder_raises_on_missing_series_member_in_full_build
    Dir.mktmpdir do |tmp|
      sketches_dir = File.join(tmp, "sketches")
      sequences_dir = File.join(tmp, "sequences")
      series_dir = File.join(tmp, "series")
      exports_dir = File.join(tmp, "exports")
      FileUtils.mkdir_p([sketches_dir, sequences_dir, series_dir, exports_dir])

      create_fixture_sketch(sketches_dir, exports_dir, "01-dawn", "Dawn", [360, 360], "#ffaa66", "Broken")
      sdir = File.join(series_dir, "broken")
      FileUtils.mkdir_p(sdir)
      File.write(
        File.join(sdir, "SERIES.md"),
        "# Broken\n\n## Members\n1. `01-dawn`\n2. `99-missing`\n"
      )

      err = assert_raises(RuntimeError) do
        Studio::SiteBuilder.build(
          out_dir: File.join(tmp, "_site"),
          sketches_dir:,
          sequences_dir:,
          series_dir:,
          exports_dir:,
          media_manifest_url: ""
        )
      end
      assert_includes err.message, "99-missing"
    end
  end

  def test_retrofitted_series_manifests_match_member_specs
    manifests = Dir.glob(File.join(Studio::SERIES_DIR, "*", "SERIES.md"))
    assert_operator manifests.size, :>=, 6, "Expected at least the 6 retrofitted series manifests"

    manifests.each do |manifest_path|
      slug = File.basename(File.dirname(manifest_path))
      text = File.read(manifest_path, encoding: "UTF-8")
      meta = Studio::SiteBuilder.parse_spec(text, slug:)
      member_slugs = Studio::SiteBuilder.parse_series_members(text)

      refute_empty member_slugs, "#{slug} should list members"
      member_slugs.each do |member_slug|
        spec_path = File.join(Studio::SKETCHES_DIR, member_slug, "SPEC.md")
        assert File.file?(spec_path), "Missing SPEC.md for #{member_slug} (listed in #{slug})"

        spec_text = File.read(spec_path, encoding: "UTF-8")
        assert_equal meta[:title], Studio::SiteBuilder.parse_series_label(spec_text),
                     "SPEC.md Series field mismatch for #{member_slug} in #{slug}"
      end
    end
  end

  private

  def create_fixture_sketch(sketches_dir, exports_dir, slug, title, dims, hex, series_title)
    sdir = File.join(sketches_dir, slug)
    edir = File.join(exports_dir, slug)
    FileUtils.mkdir_p([sdir, edir])

    File.write(File.join(sdir, "sketch.rb"), "color = \"#{hex}\"\n")
    File.write(
      File.join(sdir, "SPEC.md"),
      <<~MD
        # #{title}

        - **Slug**: `#{slug}`
        - **Collections**: Voxel, Print
        - **Series**: #{series_title}
        - **Created**: 2026-12-30
        - **Status**: Active
        - **Canvas / Paper**: `[#{dims[0]}, #{dims[1]}]`

        ## Concept
        Fixture sketch #{title}.
      MD
    )
    File.write(File.join(edir, "#{slug}.svg"), "<svg xmlns=\"http://www.w3.org/2000/svg\"></svg>")
    File.write(
      File.join(edir, "#{slug}.html"),
      '<script>AsobiPlayer.mount(document.getElementById("stage")).update({"frames":[]});</script>'
    )
    File.write(
      File.join(edir, Studio::Exporter::META_FILENAME),
      JSON.generate({ "version" => "v1", "interactive" => false })
    )
  end
end
