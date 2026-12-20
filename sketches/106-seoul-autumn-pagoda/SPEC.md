# 106 — Seoul Autumn Pagoda

- **Slug**: `106-seoul-autumn-pagoda`
- **Collections**: Studies, Editorial
- **Created**: 2026-12-19
- **Status**: Active
- **Canvas / Paper**: `[480, 270]` (`:widescreen`, 16:9, `scale: 4` -> `1920×1080`)
- **Type**: Ambient Loop (Urban-Sketcher Ink & Watercolor Wash)
- **Seed**: `10_600`

## Concept

An urban-sketcher fountain-pen and true-to-photo watercolor wash adaptation of an autumn rooftop view toward the National Folk Museum's five-tier celadon-tiled pagoda in Seoul. Cool overcast skies, hazy Bugaksan slopes, and pale stepped apartment towers recede behind the intricately bracketed pagoda and blazing golden ginkgo canopies, anchored in the foreground by a crisp, heavily inked Korean rooftop with a bolted SMC water tank, ladder, galvanized HVAC ducts, and rusted piping — brought subtly to life as a quiet 4.0-second ambient loop.

## Visual Direction

- **Medium**: Urban-sketcher fountain-pen ink (`#1C2328` deep sepia-charcoal ink) over luminous watercolor washes coupled to cream sketchbook paper via `Studio::Effects.paper(stock: :cream, grain: 0.14, discoloration: 0.05, crumple: 0.02)`.
- **Line-Weight Hierarchy (Depth Taper)**:
  - Background hillside (`Bugaksan`): zero harsh contour (soft wash & dry-brush dabs).
  - Mid-far Seoul apartments & hillside buildings: `0.30–0.48` slate-ink (`#55606B`).
  - Hero 5-tier pagoda: `0.50–0.85` crisp architectural pen lines (`#1D252B`), converging curved tile ribs, and directional under-eave cross-hatching.
  - Midground courtyard wall & foliage: `0.45–0.75` warm umber/charcoal nib scribbles (`#4A351E` / `#1D2216`).
  - Foreground rooftop anchor (parapet, bolted tank, ladder, ducts, railing): `0.85–1.35` crisp fountain-pen contours with slight corner overshoots (`0.7–1.4` units) and tight shadow hatching.
- **Empirical Palette (sampled from source photo via `bin/photo-ref`)**:
  - Sky wash: `#D9DCDB` -> `#EAEAE6` -> paper `#F4EFE6`
  - Mountain haze: `#4B5E79` / `#5A6878` / `#657383` with autumn ochre/rust dry-brush `#8D6E4A` / `#7C5D43`
  - Apartments & gallery: `#D5D0CA` / `#BBBFCA` / `#979694`, glass `#4D5E6E` / `#96A2AE`, curved gallery `#EFEFED` / `#C1C8C8`
  - Pagoda celadon roof tiles: `#9AB4C3` (highlight) / `#6C95A2` (mid-lit) / `#315969` (mid-shade) / `#1C343F` (deep shadow)
  - Under-eave shadow & dancheong: `#0C1113` / `#2C292B`, crimson `#7A2420` / `#4E1513`, ochre `#B7924F`, jade `#3F6C62`
  - Golden ginkgos: `#FD9B0E` / `#F48E04` / `#E1A714` / `#CB7410` / `#977103` / `#6C500D`
  - Dark evergreen conifer anchor: `#0A0E07` / `#151B03` / `#31371C`; right olive canopy `#24310B` / `#3C461A`
  - Courtyard stone & foreground rooftop: stone `#C8C5C0` / `#B7B6B0`, SMC water tank `#AEAAA3` / `#9D968C` / `#8D877F`, galvanized duct `#9DB0C0` / `#798E9F` / `#4C5C6A`, parapet `#BABDC0` / `#AFB2B7` / `#776458`, rust `#7D4D33`

## Verified Landmarks (`asobi` coords `x: -240..+240, y: -135..+135`)

Read directly from `ref_grid.png`:
- **Bugaksan ridgeline**: simplified `ref_ridge.json` contour spanning `x = -240, y ≈ -50` climbing behind the pagoda to `y ≈ -103` around `x = 122..164` and dipping to `y ≈ -95` at `x = 240`.
- **Left stepped apartment fabric**: `x = -240..-28`, skyline tops stepping from `y = -68` down to `y = -48`, dense mid-rise block faces from `y = -42` down to `y = +24`; tall dark glass tower at `x ≈ -186..-156, y ≈ -22..+20`.
- **Right hillside & curved gallery**: hillside buildings `x = +60..+240, y = -72..+24`; distinctive curved white modern gallery `x = +78..+164, y = -42..-22`; white steeple at `x ≈ +193, y = -40..-16`; far-right dark olive tree mass `x = +198..+240, y = -44..+86`.
- **Hero 5-tier Pagoda (`cx ≈ +31`)**:
  - Finial (*sangnyun*) tip: `(31, -125)` to base `(31, -99)` with hairline guy wires down to Tier 5 corners.
  - **Tier 5 (top)**: roof eaves `y = -98..-81`, span `x = -2..+65` (`w ≈ 67`).
  - **Tier 4**: roof eaves `y = -79..-63`, span `x = -9..+73` (`w ≈ 82`).
  - **Tier 3 (main gabled roof)**: roof eaves `y = -58..-21`, span `x = -55..+114` (`w ≈ 169`), prominent front-right crimson triangular gable (*paljakjibung*) peaking near `(62, -52)` and base `x = +46..+82, y = -36`.
  - **Tier 2**: roof eaves `y = -11..+16`, span `x = -76..+136` (`w ≈ 212`), red-and-white wall bays `y = -4..+6` above.
  - **Tier 1 (base)**: roof eaves `y = +25..+48`, span `x = -90..+145` (`w ≈ 235`), lower crimson latticework windows visible around `x = +84..+120, y = +66..+88`.
