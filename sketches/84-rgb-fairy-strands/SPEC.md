# 84 — RGB Fairy Strands

- **Slug**: `84-rgb-fairy-strands`
- **Collections**: Holiday, Motion
- **Created**: 2026-12-16
- **Status**: Active
- **Canvas / Paper**: `[270, 480]`

## Concept
Five slender vertical strands of pinprick red, green, and blue fairy lights hang completely still from top to bottom across a deep midnight Reel canvas, stepping unhurriedly through four classic holiday controller patterns. Each tiny LED dot shines with a crisp, realistic optical pinpoint and restrained feathered bloom—never oversized or cartoonish—as light cascades up and down the columns, snaps cleanly between RGB channels, shimmers in diagonal firefly waves, and bursts outward from the center strand before resetting seamlessly into the night.

## Visual Direction
- **Palette**:
  - Red LED: core `#ff3b4e`, hot pinpoint `#ffe0e3`, optical bloom `#ff1e38`
  - Green LED: core `#24e07a`, hot pinpoint `#e0ffef`, optical bloom `#00c95e`
  - Blue LED: core `#2e9aff`, hot pinpoint `#e0f2ff`, optical bloom `#147bff`
  - Unlit LED bead: `#171f33` (dim dark glass dot at `0.42` opacity when switched off)
  - Hanging wire: `#1c2640` (thin `0.85`px dark cord at `0.6` opacity)
- **Background**: `#060913` (deep midnight navy-black for high pinpoint contrast)
- **Canvas / Paper**: `[270, 480]` (9:16 vertical Reel; 5 full-height strands span `y = -246` to `+246` at `x = -92, -46, 0, +46, +92`, keeping the symmetrical focal composition and hero burst centered inside Instagram Reel safe zones: top 15% / `y >= -168`, bottom 22% / `y <= +134`, and clear of the lower-right action rail)
- **Texture / Effects**: `none (clean vector)` for `canvas_effect:`; restrained, realistic optical bloom (tight `3.5`–`5.5`px low-opacity feathered aura via 3 per-channel `blurred` layers with `0.08`–`0.15` max opacity—avoiding thick, sharp-edged, or cartoonish halo rings) paired with `grain: true` on `show` to prevent dark-background banding

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - `Asobi.circle` for tiny `1.7`px LED dot cores, `0.7`px white-hot center pinpoints, `1.4`px unlit dark glass beads, and tight `3.5`–`5.5`px feathered bloom layers scaled gently by each dot's instantaneous brightness `b ∈ [0.0, 1.0]`
  - `Studio::Geometry.world_path` for the 5 gently draped, completely still vertical cords (`±3.0`px low-frequency horizontal curve so the columns feel naturally hung rather than rigid)
  - Custom lightweight Ruby value classes (`LightDot` and `Strand` with `def to_art`) storing strand index (`0..4`), dot index (`0..15`, **16 dots per strand / 80 dots total**), world `(x, y)` coordinates along the draped wire, assigned RGB channel (`:red`, `:green`, `:blue` cycling with a `+1` channel offset per strand), and deterministic flicker/twinkle phases
  - `Asobi.nothing.animate(every: 20.0)` driven by `Studio::Ease` (`window`, `periodic_pulse`, `attack_decay`, `stepped_state`, `remap`, `clamp`)
- **Layers / Systems**:
  - **Static draped wire lattice**: 5 slender vertical cords evenly spaced at `46`px column pitch across the `270`px width, hanging completely still
  - **Static unlit bead base**: All 80 dim dark beads remain subtly visible when turned off so the 5-strand silhouette holds together during blackouts and jumps
  - **Shining RGB pinpoint layer**: Per-dot brightness `b ∈ [0.0, 1.0]` modulates grouped per-channel feathered optical bloom, core opacity, and specular pinpoint glint (`b > 0.6`); dots extinguish cleanly to `b = 0.0` during pattern gaps and dark beats
