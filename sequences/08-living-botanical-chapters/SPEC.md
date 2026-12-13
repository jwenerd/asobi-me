# 08 — Living Botanical Chapters

- **Slug**: `08-living-botanical-chapters`
- **Collections**: Botanical
- **Preset**: `:reel` (`[270, 480]` → `1080×1920`, `30` fps)
- **Canvas / Paper**: `[270, 480]`
- **FPS**: `30`
- **Duration**: `22.0s` (`660` frames, `loop: true`)
- **Poster**: `{ scene: :golden_wind, t: 0.45 }`
- **Created**: 2026-12-11
- **Status**: Active

## Concept

A vibrant, silent Ligne Claire botanical sequence tracing one symmetrical curved glass conservatory across four atmospheric chapters—Morning Mist, Sunbreak, Golden Wind, and Starlit Dew—in a seamless 22-second loop. Framed by three nested iron-and-glass arch planes for crisp 2D scale and depth, hanging vine canopies, flanking ferns, and a floating water-lily mirror basin evolve continuously as electric energy rings transform from slow breathing halos into solar impact arcs, tilted wind-sheared ellipses drifting left-to-right, and neon bioluminescent water ripples.

## Stage & Visual Direction

- **Sequence Archetype**: `shared-world` — A single persistent sanctuary helper (`LivingBotanicalChapters::ConservatoryWorld`, placed outside `scenes/`) anchors the symmetrical 3-plane conservatory arches, hanging vine canopy, flanking ferns/fiddleheads, and bottom water-lily mirror basin across all four chapters and stateful transitions.
- **Stage & Safe Zones**: `preset: :reel` (`[270, 480]` × `scale: 4` → `1080×1920`), `grain: 0.025`, `seed: 4207`, `loop: true`, non-interactive and silent. Keeps the water-lily basin, hero blossoms, and primary midground arch ribs within Instagram Reel safe zones (`x` in `[-105, 105]`, `y` in `[-180, 150]`, reserving top `60px`, bottom `90px`, and right `30px` for platform chrome; the foreground framing arch and corner fronds intentionally bleed to the outer canvas edges).
- **2D Dimensionality & Silhouettes**: Flat **Ligne Claire + Energy Rings** (`.colored(fill).stroke(ink_hex, width:)`) with **Scale & Depth Layering** across three nested symmetrical cathedral glass arches:
  - **Background Vault (Atmospheric Plane)**: Hairline strokes (`0.8px`), receding pale-tinted glass panes forming a crisp geometric sky mosaic.
  - **Midground Sanctuary (Hero Plane)**: Medium colored-ink strokes (`1.4px`) framing the hanging vine curtains, flanking ferns/fiddleheads, and floating water-lily mirror basin (`y` centered around `+126`), with crisp flat offset shadow cutouts behind major petals and arch ribs and basin-bounded stylized reflection bands inside the pool ellipse.
  - **Foreground Arch (Framing Plane)**: Heavy colored-ink iron ribs (`2.4px`) hugging the outer canvas perimeter with dark foreground corner fronds overlapping the frame.
  - **Double-Keyed Accents**: Structural outlines always use saturated dark colored ink (never pure `#000000`), reserving high-voltage neon strokes exclusively for expanding energy rings, wind-sheared ellipses, light glints, and dew ripples so living motion separates cleanly from architecture.
- **Color Script & Palettes** (Electric Botanical Print — all 6-digit hex for OKLab blending):
  - `:morning_mist`: `#background` `#1B4954` · ink `#102B33` · glass panes `#25616E` · vines/ferns `#2ECC9B` / `#4CE0B3` · closed lily buds `#7C5CBF` · mist ribbons `#5CC8D7` · energy rings `#A8FFD6` · flat shadow `#143640`
  - `:sunbreak`: `#background` `#F5C77E` · ink `#233B6E` · lit glass panes `#FFE8A3` / shaded panes `#D9A45B` · vines/ferns `#18A558` / `#2ECC71` · unfurling coral lilies `#FF6B6B` (centers `#FFF066`) · diagonal beams & solar rings `#FFF066` · flat shadow `#C78A40`
  - `:golden_wind`: `#background` `#F27D42` · ink `#3B1C4A` · glass panes `#FF9E5E` · teal vines/ferns `#0F7173` / `#1E9B94` · magenta lilies `#E83F6F` · drifting seeds `#FFBE0B` · wind-sheared ellipses `#4CC9F0` · flat shadow `#B84A27`
  - `:starlit_dew`: `#background` `#141842` · ink `#090B24` · glass panes `#1E245E` · nocturnal foliage silhouettes `#2D2A5E` / `#3E3578` · water basin `#0D1133` · spore halos & mirror-pool ripples `#38F9D7` (neon cyan) and `#C77DFF` (electric violet) · flat shadow `#0C0F2E`