- **Midground Wall, Conifer Anchor & Golden Ginkgos**:
  - Courtyard white stone wall/balustrade peeking behind left trees `x = -88..-52, y = +12..+50` and `x = -157..-66, y = +44..+74`; museum wing behind right roof `x = +106..+136, y = +12..+34`.
  - Dark evergreen conifer anchor: `x = +6..+66, y = +54..+112` (critical dark value anchor behind bright golden ginkgos).
  - Left ginkgo mass: `x = -216..-88, y = +10..+88`.
  - Center-left & center ginkgo crowns: `x = -56..+22, y = +32..+106` and `x = +22..+84, y = +18..+82`.
  - Towering right golden ginkgo: `x = +120..+214, y = +22..+135`.
- **Foreground Rooftop Anchor (edge-to-edge bottom)**:
  - Left-edge metal signboard/panel frame: `x = -240..-218, y = +66..+132`.
  - Curved galvanized HVAC ducts & mushroom vent cap: `x = -218..-120, y = +60..+116`.
  - Bolted SMC modular fiberglass water tank (`2×2` front + side panels): `x = -116..-50, y = +63..+127` with vertical steel access ladder (`x = -92..-78`) and twin curved top hoops rising to `y = +38`.
  - Concrete parapet, horizontal rusted pipe, blue tarp peek, and rooftop edge: `y = +112..+135` across `x = -240..+102`.
  - Bottom-right white slatted railing & dark tree/streetlamp frame: `x = +112..+240, y = +118..+135`.

## Build Plan & Verification

- **6-Layer Back-to-Front Painter's Stack**:
  1. Sky wash (cool overcast bands over paper grain)
  2. Bugaksan forested hillside (`ref_ridge.json` contour + muted slate/autumn dry-brush dabs)
  3. Mid-far Seoul skyline (left stepped apartments + right hillside, curved white gallery, steeple, right olive canopy)
  4. Hero 5-tier pagoda (parametric tier renderer: under-eave shadow + *gongpo/dancheong* ticks, red pillars & white plaster bays, sweeping concave celadon roofs with converging tile ribs, upturned *chuma* ridges, Tier 3 crimson gable, iron finial + guy wires)
  5. Midground courtyard wall, dark conifer anchor & layered golden ginkgo canopies (multi-tone washes + expressive pen-scribble foliage tufts + dark branch forks)
  6. Foreground rooftop anchor (parapet, bolted SMC water tank + ladder + hoops, galvanized ducts, rusted pipe, vent cap, right railing, crisp corner-overshoot ink contours & shadow cross-hatching)
- **Subtly Alive `4.0s` (`120` frames @ `30 fps`) Ambient Loop** (all static architecture pre-built once outside `animate`):
  - Outer golden ginkgo foliage clusters gently breathing/swaying (`±0.9–1.4` units on phase-offset `Math.sin(theta + phase)`).
  - 14 tiny hand-inked fan-shaped ginkgo leaves drifting down-left on seamless modulo-wrapped looping arcs (`(t + offset) % 1.0`).
  - Faint low-opacity (`0.05–0.14`) watercolor exhaust wisp curling upward from the foreground-left galvanized duct cap.
  - Barely perceptible mist-wash breath over Bugaksan + 3 tiny ink-fleck birds gliding once across the upper-left sky (`Studio::Ease.window`).

## Export Targets

- [x] `exports/106-seoul-autumn-pagoda/106-seoul-autumn-pagoda.html` (standalone 4.0s looping player)
- [x] `exports/106-seoul-autumn-pagoda/106-seoul-autumn-pagoda_at_0.00s.svg`
- [x] `exports/106-seoul-autumn-pagoda/106-seoul-autumn-pagoda_at_2.00s.svg`

## Notes & Iterations

- Initial spec grounded in `bin/photo-ref` measurement kit (`ref_grid.png`, `ref_values.png`, `ref_edges.png`, `ref_palette.json`, `ref_ridge.json`).
- v1: Built via reusable 5-phase `photo-to-sketch` workflow (`bin/photo-ref` + onion-skin massing gate + 2 visual QA refinements). Tuned `Studio::Effects.paper` to subtle `grain: 0.14, discoloration: 0.05, crumple: 0.02`, lifted palette brightness for multiply blend, moved the dark evergreen conifer anchor in front of Tier 1 wall, smoothed ginkgo foliage tufts, added midground/rooftop backing planes and corrugated shed roof, and tuned `LOOP_SECONDS = 4.0` (`120` frames) for a responsive `~36 MB` standalone `.html` export (`261 KB` SVG, `0.64s` export, 0 RuboCop offenses).
