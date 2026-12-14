# 36 — Chromatic Slit Resonance

- **Slug**: `36-chromatic-slit-resonance`
- **Collections**: Geometric & Fields
- **Created**: 2026-12-14
- **Status**: Active

## Concept
Sparse vertical filaments of additive Red, Green, and Blue light breathe across a full-bleed 9:16 void—starting as visibly separated parallel RGB strands, sweeping inward out of sync before locking into an ultra-brief pure white flash, exploding back outward through a long evolving span of fluid turbulent squiggles, and settling into a staggered vertical harmonic sine wave chorus with a subtle prismatic fringe before straightening seamlessly for the next cycle.

## Visual Direction
- **Palette**: Pure additive RGB (`#ff2a3c`, `#1aff5c`, `#2b6bff`) summing to pure white (`#ffffff`) on overlap and cyan/yellow/magenta during channel separation
- **Background**: `Studio::Palettes.bg(:void)` (`#000000`)
- **Canvas / Paper**: `[270, 480]` (9:16 vertical portrait — scales cleanly 4× to `1080 × 1920` Reel/Story; full-bleed top-to-bottom open-ended lines extending past `±240` in `y`)
- **Texture / Effects**: `blended(:screen)` per RGB channel layer, `glowing` bloom (swelling subtly during the white-line charge), `grain: true`

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**: `Studio::Geometry.world_path(points, smooth: true)`, `line`, `outlined`, `glowing`, `blended(:screen)`, `animate(every: 30.0)`
- **Layers / Systems**:
  - `11` sparse vertical strands spaced evenly across the horizontal field (`x ∈ [-100, 100]`, leaving generous dark breathing margins on the left/right edges while spanning full-bleed vertically `y ∈ [-256, 256]`)
  - Three independent additive RGB channel layers (`Red`, `Green`, `Blue`) sharing the same strand count so resting/mid-collapse offsets read unmistakably as distinct RGB filaments, perfect center overlap flashes pure white, and subtle phase/x offsets yield prismatic sine fringes
- **Motion / Loop duration**: `30.0s` seamless autonomous loop (`900` frames at 30 fps) across four continuous acts:
  1. **Separated Vertical RGB Array (`0.0s–1.8s` + loop wrap)**: Straight, full-bleed vertical filaments already visibly separated horizontally (`BASE_RGB_SPLIT = 4.6` plus gentle periodic breathing drift) so R, G, and B strands read clearly from frame 0.
  2. **De-Synced Inward Collapse & Pure-White Flash (`0.75s–6.80s`)**: Wide per-channel (`±0.55s`) and seeded per-strand (`±0.45s`) inward stagger plus lateral crossing arcs (`WEAVE_AMP = 9.5`) send Red, Green, and Blue filaments crossing organically toward `x = 0`, converging simultaneously at `6.45s` for an **ultra-brief `0.35s` pure-white flash (`6.45s–6.80s`)** with stroke/glow surge (`2.3` width, `2.2` glow).
  3. **Long Evolving Chaotic Squiggle (`6.75s–21.30s`, `~14.5s`)**: The white core bursts outward across the field into wide fluid turbulent waveforms (`TURB_AMP = 35.0`) where RGB squiggles cross and braid across neighboring columns with phase-warped speed swells (`warp`) and energetic high-frequency early curls mellowing into sweeping fluid ribbons.
  4. **Staggered Harmonic Sine Chorus & Reset (`18.80s–30.00s`)**: Turbulence smoothly tunes into open, detuned vertical RGB standing-wave S-curves (`SINE_CYCLES = 2.5` with `SINE_DETUNE = 0.22` → R: `2.28`, G: `2.50`, B: `2.72` cycles across `480`px, `SINE_AMP = 13.0`) flexing left ↔ right with a sideways ripple (`SINE_T_STAGGER = 0.56`, `SINE_SWING_CYCLES = 5.0`), bold R/G/B swing-timing separation (`FRINGE_PHASE = 0.45`), and `38%` horizontal split before dampening back to `0` by `29.6s` to reunite seamlessly with Act 1.
- **Interactivity / Audio**: None (pure autonomous generative loop)

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Void black background (`#000000`) with `grain: true`
  2. Red channel layer (`#ff2a3c`, `blended(:screen)`, dynamic `glowing`)
  3. Green channel layer (`#1aff5c`, `blended(:screen)`, dynamic `glowing`)
  4. Blue channel layer (`#2b6bff`, `blended(:screen)`, dynamic `glowing`)
