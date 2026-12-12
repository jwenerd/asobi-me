# 34 — Pressed Flora Morph

- **Slug**: `34-pressed-flora-morph`
- **Category**: `generative`
- **Created**: 2026-12-12
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept

A single top-down botanical specimen rests centered on warm archival cream paper, rendered in the flat line-and-fill aesthetic of a pressed herbarium plate without borders or text. Over a meditative 20-second seamless loop, a unified petal-rig organically reshapes, multiplies, tucks, and blends its colors in OKLab through five sharply contrasting floral silhouettes—a five-petal blue forget-me-not, a densely spiraled pink rose, a bilateral golden-amber orchid, a geometric deep-violet dahlia, and a sculpted three-tier white lotus—before unfolding seamlessly back into the forget-me-not.

## Visual Direction

- **Aspect Ratio & Framing**: `1:1` Square on `[360, 360]`, pure borderless specimen with generous archival paper margins (active blossom diameter stays within `230–260` units, leaving at least `50` units of breathing room on all four sides).
- **Dimensionality & Line Style**: Flat 2D botanical line-and-fill with consistent fine archival-ink outlines (`#2B2623`, stroke width `1.1` for primary petals and `0.75`–`0.8` for interior stamen/vein accents), crisp petal layering from outer calyx to inner heart, delicate low-opacity (`~0.30`–`0.36`) midrib ink veins on the larger open petals (Forget-Me-Not, Orchid, Lotus), and subtle tonal contrast between outer and inner tiers.
- **Background / Ground**: `"#F6F1E7"` (warm archival cream herbarium paper).
- **Palette**:
  - **Ground & Ink**: Cream paper `"#F6F1E7"`, Archival ink stroke `"#2B2623"`, Soft pressed-paper undertone `"#EAE2D3"`.
  - **1. Forget-Me-Not (Blue)**: Sky-periwinkle petals `"#5B9BD5"`, lighter inner highlight `"#8FC0EA"`, golden corona ring `"#F2C94C"`, deep ochre eye `"#C88A1E"`.
  - **2. Complex Rose (Pink)**: Outer blush petals `"#E98AA4"`, mid-tier rose `"#D85C81"`, deep inner whorl `"#A63257"`, tight crimson-plum bud core `"#751F3C"`.
  - **3. Orchid (Golden-Amber & Coral)**: Outer sepals `"#F3C85F"`, broad lateral winged petals `"#E8A838"`, sculpted coral-rose lip (`labellum`) `"#D95B5B"`, deep burgundy throat freckles `"#6E2433"`.
  - **4. Dahlia (Deep Violet)**: Outer royal-violet quills `"#5E3A8C"`, mid amethyst tier `"#7E52B5"`, inner lilac-magenta tips `"#A87CE0"`, dark plum-gold disc `"#3D2259"` with `"#E0B04B"` pollen dots.
  - **5. Lotus (Crisp White & Pale Blush)**: Outer ivory petals `"#FCFBF7"`, mid-tier warm white `"#F5EFE6"`, inner pale rose-blush petals `"#EFE2E4"` / `"#E8C6CC"`, sage-green seed pod center `"#9EB384"` with ochre seed dots `"#C9A449"`.
- **Effects & Texture**: Subtle paper `grain: true` across the entire canvas; no neon `glowing`, no `blurred`, and no heavy drop shadows so the specimen reads authentically as pressed ink and pigment on paper.
- **Typography**: None (pure borderless botanical specimen).

## Motion / Object-to-Art Design

- **Focal Point & Hero Moment**: The centered top-down blossom anchored at `[0, 0]`. Each flower's signature silhouette arrives cleanly during its bloom hold, with the most dramatic morphological contrast occurring during the **Forget-Me-Not → Rose** petal multiplication (`2.2s–4.0s`) and the **Rose → Orchid** shift from dense radial symmetry to wide bilateral butterfly geometry (`6.2s–8.0s`).
- **Loop Duration & Frame Budget**: `20.0s` at `30` fps (`600` frames; well within the `<= 900` frame limit for a single `Asobi::Reel`).
- **Loop Seam Strategy**: Five equal `4.0s` chapters (`0–4s` Forget-Me-Not, `4–8s` Rose, `8–12s` Orchid, `12–16s` Dahlia, `16–20s` Lotus). Every chapter holds for `2.2s` and morphs over `1.8s` into the next flower; Chapter 5 (`18.2s–20.0s`) morphs smoothly back into Chapter 1's exact pose at `t = 0.0s`. All idle breathing (`sin(2 * pi * t * 5)`) and gentle sway (`sin(2 * pi * t)`) complete exact integer cycles over `20.0s` with zero net rotation drift.
- **Timing & Easing**:
  - **Bloom Hold (`0.0s–2.2s` of each 4s slot)**: Subtle harmonic breathing scale (`0.986` to `1.014`) and micro-sway (`±2.0°`) so the pressed flower feels quietly alive.
  - **Morph Transition (`2.2s–4.0s` of each 4s slot)**: Driven by `Studio::Ease.in_out_cubic` on petal geometry (polar angle, radial distance, length, width, tip roundness, notch, lateral lobe) and OKLab color blending (`Studio::Color`), accompanied by a **gentle unfurling swirl** (`sin(pi * u) * 24°` bell curve peaking mid-morph and settling cleanly to `0°` for zero net drift) and a light staggered phase offset (`0.0`–`0.16` normalized) from outer tiers to inner tiers.
  - **Unified Petal-Rig Topology (`28` pooled petal slots)**:
    - *Forget-Me-Not*: 5 wide rounded outer slots active (`72°` spacing); 23 dormant slots culled cleanly at `scale < 0.03`.
    - *Complex Rose*: All 28 slots active across 4 overlapping spiral tiers (7 outer blush, 7 mid-outer rose, 7 mid-inner deep rose, 7 inner crimson-plum whorls).
    - *Orchid*: 6 specialized bilateral slots active (3 broad, softly arched Phalaenopsis back sepals at `-90°`, `42°`, `138°` overlapping behind 2 wide winged lateral petals at `-14°` and `194°`, plus 1 sculpted trilobed coral lip pointing down at `90°`); 22 dormant slots tucked cleanly behind the center column.
    - *Dahlia*: All 28 slots active across 3 sharp, pointed star-rings (outer 12 long narrow quills, mid 10 pointed petals, inner 6 compact quills).
    - *Lotus*: 18 sculpted teardrop slots active across 3 symmetrical tiers (outer 8 ivory petals, mid 6 warm-white petals, inner 4 cupped pale-blush petals); 10 dormant slots tucked beneath the sage seed pod.

