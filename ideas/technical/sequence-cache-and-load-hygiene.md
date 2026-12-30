# Sequence Cache Inputs & Deterministic Load Order Hygiene

- **Status**: In Progress (Item 2 Shipped — `PreviewBuilder` template hash live)
- **Scope**: Hygiene (`lib/studio/sequence.rb`, `lib/studio/sequence/preview_builder.rb`, `lib/studio/sequence/video_renderer.rb`)
- **Unlocks**: Eliminates manual `--force` cache invalidation after rasterizer edits and guarantees identical load order across macOS and Linux CI

## Goal & Motivation

Follow-up hygiene remaining from the `Studio::Sequence` audit (earlier items — adding `minitest` to `Gemfile`, protecting `exports/sequences/` in `Studio::Exporter.prune!`, and hashing `templates/sequence/preview.html.erb` + `preview_builder.rb` in `Studio::Sequence::PreviewBuilder.preview_digest` — are already shipped on `main`):

1. **Unsorted `Dir.glob` in `Studio::Sequence.load`**:
   - `lib/studio/sequence.rb` auto-loads `scenes/**/*.rb` and `transitions/**/*.rb` via `Dir.glob(...)` without `.sort`. Filesystem traversal order can differ between macOS APFS and Linux ext4 in CI.
2. **Uncached Rasterizer Input**:
   - `FrameRenderer.source_files_for` hashes `Gemfile.lock`, `package-lock.json`, `lib/studio.rb`, rendering-only `lib/studio/**/*.rb`, `lib/studio/typography/*.mjs`, `assets/fonts/**`, `assets/textures/**`, and `sequences/<slug>/**/*.rb` (which covers SVG segment `.json` generation cleanly), and `PreviewBuilder.preview_digest` now hashes `templates/sequence/preview.html.erb` and `preview_builder.rb`.
   - However, `VideoRenderer` (`.cache/*.mkv` / `.mp4`) also depends on `lib/studio/sequence/chrome_rasterizer.mjs`. Editing it currently requires remembering to pass `--force` to `bin/render-sequence` (noted in `AGENTS.md`).

---

## Proposed Fix

1. [ ] Add `.sort` to `Dir.glob(File.join(dir, subdir, "**", "*.rb")).sort` in `Studio::Sequence.load` (`lib/studio/sequence.rb`).
2. [x] *(Shipped in `lib/studio/sequence/preview_builder.rb`)* Include `Digest::SHA256.file` of `templates/sequence/preview.html.erb` (and `preview_builder.rb`) in `PreviewBuilder`'s `.preview-meta.json` cache check so HTML player rebuilds happen automatically when the ERB template changes (without re-rendering Ruby SVG segments unnecessarily).
3. [ ] Include `Digest::SHA256.file` of `lib/studio/sequence/chrome_rasterizer.mjs` in `VideoRenderer`'s `.mkv` cache filename/key so CDP rasterizer changes invalidate cached video segments without invalidating `.json` preview segments.
4. [ ] Add unit test coverage in `test/sequence_test.rb` and remove the remaining `chrome_rasterizer.mjs` `--force` caveat from `AGENTS.md` and `PROJECT_SPEC.md` once shipped.
