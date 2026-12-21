# 110 — Backlit Kunzite Cluster

- **Slug**: `110-backlit-kunzite-cluster`
- **Created**: 2026-12-21
- **Status**: Active

## Concept
An ultra-minimal stained-glass crystal cluster of frosted lavender-pink kunzite spires rising from a stark dark rock base, illuminated directly from behind by an icy white-pink backlight so its crisp geometric facets and outer edges ignite against a deep night ground. Over an eight-second seamless loop, the backlight softly breathes in and out, sending a calm harmonic swell across facet translucency, glowing rim lines, and sparse drifting dust motes.

## Visual Direction
- **Palette**: Custom *Icy Kunzite & Mist* palette —
  - Backlight core & hot bloom: `#fff5fb` (icy white-pink core), `#ffd6ed` (inner mist halo), `#e87ac0` (outer magenta-rose wash)
  - Stained-glass crystal facets: `#f7b2d9` (translucent lit face), `#e598c5` (mid frosted lavender-pink), `#c76ba4` (inner refraction plane), `#9c4b83` (deep shadow facet), `#5c2552` (occluded base facet)
  - Rim highlights & edge glints: `#ffeaf6` (bright inner rim), `#b8f2ff` (subtle pale cyan outer edge glint)
  - Rock base: `#0c0d16` / `#131524` (stark flat dark-slate silhouette with a razor-thin `#9c4b83` / `#e598c5` rim edge where backlight grazes the ridge)
  - Dust motes: `#ffeaf6` and `#b8f2ff` (low-opacity micro specks)
- **Background**: `#030308` (near-void obsidian indigo)
- **Canvas / Paper**: `[360, 360]` (1:1 square specimen study; generous dark negative space around the towering tilted hero spire and off-frame god-rays)
- **Texture / Effects**: Clean ultra-minimal vector — native `glowing`, `blurred`, `blended(:screen)`, and subtle `grain: 0.045` on `Studio.sketch`; zero internal fracture veins and no whole-canvas `Studio::Effects` medium override.

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `require_relative "../../lib/studio"` (reusing `Studio::Palettes`, `Studio::Ease`, `Studio::Color`, `Studio::Geometry.world_path` / `rotate_points`, and `Studio.compose`).
  - Pure geometric crystal shard data structs (`ShardSpec` holding base anchor, tilt angle, width, shaft height, tip asymmetry, facet split ratio, phase offset, and z-order) rendered via `world_path(points, closed: true)` for crisp flat-shaded polygonal facets and thin `stroke` / `outlined` rim lines.
  - Backlight halo built from concentric soft-blurred discs/ellipses positioned directly behind the central spire's lower-mid core so light visibly spills through the V-shaped gaps between the hero spire and angled sister shards.
  - Stark rock base built as a low angular multi-vertex silhouette polygon (`world_path(..., closed: true)`) spanning beneath the crystal cluster root with minimal top-edge bounce rim segments.
  - Sparse ambient dust motes positioned deterministically around the upper halo cone via `::Random.new(SEED)` and `drift` / periodic phase wrap.
- **Layers / Systems**:
  - **Background**: Deep `:night` canvas + wide atmospheric kunzite haze.
  - **Midground**: Breathing concentric icy white-pink backlight disc directly behind the crystal cluster core + subtle dark silhouette rock bed.
  - **Foreground**: 5–7 stained-glass crystal spires (1 dominant hero spire slightly off-dead-center or dead-center + angled flanking sister shards on both sides) rendered as flat high-contrast translucent facet polygons + crisp glowing edge lines + pale cyan rim glints.
- **Motion / Loop duration**: `8.0s` seamless loop (`240` frames at `30 fps`).
  - Breathing cycle: `phase = Math::sin(Studio::Ease::TAU * t - Math::PI / 2)` mapped to `[0, 1]` (or `0.5 - 0.5 * Math.cos(TAU * t)`? Wait: to place peak glow at `--at 2.0s` i.e. `t = 0.25`, use `0.5 + 0.5 * Math.sin(Studio::Ease::TAU * t)` so `t = 0.0` is neutral mid-glow, `t = 0.25` (`2.0s`) is **peak bloom**, `t = 0.5` (`4.0s`) is neutral, `t = 0.75` (`6.0s`) is softest dim trough, and `t = 1.0` wraps cleanly back to `t = 0.0`!).
  - Core halo radius, halo opacity, backlit facet luminance/opacity, and rim line intensity pulse smoothly with the breathing phase, with slight phase offsets (`0.04–0.12`) from the central spire outward to the angled side shards.
  - 14–18 tiny dust motes gently rise/oscillate on integer-harmonic orbital/sinusoidal paths so every mote closes seamlessly at `t = 1.0`.