## Interactivity & Audio

- **Interactivity**: None (standalone silent looping visual).
- **Audio & Sound**: None.

## Export Targets

- [x] Standalone HTML (`exports/34-pressed-flora-morph/34-pressed-flora-morph.html`)
- [x] Static SVG at rest (`exports/34-pressed-flora-morph/34-pressed-flora-morph.svg`)
- [x] Hero keyframe SVGs (`bin/export 34-pressed-flora-morph --at <seconds>`)
- [ ] Optional MP4 / GIF loop (`bin/render-loop 34-pressed-flora-morph`)

## Build Plan & Verification

### Layer Stack (Back to Front)

1. **Background**: Solid archival cream paper `"#F6F1E7"` with deterministic pressed-paper texture flecks (low-opacity `"#EAE2D3"` dots scattered via `::Random.new(SEED)`) and global `grain: true`.
2. **Outer Calyx / Dormant Shadow Base**: Soft paper-tone halo (`"#EAE2D3"`, `opacity: 0.34`) centered at `[0, 0]` to ground the specimen lightly on the page.
3. **Hero Subject — Unified 28-Slot Petal Rig**: Rendered back-to-front by tier (`0..27`). Each active petal is a parametric closed cubic-Bezier `Studio::Geometry.world_path` filled with OKLab-blended pigment, outlined in `"#2B2623"` (`width: 1.1`), with optional delicate midrib ink veins (`width: 0.75`) on open petals.
4. **Foreground — Morphing Floral Heart**: Center geometry at `[0, 0]` smoothly dissolving between all five species hearts (Forget-Me-Not 5-lobed golden corona + eye → Rose tight spiral core → Orchid sculpted column + speckled throat → Dahlia dark plum disc with radial pollen dots → Lotus sage seed pod with concentric ochre seeds).

### Ruby Structure & Primitives

- **Requires & Helpers**: `# frozen_string_literal: true`, `require_relative "../../lib/studio"`, using `Studio::Ease`, `Studio::Color`, `Studio::Geometry`, and `Studio.compose`.
- **Deterministic Seed**: `SEED = 4207` using `::Random.new(SEED)`.
- **Ending `show` Call**: `show animation, on: "#F6F1E7", paper: [360, 360], grain: true`.

### Verification & QA Checkpoints

- **Hero Keyframes** (run BEFORE primary export):
  - `bin/export 34-pressed-flora-morph --at 1.0 --force` (Forget-Me-Not full bloom)
  - `bin/export 34-pressed-flora-morph --at 3.1 --force` (Mid-morph: Forget-Me-Not → Rose)
  - `bin/export 34-pressed-flora-morph --at 5.0 --force` (Complex Pink Rose full bloom)
  - `bin/export 34-pressed-flora-morph --at 9.0 --force` (Golden-Amber Orchid full bloom)
  - `bin/export 34-pressed-flora-morph --at 13.0 --force` (Deep Violet Dahlia full bloom)
  - `bin/export 34-pressed-flora-morph --at 17.0 --force` (Crisp White Lotus full bloom)
- **Primary Export** (run LAST): `bin/export 34-pressed-flora-morph --force`.

## Notes & Iterations

- v1: Implemented 28-slot parametric Bezier petal rig with OKLab pigment transitions, gentle unfurling swirl (`24°` bell curve), delicate midrib ink veins on open petals, and 5 botanical hearts on warm archival cream paper.
- v2: Reshaped the Orchid's 3 back sepals from narrow pointed triangles into broad, softly curved Phalaenopsis ovals (`-90°`, `42°`, `138°`) that tuck and overlap naturally behind the lateral winged petals and coral lip, and bumped petal Bezier sampling to `steps: 6` for smoother organic contours.