- **Typography**: None (pure wordless).

## Scenes & Transitions

### Timeline Summary

| # | Segment | Class / Bridge | Duration | Loops | Frames (30 fps) | Background Hex |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Scene `:morning_mist` | `LivingBotanicalChapters::MorningMistScene` | `4.0s` | `1` | `120` | `#1B4954` |
| 2 | Transition | `LivingBotanicalChapters::BreathBridge` | `1.5s` | `-` | `45` | OKLab `#1B4954` → `#F5C77E` |
| 3 | Scene `:sunbreak` | `LivingBotanicalChapters::SunbreakScene` | `4.0s` | `1` | `120` | `#F5C77E` |
| 4 | Transition | `LivingBotanicalChapters::BreathBridge` | `1.5s` | `-` | `45` | OKLab `#F5C77E` → `#F27D42` |
| 5 | Scene `:golden_wind` | `LivingBotanicalChapters::GoldenWindScene` | `4.0s` | `1` | `120` | `#F27D42` |
| 6 | Transition | `LivingBotanicalChapters::BreathBridge` | `1.5s` | `-` | `45` | OKLab `#F27D42` → `#141842` |
| 7 | Scene `:starlit_dew` | `LivingBotanicalChapters::StarlitDewScene` | `4.0s` | `1` | `120` | `#141842` |
| 8 | Closing Transition | `LivingBotanicalChapters::BreathBridge` | `1.5s` | `-` | `45` | OKLab `#141842` → `#1B4954` |

### Scene Details

#### 1. `:morning_mist` (`LivingBotanicalChapters::MorningMistScene`)
- **Timing**: `4.0s`, `loops: 1` (`120` frames), looping ambient (periodic `t` in `[0.0, 1.0)`).
- **Background**: `"#1B4954"`
- **Composition & Motion**: Background Vault glass mosaic (`#25616E`) with hairline `#102B33` mullions, slow horizontal mist ribbons (`#5CC8D7`) drifting between arches, hanging vines at gentle vertical rest, tightly coiled fern fiddleheads, calm mirror basin with closed `#7C5CBF` buds pulsing on `sin(2πt)`, soft `#A8FFD6` breathing halo rings expanding from buds and vine tips, and a luminous dew bead swelling on the upper-right foreground arch rib near `t = 0.85`.
- **Contract Tier**: Tier 1 (`render(t)`) + shared `world_state(t)` descriptor for `BreathBridge`.

#### Transition `:morning_mist` → `:sunbreak`
- **Type & Options**: Custom `LivingBotanicalChapters::BreathBridge` (`duration: 1.5s`, `45` frames, `ease: :in_out_cubic`, `zoom_peak: 1.05`).
- **Continuity Behavior**: OKLab palette interpolation with a swell-and-settle 3-plane parallax breath (peaking at `u = 0.5` and returning seamlessly to `1.00x` at `u = 1.0`). Mist lifts, diagonal `#FFF066` light shafts enter, fiddleheads uncoil, and lily buds part.

#### 2. `:sunbreak` (`LivingBotanicalChapters::SunbreakScene`)
- **Timing**: `4.0s`, `loops: 1` (`120` frames), looping ambient (periodic `t` in `[0.0, 1.0)`).
- **Background**: `"#F5C77E"`
- **Composition & Motion**: Geometric vault panes brightening cleanly from `#D9A45B` to `#FFE8A3` as two diagonal volumetric `#FFF066` shafts sweep upper-left to lower-right carrying pollen motes; specular iron glint along midground arch; emerald ferns unfurling in staggered `Studio::Ease.periodic_pulse` waves; open `#FF6B6B` coral lilies over basin-bounded shimmer reflections; tight `#FFF066` solar impact arcs pulsing where beams cross ferns and blossoms.
- **Contract Tier**: Tier 1 (`render(t)`) + shared `world_state(t)` descriptor for `BreathBridge`.

#### Transition `:sunbreak` → `:golden_wind`
- **Type & Options**: Custom `LivingBotanicalChapters::BreathBridge` (`duration: 1.5s`, `45` frames, `ease: :in_out_cubic`, `zoom_peak: 1.04`).
- **Continuity Behavior**: OKLab transition from apricot/cobalt (`#F5C77E` / `#233B6E`) to tangerine/plum (`#F27D42` / `#3B1C4A`), diagonal beams flattening into horizontal breeze streams, wind amplitude ramping to `1.0`, and solar rings giving way to wind-sheared cyan ellipses.

