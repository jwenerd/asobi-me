# frozen_string_literal: true

# Unit and integration tests for `Studio::SiteBuilder`, sequence gallery outputs
# (`player.html`, `preview.svg`, `.preview-meta.json`), and export pruning.
# Run with: `bundle exec rake test` (or `ruby test/site_builder_test.rb`).

require "fileutils"
require "json"
require "minitest/autorun"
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
      assert_includes index_html, 'data-filter="sequence"'
      assert_includes index_html, "SEQ. 02"
      assert_includes index_html, "FIG. 01"
      assert_includes index_html, "https://example.test/manifest.json"
      assert_includes index_html, 'class="card-mp4-pill"'
      assert_includes index_html, 'data-mp4-key="sketch/01-demo-sketch"'
      assert_includes index_html, 'data-mp4-key="sequence/02-demo-sequence"'
      assert_operator index_html.index("02-demo-sequence"), :<, index_html.index("01-demo-sketch")

      sketch_html = File.read(File.join(site_dir, "sketches", "01-demo-sketch", "index.html"), encoding: "UTF-8")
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
      assert_includes sketch_html, "<h1>01 — Demo Sketch</h1>"
      assert_includes sketch_html, "<h2>Concept</h2>"
      assert_includes sketch_html, "<li><strong>Category</strong>: <code>generative</code></li>"
      refute_includes sketch_html, '<pre class="spec-block">'

      seq_dir = File.join(site_dir, "sequences", "02-demo-sequence")
      assert File.file?(File.join(seq_dir, "player.html"))
      assert File.file?(File.join(seq_dir, "preview.svg"))

      seq_html = File.read(File.join(seq_dir, "index.html"), encoding: "UTF-8")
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

  private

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

      - **Category**: `generative`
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

        resolved = File.expand_path(target, base_dir)
        resolved = File.join(resolved, "index.html") if target.end_with?("/")
        assert File.file?(resolved), "Broken relative link #{target.inspect} in #{html_file} -> #{resolved}"
      end
    end
  end
end
