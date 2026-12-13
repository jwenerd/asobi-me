# frozen_string_literal: true

# Unit and integration tests for `Studio::SiteBuilder`, sequence gallery outputs
# (`player.html`, `preview.svg`, `.preview-meta.json`), and export pruning.
# Run with: `bundle exec rake test` (or `ruby test/site_builder_test.rb`).

require "fileutils"
require "json"
require "minitest/autorun"
require "open3"
require "tmpdir"
require_relative "../lib/studio"

class SiteBuilderTest < Minitest::Test
  class FirstPosterScene < Studio::Sequence::Scene
    def background = "#fdf6ec"

    def render(t)
      circle(24 + 6 * Math.sin(2.0 * Math::PI * t)).colored("#ff5a36")
    end
  end

  class SecondPosterScene < Studio::Sequence::Scene
    def background = "#1d4ed8"

    def render(t)
      square(28).rotate(360.0 * t).colored("#facc15")
    end
  end

  def test_exporter_prune_preserves_sequences_directory
    Dir.mktmpdir do |exports_root|
      FileUtils.mkdir_p(File.join(exports_root, "01-valid-sketch"))
      FileUtils.mkdir_p(File.join(exports_root, "99-stale-sketch"))
      FileUtils.mkdir_p(File.join(exports_root, "sequences", "01-kept-sequence"))

      removed = Studio::Exporter.prune!(valid_slugs: ["01-valid-sketch"], out_root: exports_root)

      assert_equal ["99-stale-sketch"], removed
      assert Dir.exist?(File.join(exports_root, "01-valid-sketch"))
      refute Dir.exist?(File.join(exports_root, "99-stale-sketch"))
      assert Dir.exist?(File.join(exports_root, "sequences", "01-kept-sequence"))
    end
  end

  def test_preview_builder_prune_removes_only_stale_sequences
    Dir.mktmpdir do |seq_exports_root|
      FileUtils.mkdir_p(File.join(seq_exports_root, "01-active"))
      FileUtils.mkdir_p(File.join(seq_exports_root, "02-deleted"))

      removed = Studio::Sequence::PreviewBuilder.prune!(valid_slugs: ["01-active"], out_root: seq_exports_root)

      assert_equal ["02-deleted"], removed
      assert Dir.exist?(File.join(seq_exports_root, "01-active"))
      refute Dir.exist?(File.join(seq_exports_root, "02-deleted"))
    end
  end

  def test_poster_spec_defaults_and_overrides
    default_seq = build_fixture_sequence
    spec = default_seq.poster_spec
    assert_equal :first, spec[:scene_entry][:name]
    assert_in_delta 0.0, spec[:t], 1e-9

    time_seq = build_fixture_sequence(poster: 0.25)
    assert_equal :first, time_seq.poster_spec[:scene_entry][:name]
    assert_in_delta 0.25, time_seq.poster_spec[:t], 1e-9

    sym_seq = build_fixture_sequence(poster: :second)
    assert_equal :second, sym_seq.poster_spec[:scene_entry][:name]
    assert_in_delta 0.0, sym_seq.poster_spec[:t], 1e-9

    hash_seq = build_fixture_sequence(poster: { scene: :second, t: 0.5 })
    assert_equal :second, hash_seq.poster_spec[:scene_entry][:name]
    assert_in_delta 0.5, hash_seq.poster_spec[:t], 1e-9

    bad_seq = build_fixture_sequence(poster: :missing)
    assert_raises(ArgumentError) { bad_seq.poster_spec }
  end

  def test_preview_builder_emits_studio_gallery_svg_and_meta
    seq = build_fixture_sequence(poster: { scene: :second, t: 0.25 })

    Dir.mktmpdir do |seq_exports_root|
      result = Studio::Sequence::PreviewBuilder.build(seq, out_root: seq_exports_root)

      assert File.file?(result.html_path)
      assert File.file?(result.player_path)
      assert File.file?(result.svg_path)
      assert_equal 2, result.scene_count

      studio_html = File.read(result.html_path, encoding: "UTF-8")
      assert_includes studio_html, "<header>"
      assert_includes studio_html, "GALLERY_MODE = false"
      refute_includes studio_html, 'id="advancedControls" hidden'

      player_html = File.read(result.player_path, encoding: "UTF-8")
      refute_includes player_html, "<header>"
      assert_includes player_html, "GALLERY_MODE = true"
      assert_includes player_html, 'id="advancedControls" hidden'
      assert_includes player_html, 'id="toggleControlsBtn"'
      assert_includes player_html, 'aria-expanded="false"'
      assert_includes player_html, 'id="pauseIcon"'
      assert_includes player_html, 'id="playIcon"'

      svg = File.read(result.svg_path, encoding: "UTF-8")
      assert_includes svg, "<svg"
      assert_includes svg, "#1d4ed8"

      meta_path = File.join(seq_exports_root, seq.slug, Studio::Sequence::PreviewBuilder::META_FILENAME)
      meta = JSON.parse(File.read(meta_path, encoding: "UTF-8"))
      assert_equal 2, meta["scene_count"]
      assert_equal 1080, meta["output_width"]
      assert_equal 1080, meta["output_height"]
      assert_equal result.total_frames, meta["total_frames"]
    end
  end

  def test_site_builder_builds_unified_catalog_with_valid_relative_links
    Dir.mktmpdir do |root|
      sketches_dir = File.join(root, "sketches")
      sequences_dir = File.join(root, "sequences")
      exports_dir = File.join(root, "exports")
      site_dir = File.join(root, "_site")

      write_fixture_sketch(sketches_dir, exports_dir)
      write_fixture_sequence(sequences_dir, exports_dir)

      build = Studio::SiteBuilder.build(
        out_dir:            site_dir,
        sketches_dir:,
        sequences_dir:,
        exports_dir:,
        media_manifest_url: "https://example.test/manifest.json"
      )

      assert_equal 1, build.sketches.size
      assert_equal 1, build.sequences.size
      assert_equal %w[02-demo-sequence 01-demo-sketch], build.entries.map(&:slug)

      index_html = File.read(File.join(site_dir, "index.html"), encoding: "UTF-8")
      assert_includes index_html, 'class="lab-bar-repo"'
      assert_includes index_html, 'href="https://github.com/jwenerd/asobi-me"'
      assert_includes index_html, 'target="_blank"'
      assert_includes index_html, 'rel="noopener noreferrer"'
      assert_includes index_html, 'class="lab-bar-repo-icon"'
      assert_includes index_html, 'data-type-filter="sequence"'
      assert_includes index_html, 'data-type="sequence"'
      assert_includes index_html, 'data-type="sketch"'
      assert_includes index_html, "badge--sketch"
      assert_includes index_html, "badge--sequence"
      refute_includes index_html, "data-category"
      refute_includes index_html, "badge--generative"
      assert_includes index_html, "SEQ. 02"
      assert_includes index_html, "FIG. 01"
      assert_includes index_html, "https://example.test/manifest.json"
      assert_includes index_html, 'class="card-mp4-pill"'
      assert_includes index_html, 'data-mp4-key="sketch/01-demo-sketch"'
      assert_includes index_html, 'data-mp4-key="sequence/02-demo-sequence"'
      assert_operator index_html.index("02-demo-sequence"), :<, index_html.index("01-demo-sketch")

      sketch_html = File.read(File.join(site_dir, "sketches", "01-demo-sketch", "index.html"), encoding: "UTF-8")
      assert_includes sketch_html, 'class="lab-bar-repo"'
      assert_includes sketch_html, 'href="https://github.com/jwenerd/asobi-me"'
      assert_includes sketch_html, "../../sequences/02-demo-sequence/"
      assert_includes sketch_html, 'id="mp4-download-btn"'
      assert_includes sketch_html, 'data-mp4-key="sketch/01-demo-sketch"'
      assert_includes sketch_html, 'data-mp4-eligible="false"'
      assert_includes sketch_html, '<section class="palette-strip" aria-label="Color palette">'
      assert_includes sketch_html, "PALETTE // 2 INKS"
      assert_includes sketch_html, '<span class="palette-chip-hex">#fdf6ec</span>'
      assert_includes sketch_html, '<span class="palette-chip-hex">#1d4ed8</span>'
      assert_includes sketch_html, '<pre class="code-block highlight"><code>'
      assert_includes sketch_html,
                      '<span class="hex-swatch" style="--swatch: #1d4ed8" aria-hidden="true"></span>"#1d4ed8"'
      assert_includes sketch_html, '<div class="spec-prose">'
      assert_includes sketch_html, 'class="badge badge--sketch"'
      assert_includes sketch_html, "<h1>01 — Demo Sketch</h1>"
      assert_includes sketch_html, "<h2>Concept</h2>"
      assert_includes sketch_html, "<li><strong>Slug</strong>: <code>01-demo-sketch</code></li>"
      refute_includes sketch_html, '<pre class="spec-block">'

      seq_dir = File.join(site_dir, "sequences", "02-demo-sequence")
      assert File.file?(File.join(seq_dir, "player.html"))
      assert File.file?(File.join(seq_dir, "preview.svg"))

      seq_html = File.read(File.join(seq_dir, "index.html"), encoding: "UTF-8")
      assert_includes seq_html, 'class="lab-bar-repo"'
      assert_includes seq_html, 'href="https://github.com/jwenerd/asobi-me"'
      assert_includes seq_html, "SEQUENCE 02"
      assert_includes seq_html, "../../sketches/01-demo-sketch/"
      assert_includes seq_html, "sequences/02-demo-sequence/sequence.rb"
      assert_includes seq_html, "sequences/02-demo-sequence/scenes/opening.rb"
      assert_includes seq_html, "sequences/02-demo-sequence/SPEC.md"
      assert_includes seq_html, '<section class="palette-strip" aria-label="Color palette">'
      assert_includes seq_html, "PALETTE // 2 INKS"
      assert_includes seq_html, '<pre class="code-block highlight"><code>'
      assert_includes seq_html, '<span class="k">class</span>'
      assert_includes seq_html, '<div class="spec-prose">'
      assert_includes seq_html, "<h1>02 — Demo Sequence</h1>"
      assert_includes seq_html, "<li><strong>Slug</strong>: <code>02-demo-sequence</code></li>"
      refute_includes seq_html, '<pre class="spec-block">'
      assert_includes seq_html, 'id="mp4-download-btn"'
      assert_includes seq_html, 'data-mp4-key="sequence/02-demo-sequence"'
      assert_includes seq_html, 'data-mp4-eligible="true"'

      assert_all_relative_links_resolve(site_dir)
    end
  end

  def test_site_builder_only_slug_builds_single_sketch_without_other_exports
    Dir.mktmpdir do |root|
      sketches_dir = File.join(root, "sketches")
      sequences_dir = File.join(root, "sequences")
      exports_dir = File.join(root, "exports")
      site_dir = File.join(root, "_site")

      write_fixture_sketch(sketches_dir, exports_dir)
      # Unexported sibling sketch & sequence must not block --only build
      unexported_sketch = File.join(sketches_dir, "99-unexported-sketch")
      FileUtils.mkdir_p(unexported_sketch)
      File.write(File.join(unexported_sketch, "sketch.rb"), "show circle(10)\n", encoding: "UTF-8")

      build = Studio::SiteBuilder.build(
        out_dir:       site_dir,
        sketches_dir:,
        sequences_dir:,
        exports_dir:,
        only_slug:     "01-demo-sketch"
      )

      assert_equal ["01-demo-sketch"], build.entries.map(&:slug)
      assert File.file?(File.join(site_dir, "index.html"))
      assert File.file?(File.join(site_dir, "assets", "style.css"))
      assert File.file?(File.join(site_dir, "sketches", "01-demo-sketch", "index.html"))
      refute Dir.exist?(File.join(site_dir, "sketches", "99-unexported-sketch"))
      assert_all_relative_links_resolve(site_dir)
    end
  end

  def test_site_builder_only_slug_builds_single_sequence_and_errors_on_unknown
    Dir.mktmpdir do |root|
      sketches_dir = File.join(root, "sketches")
      sequences_dir = File.join(root, "sequences")
      exports_dir = File.join(root, "exports")
      site_dir = File.join(root, "_site")

      write_fixture_sequence(sequences_dir, exports_dir)

      build = Studio::SiteBuilder.build(
        out_dir:       site_dir,
        sketches_dir:,
        sequences_dir:,
        exports_dir:,
        only_slug:     "02-demo-sequence"
      )

      assert_equal ["02-demo-sequence"], build.entries.map(&:slug)
      assert File.file?(File.join(site_dir, "sequences", "02-demo-sequence", "index.html"))
      refute Dir.exist?(File.join(site_dir, "sketches", "01-demo-sketch"))
      assert_all_relative_links_resolve(site_dir)

      assert_raises(ArgumentError) do
        Studio::SiteBuilder.build(
          out_dir:       site_dir,
          sketches_dir:,
          sequences_dir:,
          exports_dir:,
          only_slug:     "nonexistent-slug"
        )
      end
    end
  end

  def test_repo_url_normalization_env_resolution_and_blank_omission
    assert_equal(
      "https://github.com/octocat/asobi-me",
      Studio::SiteBuilder.normalize_repo_url("git@github.com:octocat/asobi-me.git")
    )
    assert_equal(
      "https://github.com/octocat/asobi-me",
      Studio::SiteBuilder.normalize_repo_url("ssh://git@github.com/octocat/asobi-me.git")
    )
    assert_equal(
      "https://github.com/octocat/asobi-me",
      Studio::SiteBuilder.normalize_repo_url("https://x-access-token:secret@github.com/octocat/asobi-me.git/")
    )
    assert_nil Studio::SiteBuilder.normalize_repo_url("not-a-url")

    assert_equal(
      "https://github.com/custom/repo",
      Studio::SiteBuilder.default_repo_url(env: { "ASOBI_REPO_URL" => "https://github.com/custom/repo.git" }, repo_dir: nil)
    )
    assert_equal(
      "https://ghe.example.com/fork/asobi-me",
      Studio::SiteBuilder.default_repo_url(
        env:      { "GITHUB_SERVER_URL" => "https://ghe.example.com/", "GITHUB_REPOSITORY" => "fork/asobi-me" },
        repo_dir: nil
      )
    )
    assert_equal(
      Studio::SiteBuilder::DEFAULT_REPO_URL,
      Studio::SiteBuilder.default_repo_url(env: {}, repo_dir: nil)
    )

    Dir.mktmpdir do |root|
      sketches_dir = File.join(root, "sketches")
      sequences_dir = File.join(root, "sequences")
      exports_dir = File.join(root, "exports")
      site_dir = File.join(root, "_site")

      write_stub_sketch(sketches_dir, exports_dir, slug: "01-demo", created: "2026-12-01")

      Studio::SiteBuilder.build(
        out_dir:       site_dir,
        sketches_dir:,
        sequences_dir:,
        exports_dir:,
        repo_url:      "https://github.com/example/forked-asobi"
      )
      index_html = File.read(File.join(site_dir, "index.html"), encoding: "UTF-8")
      assert_includes index_html, 'href="https://github.com/example/forked-asobi"'

      Studio::SiteBuilder.build(
        out_dir:       site_dir,
        sketches_dir:,
        sequences_dir:,
        exports_dir:,
        repo_url:      nil
      )
      omitted_html = File.read(File.join(site_dir, "index.html"), encoding: "UTF-8")
      refute_includes omitted_html, 'class="lab-bar-repo"'
    end
  end

  def test_render_spec_markdown_formats_gfm_and_rewrites_spec_links
    md = <<~MD
      # 19 — Spec Title

      Variation of [08-lofi-space-roadway](../08-lofi-space-roadway/SPEC.md) with **bold**, *italic*, `world_path(*pts)`, `#f7f4ea`, and [docs](https://example.com/a_b).

      ## Layers
      - **Outer**:
        1. First nested step
        2. Second nested step

      ## Export Targets
      - [x] Standalone HTML (`bin/export`)
      - [ ] Video render

      ```ruby
      def render(t) = circle(20)
      ```
    MD

    html = Studio::SiteBuilder.render_spec_markdown(md)

    assert_includes html, "<h1>19 — Spec Title</h1>"
    assert_includes html, "<strong>bold</strong>"
    assert_includes html, "<em>italic</em>"
    assert_includes html, "<code>world_path(*pts)</code>"
    assert_includes html,
                    '<code class="hex-code">' \
                    '<span class="hex-swatch" style="--swatch: #f7f4ea" aria-hidden="true"></span>#f7f4ea</code>'
    assert_includes html, '<a href="../08-lofi-space-roadway/">08-lofi-space-roadway</a>'
    assert_includes html, '<a href="https://example.com/a_b" target="_blank" rel="noopener noreferrer">docs</a>'
    assert_includes html, "<ol>\n      <li>First nested step</li>"
    assert_includes html, 'class="task-list-item-checkbox"'
    assert_includes html, 'checked="checked"'
    assert_includes html, '<span class="k">def</span>'
  end

  def test_highlight_ruby_emits_rouge_spans
    html = Studio::SiteBuilder.highlight_ruby("show circle(40).colored(\"#1d4ed8\")\n")

    assert_includes html, '<span class="mi">40</span>'
    assert_includes html,
                    '<span class="s2">' \
                    '<span class="hex-swatch" style="--swatch: #1d4ed8" aria-hidden="true"></span>"#1d4ed8"</span>'
  end

  def test_extract_palette_colors_orders_neutrals_then_hue_families_and_expands_palettes
    colors = Studio::SiteBuilder.extract_palette_colors(
      'on: Studio::Palettes.bg(:paper), accent: "#3a5a40", light: "#a3b18a", ink: "#2b2d42"',
      "Palette: `#ffffff`, `#3A5A40`, `#ffb3c1`"
    )

    assert_equal %w[#2b2d42 #faf6ee #ffffff #ffb3c1 #3a5a40 #a3b18a], colors
  end

  def test_site_builder_orders_by_git_last_modified_and_ignores_bulk_commits
    Dir.mktmpdir do |root|
      init_fixture_git_repo(root)
      sketches_dir = File.join(root, "sketches")
      sequences_dir = File.join(root, "sequences")
      exports_dir = File.join(root, "exports")
      site_dir = File.join(root, "_site")

      write_stub_sketch(sketches_dir, exports_dir, slug: "20-late-sketch", created: "2026-12-07")
      git_commit_all(root, message: "Add 20-late-sketch", timestamp: "2026-12-07T01:00:00Z")

      write_stub_sketch(sketches_dir, exports_dir, slug: "10-older-sketch", created: "2026-12-05")
      git_commit_all(root, message: "Add 10-older-sketch", timestamp: "2026-12-07T02:00:00Z")

      write_stub_sketch(sketches_dir, exports_dir, slug: "15-mid-sketch", created: "2026-12-06")
      git_commit_all(root, message: "Add 15-mid-sketch", timestamp: "2026-12-07T03:00:00Z")

      write_stub_sequence(sequences_dir, exports_dir, slug: "05-new-sequence", created: "2026-12-07")
      git_commit_all(root, message: "Add 05-new-sequence", timestamp: "2026-12-07T04:00:00Z")

      # Edit 10-older-sketch after the sequence so it floats to #1
      File.write(File.join(sketches_dir, "10-older-sketch", "sketch.rb"), "# v2\nshow circle(20)\n", encoding: "UTF-8")
      git_commit_all(root, message: "Polish 10-older-sketch", timestamp: "2026-12-07T05:00:00Z")

      # Bulk maintenance commit touching all 4 pieces (> BULK_COMMIT_PIECE_LIMIT) must be ignored
      %w[20-late-sketch 10-older-sketch 15-mid-sketch].each do |slug|
        path = File.join(sketches_dir, slug, "sketch.rb")
        File.write(path, "#{File.read(path, encoding: 'UTF-8')}# lint\n", encoding: "UTF-8")
      end
      seq_path = File.join(sequences_dir, "05-new-sequence", "sequence.rb")
      File.write(seq_path, "#{File.read(seq_path, encoding: 'UTF-8')}# lint\n", encoding: "UTF-8")
      git_commit_all(root, message: "Bulk RuboCop sweep", timestamp: "2026-12-07T06:00:00Z")

      build = Studio::SiteBuilder.build(
        out_dir:       site_dir,
        sketches_dir:,
        sequences_dir:,
        exports_dir:,
        now:           Time.utc(2026, 12, 7, 12, 0, 0)
      )

      assert_equal %w[10-older-sketch 05-new-sequence 15-mid-sketch 20-late-sketch], build.entries.map(&:slug)

      index_html = File.read(File.join(site_dir, "index.html"), encoding: "UTF-8")
      assert_includes index_html, "Updated 2026-12-07"
      sketch_html = File.read(File.join(site_dir, "sketches", "10-older-sketch", "index.html"), encoding: "UTF-8")
      assert_includes sketch_html, '<span class="badge">Updated 2026-12-07</span>'
    end
  end

  def test_site_builder_spec_updated_override_and_future_guard
    Dir.mktmpdir do |root|
      init_fixture_git_repo(root)
      sketches_dir = File.join(root, "sketches")
      sequences_dir = File.join(root, "sequences")
      exports_dir = File.join(root, "exports")
      site_dir = File.join(root, "_site")
      now = Time.utc(2026, 12, 7, 12, 0, 0)

      write_stub_sketch(
        sketches_dir, exports_dir,
        slug: "01-pinned-today", created: "2026-12-01", updated: "2026-12-07"
      )
      git_commit_all(root, message: "Add 01-pinned-today", timestamp: "2026-12-01T10:00:00Z")

      write_stub_sketch(
        sketches_dir, exports_dir,
        slug: "02-future-date-ignored", created: "2026-12-02", updated: "2099-01-01"
      )
      git_commit_all(root, message: "Add 02-future-date-ignored", timestamp: "2026-12-02T10:00:00Z")

      write_stub_sketch(
        sketches_dir, exports_dir,
        slug: "03-future-time-ignored", created: "2026-12-03", updated: "2026-12-07T18:00:00Z"
      )
      git_commit_all(root, message: "Add 03-future-time-ignored", timestamp: "2026-12-03T10:00:00Z")

      write_stub_sequence(
        sequences_dir, exports_dir,
        slug: "04-recent-git", created: "2026-12-06"
      )
      git_commit_all(root, message: "Add 04-recent-git", timestamp: "2026-12-06T15:00:00Z")

      build = Studio::SiteBuilder.build(
        out_dir:       site_dir,
        sketches_dir:,
        sequences_dir:,
        exports_dir:,
        now:
      )

      # 01-pinned-today (Updated: 2026-12-07 <= today) beats 04-recent-git (git Dec 6),
      # while both future overrides (2099-01-01 and 2026-12-07T18:00Z > now) are ignored.
      assert_equal(
        %w[01-pinned-today 04-recent-git 03-future-time-ignored 02-future-date-ignored],
        build.entries.map(&:slug)
      )
      entries_by_slug = build.entries.to_h { |e| [e.slug, e] }
      assert_equal "2026-12-07", entries_by_slug["01-pinned-today"].updated
      assert_nil entries_by_slug["02-future-date-ignored"].updated
      assert_nil entries_by_slug["03-future-time-ignored"].updated
    end
  end

  def test_exporter_and_frame_renderer_fingerprints_exclude_non_rendering_files
    sketch_path = File.join(Studio::SKETCHES_DIR, "01-generative-bloom", "sketch.rb")
    exporter_rel = Studio::Exporter.source_files_for(sketch_path).map { |f| f.sub("#{Studio::ROOT}/", "") }

    assert_includes exporter_rel, "lib/studio.rb"
    assert_includes exporter_rel, "lib/studio/geometry.rb"
    assert_includes exporter_rel, "lib/studio/typography/shaper.mjs"
    refute_includes exporter_rel, "lib/studio/site_builder.rb"
    refute_includes exporter_rel, "lib/studio/loop_renderer.rb"
    refute_includes exporter_rel, "lib/studio/sequence/video_renderer.rb"
    refute_includes exporter_rel, "lib/studio/sequence/chrome_rasterizer.mjs"
    assert(exporter_rel.none? { |f| f.start_with?("lib/rubocop/", "lib/studio/sequence/") })

    seq = build_fixture_sequence
    seq_rel = Studio::Sequence::FrameRenderer.source_files_for(seq).map { |f| f.sub("#{Studio::ROOT}/", "") }

    assert_includes seq_rel, "lib/studio.rb"
    assert_includes seq_rel, "lib/studio/geometry.rb"
    assert_includes seq_rel, "lib/studio/stage.rb"
    assert_includes seq_rel, "lib/studio/sequence/frame_renderer.rb"
    assert_includes seq_rel, "lib/studio/typography/shaper.mjs"
    refute_includes seq_rel, "lib/studio/site_builder.rb"
    refute_includes seq_rel, "lib/studio/exporter.rb"
    refute_includes seq_rel, "lib/studio/loop_renderer.rb"
    refute_includes seq_rel, "lib/studio/sketch.rb"
    refute_includes seq_rel, "lib/studio/sequence/video_renderer.rb"
    refute_includes seq_rel, "lib/studio/sequence/preview_builder.rb"
    refute_includes seq_rel, "lib/studio/sequence/chrome_rasterizer.mjs"
  end

  def test_preview_builder_caches_outputs_and_prunes_stale_segment_cache
    seq = build_fixture_sequence(poster: { scene: :second, t: 0.25 })

    Dir.mktmpdir do |seq_exports_root|
      first = Studio::Sequence::PreviewBuilder.build(seq, out_root: seq_exports_root)
      refute first.cached

      cache_dir = File.join(seq_exports_root, seq.slug, ".cache")
      stale_cache = File.join(cache_dir, "stale_deadbeef.json")
      File.write(stale_cache, "{}", encoding: "UTF-8")

      # Stamp an older mtime on player.html to verify the cached path does not rewrite it
      old_time = Time.utc(2020, 1, 1, 0, 0, 0)
      File.utime(old_time, old_time, first.player_path)

      second = Studio::Sequence::PreviewBuilder.build(seq, out_root: seq_exports_root)
      assert second.cached
      assert_equal old_time, File.mtime(second.player_path).utc
      refute File.exist?(stale_cache)

      forced = Studio::Sequence::PreviewBuilder.build(seq, out_root: seq_exports_root, force: true)
      refute forced.cached
      assert_operator File.mtime(forced.player_path).utc, :>, old_time
    end
  end

  def test_parse_spec_extracts_and_normalizes_collections
    spec_text = <<~MD
      # 01 — Test Piece

      - **Slug**: `01-test-piece`
      - **Collections**: Characters, Kawaii, `Harsh Noise`, Botanical, botanical, none, n/a, -, other, ""
      - **Created**: 2026-12-01

      ## Concept
      Collection: ShouldBeIgnored, AnotherIgnored
      - **Collections**: IgnoredInProse

      ## Notes
      - **Collection**: AlsoIgnored
    MD

    parsed = Studio::SiteBuilder.parse_spec(spec_text, slug: "01-test-piece")
    assert_equal %w[characters kawaii harsh-noise botanical], parsed[:collections].map(&:slug)
    assert_equal ["Characters", "Kawaii", "Harsh Noise", "Botanical"], parsed[:collections].map(&:name)

    single = Studio::SiteBuilder.parse_spec("- **Collection**: botanical\n", slug: "single")
    assert_equal ["botanical"], single[:collections].map(&:slug)
    assert_equal ["botanical"], single[:collections].map(&:name)

    colon_inside = Studio::SiteBuilder.parse_spec("- **Collections:** Desert, Botanical\n", slug: "colon-inside")
    assert_equal %w[desert botanical], colon_inside[:collections].map(&:slug)
    assert_equal %w[Desert Botanical], colon_inside[:collections].map(&:name)
  end

  def test_sketch_mp4_eligibility_uses_interactivity_not_category
    Dir.mktmpdir do |root|
      sketches_dir = File.join(root, "sketches")
      exports_dir = File.join(root, "exports")

      # 1. Interactive flagged in .export-meta.json
      write_stub_sketch(sketches_dir, exports_dir, slug: "01-meta-interactive", created: "2026-12-01", has_html: true)
      File.write(
        File.join(exports_dir, "01-meta-interactive", Studio::Exporter::META_FILENAME),
        JSON.generate("digest" => "abc", "outputs" => ["01-meta-interactive.html"], "interactive" => true),
        encoding: "UTF-8"
      )

      # 2. Legacy .export-meta.json without interactive key, fallback to source regex
      write_stub_sketch(
        sketches_dir, exports_dir,
        slug: "02-source-interactive", created: "2026-12-02", has_html: true,
        source_code: "show circle(10).on_beat(:mic)\n"
      )
      File.write(
        File.join(exports_dir, "02-source-interactive", Studio::Exporter::META_FILENAME),
        JSON.generate("digest" => "def", "outputs" => ["02-source-interactive.html"]),
        encoding: "UTF-8"
      )

      # 3. Non-interactive looping sketch with HTML
      write_stub_sketch(
        sketches_dir, exports_dir,
        slug: "03-looping-non-interactive", created: "2026-12-03", has_html: true,
        source_code: "show circle(10).spin(every: 4)\n"
      )

      # 4. Static SVG-only sketch
      write_stub_sketch(sketches_dir, exports_dir, slug: "04-static-svg", created: "2026-12-04", has_html: false)

      entries = %w[01-meta-interactive 02-source-interactive 03-looping-non-interactive 04-static-svg].map do |slug|
        Studio::SiteBuilder.load_entry(File.join(sketches_dir, slug, "sketch.rb"), exports_dir:)
      end

      refute entries[0].mp4_eligible?
      assert entries[0].interactive?
      refute entries[1].mp4_eligible?
      assert entries[1].interactive?
      assert entries[2].mp4_eligible?
      refute entries[2].interactive?
      refute entries[3].mp4_eligible?
    end
  end

  def test_site_builder_orders_collections_by_newest_active_member_in_dropdown
    Dir.mktmpdir do |root|
      sketches_dir = File.join(root, "sketches")
      sequences_dir = File.join(root, "sequences")
      exports_dir = File.join(root, "exports")
      site_dir = File.join(root, "_site")

      # 8 named collections + 1 untagged piece; col1 has both an old and the newest piece.
      write_stub_sketch(sketches_dir, exports_dir, slug: "01-old-c1", created: "2026-11-01", collections: "Col One")
      write_stub_sketch(sketches_dir, exports_dir, slug: "02-c2", created: "2026-12-02", collections: "Col Two")
      write_stub_sketch(sketches_dir, exports_dir, slug: "03-c3", created: "2026-12-03", collections: "Col Three")
      write_stub_sketch(sketches_dir, exports_dir, slug: "04-c4", created: "2026-12-04", collections: "Col Four")
      write_stub_sketch(sketches_dir, exports_dir, slug: "05-c5", created: "2026-12-05", collections: "Col Five")
      write_stub_sketch(sketches_dir, exports_dir, slug: "06-c6", created: "2026-12-06", collections: "Col Six")
      write_stub_sketch(sketches_dir, exports_dir, slug: "07-c7", created: "2026-12-07", collections: "Col Seven")
      write_stub_sketch(sketches_dir, exports_dir, slug: "08-c8", created: "2026-12-08", collections: "Col Eight")
      write_stub_sketch(sketches_dir, exports_dir, slug: "09-untagged", created: "2026-12-09")
      write_stub_sequence(
        sequences_dir, exports_dir,
        slug: "10-newest-c1-multi", created: "2026-12-10", collections: "Characters, Kawaii, Col One"
      )

      build = Studio::SiteBuilder.build(out_dir: site_dir, sketches_dir:, sequences_dir:, exports_dir:)

      expected_order = %w[
        col-one characters kawaii col-eight col-seven col-six col-five col-four col-three col-two other
      ]
      assert_equal expected_order, build.collections.map(&:slug)
      assert build.collections.last.other?

      index_html = File.read(File.join(site_dir, "index.html"), encoding: "UTF-8")
      dropdown_html = index_html[%r{<details class="collection-dropdown"[^>]*>(.*?)</details>}m, 1]
      type_html = index_html[%r{<div class="type-filter-group"[^>]*>(.*?)</div>}m, 1]

      assert dropdown_html
      assert type_html
      refute_includes index_html, "collection-pills-track"
      assert_includes dropdown_html, "Collections: All (10) ▾"
      assert_includes dropdown_html, 'data-collection="all"'
      assert_includes dropdown_html, '<hr class="collection-popover-sep">'

      dropdown_slugs = dropdown_html.scan(/data-collection="([^"]+)"/).flatten
      assert_equal ["all", *expected_order], dropdown_slugs

      assert_includes type_html, 'class="filter-pill" data-type-filter="all"'
      assert_includes type_html, 'class="filter-pill" data-type-filter="sketch"'
      assert_includes type_html, 'class="filter-pill" data-type-filter="sequence"'

      assert_includes index_html, 'data-collections="characters kawaii col-one"'
      assert_includes index_html, 'data-collections="other"'
      assert_includes index_html, 'data-collection-trigger="col-one"'

      untagged_card = index_html[%r{<article[^>]*data-collections="other".*?</article>}m]
      assert untagged_card
      refute_includes untagged_card, "card-collections"
    end
  end

  def test_site_builder_omits_other_in_dropdown_when_all_tagged
    Dir.mktmpdir do |root|
      sketches_dir = File.join(root, "sketches")
      sequences_dir = File.join(root, "sequences")
      exports_dir = File.join(root, "exports")
      site_dir = File.join(root, "_site")

      write_stub_sketch(sketches_dir, exports_dir, slug: "01-alpha", created: "2026-12-01", collections: "Alpha")
      write_stub_sketch(sketches_dir, exports_dir, slug: "02-beta", created: "2026-12-02", collections: "Beta")
      write_stub_sketch(sketches_dir, exports_dir, slug: "03-untagged", created: "2026-12-03")

      build = Studio::SiteBuilder.build(out_dir: site_dir, sketches_dir:, sequences_dir:, exports_dir:)
      index_html = File.read(File.join(site_dir, "index.html"), encoding: "UTF-8")

      assert_equal %w[beta alpha other], build.collections.map(&:slug)
      assert_includes index_html, '<details class="collection-dropdown"'
      assert_includes index_html, 'data-collection="other"'
      assert_includes index_html, '<hr class="collection-popover-sep">'

      # Tag the remaining untagged piece and rebuild -> Other disappears completely
      write_stub_sketch(sketches_dir, exports_dir, slug: "03-untagged", created: "2026-12-03", collections: "Gamma")
      build_all_tagged = Studio::SiteBuilder.build(out_dir: site_dir, sketches_dir:, sequences_dir:, exports_dir:)
      index_all_tagged = File.read(File.join(site_dir, "index.html"), encoding: "UTF-8")

      assert_equal %w[gamma beta alpha], build_all_tagged.collections.map(&:slug)
      refute_includes index_all_tagged, 'data-collection="other"'
      refute_includes index_all_tagged, '<hr class="collection-popover-sep">'
    end
  end

  def test_site_builder_normalizes_collection_casing_across_pieces
    Dir.mktmpdir do |root|
      sketches_dir = File.join(root, "sketches")
      sequences_dir = File.join(root, "sequences")
      exports_dir = File.join(root, "exports")
      site_dir = File.join(root, "_site")

      write_stub_sketch(sketches_dir, exports_dir, slug: "01-lower", created: "2026-12-01", collections: "botanical")
      write_stub_sketch(sketches_dir, exports_dir, slug: "02-title", created: "2026-12-02", collections: "Botanical")

      build = Studio::SiteBuilder.build(out_dir: site_dir, sketches_dir:, sequences_dir:, exports_dir:)
      assert_equal 1, build.collections.size
      assert_equal "botanical", build.collections.first.slug
      assert_equal "Botanical", build.collections.first.name
      assert_equal 2, build.collections.first.count
    end
  end

  def test_detail_pages_link_to_collection_filter_urls
    Dir.mktmpdir do |root|
      sketches_dir = File.join(root, "sketches")
      sequences_dir = File.join(root, "sequences")
      exports_dir = File.join(root, "exports")
      site_dir = File.join(root, "_site")

      write_stub_sketch(
        sketches_dir, exports_dir,
        slug: "01-tagged-sketch", created: "2026-12-01", collections: "Geometric & Fields"
      )
      write_stub_sketch(sketches_dir, exports_dir, slug: "02-untagged-sketch", created: "2026-12-02")
      write_stub_sequence(
        sequences_dir, exports_dir,
        slug: "03-tagged-seq", created: "2026-12-03", collections: "Botanical, Kawaii"
      )

      Studio::SiteBuilder.build(out_dir: site_dir, sketches_dir:, sequences_dir:, exports_dir:)

      tagged_sketch_html = File.read(
        File.join(site_dir, "sketches", "01-tagged-sketch", "index.html"), encoding: "UTF-8"
      )
      untagged_sketch_html = File.read(
        File.join(site_dir, "sketches", "02-untagged-sketch", "index.html"), encoding: "UTF-8"
      )
      tagged_seq_html = File.read(File.join(site_dir, "sequences", "03-tagged-seq", "index.html"), encoding: "UTF-8")

      assert_includes tagged_sketch_html,
                      '<a class="badge badge--collection" ' \
                      'href="../../?collection=geometric-and-fields">Geometric &amp; Fields</a>'
      refute_includes untagged_sketch_html, "badge--collection"
      assert_includes tagged_seq_html,
                      '<a class="badge badge--collection" href="../../?collection=botanical">Botanical</a>'
      assert_includes tagged_seq_html, '<a class="badge badge--collection" href="../../?collection=kawaii">Kawaii</a>'
      assert_all_relative_links_resolve(site_dir)
    end
  end

  private

  def init_fixture_git_repo(root)
    _out, err, status = Open3.capture3("git", "-C", root, "init")
    raise "git init failed: #{err}" unless status.success?
  end

  def git_commit_all(root, message:, timestamp:)
    env = {
      "GIT_AUTHOR_NAME"     => "Studio Test",
      "GIT_AUTHOR_EMAIL"    => "test@example.com",
      "GIT_COMMITTER_NAME"  => "Studio Test",
      "GIT_COMMITTER_EMAIL" => "test@example.com",
      "GIT_AUTHOR_DATE"     => timestamp,
      "GIT_COMMITTER_DATE"  => timestamp
    }
    _out, err, status = Open3.capture3(env, "git", "-C", root, "add", "-A")
    raise "git add failed: #{err}" unless status.success?

    _out, err, status = Open3.capture3(env, "git", "-C", root, "commit", "-m", message)
    raise "git commit failed: #{err}" unless status.success?
  end

  def write_stub_sketch(sketches_dir, exports_dir, slug:, created:, updated: nil, collections: nil,
                        has_html: false, source_code: nil)
    sketch_dir = File.join(sketches_dir, slug)
    FileUtils.mkdir_p(sketch_dir)
    File.write(File.join(sketch_dir, "sketch.rb"), source_code || "show circle(10)\n", encoding: "UTF-8")

    collections_line = collections ? "- **Collections**: #{collections}\n" : ""
    updated_line = updated ? "- **Updated**: #{updated}\n" : ""
    File.write(File.join(sketch_dir, "SPEC.md"), <<~MD, encoding: "UTF-8")
      # #{slug}

      - **Slug**: `#{slug}`
      #{collections_line}- **Created**: #{created}
      #{updated_line}- **Status**: Stable
      - **Canvas / Paper**: `[200, 200]`

      ## Concept
      Stub sketch.
    MD

    export_dir = File.join(exports_dir, slug)
    FileUtils.mkdir_p(export_dir)
    File.write(File.join(export_dir, "#{slug}.svg"), "<svg></svg>", encoding: "UTF-8")
    File.write(File.join(export_dir, "#{slug}.html"), "<html></html>", encoding: "UTF-8") if has_html
  end

  def write_stub_sequence(sequences_dir, exports_dir, slug:, created:, updated: nil, collections: nil)
    seq_dir = File.join(sequences_dir, slug)
    FileUtils.mkdir_p(seq_dir)
    File.write(File.join(seq_dir, "sequence.rb"), "# stub sequence\n", encoding: "UTF-8")

    collections_line = collections ? "- **Collections**: #{collections}\n" : ""
    updated_line = updated ? "- **Updated**: #{updated}\n" : ""
    File.write(File.join(seq_dir, "SPEC.md"), <<~MD, encoding: "UTF-8")
      # #{slug}

      - **Slug**: `#{slug}`
      #{collections_line}- **Created**: #{created}
      #{updated_line}- **Status**: Active

      ## Concept
      Stub sequence.
    MD

    export_dir = File.join(exports_dir, "sequences", slug)
    FileUtils.mkdir_p(export_dir)
    File.write(File.join(export_dir, "player.html"), "<html></html>", encoding: "UTF-8")
    File.write(File.join(export_dir, "preview.svg"), "<svg></svg>", encoding: "UTF-8")
    meta_path = File.join(export_dir, Studio::Sequence::PreviewBuilder::META_FILENAME)
    File.write(
      meta_path,
      JSON.generate(
        title:          slug,
        scene_count:    1,
        total_duration: 1.0,
        total_frames:   30,
        fps:            30,
        output_width:   360,
        output_height:  360
      ),
      encoding: "UTF-8"
    )
  end

  def build_fixture_sequence(poster: nil)
    Studio::Sequence.define(slug: "poster-fixture", title: "Poster Fixture", preset: :square, fps: 10, poster:) do
      scene :first, FirstPosterScene, duration: 0.5, loops: 1
      transition :crossfade, duration: 0.5
      scene :second, SecondPosterScene, duration: 0.5, loops: 1
    end
  end

  def write_fixture_sketch(sketches_dir, exports_dir)
    sketch_dir = File.join(sketches_dir, "01-demo-sketch")
    FileUtils.mkdir_p(sketch_dir)

    sketch_path = File.join(sketch_dir, "sketch.rb")
    File.write(sketch_path, <<~RUBY, encoding: "UTF-8")
      # frozen_string_literal: true
      require "asobi"
      show circle(40).colored("#1d4ed8"), on: "#fdf6ec", paper: [200, 200]
    RUBY

    File.write(File.join(sketch_dir, "SPEC.md"), <<~MD, encoding: "UTF-8")
      # 01 — Demo Sketch

      - **Slug**: `01-demo-sketch`
      - **Created**: 2026-12-01
      - **Status**: Stable
      - **Canvas / Paper**: `[200, 200]`

      ## Concept
      A minimal fixture sketch for site builder testing.
    MD

    Studio::Exporter.export(sketch_path, out_root: exports_dir)
  end

  def write_fixture_sequence(sequences_dir, exports_dir)
    seq_dir = File.join(sequences_dir, "02-demo-sequence")
    scenes_dir = File.join(seq_dir, "scenes")
    FileUtils.mkdir_p(scenes_dir)

    File.write(File.join(scenes_dir, "opening.rb"), <<~RUBY, encoding: "UTF-8")
      # frozen_string_literal: true
      class DemoFixtureOpeningScene < Studio::Sequence::Scene
        def background = "#fdf6ec"
        def render(t) = circle(20 + 4 * Math.sin(2.0 * Math::PI * t)).colored("#ff5a36")
      end
    RUBY

    seq_path = File.join(seq_dir, "sequence.rb")
    File.write(seq_path, <<~RUBY, encoding: "UTF-8")
      # frozen_string_literal: true
      Studio::Sequence.define(slug: "02-demo-sequence", title: "Demo Sequence", preset: :square, fps: 10) do
        scene :opening, DemoFixtureOpeningScene, duration: 0.5, loops: 1
      end
    RUBY

    File.write(File.join(seq_dir, "SPEC.md"), <<~MD, encoding: "UTF-8")
      # 02 — Demo Sequence

      - **Slug**: `02-demo-sequence`
      - **Preset**: `square`
      - **Created**: 2026-12-05
      - **Status**: Pilot

      ## Concept
      A minimal fixture sequence for site builder testing.
    MD

    seq = Studio::Sequence.load(seq_path)
    Studio::Sequence::PreviewBuilder.build(seq, out_root: File.join(exports_dir, "sequences"))
  end

  def assert_all_relative_links_resolve(site_dir)
    Dir.glob(File.join(site_dir, "**", "*.html")).each do |html_file|
      # Skip self-contained player/art payloads embedded inside iframes.
      next unless File.basename(html_file) == "index.html"

      html = File.read(html_file, encoding: "UTF-8")
      base_dir = File.dirname(html_file)

      html.scan(/\b(?:href|src)="([^"]+)"/) do |match|
        target = match[0]
        next if target.start_with?("http://", "https://", "#", "mailto:", "data:")

        target_path = target.split(/[?#]/, 2).first
        resolved = File.expand_path(target_path, base_dir)
        resolved = File.join(resolved, "index.html") if target_path.end_with?("/")
        assert File.file?(resolved), "Broken relative link #{target.inspect} in #{html_file} -> #{resolved}"
      end
    end
  end
end