#### 3. `:golden_wind` (`LivingBotanicalChapters::GoldenWindScene`)
- **Timing**: `4.0s`, `loops: 1` (`120` frames), looping ambient (periodic `t` in `[0.0, 1.0)`).
- **Background**: `"#F27D42"`
- **Composition & Motion**: Background Vault panes (`#FF9E5E`) with sweeping dusk light bands; teal hanging vines and ferns driven by a traveling horizontal delay wave (`sin(2πt - x * 0.025)`) plus a leaf harmonic; rocking `#E83F6F` magenta water lilies; signature tilted wind-sheared `#4CC9F0` ellipses trailing vine tips, blossoms, and detached `#FFBE0B` golden seeds drifting left-to-right between midground and foreground arches.
- **Contract Tier**: Tier 1 (`render(t)`) + shared `world_state(t)` descriptor for `BreathBridge`.

#### Transition `:golden_wind` → `:starlit_dew`
- **Type & Options**: Custom `LivingBotanicalChapters::BreathBridge` (`duration: 1.5s`, `45` frames, `ease: :in_out_cubic`, `zoom_peak: 0.99`).
- **Continuity Behavior**: OKLab deepens into midnight ultramarine/indigo (`#141842` / `#090B24`), wind decays to stillness, golden seeds decelerate and give way to rising bioluminescent cyan/violet spores, and the 3 arch planes settle back into serene nocturnal framing.

#### 4. `:starlit_dew` (`LivingBotanicalChapters::StarlitDewScene`)
- **Timing**: `4.0s`, `loops: 1` (`120` frames), looping ambient (periodic `t` in `[0.0, 1.0)`).
- **Background**: `"#141842"`
- **Composition & Motion**: Geometric 4-point stars twinkling behind vault panes on staggered harmonics; still nocturnal `#2D2A5E` / `#3E3578` vines and ferns; dark `#0D1133` mirror basin with basin-bounded inverted reflections; upper-vault bioluminescent spores with tiny `#38F9D7` / `#C77DFF` vertical halo rings; single luminous dewdrop detaching from the upper arch apex at `t = 0.20`, impacting the mirror pool at `t = 0.42`, and radiating flattened perspective neon ripples across the water.
- **Contract Tier**: Tier 1 (`render(t)`) + shared `world_state(t)` descriptor for `BreathBridge`.

#### Closing Transition `:starlit_dew` → `:morning_mist`
- **Type & Options**: Custom `LivingBotanicalChapters::BreathBridge` (`duration: 1.5s`, `45` frames, `ease: :in_out_cubic`, `zoom_peak: 1.02`).
- **Continuity Behavior**: OKLab lifts from midnight ultramarine (`#141842`) back to morning teal-slate (`#1B4954`). Spores dim, pool ripples soften into rising `#5CC8D7` horizontal mist ribbons, ferns curl back into fiddleheads, and water lilies fold shut—landing seamlessly 1 frame before `:morning_mist` `t = 0.0`.

## Export Targets

- [x] Chunked HTML timeline preview (`bin/preview-sequence 08-living-botanical-chapters --no-open`)
- [x] Gallery player & poster SVG (`bin/export 08-living-botanical-chapters` → `player.html`, `preview.svg`)
- [ ] Deterministic MP4 render (`bin/render-sequence 08-living-botanical-chapters`)

## Build Plan & Verification

### File & Module Architecture

- **Module Namespace**: `LivingBotanicalChapters`
- **Entrypoint**: `sequences/08-living-botanical-chapters/sequence.rb`
- **Shared World Helper**: `sequences/08-living-botanical-chapters/conservatory_world.rb` (outside `scenes/`)
- **Scenes**:
  - `sequences/08-living-botanical-chapters/scenes/morning_mist_scene.rb`
  - `sequences/08-living-botanical-chapters/scenes/sunbreak_scene.rb`
  - `sequences/08-living-botanical-chapters/scenes/golden_wind_scene.rb`
  - `sequences/08-living-botanical-chapters/scenes/starlit_dew_scene.rb`
- **Custom Transition**: `sequences/08-living-botanical-chapters/transitions/breath_bridge.rb`

### Verification & QA Checkpoints

- **Lint**: `bin/rubocop sequences/08-living-botanical-chapters/`
- **Export**: `bundle exec bin/export 08-living-botanical-chapters`

## Notes & Iterations

- v1 (2026-12-11): Initial build of `08-living-botanical-chapters` (22.0s / 660 frames, `:reel`, 4 chapters + 4 stateful OKLab `BreathBridge` transitions with swell-and-settle `1.00x` resting parallax scale and basin-bounded stylized mirror reflections).
