# 09 — RGB Fairy Strands Symphony

- **Slug**: `09-rgb-fairy-strands-symphony`
- **Collections**: Holiday, Motion
- **Preset**: `custom` (`[480, 300]` → `1920×1200`, `30` fps)
- **Canvas / Paper**: `[480, 300]` (16:10 widescreen curtain)
- **FPS**: `30`
- **Duration**: `90.0s` (`2700` frames, 10 scenes + 10 bridges, `loop: true`)
- **Poster**: `{ scene: :crescendo_curtain_drop, t: 0.65 }`
- **Created**: 2026-12-16
- **Status**: Active

## Concept
Eleven slender vertical strands of fixed red, green, and blue pinpoint fairy lights hang completely still across a wide 16:10 midnight curtain, performing a 90-second choreographed symphony of ten distinct controller programs. Without a single wire or glass bead ever shifting in space, the rig swings across slow breathing swells, rhythmic column waterfalls, harsh zero-fade RGB channel jumps, quiet winking fireflies, brisk marquee sweeps, quantized strobe matrices, diamond ripples, hyper rain, chromatic phase drift, and a full-curtain crescendo that drops into darkness to loop cleanly back to the start.

## Visual Direction
- **Style & Finish**: Clean vector optical pinpoints on a pitch-dark background, preserving the crisp, restrained realism of `84-rgb-fairy-strands` (never oversized or cartoonish halos).
- **Palettes & Skies**:
  - Background (all scenes & bridges): `#060913` (deep midnight navy-black)
  - Red LED: core `#ff3b4e`, hot pinpoint `#ffe0e3`, optical bloom `#ff1e38`
  - Green LED: core `#24e07a`, hot pinpoint `#e0ffef`, optical bloom `#00c95e`
  - Blue LED: core `#2e9aff`, hot pinpoint `#e0f2ff`, optical bloom `#147bff`
  - Unlit LED bead: `#171f33` (`1.4`px radius at `0.42` opacity)
  - Hanging wire: `#1c2640` (`0.85`px stroke at `0.60` opacity)
- **Grain & Seed**: `grain: 0.012`, `seed: 1225`
- **Surface / Medium**: `none (clean vector)` with tight per-channel feathered optical bloom (`3.5`–`5.5`px radius, `0.08`–`0.15` max opacity, `.blurred(2.2)`) and `0.7`px white-hot center pinpoints when `b > 0.6`
- **Framing & Grid**: 11 gently draped vertical strands (`x = -190..+190` at `38`px pitch, leaving `50`px balanced side margins inside `[480, 300]`) × 10 LEDs per strand (`y = -126..+126` at `28`px vertical pitch; `110` fixed dots total), centered on strand 6 (`x = 0`) for symmetrical bursts.

