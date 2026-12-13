# 07 — Chromatic Orb Overlaps (16:9)

- **Slug**: `07-chromatic-orb-overlaps`
- **Collections**: Geometric & Fields
- **Created**: 2026-12-02
- **Status**: Active Live Session

## Concept
Five very large, semi-transparent stained-glass circles gliding along curved toroidal paths across a widescreen `16:9` deep charcoal canvas, seamlessly wrapping from one screen edge to the opposite side. Composited with native `:screen` blending at calibrated mid-intensity colors, every 2-, 3-, 4-, and 5-way overlap smoothly blooms into a progressively brighter, distinct color with crisp edges and zero flicker.

## Visual Direction
- **Palette**: Mid-intensity stained-glass jewel tones — Rose Crimson (`#c43058`), Cobalt Blue (`#2c64cc`), Emerald Seafoam (`#22a876`), Warm Amber (`#c87e22`), and Soft Violet (`#883ec4`)
- **Background**: Deep charcoal (`#101218`)
- **Canvas / Paper**: `[480, 270]` (exact `16:9` widescreen — scales 4× cleanly to `1920 × 1080`)
- **Texture / Effects**: Native `blended(:screen)` additive glass overlaps, crisp geometric edges, subtle film grain (`grain: true`)

## Motion / Object-to-Art Design
- **Core primitives**: `circle`, `colored`, `opacity`, `move`, `blended(:screen)`, `animate`
- **Orbs**: 5 large circles (`radii 70–84`, `opacity: 0.64`) with toroidal wrapped edge copies so circles glide smoothly off one side and re-enter on the opposite side
- **Motion / Loop duration**: `every: 20` seconds seamless toroidal loop, converging organically near `t = 0.5` so 2-, 3-, 4-, and 5-way overlaps all unfold naturally

## Export Targets
- [x] Standalone looping HTML (`bin/export 07-chromatic-orb-overlaps`)
- [ ] Static SVG keyframe (`bin/export 07-chromatic-orb-overlaps --at 10`)
- [ ] Widescreen MP4 (`1920 × 1080`, H.264 `yuv420p`)

## Notes & Iterations
- v2: Replaced nested `clipped_by` SVG masks (which caused browser mask-re-layout flicker) with clean native `blended(:screen)` compositing across 5 calibrated mid-intensity stained-glass circles — zero flicker, crisp boundaries, and lightweight HTML exports.
