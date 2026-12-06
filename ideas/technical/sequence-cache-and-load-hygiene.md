# Sequence Cache Inputs & Deterministic Load Order Hygiene

- **Status**: Proposed
- **Scope**: Hygiene (`lib/studio/sequence.rb`, `lib/studio/sequence/preview_builder.rb`, `lib/studio/sequence/video_renderer.rb`)
- **Unlocks**: Eliminates manual `--force` cache invalidation after template/rasterizer edits and guarantees identical load order across macOS and Linux CI

## Goal & Motivation

Follow-up hygiene remaining from the `Studio::Sequence` audit (earlier items — adding `minitest` to `Gemfile` and protecting `exports/sequences/` in `Studio::Exporter.prune!` — are already shipped on `main`):

1. **Unsorted `Dir.glob` in `Studio::Sequence.load`**:
   - `lib/studio/sequence.rb` auto-loads `scenes/**/*.rb` and `transitions/**/*.rb` via `Dir.glob(...)` without `.sort`. Filesystem traversal order can differ between macOS APFS and Linux ext4 in CI.
2. **Uncached Template & Rasterizer Inputs**:
   - `FrameRenderer.source_files_for` hashes `Gemfile.lock`, `lib/studio.rb`, `lib/studio/**/*.rb`, and `sequences/<slug>/**/*.rb` (which covers SVG segment `.json` generation cleanly).
   - However, `PreviewBuilder` (`preview.html` / `player.html`) also depends on `templates/sequence/preview.html.erb`, and `VideoRenderer` (`.cache/*.mkv` / `.mp4`) also depends on `lib/studio/sequence/chrome_rasterizer.mjs`. Editing either currently requires remembering to pass `--force` (noted in `AGENTS.md`).

---

## Proposed Fix

1. Add `.sort` to `Dir.glob(File.join(dir, subdir, "**", "*.rb")).sort` in `Studio::Sequence.load` (`lib/studio/sequence.rb`).
2. Include `Digest::SHA256.file` of `templates/sequence/preview.html.erb` in `PreviewBuilder`'s `.preview-meta.json` cache check so HTML player rebuilds happen automatically when the ERB template changes (without re-rendering Ruby SVG segments unnecessarily!).
3. Include `Digest::SHA256.file` of `lib/studio/sequence/chrome_rasterizer.mjs` in `VideoRenderer`'s `.mkv` cache filename/key so CDP rasterizer changes invalidate cached video segments without invalidating `.json` preview segments.
4. Add unit test coverage in `test/sequence_test.rb` and remove the manual `--force` caveat from `AGENTS.md` and `PROJECT_SPEC.md` once shipped.
