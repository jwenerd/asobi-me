# Canvas Effects Ideas Backlog (`Studio::Effects`)

- **Status**: Proposed (Living)
- **Scope**: Core Library (`Studio::Effects`)
- **Unlocks**: Reusable tactile, optical, printmaking, and lo-fi surface presets across all `sketches/` and `sequences/` via `canvas_effect:`
- **Already Shipped**: `Paper` (`39`, `43`–`45`), `Crt` (`40`, `46`–`48`, `54`), `Canvas` (`41`, `49`–`51`), `Risograph` (`42`, `52`–`53`), `Lenticular` (`55`–`58`), `CrossStitch` (`59`–`62`), `Watercolor` (`63`–`66`)

## Goal & Motivation

A living backlog of creative canvas, optical, printmaking, material, and lo-fi signal post-process effects designed for the `Studio::Effects` hybrid SVG `<filter>` + substrate/overlay pipeline in `asobi-me`. Each entry becomes a reusable `Studio::Effects::<Name>` module (`canvas_effect:`) rather than a one-off sketch, unlocking new physical textures and kinetic lighting across standalone sketches and multi-scene `Studio::Sequence` pieces.

## Guardrails & Compatibility

- Subclass `Studio::Effects::Base` and return a `Studio::Effects::LayerSet` (`defs_svg`, `substrate_svg`, `artwork_attrs`, `artwork_wrap`, `overlay_svg`) consumed by `Studio::Effects::SvgCompositor`.
- Use explicit `filterUnits="userSpaceOnUse"` and `color-interpolation-filters="sRGB"` aligned to the centered viewBox, preserving existing `<defs>` and wrapping overlays with `pointer-events="none"`.
- Implement deterministic `static?` and `cache_key` contracts so static effects render once per segment while time-aware `(t:, frame:)` effects step per frame in `Studio::LoopRenderer` and `Studio::Sequence::FrameRenderer`.
- Compatible with `bin/live`, `bin/export`, `bin/build-site`, `bin/rubocop`, and pure-Ruby CI; verify new effect families with `test/effects_test.rb` and a `rake effects:verify_<name>` 1080×1080 PNG sweep in Headless Chrome.

---

## Optical, Glass & Light

### Fluted / Reeded Glass

Vertical (or geometric) ribbed glass refraction over the entire canvas, paired with subtle frost blur and crisp specular highlights along each ridge.

- **Why it shines in motion:** Simple shapes drifting behind the glass slice, stretch, and shimmer organically across the flutes.

### Watercolor / Wet-on-Wet Wash *(Shipped — `lib/studio/effects/watercolor.rb`, sketches `63`–`66`)*

Pigment pooling (slightly darker edges where paint settles), soft feathered blooms, and subtle granulation in the middle of flat fills.

- **Why it shines in motion:** Turns clean, geometric vector shapes into loose, hand-painted studies.

### Overhead Projector / Acetate Cel

Colored transparent acetate sheets resting on a warm, slightly uneven lamp-lit glass stage, casting a soft offset shadow onto the surface below with faint corner falloff and tiny dust motes.

- **Why it shines in motion:** Moving layers feel physically suspended above the lit glass bed.

### Stained / Hammered Glass

Backlit luminous glow with gentle irregular refraction ripples and subtle metallic/lead-like edge contrast.

- **Why it shines in motion:** Works especially well for bold, segmented botanical or geometric compositions.

### Frosted / Condensing Window

Soft frosted-glass blur paired with subtle specular condensation streaks and tiny refracting droplets across the pane.

- **Why it shines in motion:** Bright colors and silhouettes bloom softly behind the frost and sharpen slightly where they pass behind droplets.

### Lenticular / Prismatic Sheet *(Shipped — `lib/studio/effects/lenticular.rb`, sketches `55`–`58`)*

Fine repeating optical ribs that introduce a subtle horizontal parallax slice and delicate rainbow-edge dispersion along high-contrast borders.

- **Why it shines in motion:** Slow-moving geometric forms shimmer with a tactile, collectible-card optical shift.

### Camera Obscura / Pinhole Lens

Soft peripheral blur, gentle radial exposure falloff, and muted warm-shadow tonal compression around the edges of the frame.

- **Why it shines in motion:** Draws focus naturally to the center of the canvas while giving motion a dreamy, early-photography stillness.

---

## Printmaking & Analog Darkroom

### Cyanotype / Sun Print

Deep Prussian-blue chemical wash with brushed, slightly uneven emulsion borders and bright cream/white exposed artwork.

- **Why it shines in motion:** Tailor-made for botanicals, silhouettes, and crisp line drawings.

### Blueprint / Architectural Diazo

Crisp engineering blue ground with faint technical drafting grid lines, slight chemical streak aging, and stark white/pale-cyan linework coupling.

- **Why it shines in motion:** Makes mechanical, orbital, or geometric sketches feel like living technical schematics.