- **Motion / Loop duration**: `20.0s` unhurried seamless loop (`600` frames at 30 fps), divided into **4 distinct `5.0s` (`150`-frame) controller patterns** separated by crisp `0.24s`–`0.25s` dark breathing beats via `Studio::Ease.window`:
  1. **Pattern 1 — Waterfall Cascade (`0.0s – 5.0s`)**: Alternating up-and-down column chase. Lit packets glide downward on strands `1, 3, 5` while rising upward on strands `2, 4`, firing with an `attack_decay` sparkle and trailing a smooth 3-dot fading tail.
  2. **Pattern 2 — RGB Channel Jump (`5.0s – 10.0s`)**: Deliberate mechanical 3-channel holiday controller hopping using `Studio::Ease.stepped_state`. Strands snap cleanly between Red-only → Green-only → Blue-only → All-Off blackout → Red+Green → Green+Blue → Red+Blue → Full RGB hold, with faint per-dot micro-flicker while lit.
  3. **Pattern 3 — Diagonal Shimmer & Twinkle (`10.0s – 15.0s`)**: A slow diagonal luminous wave sweeps across all 5 strands (`x + 0.45 * y` phase) while individual dots independently twinkle and wink completely off via deterministic `periodic_pulse` waves.
  4. **Pattern 4 — Center-Out Burst & Curtain Drop (`15.0s – 20.0s`)**: Symmetrical finale. Light ignites on the center strand (`strand 3`) and expands outward (`3 → 2 & 4 → 1 & 5`) in two unhurried chevron pulses, peaks in a full-canvas twinkling shimmer at `17.5s` (hero moment), then zips off top-to-bottom into a crisp `0.25s` blackout that wraps cleanly into Pattern 1 at `t = 0.0s`.
- **Interactivity / Audio**: None (silent, non-interactive looping Reel)

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Deep midnight solid background (`on: "#060913"`, `grain: true`)
  2. 5 slender gently draped, completely still vertical wires (`#1c2640`, `0.85`px stroke, `0.6` opacity)
  3. 80 unlit LED bead bases (`#171f33`, radius `1.4`px, `0.42` opacity)
  4. Grouped per-channel tight optical bloom layers (`#ff1e38` / `#00c95e` / `#147bff`, radius `3.5`–`5.5`px scaled by `b`, low opacity `0.08 * b`–`0.15 * b`, feathered with `.blurred(2.2)`—no hard halo rings)
  5. Crisp lit RGB LED dot cores (`#ff3b4e` / `#24e07a` / `#2e9aff`, radius `1.7`px, opacity `b`)
  6. White-hot specular center pinpoints (`#ffe0e3` / `#e0ffef` / `#e0f2ff`, radius `0.7`px, visible when `b > 0.6`)
- **Architecture & determinism**:
  - Require `../../lib/studio` and use `Studio::Ease` (`window`, `periodic_pulse`, `attack_decay`, `stepped_state`, `remap`, `clamp`) and `Studio::Geometry.world_path`
  - Seed all per-dot flicker phases and subtle wire-drape offsets from `::Random.new(1225)` (never top-level `rand`/`srand`)
  - Combine strand and dot collections with `Studio.compose` (never bare `.sum`)
  - End `sketch.rb` with `show animation, on: "#060913", paper: [270, 480], grain: true`
- **Frame budget**: `20.0s * 30 fps = 600` frames (`<= 900` frames single-`Asobi::Reel` limit)
- **Visual QA checkpoints**:
  - Keyframe inspection across all 4 patterns:
    - `bin/export 84-rgb-fairy-strands --at 2.0 --force` (Pattern 1: Waterfall Cascade up/down trails)
    - `bin/export 84-rgb-fairy-strands --at 6.5 --force` (Pattern 2: RGB Channel Jump single-channel snap)
    - `bin/export 84-rgb-fairy-strands --at 12.5 --force` (Pattern 3: Diagonal Shimmer & Twinkle)
    - `bin/export 84-rgb-fairy-strands --at 17.5 --force` (Pattern 4: Hero full-canvas twinkle peak)
  - Framing & safe zones: confirm all 5 strands sit cleanly within `x ∈ [-92, +92]` with even side margins and primary focal burst inside Reel safe zones (`y ∈ [-168, +134]`)
  - Contrast & effects: verify dots read as delicate, realistic shining fairy pinpoints (not oversized bulbs or cartoonish halos) and adjacent strands remain sharply distinct across the `46`px pitch
  - Loop seam: confirm `t = 19.97s` dark curtain-drop resolves cleanly into `t = 0.0s` Waterfall Cascade onset with zero visual pop

## Export Targets
- [x] Standalone HTML (`bin/export 84-rgb-fairy-strands`)
- [x] Static SVG keyframe (`bin/export 84-rgb-fairy-strands --at 17.5`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- v1: Built `84-rgb-fairy-strands` with 5 completely still gently draped strands, 80 RGB pinpoint LEDs (16 per strand), grouped per-channel feathered optical bloom, and 4 classic holiday controller modes across a seamless 20.0s (600-frame) 9:16 Reel loop.