## Scenes & Transitions
1. **Slow Wake** (`8.0s` × `1` = `8.0s` / `240`f, `#060913`) — *Slow / gentle*: wide, unhurried breathing swells drifting across the 11-strand curtain.
2. → **LightBridge (`:blend`)** (`0.7s` / `21`f) — smooth per-bulb brightness cross-blend keeping static wires and beads locked.
3. **Waterfall Cascade** (`4.2s` × `2` = `8.4s` / `252`f, `#060913`) — *Mid / rhythmic*: alternating odd/even up-and-down column chases with `attack_decay` heads and fading tails.
4. → **LightBridge (`:blackout`)** (`0.3s` / `9`f) — crisp hardware blackout snap before mechanical channel stepping.
5. **RGB Channel Jump** (`4.5s` × `2` = `9.0s` / `270`f, `#060913`) — *Mid / harsh*: zero-fade mechanical `stepped_state` hops across isolated Red, Green, Blue, dual pairs, blackouts, and full RGB holds.
6. → **LightBridge (`:blackout`)** (`0.4s` / `12`f) — dark reset settling into sparse twilight.
7. **Firefly Dusk** (`8.0s` × `1` = `8.0s` / `240`f, `#060913`) — *Slow / gentle*: quiet prime-integer twinkling where individual dots ignite softly and wink completely off.
8. → **LightBridge (`:blend`)** (`0.6s` / `18`f) — soft fade into lateral scanner motion.
9. **Marquee Sweep** (`4.0s` × `2` = `8.0s` / `240`f, `#060913`) — *Fast / kinetic*: brisk vertical light bar rebounding left-to-right across the 11 strands with phosphor afterglow tails.
10. → **LightBridge (`:blackout`)** (`0.3s` / `9`f) — crisp blackout cut before the digital matrix.
11. **Strobe Matrix** (`4.2s` × `2` = `8.4s` / `252`f, `#060913`) — *Fast / harsh*: 21 quantized zero-fade matrix snaps cycling through checkerboards, left/right curtain splits, horizontal scan bars, odd/even strand strobes, and RGB flashes.
12. → **LightBridge (`:blackout`)** (`0.4s` / `12`f) — clean dark breath before symmetrical ripples.
13. **Diamond Ripples** (`4.5s` × `2` = `9.0s` / `270`f, `#060913`) — *Mid / gentle*: symmetrical diamond shockwaves radiating smoothly outward from the center bulb (`strand 6`).
14. → **LightBridge (`:blend`)** (`0.6s` / `18`f) — smooth blend into vertical rainfall.
15. **Hyper Rain** (`4.0s` × `2` = `8.0s` / `240`f, `#060913`) — *Fast / kinetic*: dense rapid droplets streaming down each strand at varied multi-speed integer cadences.
16. → **LightBridge (`:blend`)** (`0.7s` / `21`f) — seamless cross-blend into chromatic phase interference.
17. **RGB Phase Drift** (`8.5s` × `1` = `8.5s` / `255`f, `#060913`) — *Mid / gentle*: independent harmonic waves on Red, Green, and Blue channels drifting in and out of phase across the rig.
18. → **LightBridge (`:blend`, `freeze_to: 0.0`)** (`0.6s` / `18`f) — smooth handoff into the opening shimmer of the finale.
19. **Crescendo & Curtain Drop** (`9.5s` × `1` = `9.5s` / `285`f, `#060913`) — *Fast → slow finale*: accelerating center-out chevrons surging into a full-rig twinkling climax (`t = 0.65` hero poster), followed by a crisp top-to-bottom curtain drop into midnight darkness.
20. → **LightBridge (`:blackout`, `freeze_from: 0.99`)** (`0.6s` / `18`f) — dark curtain hold waking smoothly into Scene 1 (`Slow Wake`) for a seamless `90.0s` loop.

## Build Plan & Verification
- **Module namespace & file layout**:
  - Namespace: `RgbFairyStrandsSymphony`
  - Shared physical rig & renderer: `sequences/09-rgb-fairy-strands-symphony/rig_world.rb`
  - Custom transition: `sequences/09-rgb-fairy-strands-symphony/transitions/light_bridge.rb`
  - Scenes: `sequences/09-rgb-fairy-strands-symphony/scenes/*.rb` (10 scenes subclassing `RigScene`)
- **Contracts & determinism**:
  - All 11 wires and 110 bead geometries are built once from `stage.rng(:fairy_rig)` so positions never drift across scenes or bridges.
  - Each scene implements `#brightness_for(dot, t)` returning `0.0..1.0` and inherits `#render(t)` from `RigScene`.
  - `LightBridge` blends or blacks out per-bulb brightness without duplicating static wires or beads.
- **Visual QA checkpoints**:
  - Poster SVG: `exports/sequences/09-rgb-fairy-strands-symphony/preview.svg` (`crescendo_curtain_drop` at `t: 0.65`)
  - Headless export: `bundle exec bin/export 09-rgb-fairy-strands-symphony`

## Export Targets
- [x] Timeline HTML preview & gallery player (`bin/export 09-rgb-fairy-strands-symphony --force`)
- [x] Gallery poster SVG (`exports/sequences/09-rgb-fairy-strands-symphony/preview.svg`)
- [ ] Rendered MP4 video (`bin/render-sequence 09-rgb-fairy-strands-symphony --force`)

## Notes & Iterations
- v1: Built `09-rgb-fairy-strands-symphony` on a custom `16:10` stage (`[480, 300]` → `1920×1200` at `30` fps, `90.0s` / `2,700` frames, `loop: true`) with 11 motionless draped strands × 10 RGB pinpoint LEDs (`110` dots) across 10 varied scenes (`SlowWake`, `WaterfallCascade`, `RgbChannelJump`, `FireflyDusk`, `MarqueeSweep`, `StrobeMatrix`, `DiamondRipples`, `HyperRain`, `RgbPhaseDrift`, `CrescendoCurtainDrop`) and custom `LightBridge` (`:blend` and `:blackout`) transitions. Verified cleanly via `bundle exec bin/export 09-rgb-fairy-strands-symphony`.
- v2: Reduced `grain` from `true` (default `0.06`) to `0.012` for a much cleaner midnight backdrop with only subtle anti-banding texture.