- **Interactivity / Audio**: None — pure ambient looping composition and crisp static SVG showcase.

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Solid `:night` (`#070812`) background + wide low-opacity ambient plum/magenta radial glow (`blurred`).
  2. Backlight core directly behind the cluster: 3 nested blurred circles/ellipses (`#e87ac0` outer wash -> `#ffd6ed` inner halo -> `#fff5fb` incandescent core) centered behind the cluster spine (~`y = 18` to `26` near where the shards fan open).
  3. Back-row sister shards (smaller, deeper `#9c4b83` / `#5c2552` translucent facets with crisp `#e598c5` rim edges).
  4. Hero central spire + front-flanking angled shards: 3–4 crisp longitudinal facet planes per spire (shadow flank, mid translucent plane, lit core-facing plane, and angled termination facets) plus ultra-thin glowing inner white-pink ridge strokes and selective `#b8f2ff` pale cyan outer edge glints.
  5. Crisp edge-lit glow halo pass on the outer silhouette contours (subtle `glowing` stroke pass behind or over key edges) so the backlight visually ignites the crystal borders like stained glass.
  6. Stark flat-silhouette angular rock base (`#0c0d16` with subtle `#131524` facet break) anchored firmly across the bottom third, overlapping the shard roots cleanly, topped by razor-thin grazing backlight rim lines only on upward-facing exposed ledges between shards.
  7. Floating sparse dust motes (tiny `#ffeaf6` / `#b8f2ff` circles) drifting calmly inside the backlight zone with harmonic fade and seamless wrap.
- **Architecture & determinism**:
  - `Studio.sketch(width: 360, height: 360, background: Studio::Palettes.bg(:night), grain: true, duration: 8.0, fps: 30) { |stage| ... }`
  - Deterministic RNG (`::Random.new(110_2026)`) for mote placement, sizes, and drift amplitudes.
  - Anchor every shard and rock polygon via `world_path` (never raw un-anchored `Asobi.path`) and combine collections with `Studio.compose(...)` or `.sum(Asobi.nothing)`.
  - Rotate shard local geometry with `Studio::Geometry.rotate_points` and interpolate breathing tints with `Studio::Color.lerp(..., space: :oklab)`.
  - Keep facet geometry strictly minimal — zero internal cracks, veins, striations, or textured noise fills.
- **Frame budget**: `8.0s * 30 fps = 240` frames (well under the `900`-frame Reel cap).
- **Visual QA checkpoints**:
  - Keyframe inspection: `bin/export 110-backlit-kunzite-cluster --at 2.0 --force` (peak glow hero frame), plus `--at 0` and `--at 6.0` (trough dim frame) to verify the backlight genuinely reads as *shining from behind* at both peak and dim states.
  - Framing & safe zones: Cluster fills ~60–68% of canvas height with centered horizontal balance, rock base grounded cleanly below `y = 65..125`, generous `:night` margin around the upper spire tips and outer bloom.
  - Contrast & effects: Facet planes stay razor-crisp like stained glass (not washed out by blur/glow), pale cyan edge glints read as delicate accents rather than competing neon, rock base reads unmistakably as a dark silhouette anchoring the cluster.
  - Loop seam: Verify `t = 0.0` and `t = 1.0` match identically (pure `TAU * t` integer harmonics for glow, facet modulation, and dust motes).

## Export Targets
- [x] Standalone HTML (`bin/export 110-backlit-kunzite-cluster`)
- [x] Static SVG keyframe (`bin/export 110-backlit-kunzite-cluster --at 2.0`)

## Notes & Iterations
- Spec created via `sketch-grill`.
- v1: Built `sketches/110-backlit-kunzite-cluster/sketch.rb` with 7 faceted stained-glass kunzite spires (3 depth tiers), 5-layer breathing icy white-pink backlight core + 4 subtle fanning light shafts behind the cluster, per-facet OKLab backlight tinting, glowing rim lines with pale cyan outer edge glints, screen-blended core halation wrap, stark full-width angular horizon rock silhouette with grazing rim segments, and 16 deterministic harmonic dust motes (`::Random.new(110_2026)`). Passed `bin/rubocop` (`0` offenses), exported `--at 2.0` (peak bloom), `--at 6.0` (calm trough), and primary `.svg`/`.html` (`26.4 KB` SVG, `11` SVG filters, `120` paths, `22` circles, zero NaN/Infinity).
- v2: Applied all dramatic upgrades — obsidian `#030308` void & `#040409` rock base, bruised plum-black shadow facets (`#2b0b29`/`#3f123d`) with anisotropic upward falloff so tips drop into shadow, off-center drifting peeking backlight (`x = 15 ± 12px`) with razor-thin horizontal cyan-white anamorphic flare, asymmetric tilted hero spire (`-8.5°`, ~15% taller), near-black foreground occlusion shard (`:fg_shadow`), hot-pink inner vs. electric-cyan (`#72f2ff`) outer rim separation, 4 blurred foreground bokeh motes, and asymmetric `surge(u)**2.8` loop peaking sharply at `2.0s`.
- v3: Visual QA polish after headless-Chrome PNG inspection — blurred hard-edged `pinpoint` core (`3.0px`) so `0.0s`/`6.0s` read as smooth optical light instead of a flat disc; extended rose-tinted god-rays off-frame (`320–340px`, `blur: 6.2`) to eliminate boxy ends and muddy grey falloff; replaced floating caustic rectangles with vertex-anchored rock crease highlights; dropped `grain` from `true` (`0.12`) to `0.045` for velvety obsidian corners. Passed `bin/rubocop` (`0` offenses) and exported primary `.html` (`8.6 MB`) + `.svg` (`28.9 KB`).
