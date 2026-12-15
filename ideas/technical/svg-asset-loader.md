# SVG Asset Loader & Cutout Rigging (Studio::Svg)

- **Status**: Proposed
- **Scope**: Core Library
- **Unlocks**: [Man & Goat Wine Struggle](../sketches/man-and-goat-wine-struggle.md)

## Goal & Motivation

Allow sketches and sequences to import external monochrome or vector SVG artwork (such as vintage woodcuts, etchings, or hand-inked line art) directly into `asobi` while preserving exact linework, automatically stripping dead `viewBox` margins, and supporting Terry Gilliam-style cutout puppet rigging.

This also solves a common real-world auto-trace hurdle: scanned woodcuts (like `man-goat.svg`, where `path[0]` is `104 KB` inside an oversized `4204×3904` `viewBox`) often fuse touching figures into one large compound `<path>` (hands-to-horns, hoof-to-rim, foot-to-base). A shared `Studio::Svg` module lets pieces load, crop, normalize, and hinge cutout regions cleanly without per-sketch parsing boilerplate.

## Proposed Design / API

- **`Studio::Svg.load(path, width: nil, height: nil, crop: true)`**
  - Pure-Ruby SVG `<path d="...">` command parser (handling `M/m, L/l, H/h, V/v, C/c, S/s, Q/q, T/t, A/a, Z/z`) returning normalized, `[0, 0]`-centered `Asobi::Path` (`fill_rule: :nonzero`) with excess transparent margins cropped away.
- **Cutout & rigging helpers** (e.g., `Studio::Svg.cutout(art, mask:, pivot:)` or pre-sliced layer loader)
  - Uses `clipped_by` plus pivot transforms so individual body parts, props, and joints can rock, jolt, and hinge cleanly without mutating the source artwork.
- **Optional SHA-256 disk cache** (mirroring `Studio::Typography`)
  - Avoids re-parsing large compound `<path>` strings on every `bin/live` reload.

## Guardrails & Compatibility

- Pure Ruby only (zero native gems), compatible with `bin/live`, `bin/export`, `bin/build-site`, `bin/rubocop`, and GitHub Actions CI.
- **HTML loop size caution**: embedding a `104 KB` compound path on every frame of a 30 fps loop (120–180 frames) would bloat standalone HTML exports; evaluate `<defs>`/`<use>` reuse, path precision rounding/simplification, or pre-sliced lightweight layers before shipping.