### Letterpress / Debossed Woodblock

Uses directional lighting on the artwork's own silhouette to press the ink physically down into thick cotton stock (subtle inner top shadow + bottom highlight), paired with slightly starved, mottled ink coverage.

- **Why it shines in motion:** Gives stark graphic motion a heavy, physical relief feel.

### Super 8 / 16mm Film Gate

Rounded projector-gate frame, warm halation around bright colors, tiny per-frame "gate weave" (micro-jitter), and occasional 1-frame organic dust specks or hairline scratches.

- **Why it shines in motion:** Uses the time-aware `(t:, frame:)` contract to bring genuine analog projector life to looping sketches.

### Halftone Newsprint

Angled dot-screen patterns modulating midtones on cheap, slightly yellowed pulp stock, with heavy ink spread that softens crisp vector corners.

- **Why it shines in motion:** Moving gradients and overlapping shapes create lively moiré and tonal shifts.

### Metallic Foil Stamp

Dark, toothy matte cardstock paired with a sweeping anisotropic specular sheen over the artwork, mimicking hot-stamped gold, copper, or holographic foil.

- **Why it shines in motion:** A slow time-driven light sweep across the foil makes flat shapes catch glint as they move.

---

## Tactile Surfaces, Craft & Natural Materials

### Chalkboard / Dusty Slate

Matte charcoal or deep forest-green slate with faint ghosted smudge clouds from "previous erasures" underneath, while the artwork gets a dry, dusty chalk-tooth erosion along its edges.

- **Why it shines in motion:** Gives hand-drawn or playful sketches a warm, tactile classroom/café-board character.

### Glazed Ceramic / Craquelure

A glossy top sheen across the canvas with a delicate web of hairline kiln cracks running over both the background and the painted motifs, like a hand-painted tile.

- **Why it shines in motion:** Moving motifs pass smoothly beneath the fixed glaze sheen and crackle network.

### Folded Poster / Map Creases

Crisp, geometric grid fold lines (quarters, eighths, or diagonal origami creases) with sharp directional lighting and slight ink-wear whitening right along the fold seams.

- **Why it shines in motion:** Unlike organic crumpled paper, clean architectural folds give graphic posters a structured, unfolded-print feel.

### Woodgrain / Pyrography

Warm timber substrate with flowing organic wood rings and fiber relief, where dark artwork lines appear slightly scorched and recessed into the grain.

- **Why it shines in motion:** Pairs naturally with folk-art, botanical, and bold black-line illustrations.

### Sandblasted Concrete / Mural Wall

Pitted, porous mineral plaster or concrete surface with subtle weathered paint flaking and ambient crevice shadows.

- **Why it shines in motion:** Makes bold flat-color animations feel like living street murals painted onto brick or stucco.

### Brushed Metal / Anodized Plate

Fine directional horizontal brushed-aluminum grain with a broad, soft metallic glare band and etched/anodized artwork coupling.

- **Why it shines in motion:** Ideal for sleek, minimal, or clockwork/orbital sketches.

### Cross-Stitch / Woven Aida Cloth *(Shipped — `lib/studio/effects/cross_stitch.rb`, sketches `59`–`62`)*

Coarse grid-woven embroidery cloth with subtle thread dimples and a quantized, stitched-edge relief over the artwork.

- **Why it shines in motion:** Turns simple geometric or kawaii characters into charming animated needlework.

---

## Lo-Fi Electronic & Signal

### VHS / Magnetic Tape

Horizontal chroma smear (color bleeding slightly sideways while luminance stays sharper), occasional rolling tracking-band shear, and a strip of noisy head-switching static along the bottom edge.

- **Why it shines in motion:** Time-varying tracking bands and chroma drift add raw, nostalgic video texture.

### Thermal Receipt / Xerox

Harsh high-contrast toner crunch, faint vertical roller streaks, and subtle fade/burn bands.

- **Why it shines in motion:** Ideal for stark black-and-white drawings, typography, or intentionally abrasive sketches.

### E-Ink / Matte Stipple

Low-bit quantized tones on a warm, matte e-paper ground with crisp stipple/dither texture — optionally with a brief, subtle "ghosting" or inverted refresh beat once per loop.

- **Why it shines in motion:** Creates a distinctive, restrained kinetic feel that contrasts sharply with smooth 30fps vector motion.

### Dot-Matrix LCD (Handheld)

Olive-green or silver-grey reflective LCD backing with a fine pixel-grid overlay and a tiny offset drop-shadow cast by the dark LCD segments onto the reflective layer behind them.

- **Why it shines in motion:** That subtle physical gap shadow between the pixels and the backing gives flat shapes unmistakable retro-hardware depth.

### Radar / Sonar Scope

Dark circular phosphor grid with concentric range rings, subtle radial glow, and a rotating sweep beam driven by `t`.

- **Why it shines in motion:** Naturally integrates with looping animations as the sweep beam illuminates shapes as it passes over them.