- **Architecture & determinism**:
  - `require_relative "../../lib/studio"` — use `Studio::Palettes.bg(:void)`, `Studio::Ease` (`TAU`, `clamp`, `lerp`, `apply`, `window`, `periodic_pulse`), `Studio::Layout.positions(LINE_COUNT, FIELD_WIDTH)`, and `Studio::Geometry.world_path(points, smooth: true)` (critical so vertical curves preserve exact world `x`/`y` coordinates instead of re-centering like raw `Asobi.path`).
  - Sample each strand along `y` from `-256` to `+256` (`37` sample points per curved line via `SAMPLE_STEPS = 36`, using a crisp straight `line` fast path when turbulence and sine amplitudes are zero) so smooth curves stay silky even during peak turbulent squiggles and never expose endpoints inside the `[-240, +240]` viewport.
  - Use deterministic constants / `::Random.new(SEED)` for any per-strand frequency/phase table, and `.reduce(:+)` / `Studio.compose` when combining channel layers.
- **Frame budget**: `30.0 * 30 = 900` frames (`<= 900` frame `Asobi::Reel` cap).
- **Visual QA checkpoints**:
  - Keyframe inspection:
    - `bin/export 36-chromatic-slit-resonance --force` (resting `t = 0.0` visibly separated vertical RGB strands)
    - `bin/export 36-chromatic-slit-resonance --at 4.2 --force` (Act 2 de-synced inward RGB convergence & crossing weave)
    - `bin/export 36-chromatic-slit-resonance --at 6.6 --force` (Act 2 `0.35s` pure white center flash)
    - `bin/export 36-chromatic-slit-resonance --at 11.5 --force` (Act 3 wide evolving fluid turbulent RGB squiggle braids)
    - `bin/export 36-chromatic-slit-resonance --at 24.5 --force` (Act 4 staggered vertical harmonic sine waves with subtle prismatic fringe)
  - Framing & safe zones: verify clean left/right negative-space margins inside `[270, 480]` and full-bleed top/bottom bleed past `±240` with zero clipped endpoints.
  - Contrast & effects: confirm R+G+B convergence sums cleanly to crisp `#ffffff` on `:void` without blowing out into mud, and verify the subtle prismatic fringe remains legible during the harmonic sine finale.
  - Loop seam: verify `t = 0.999` returns smoothly to straight vertical lines matching `t = 0.0` with zero jump.

## Export Targets
- [x] Standalone HTML (`bin/export 36-chromatic-slit-resonance`)
- [x] Static SVG keyframe (`bin/export 36-chromatic-slit-resonance --at 11.5`)
- [ ] Recorded video -> MP4 / GIF (`bin/convert-video <file.webm> --mp4 --gif`)

## Notes & Iterations
- Spec created via `sketch-grill` (branching the additive RGB line aesthetic of `03-rgb-grid-drift` and `04-rgb-grid-drift-story` into a 4-act vertical collapse, turbulent burst, and harmonic sine wave study).
- v1: Built 24.0s (720-frame) 9:16 portrait loop with 11 full-bleed additive RGB strands, 0.8s charged white-line singularity hold, fluid turbulent outward burst, staggered harmonic vertical sine chorus with subtle prismatic fringe, and a straight-line fast path for uncurved acts.
- v2: Expanded to 30.0s (900 frames); visibly separated R/G/B vertical strands at rest (`BASE_RGB_SPLIT = 4.6`); added wide per-channel (`±0.55s`) + seeded per-strand (`±0.45s`) inward/outward stagger and lateral crossing weave (`WEAVE_AMP = 9.5`); tightened white center hold into an ultra-brief `0.35s` flash (`6.45s–6.80s`); extended chaotic fluid turbulence to `~14.5s` (`TURB_AMP = 35.0`) with phase-warped speed swells and early high-frequency curls mellowing into rolling ribbons; kept `~6s` staggered harmonic sine wave finale.
- v3: Replaced the fast downward-scrolling Act 4 sine curtain with open `2.0`-cycle vertical standing waves (`SINE_AMP = 8.5` inside `20.0` lane spacing for crisp dark separation), staggered left-to-right sideways ripple oscillation (`SINE_T_STAGGER = 0.56`, `SINE_SWING_CYCLES = 5.0`), traveling amplitude swell, and dynamic prismatic R/G/B swing-timing fringe (`FRINGE_PHASE = 0.22`).
- v4: Boosted Act 4 individual color visibility via Options 1 + 2 (`SINE_AMP = 13.0`, `SINE_CYCLES = 2.5`, per-channel spatial harmonic detune `SINE_DETUNE = 0.22`, `FRINGE_PHASE = 0.45`, and `38%` horizontal RGB split).
