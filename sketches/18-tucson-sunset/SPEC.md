# 18 — Tucson Sunset

- **Slug**: `18-tucson-sunset`
- **Category**: `generative`
- **Created**: 2026-12-07
- **Status**: Active

## Concept
Dry autumn desert sunshine at sunset on the outskirts of Tucson, rendered as a crisp Southwest flat silkscreen poster: a low sun tucked behind a western mountain saddle radiates frameless, solid-color stained-glass wedges across the sky on a seamless 12-second loop while a static ascending line of dark sage-charcoal saguaro cacti stands rooted behind a faceted 2D rock mountain ridge.

## Visual Direction
- **Palette**: Dry Autumn Southwest Silkscreen
  - Stained-glass sky wedges: bleached sun cream (`#FBF0D9`), desert marigold (`#F2B84B`), burnt apricot (`#E88D4F`), dusty coral (`#D95D39`), dry rose (`#C76B6B`), muted turquoise-slate (`#5C7A82`)
  - Distant atmospheric mountain planes: hazy dusty terracotta (`#D68A6E`), sun-washed pale ochre (`#E2A673`), muted dusty rose-rust (`#A86458`)
  - 2D rock mountain planes: sun-baked ochre (`#C97A40`), adobe terracotta (`#B55239`), canyon rust (`#6E2E26`), deep umber (`#442220`)
  - Saguaro silhouettes: dark desert sage-charcoal (`#2A3B2C`)
- **Background**: `#5C7A82` (muted turquoise-slate upper desert sky)
- **Canvas / Paper**: `[480, 270]` (`:widescreen`, 4× = 1920×1080)
- **Texture / Effects**: Clean flat vector finish (`grain: false`) — solid colors touching edge-to-edge with zero gradients, zero lead lines, and razor-sharp screenprint silhouettes.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Self-contained `TucsonSunset` module inside `sketches/18-tucson-sunset/sketch.rb` reusing `lib/studio` (`Studio.sketch(preset: :widescreen, ...)`, `Studio.compose`, `Studio::Ease`, `Studio::Geometry`).
  - Uses `Studio::Geometry.world_path` and `Studio::Geometry.arch`, plus `Asobi.circle`, `Asobi.rect`, and `Asobi.nothing`.
- **Layers / Systems**:
  - **Stained-Glass Silkscreen Sky (`2B`)**: 32 frameless radial wedges (`11.25°` each, 4-wedge repeating color cycle = `45°` symmetry period) subdivided into 4 concentric faceted tiers radiating from a low autumn sun (`[-96, 20]`). Solid color wedges rotate slowly clockwise by one exact symmetry period (`45°`) over 12s while the radial tier boundaries gently breathe outward, keeping the loop seam invisible.
  - **2D Rock Mountain Formation**: Three flat architectural depth planes — a distant Santa Catalina / western saddle range catching the low sun, a bold diagonal hero rock formation climbing from lower-left (`[-245, 106]`) to upper-right summit (`[206, -34]`) with sunlit ochre/terracotta faces and canyon-rust/umber shadow planes, and a deep-umber foreground rocky anchor ledge.
  - **Ridge-Line Saguaros (`3A` Static Silhouettes)**: 13 pre-built flat dark sage-charcoal (`#2A3B2C`) saguaro silhouettes (`h: 18.0..37.5`, `w: 2.4..4.3`) with varied classic arm profiles planted along `ridge_y(x) + (2.0 + 3.5 * (1 - u))` and layered behind the hero mountain so their bases are cleanly occluded while the upper-ridge cacti stand tall above the crest.
- **Motion / Loop duration**: `12.0s` seamless loop (`360` frames at `30` fps):
  - **Static Saguaros**: Completely still and anchored behind the hero ridge with zero sway or overhang.
  - **Stained-Glass Sun Rays**: Continuous `45°` clockwise sweep (exact 4-wedge symmetry period) paired with a 1-cycle outward-traveling radial tier breath and subtle sun-disc pulse.
- **Interactivity / Audio**: None — pure ambient seamless looping sketch.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Muted turquoise-slate sky backdrop (`on: "#5C7A82"`, `grain: false`)
  2. Four concentric tiers of frameless solid-color stained-glass sun wedges + solid bleached-cream sun disc (`render_stained_glass_sky`)
  3. Distant western saddle & Santa Catalina mountain range with sunlit ochre and shadow rust facets (`render_far_mountains`)
  4. Static ascending line of 13 smaller dark sage-charcoal saguaros planted behind the hero ridge (`render_saguaros`)
  5. Hero diagonal rock mountain formation occluding the saguaro bases with sunlit ochre/terracotta ledges and rust/umber shadow planes (`render_hero_mountain`)
  6. Deep-umber foreground desert floor / rocky ridge anchor (`render_foreground_ridge`)
- **Architecture & determinism**: `Studio.sketch(preset: :widescreen, on: TucsonSunset::SKY_SLATE, grain: false, seed: 1801)`, deterministic layout and arm profiles, `Studio.compose` / `.sum(Asobi.nothing)` composition.
- **Frame budget**: `12.0s × 30 fps = 360` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Hero keyframe export at `--at 3` (`t = 0.25`) plus primary `t = 0.0` SVG and standalone HTML.
  - Confirm `[480, 270]` 16:9 widescreen framing, frameless flat stained-glass contrast, crisp rock facets, clear domino-line saguaro silhouettes climbing the ridge, and seamless loop closure at `t = 0` / `t = 1`.

## Export Targets
- [x] Standalone HTML (`bin/export 18-tucson-sunset`)
- [x] Static SVG keyframe (`bin/export 18-tucson-sunset --at 3`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `18-tucson-sunset` from locked Issue #34 thread spec (`1A` widescreen `[480, 270]`, `2B` frameless flat silkscreen stained-glass sun wedges, `3A` pure ambient domino-breeze loop, dark sage-charcoal saguaros, clean flat vector finish).
- v2: Froze the saguaros (removed sway animation), scaled `SAGUARO_PROFILES` down ~33% (`h: 18.0..37.5`), pulled the rightmost placement slightly inward, and moved `render_saguaros` behind `hero_mountain` at `ridge_y(x) + 8.0` so all bases are cleanly grounded behind the rock crest with zero overhang.
- v3: Added lighter hazy atmospheric tones (`FAR_BASE`, `FAR_SUN`, `FAR_SHADOW`) to `far_mountains` for clear tonal separation behind the left-side cacti and hero ridge, and tapered saguaro sink depth from `5.5` (left) to `2.0` (upper-right crest) so the smaller upper-ridge cacti stand clearly above the crest.
